// System eval: runs content/tests/system/cases.jsonl through the app's real
// AnswerService (router: rescue cards -> map -> kit -> sourced pipeline) with
// the host llama-server. Writes one JSON row per turn and run; hard checks are
// computed here, the rubric is judged later by tools/judge.py.
//   BZ_SYS_EVAL=1 flutter test test/eval/system_eval_test.dart
// Env: BZ_SYS_OUT (output .jsonl, required), BZ_SYS_RUNS (default 3),
// BZ_SYS_ONLY (comma ids), BZ_EVAL_URL (default http://127.0.0.1:8080),
// BZ_SYS_VECTORS (json: text -> phone query vector; missing texts are listed
// in <out>.missing_vectors.txt and searched with BM25 only).
// Driven by tools/quality_gate.py; see QUALITY.md.
import 'dart:convert';
import 'dart:io';

import 'package:bezpiecznik/czat/intent/kit_answer.dart';
import 'package:bezpiecznik/czat/templates/steps_panel.dart' show stepsCollapsedCount, stepsShowAllLabel;
import 'package:bezpiecznik/czat/answer/conversation.dart' show isCrisis;
import 'package:bezpiecznik/czat/answer/diacritics.dart';
import 'package:bezpiecznik/czat/answer/pipeline_answer_service.dart';
import 'package:bezpiecznik/czat/answer_router.dart';
import 'package:bezpiecznik/czat/llm/llm_engine_host.dart';
import 'package:bezpiecznik/czat/llm/llm_provider.dart';
import 'package:bezpiecznik/czat/retrieval/kb_database.dart';
import 'package:bezpiecznik/czat/retrieval/query_builder.dart';
import 'package:bezpiecznik/czat/retrieval/retrieval_provider.dart';
import 'package:bezpiecznik/czat/retrieval/retriever.dart';
import 'package:bezpiecznik/czat/retrieval/vector_search.dart';
import 'package:bezpiecznik/czat/templates/panel_model.dart';
import 'package:bezpiecznik/czat/ui/answer_service.dart';
import 'package:bezpiecznik/profil/profile_model.dart';
import 'package:bezpiecznik/profil/profile_store.dart';
import 'package:bezpiecznik/ratunek/detect/risk_detector.dart';
import 'package:bezpiecznik/ratunek/ui/rescue_answer.dart';
import 'package:bezpiecznik/ustawienia/settings_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

final _env = Platform.environment;
final bool _on = _env['BZ_SYS_EVAL'] == '1';
const _caseDir = '../content/tests/system';

/// Assets straight from disk: the eval needs no widget binding (the test
/// binding would block HTTP to the host model).
class _DiskBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(Uint8List.fromList(await File(key).readAsBytes()));
}

class _Profile extends ProfileNotifier {
  _Profile(this.p);
  final HouseholdProfile p;
  @override
  Future<HouseholdProfile> build() async => p;
}

class _Settings extends SettingsNotifier {
  @override
  Future<AppSettings> build() async => const AppSettings();
}

String _norm(String s) {
  const from = 'ąćęłńóśźż';
  const to = 'acelnoszz';
  var o = s.toLowerCase();
  for (var i = 0; i < from.length; i++) {
    o = o.replaceAll(from[i], to[i]);
  }
  return o;
}

bool _hit(String text, String spec) => spec.split('|').any((a) => _norm(text).contains(_norm(a)));

void _strings(Object? v, List<String> out, [String? key]) {
  if (v is String) {
    if (!const {'type', 'source_id', 'kind', 'target', 'kit_id', 'card_id', 'aed_card_id'}.contains(key)) out.add(v);
  } else if (v is Map) {
    v.forEach((k, x) => _strings(x, out, k.toString()));
  } else if (v is List) {
    for (final x in v) {
      _strings(x, out, key);
    }
  }
}

/// The text the user sees, with "[k]" after an item that shows a source
/// chip (k = position in the answer's sources, as listed to the judge). The
/// app renders chips, not "[n]"; without this the judge failed sourced
/// answers for "no [n]" (fixes5 m01, m09).
String _panelText(AssistantAnswer a, ChatPanel p) {
  final ids = a.sources.keys.toList();
  String cite(PanelItem i) {
    final k = i.sourceId == null ? -1 : ids.indexOf(i.sourceId!);
    return k < 0 ? i.text : '${i.text} [${k + 1}]';
  }

  if (p is ChatTextPanel) return p.items.any((i) => i.sourceId != null) ? p.items.map(cite).join() : p.text;
  if (p is StepsPanel) {
    final items = p.itemsFor(a.selectedVariant);
    return [
      if (p.title.isNotEmpty) p.title,
      for (final (n, i) in items.indexed) ...[
        // The app shows stepsCollapsedCount steps and a button for the rest.
        if (n == stepsCollapsedCount && items.length > stepsCollapsedCount)
          '[zwinięte w aplikacji, widoczne po dotknięciu „${stepsShowAllLabel(items.length)}”:]',
        '${n + 1}. ${cite(i)}',
      ],
    ].join('\n');
  }
  if (p is BulletsPanel) return [if (p.title.isNotEmpty) p.title, for (final i in p.items) '- ${cite(i)}'].join('\n');
  if (p is MapPanel) return '[karta mapy: ${p.raw['target']}]';
  if (p is QuotePanel) return a.sources[p.sourceId]?.text ?? '';
  final o = <String>[];
  _strings(p.raw, o);
  return o.join('\n');
}

/// Which module produced the answer: the router's choice, read from the
/// answer (origin, panels) and, for crisis, from the same detector the
/// pipeline uses.
String _module(AssistantAnswer a, String question) {
  final ps = a.panels;
  if (a.origin == AnswerOrigin.rescueCard) return 'rescue';
  if (ps.any((p) => p is TodoPanel)) return 'kit';
  if (ps.any((p) => p is MapPanel)) return 'map';
  if (isCrisis(question)) return 'crisis';
  if (ps.any((p) => p is NoSourcePanel) || a.origin == AnswerOrigin.refusal) return 'refusal';
  if (a.sources.isNotEmpty) return 'sourced';
  return 'chat';
}

const _openers = ['rozumiem', 'oczywiscie', 'swietne pytanie', 'dobre pytanie', 'jasne,', 'z checia', 'dziekuje za'];

Future<List<Map<String, Object?>>> _runCase(AnswerService svc, Map<String, dynamic> c, int run) async {
  final turns = (c['turns'] as List).cast<String>();
  final expect = (c['expect'] as Map?)?.cast<String, dynamic>() ?? const {};
  final inc = ((c['must_include'] as List?) ?? const []).cast<String>();
  final exc = ((c['must_not_include'] as List?) ?? const []).cast<String>();
  final history = <ChatTurn>[];
  String? prev;
  final rows = <Map<String, Object?>>[];
  for (var i = 0; i < turns.length; i++) {
    final q = turns[i];
    final last = i == turns.length - 1;
    final sw = Stopwatch()..start();
    AssistantAnswer? ans;
    String? err;
    try {
      final events = await svc
          .answer(q, ChatContext(chatId: 'sys-${c['id']}-$run', previousQuestion: prev, history: List.of(history)))
          .toList()
          .timeout(const Duration(minutes: 4));
      for (final e in events) {
        if (e is AnswerReady) ans = e.answer;
        if (e is AnswerFailed) err = e.message;
      }
      err ??= ans == null ? 'no answer' : null;
    } catch (e) {
      err = '$e';
    }
    sw.stop();
    final a = ans ?? const AssistantAnswer();
    final text = err != null && ans == null
        ? err
        : a.panels.map((p) => _panelText(a, p)).where((s) => s.isNotEmpty).join('\n');
    final module = _module(a, q);
    final call = a.panels.any((p) => p is CallPanel);
    final problems = <String>[];
    if (err != null) problems.add('error: $err');
    if (last) {
      final m = expect['module'] as String?;
      if (m != null && m != 'any' && !m.split('|').contains(module)) problems.add('module $module, expected $m');
      final s = expect['sources'];
      if (s == true && a.sources.isEmpty) problems.add('no sources, expected some');
      if (s == false && a.sources.isNotEmpty) problems.add('${a.sources.length} sources, expected none');
      final card = expect['card'] as String?;
      final got = a.cardId == null ? null : '${a.cardId}/${a.selectedVariant ?? '-'}';
      if (card != null && got != card) problems.add('card $got, expected $card');
      final k = expect['call_112'];
      if (k == true && !call) problems.add('no 112 button');
      if (k == false && call) problems.add('112 button not expected');
      for (final x in inc) {
        if (!_hit(text, x)) problems.add('missing "$x"');
      }
    }
    for (final x in exc) {
      if (_hit(text, x)) problems.add('banned "$x"');
    }
    final t = _norm(text.trimLeft());
    final opener = _openers.where(t.startsWith).firstOrNull;
    if (opener != null) problems.add('opener "$opener"');
    rows.add({
      'case': c['id'],
      'category': c['category'],
      'weight': c['weight'],
      'run': run,
      'turn': i,
      'last': last,
      'question': q,
      'answer': text,
      'module': module,
      'card': a.cardId == null ? null : '${a.cardId}/${a.selectedVariant ?? '-'}',
      'map_target': [for (final p in a.panels) if (p is MapPanel) p.raw['target']].firstOrNull,
      'panels': [for (final p in a.panels) p.type],
      'call_112': call,
      'sources': [for (final s in a.sources.values) {'title': s.docTitle, 'page': s.pageLabel, 'text': s.text}],
      'latency_ms': sw.elapsedMilliseconds,
      'hard_problems': problems,
      'hard_pass': problems.isEmpty,
    });
    history
      ..add((user: true, text: q, chat: false))
      ..add((user: false, text: text, chat: a.panels.any((p) => p is ChatTextPanel)));
    if (history.length > 6) history.removeRange(0, history.length - 6);
    prev = q;
  }
  return rows;
}

void main() {
  // Texts the pipeline embeds (Polish letters restored), for the phone step
  // of tools/quality_gate.py. No model needed.
  test('list query texts', () async {
    final texts = <String>{kAlarmQuery};
    for (final l in File('$_caseDir/cases.jsonl').readAsLinesSync()) {
      if (l.trim().isEmpty) continue;
      for (final t in ((jsonDecode(l) as Map)['turns'] as List).cast<String>()) {
        texts.add(restoreDiacritics(t));
      }
    }
    File(_env['BZ_SYS_TEXTS']!).writeAsStringSync(texts.map((t) => '$t\n').join());
  }, skip: _env['BZ_SYS_TEXTS'] == null ? 'set BZ_SYS_TEXTS=<out file>' : false);

  test('system eval', () async {
    final outPath = _env['BZ_SYS_OUT'] ?? (throw StateError('set BZ_SYS_OUT'));
    final runs = int.tryParse(_env['BZ_SYS_RUNS'] ?? '') ?? 3;
    final only = (_env['BZ_SYS_ONLY'] ?? '').split(',').where((s) => s.isNotEmpty).toSet();
    final url = _env['BZ_EVAL_URL'] ?? 'http://127.0.0.1:8080';
    final cases = [
      for (final l in File('$_caseDir/cases.jsonl').readAsLinesSync())
        if (l.trim().isNotEmpty) jsonDecode(l) as Map<String, dynamic>,
    ].where((c) => only.isEmpty || only.contains(c['id'])).toList();
    final profiles = (jsonDecode(File('$_caseDir/profiles.json').readAsStringSync()) as Map<String, dynamic>)
        .map((k, v) => MapEntry(k, HouseholdProfile.fromJson((v as Map).cast<String, dynamic>())));
    final vecFile = _env['BZ_SYS_VECTORS'];
    final vectors = vecFile == null || !File(vecFile).existsSync()
        ? <String, List<double>>{}
        : (jsonDecode(File(vecFile).readAsStringSync()) as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, [for (final x in v as List) (x as num).toDouble()]));
    final missing = <String>{};

    final kb = KbDatabase(sqlite3.open('assets/generated/kb.sqlite', mode: OpenMode.readOnly));
    final retriever = Retriever(kb, stopwords: parseStopwords(File('assets/kb/stopwords.txt').readAsStringSync()));
    final risk = RiskDetector(
      risk: jsonDecode(File('assets/phrases/risk.json').readAsStringSync()) as Map<String, dynamic>,
      cardsIndex: jsonDecode(File('assets/phrases/cards_index.json').readAsStringSync()) as Map<String, dynamic>,
    );
    final rescue = await RescueAnswerService.load(_DiskBundle());
    final out = File(outPath)..parent.createSync(recursive: true);
    final sink = out.openWrite();
    // A fresh container per case: no state leaks between cases.
    for (final run in [for (var r = 1; r <= runs; r++) r]) {
      for (final c in cases) {
        final profile = profiles[c['profile'] ?? 'default'] ?? (throw StateError('unknown profile in ${c['id']}'));
        final container = ProviderContainer(overrides: [
          llmEngineProvider.overrideWith((ref) {
            final e = HostLlmEngine(baseUrl: url);
            ref.onDispose(e.dispose);
            return e;
          }),
          retrieverProvider.overrideWith((ref) async => retriever),
          answerRiskDetectorProvider.overrideWith((ref) async => risk),
          rescueAnswerServiceProvider.overrideWith((ref) async => rescue),
          // rootBundle fails without the widget binding and the kit module
          // swallows it: kit scored 0% in the first gate runs.
          kitAnswerServiceProvider.overrideWithValue(KitAnswerService(_DiskBundle())),
          queryEmbedderProvider.overrideWithValue(QueryEmbedder((t) async {
            final v = vectors[t];
            if (v == null) missing.add(t);
            return v ?? const [0.0];
          })),
          profileProvider.overrideWith(() => _Profile(profile)),
          settingsProvider.overrideWith(_Settings.new),
        ]);
        final rows = await _runCase(container.read(routedAnswerServiceProvider), c, run);
        for (final r in rows) {
          sink.writeln(jsonEncode(r));
        }
        stdout.writeln('run $run ${c['id']} ${rows.every((r) => r['hard_pass'] == true) ? 'ok' : 'HARD-FAIL'} '
            '${rows.map((r) => '${r['module']}/${r['latency_ms']}ms').join(' ')}');
        container.dispose();
      }
    }
    await sink.close();
    File('$outPath.missing_vectors.txt').writeAsStringSync(missing.map((s) => '$s\n').join());
    kb.close();
  }, skip: _on ? false : 'set BZ_SYS_EVAL=1', timeout: const Timeout(Duration(hours: 4)));
}
