/// Vector half of the hybrid search (odpowiedzi-ze-zrodlami.md, Wyszukiwanie):
/// chunk vectors ship in `kb.sqlite` (`chunk_vectors`, computed on a phone
/// at build time), only the question is embedded on the device.
///
/// Measured on the Mi 9T Pro (research/handoff-next/emb/): one question
/// ~135 ms on the CPU, +~320 MB RSS with the embedder loaded, no change in
/// the chat model's prefill or decode speed. To stay inside the 5% budget the
/// composer embeds the text while the user types ([QueryEmbedder.prefetch]),
/// so the send usually finds the vector ready.
library;

import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import '../../paczki/pack.dart' show embedderPackFileName;
import 'kb_database.dart';
import 'retriever.dart';

/// File name of the embedding model (EmbeddingGemma 2 text 270M, Apache-2.0,
/// litert-community/embeddinggemma-2-text-270m-litert-lm @ 9be6e8b9).
const String embedderFileName = embedderPackFileName;

/// Cosine a vector-only hit needs (no BM25 hit for the question). On the
/// hand-marked set the 27 no-source / off-topic questions reached at most
/// 0.778; answerable questions have a median of 0.805.
const double kVectorOnlyFloor = 0.79;

/// Cosine a vector hit needs to be fused with BM25 hits.
const double kVectorFloor = 0.72;

/// Chunk vectors of the knowledge base, unit length.
class VectorIndex {
  VectorIndex(this._vectors);

  final Map<String, Float32List> _vectors;

  int get length => _vectors.length;

  /// The `chunk_vectors` table, or null when the KB has none (older build,
  /// tests): retrieval then runs on BM25 alone.
  static VectorIndex? load(KbDatabase kb) {
    try {
      final rows = kb.db.select('SELECT id, vec FROM chunk_vectors');
      if (rows.isEmpty) return null;
      return VectorIndex({
        for (final r in rows)
          r['id'] as String: _unit(Float32List.view(Uint8List.fromList(r['vec'] as List<int>).buffer)),
      });
    } catch (_) {
      return null;
    }
  }

  static Float32List _unit(Float32List v) {
    var n = 0.0;
    for (final x in v) {
      n += x * x;
    }
    n = sqrt(n);
    return n == 0 ? v : Float32List.fromList([for (final x in v) x / n]);
  }

  /// Chunk ids by cosine to [query], best first, at least [floor].
  List<(String, double)> search(List<double> query, {int k = 10, double floor = kVectorFloor}) {
    final q = _unit(Float32List.fromList(query));
    final scored = <(String, double)>[];
    for (final e in _vectors.entries) {
      final v = e.value;
      if (v.length != q.length) continue;
      var d = 0.0;
      for (var i = 0; i < v.length; i++) {
        d += v[i] * q[i];
      }
      if (d >= floor) scored.add((e.key, d));
    }
    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return scored.take(k).toList();
  }
}

/// Embeds question text. [embed] returns null when no embedder is available
/// (model file missing, load failed): the caller then searches BM25 alone.
class QueryEmbedder {
  QueryEmbedder(this._embed, {this.debounce = const Duration(milliseconds: 350)});

  /// The raw embedding call (the device model); throws when unavailable.
  final Future<List<double>> Function(String text) _embed;
  final Duration debounce;

  final Map<String, Future<List<double>?>> _pending = {};
  final Map<String, List<double>> _done = {};
  Timer? _timer;
  bool _broken = false;

  /// The vector of [text]: from the cache when [prefetch] already ran it; for
  /// a follow-up searched as `previous + " " + question` the mean of the two
  /// cached vectors, so a follow-up costs no second embedding.
  Future<List<double>?> embed(String text) {
    final key = text.trim();
    if (key.isEmpty || _broken) return Future.value();
    final hit = _done[key] ?? _joined(key);
    if (hit != null) return Future.value(hit);
    return _pending[key] ??= _run(key);
  }

  List<double>? _joined(String key) {
    for (final a in _done.keys) {
      final b = _done[key.startsWith('$a ') ? key.substring(a.length + 1) : ''];
      if (b != null) return [for (var i = 0; i < b.length; i++) (_done[a]![i] + b[i]) / 2];
    }
    return null;
  }

  Future<List<double>?> _run(String key) async {
    try {
      final v = await _embed(key);
      _done[key] = v;
      // ponytail: keep the last few questions only.
      while (_done.length > 8) {
        _done.remove(_done.keys.first);
      }
      return v;
    } catch (_) {
      // ponytail: one failure turns vectors off until restart (missing model
      // file, failed load); a retry policy only if loads fail transiently.
      _broken = true;
      return null;
    } finally {
      _pending.remove(key);
    }
  }

  /// Embeds [text] once the user stops typing for [debounce].
  void prefetch(String text) {
    _timer?.cancel();
    if (text.trim().length < 3) return;
    _timer = Timer(debounce, () => unawaited(embed(text)));
  }

  void dispose() => _timer?.cancel();
}

/// [first] and [second] taken in turns (first[0], second[0], first[1], ...),
/// duplicates once. Reciprocal rank fusion was measured too: with 3 snippets
/// it kept BM25's pages and dropped the vector hits that fixed the misses
/// (research/handoff-next/retrieval.md).
List<String> interleave(List<String> first, List<String> second) {
  final out = <String>[];
  for (var i = 0; i < first.length || i < second.length; i++) {
    for (final l in [first, second]) {
      if (i < l.length && !out.contains(l[i])) out.add(l[i]);
    }
  }
  return out;
}

/// BM25 (with its gates) merged with vector hits. A BM25 hit list is
/// interleaved with vector hits above [kVectorFloor], vector first; without a BM25 hit, only vectors
/// above [kVectorOnlyFloor] count, and never for a question BM25 refused as
/// a health topic the guides do not cover ("ugryzienie węża").
Future<RetrievalResult> hybridSearch({
  required Retriever bm25,
  required String query,
  required List<double>? vector,
  VectorIndex? index,
  int k = kDefaultTopK,
}) async {
  final lexical = await bm25.search(query, k: k);
  if (vector == null || index == null) return _take(lexical, k);
  final vec = index.search(vector);
  final List<String> ids;
  if (lexical.decision == RetrievalDecision.found) {
    ids = interleave([for (final v in vec) v.$1], [for (final c in lexical.chunks) c.id]);
  } else if (lexical.uncovered) {
    return lexical;
  } else {
    ids = [for (final v in vec) if (v.$2 >= kVectorOnlyFloor) v.$1];
  }
  if (ids.isEmpty) return _take(lexical, k);
  final known = {for (final c in lexical.chunks) c.id: c};
  final missing = [for (final id in ids.take(k)) if (!known.containsKey(id)) id];
  final fetched = await bm25.sourcesFor(missing);
  final chunks = [for (final id in ids.take(k)) known[id] ?? fetched[id]].whereType<KbChunk>().toList();
  return RetrievalResult(decision: RetrievalDecision.found, chunks: chunks, matchQuery: lexical.matchQuery);
}

RetrievalResult _take(RetrievalResult r, int k) => r.chunks.length <= k
    ? r
    : RetrievalResult(decision: r.decision, chunks: r.chunks.take(k).toList(), matchQuery: r.matchQuery);
