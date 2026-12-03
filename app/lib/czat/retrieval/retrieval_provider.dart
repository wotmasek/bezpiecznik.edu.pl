import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart' show LiteRtEmbeddingBackend;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../ratunek/detect/normalize.dart';
import '../llm/llm_engine_edge.dart' show defaultModelDirs;
import 'kb_database.dart';
import 'query_builder.dart';
import 'retriever.dart';
import 'stopwords_fallback.dart';
import 'vector_search.dart';

/// Stopwords from `assets/kb/stopwords.txt`, falling back to the const list.
Future<Set<String>> loadStopwords() async {
  try {
    final s = parseStopwords(
      await rootBundle.loadString('assets/kb/stopwords.txt'),
    );
    if (s.isNotEmpty) return s;
  } catch (_) {}
  return {for (final w in fallbackStopwords) normalizePl(w)};
}

/// Rescue-card phrases (`cards_index.json`) and risk phrases (`risk.json`,
/// leading `=` exact-match marker stripped) as extra domain vocabulary; empty
/// when unavailable.
Future<List<String>> loadRescuePhrases() async {
  final out = <String>[];
  try {
    final j = jsonDecode(
      await rootBundle.loadString('assets/phrases/cards_index.json'),
    );
    for (final c in (j['cards'] as List)) {
      for (final p in ((c as Map)['phrases'] as List)) {
        out.add(p.toString());
      }
    }
  } catch (_) {}
  try {
    final j = jsonDecode(
      await rootBundle.loadString('assets/phrases/risk.json'),
    );
    for (final p in (j['phrases'] as List)) {
      out.add(p.toString().replaceFirst('=', ''));
    }
  } catch (_) {}
  return out;
}

/// Opens the bundled knowledge base once and builds the [Retriever].
final retrieverProvider = FutureProvider<Retriever>((ref) async {
  final kb = await KbDatabase.openBundled();
  ref.onDispose(kb.close);
  return Retriever(
    kb,
    stopwords: await loadStopwords(),
    extraVocabulary: await loadRescuePhrases(),
  );
});

/// Chunk vectors of the bundled KB; null when it has none (BM25 alone).
final vectorIndexProvider = FutureProvider<VectorIndex?>(
  (ref) async => VectorIndex.load((await ref.watch(retrieverProvider.future)).kb),
);

/// The question embedder (on-device EmbeddingGemma 2). Loads at its first
/// use, usually a prefetch while the user types, and stays loaded.
final queryEmbedderProvider = Provider<QueryEmbedder>((ref) {
  final e = QueryEmbedder(_EdgeEmbed().call);
  ref.onDispose(e.dispose);
  return e;
});

/// BM25 + vectors for one question (odpowiedzi-ze-zrodlami.md, Wyszukiwanie).
Future<RetrievalResult> knowledgeSearch(Ref ref, String query) async {
  final bm25 = await ref.read(retrieverProvider.future);
  final index = await ref.read(vectorIndexProvider.future);
  final vector = index == null ? null : await ref.read(queryEmbedderProvider).embed(query);
  return hybridSearch(bm25: bm25, query: query, vector: vector, index: index);
}

class _EdgeEmbed {
  Future<EmbeddingModel>? _model;

  Future<List<double>> call(String text) async {
    final m = await (_model ??= _load());
    return m.embed(EmbeddingInput.text(text), taskType: TaskType.retrievalQuery);
  }

  static Future<EmbeddingModel> _load() async {
    String? path;
    for (final dir in await defaultModelDirs()) {
      final f = File(p.join(dir, embedderFileName));
      if (await f.exists()) {
        path = f.path;
        break;
      }
    }
    if (path == null) throw StateError('$embedderFileName not found');
    // Adds the embedding backend; the chat model's engine registers itself
    // in its own initialize (registries are additive).
    await FlutterEdgeAi.initialize(embeddingBackends: const [LiteRtEmbeddingBackend()]);
    await FlutterEdgeAi.installEmbedder().modelFromFile(path).install();
    // CPU: the backend the chunk vectors were made with (kb_vectors_test).
    return FlutterEdgeAi.getActiveEmbedder(preferredBackend: PreferredBackend.cpu);
  }
}
