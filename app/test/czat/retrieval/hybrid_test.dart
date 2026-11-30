// Hybrid search (handoff item 2): BM25 + chunk vectors from kb.sqlite.
import 'dart:io';
import 'dart:typed_data';

import 'package:bezpiecznik/czat/retrieval/kb_database.dart';
import 'package:bezpiecznik/czat/retrieval/query_builder.dart';
import 'package:bezpiecznik/czat/retrieval/retriever.dart';
import 'package:bezpiecznik/czat/retrieval/vector_search.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('interleave takes turns, first list first, duplicates once', () {
    expect(interleave(['v1', 'b1', 'v2'], ['b1', 'b2']), ['v1', 'b1', 'b2', 'v2']);
  });

  group('QueryEmbedder', () {
    test('cache, follow-up mean, failure turns vectors off', () async {
      final calls = <String>[];
      var fail = false;
      final e = QueryEmbedder((t) async {
        calls.add(t);
        if (fail) throw StateError('no model');
        return t == 'a' ? [1.0, 0.0] : [0.0, 1.0];
      });
      expect(await e.embed('a'), [1.0, 0.0]);
      expect(await e.embed(' a '), [1.0, 0.0]);
      expect(await e.embed('b c'), [0.0, 1.0]);
      expect(await e.embed('a b c'), [0.5, 0.5]); // "<previous> <question>"
      expect(calls, ['a', 'b c']);
      fail = true;
      expect(await e.embed('new'), isNull);
      expect(await e.embed('other'), isNull);
      expect(calls, ['a', 'b c', 'new']);
    });

    test('prefetch embeds after the pause, once', () async {
      final calls = <String>[];
      final e = QueryEmbedder((t) async {
        calls.add(t);
        return [1.0];
      }, debounce: const Duration(milliseconds: 10));
      e.prefetch('Jak');
      e.prefetch('Jak zatamować');
      await Future<void>.delayed(const Duration(milliseconds: 30));
      await e.embed('Jak zatamować');
      expect(calls, ['Jak zatamować']);
    });
  });

  final hasKb = File('assets/generated/kb.sqlite').existsSync();
  group('hybridSearch on kb.sqlite', () {
    late KbDatabase kb;
    late Retriever bm25;
    late VectorIndex? index;
    setUpAll(() {
      if (!hasKb) return;
      kb = KbDatabase(sqlite3.open('assets/generated/kb.sqlite', mode: OpenMode.readOnly));
      bm25 = Retriever(kb, stopwords: parseStopwords(File('assets/kb/stopwords.txt').readAsStringSync()));
      index = VectorIndex.load(kb);
    });
    tearDownAll(() {
      if (hasKb) kb.close();
    });

    List<double> vectorOf(String id) => _decode(kb, id);

    test('every chunk has a vector', () {
      expect(index, isNotNull);
      expect(index!.length, kb.db.select('SELECT count(*) AS n FROM chunks').first['n']);
    });

    test('without a vector it is BM25 alone', () async {
      final h = await hybridSearch(bm25: bm25, query: 'Jak zatamować krwotok?', vector: null, index: index);
      final b = await bm25.search('Jak zatamować krwotok?');
      expect(h.chunks.map((c) => c.id), b.chunks.map((c) => c.id));
    });

    test('a strong vector hit answers when BM25 finds nothing; vector goes first', () async {
      const id = 'erc-2025-broszura-resuscytacja-dla-kazdego-s26-f1';
      final off = await hybridSearch(bm25: bm25, query: 'asdf qwer', vector: vectorOf(id), index: index);
      expect(off.decision, RetrievalDecision.found);
      expect(off.chunks.first.id, id);
      final mixed = await hybridSearch(bm25: bm25, query: 'Jak zatamować krwotok?', vector: vectorOf(id), index: index);
      expect(mixed.chunks.first.id, id);
    });

    test('a topic the guides do not cover stays refused whatever the vector', () async {
      final r = await hybridSearch(
        bm25: bm25,
        query: 'Co robić przy ugryzieniu węża?',
        vector: vectorOf('erc-2025-pierwsza-pomoc-s12-f1'),
        index: index,
      );
      expect(r.decision, RetrievalDecision.noSource);
    });
  }, skip: hasKb ? false : 'no kb.sqlite');
}

List<double> _decode(KbDatabase kb, String id) {
  final bytes = kb.db.select('SELECT vec FROM chunk_vectors WHERE id = ?', [id]).first['vec'] as List<int>;
  final data = ByteData.sublistView(Uint8List.fromList(bytes));
  return [for (var i = 0; i < bytes.length; i += 4) data.getFloat32(i, Endian.little)];
}
