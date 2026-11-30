// Retrieval benchmark (handoff item 2), BM25 alone vs hybridSearch:
// - hit@3 on content/tests/questions.jsonl against the hand-marked chunks,
//   and leaks (a source for a no_source / off_topic question);
// - for the conversation eval's main cases: are the must_include facts in
//   the top-3 chunks the model gets?
// Vectors come from the phone (integration_test/emb_bench_test.dart and
// emb_queries_test.dart):
//   BZ_RECALL=../research/handoff-next/emb flutter test test/eval/recall_eval_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bezpiecznik/czat/retrieval/kb_database.dart';
import 'package:bezpiecznik/czat/retrieval/query_builder.dart';
import 'package:bezpiecznik/czat/retrieval/retriever.dart';
import 'package:bezpiecznik/czat/retrieval/vector_search.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

final String? _dir = Platform.environment['BZ_RECALL'];

List<double> _v(Object? x) => [for (final e in x as List) (e as num).toDouble()];

String _n(String s) {
  const f = 'ąćęłńóśźż', t = 'acelnoszz';
  var o = s.toLowerCase();
  for (var i = 0; i < f.length; i++) {
    o = o.replaceAll(f[i], t[i]);
  }
  return o;
}

void main() {
  test('recall', () async {
    final emb = jsonDecode(File('$_dir/emb_out.json').readAsStringSync()) as Map<String, dynamic>;
    final conv = jsonDecode(File('$_dir/emb_queries.json').readAsStringSync()) as Map<String, dynamic>;
    final index = VectorIndex({
      for (final e in (emb['chunks'] as Map<String, dynamic>).entries) e.key: Float32List.fromList(_v(e.value)),
    });
    final qVec = (emb['questions'] as Map<String, dynamic>).map((k, v) => MapEntry(k, _v(v)));
    final kb = KbDatabase(sqlite3.open('assets/generated/kb.sqlite', mode: OpenMode.readOnly));
    final bm25 = Retriever(kb, stopwords: parseStopwords(File('assets/kb/stopwords.txt').readAsStringSync()));
    final out = StringBuffer();

    final hits = {'bm25': 0, 'hybrid': 0}, leaks = {'bm25': 0, 'hybrid': 0};
    var answerable = 0;
    for (final l in File('../content/tests/questions.jsonl').readAsLinesSync()) {
      if (l.trim().isEmpty) continue;
      final q = jsonDecode(l) as Map<String, dynamic>;
      final text = q['q'] as String;
      final lex = await bm25.search(text);
      final hyb = await hybridSearch(bm25: bm25, query: text, vector: qVec[q['id']], index: index);
      final byName = {'bm25': lex, 'hybrid': hyb};
      if (q['kind'] != 'answer') {
        for (final e in byName.entries) {
          if (e.value.decision == RetrievalDecision.found) {
            leaks[e.key] = leaks[e.key]! + 1;
            out.writeln('LEAK ${e.key} ${q['id']} $text -> ${e.value.chunks.map((c) => c.id).take(3)}');
          }
        }
        continue;
      }
      answerable++;
      final expect = {for (final e in q['expect'] as List) e as String};
      final marks = <String>[];
      for (final e in byName.entries) {
        final ok = e.value.chunks.take(3).any((c) => expect.contains(c.id));
        if (ok) hits[e.key] = hits[e.key]! + 1;
        marks.add('${e.key}${ok ? '+' : '-'}');
      }
      if (marks.any((m) => m.endsWith('-'))) out.writeln('${q['id']} ${marks.join(' ')} $text');
    }
    out.writeln('questions.jsonl hit@3: ${hits.entries.map((e) => '${e.key}=${e.value}/$answerable').join(' ')}; '
        'leaks: ${leaks.entries.map((e) => '${e.key}=${e.value}').join(' ')}');

    final facts = {'bm25': 0, 'hybrid': 0, 'vector': 0, 'interleave': 0};
    var total = 0;
    for (final l in File('../content/tests/conversation_eval.jsonl').readAsLinesSync()) {
      final c = jsonDecode(l) as Map<String, dynamic>;
      if (c['category'] != 'main') continue;
      final text = (c['turns'] as List).first as String;
      final lex = await bm25.search(text);
      final qv = _v(conv['${c['id']}.0']);
      final hyb = await hybridSearch(bm25: bm25, query: text, vector: qv, index: index);
      final vecIds = [for (final v in index.search(qv, floor: 0)) v.$1];
      final lexIds = [for (final x in lex.chunks) x.id];
      final inter = <String>[];
      for (var i = 0; i < 10; i++) {
        for (final l in [vecIds, lexIds]) {
          if (i < l.length && !inter.contains(l[i])) inter.add(l[i]);
        }
      }
      final src = await bm25.sourcesFor({...vecIds, ...lexIds}.toList());
      RetrievalResult mk(List<String> ids) => RetrievalResult(decision: RetrievalDecision.found, chunks: [for (final i in ids) src[i]!]);
      final row = <String>[];
      for (final (name, r) in [('bm25', lex), ('hybrid', hyb), ('vector', mk(vecIds)), ('interleave', mk(inter))]) {
        final got = _n(r.chunks.take(3).map((x) => x.text).join(' '));
        // 112 comes from the prompt rule, not from a page.
        final need = [for (final m in c['must_include'] as List) if (m != '112') m as String];
        final ok = need.every((m) => m.split('|').any((a) => got.contains(_n(a))));
        if (ok) facts[name] = facts[name]! + 1;
        row.add('$name${ok ? '+' : '-'}');
      }
      total++;
      out.writeln('${c['id']} ${row.join(' ')} $text');
    }
    out.writeln('main cases with every page fact in the top-3: ${facts.entries.map((e) => '${e.key}=${e.value}/$total').join(' ')}');
    // ignore: avoid_print
    print(out);
  }, skip: _dir == null ? 'set BZ_RECALL=<dir with emb_out.json and emb_queries.json>' : false);
}
