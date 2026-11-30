import 'dart:convert';
import 'dart:io';

import 'package:bezpiecznik/czat/answer/answer_prompt.dart';
import 'package:bezpiecznik/czat/retrieval/kb_database.dart';
import 'package:bezpiecznik/czat/retrieval/retrieval_provider.dart';
import 'package:bezpiecznik/czat/retrieval/retriever.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart'
    show LiteRtEmbeddingBackend, LiteRtLmEngine;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Embedder cost next to the chat model on a phone (handoff item 2, 5% rule).
/// Needs in the app's external files dir: `gemma-4-E2B-it.litertlm` and
/// `embeddinggemma-2-text-270m.litertlm`, `questions.jsonl` (content/tests). Run (keep --no-uninstall):
///   flutter test integration_test/emb_bench_test.dart --no-uninstall -d SERIAL
/// Rounds A (chat only) and B (embedder loaded, query embedded before each
/// turn) alternate A B A B so heat and drift show. Prints `EMB:` lines and
/// writes `emb_out.json` (chunk + question vectors) next to the models.
const _turns = [
  'Jak przygotować się na brak prądu?',
  'A ile wody?',
  'Dzięki',
  'Co robić, gdy usłyszę syreny alarmowe?',
];
const _profile = 'dorosły, dziecko; pies; parter, bez windy.';

void _log(String m) => debugPrint('EMB: t=${DateTime.now().millisecondsSinceEpoch} rss_mb=${ProcessInfo.currentRss >> 20} $m');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('embedder bench', (tester) async {
    final dir = (await getExternalStorageDirectory())!.path;
    await FlutterEdgeAi.initialize(
      inferenceEngines: const [LiteRtLmEngine()],
      embeddingBackends: const [LiteRtEmbeddingBackend()],
    );
    await FlutterEdgeAi.installModel(modelType: ModelType.gemma4, fileType: ModelFileType.litertlm)
        .fromFile(p.join(dir, 'gemma-4-E2B-it.litertlm'))
        .install();
    await FlutterEdgeAi.installEmbedder()
        .modelFromFile(p.join(dir, 'embeddinggemma-2-text-270m.litertlm'))
        .install();

    final kb = await KbDatabase.openBundled();
    final retriever = Retriever(kb, stopwords: await loadStopwords(), extraVocabulary: await loadRescuePhrases());
    final system = answerSystemPrompt(profile: _profile);

    var sw = Stopwatch()..start();
    final model = await FlutterEdgeAi.getActiveModel(maxTokens: kModelContextTokens, preferredBackend: PreferredBackend.cpu);
    _log('llm_load_ms=${sw.elapsedMilliseconds}');

    EmbeddingModel? embedder;

    Future<void> round(String label) async {
      sw = Stopwatch()..start();
      final chat = await model.openChat(
        temperature: 0,
        enableThinking: false,
        systemInstruction: system,
        maxOutputTokens: kAnswerMaxTokens,
        modelType: ModelType.gemma4,
      );
      // Same hidden prime turn as FlutterEdgeAiRuntime.prepare.
      await chat.addQuery(Message.text(text: '(Początek rozmowy. Odpowiedz jednym słowem: Gotowe.)', isUser: true));
      await for (final r in chat.generateChatResponseAsync()) {
        if (r is TextResponse && r.token.isNotEmpty) {
          await chat.stopGeneration();
          break;
        }
      }
      _log('round=$label prime_ms=${sw.elapsedMilliseconds}');
      String? prev;
      for (final q in _turns) {
        final t0 = Stopwatch()..start();
        var embedMs = -1;
        if (embedder != null) {
          await embedder!.embed(EmbeddingInput.text(q), taskType: TaskType.retrievalQuery);
          embedMs = t0.elapsedMilliseconds;
        }
        final res = await retriever.search(prev != null && q.split(' ').length <= 3 ? '$prev $q' : q);
        final chunks = res.decision == RetrievalDecision.found ? res.chunks.take(kMaxPromptChunks).toList() : const <KbChunk>[];
        final pre = t0.elapsedMilliseconds;
        await chat.addQuery(Message.text(text: snippetMessage(q, chunks), isUser: true));
        int? ttft;
        final out = StringBuffer();
        await for (final r in chat.generateChatResponseAsync()) {
          if (r is TextResponse && r.token.isNotEmpty) {
            ttft ??= t0.elapsedMilliseconds;
            out.write(r.token);
          }
        }
        final total = t0.elapsedMilliseconds;
        final text = out.toString();
        _log('round=$label q="$q" embed_ms=$embedMs pre_ms=$pre ttft_ms=$ttft total_ms=$total chunks=${chunks.length} '
            'out_chars=${text.length} decode_cps=${ttft == null || total == ttft ? 0 : (text.length * 1000 / (total - ttft)).toStringAsFixed(1)} '
            'answer=${text.replaceAll('\n', ' / ').substring(0, text.length.clamp(0, 120))}');
        prev = q;
      }
      await chat.close();
    }

    Future<void> loadEmbedder() async {
      final s = Stopwatch()..start();
      embedder = await FlutterEdgeAi.getActiveEmbedder(preferredBackend: PreferredBackend.cpu);
      _log('emb_load_ms=${s.elapsedMilliseconds} backend=${embedder!.activeBackend}');
    }

    await round('A1');
    await loadEmbedder();

    // Vectors of every chunk and every hand-marked question (recall@3 offline).
    final chunks = kb.db.select(
      'SELECT c.id, d.title, c.chapter, c.text FROM chunks c JOIN documents d ON d.doc_id = c.doc_id ORDER BY c.id',
    );
    final vecs = <String, List<double>>{};
    sw = Stopwatch()..start();
    for (final r in chunks) {
      final title = [r['title'], r['chapter']].whereType<String>().where((s) => s.isNotEmpty).join(' — ');
      vecs[r['id'] as String] = await embedder!.embed(
        EmbeddingInput.text(title.isEmpty ? '${r['text']}' : '$title. ${r['text']}'),
        taskType: TaskType.retrievalDocument,
      );
    }
    _log('chunks=${chunks.length} embed_all_ms=${sw.elapsedMilliseconds}');
    final qs = <String, List<double>>{};
    final qms = <int>[];
    for (final line in const LineSplitter().convert(await File(p.join(dir, 'questions.jsonl')).readAsString())) {
      if (line.trim().isEmpty) continue;
      final j = jsonDecode(line) as Map<String, dynamic>;
      final s = Stopwatch()..start();
      qs[j['id'] as String] = await embedder!.embed(EmbeddingInput.text(j['q'] as String), taskType: TaskType.retrievalQuery);
      qms.add(s.elapsedMilliseconds);
    }
    qms.sort();
    _log('questions=${qs.length} query_ms_median=${qms[qms.length ~/ 2]} p90=${qms[(qms.length * 9) ~/ 10]} max=${qms.last}');
    await File(p.join(dir, 'emb_out.json')).writeAsString(jsonEncode({'chunks': vecs, 'questions': qs}));

    await round('B1');
    await embedder!.close();
    embedder = null;
    _log('emb_closed');
    await round('A2');
    await loadEmbedder();
    await round('B2');
    await embedder!.close();
    await model.close();
    kb.close();
    _log('done');
  }, timeout: const Timeout(Duration(minutes: 40)));
}
