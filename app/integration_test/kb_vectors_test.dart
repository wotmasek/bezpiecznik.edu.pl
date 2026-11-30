import 'dart:convert';
import 'dart:io';

import 'package:bezpiecznik/czat/retrieval/kb_database.dart';
import 'package:bezpiecznik/czat/retrieval/vector_search.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart' show LiteRtEmbeddingBackend;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Build step, run on a phone after the knowledge content changes: embeds
/// every chunk of the bundled kb.sqlite with the app's embedder (CPU, the
/// backend the app uses for questions) and writes `kb_vectors.json` to the
/// external files dir. Then on the laptop:
///   adb pull /sdcard/Android/data/pl.edu.bezpiecznik.bezpiecznik/files/kb_vectors.json content/vectors/chunks.json
///   uv run --script tools/build_knowledge.py
/// Needs `embeddinggemma-2-text-270m.litertlm` in the external files dir.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('kb vectors', (tester) async {
    final dir = (await getExternalStorageDirectory())!.path;
    await FlutterEdgeAi.initialize(embeddingBackends: const [LiteRtEmbeddingBackend()]);
    await FlutterEdgeAi.installEmbedder().modelFromFile(p.join(dir, embedderFileName)).install();
    final e = await FlutterEdgeAi.getActiveEmbedder(preferredBackend: PreferredBackend.cpu);
    final kb = await KbDatabase.openBundled();
    final out = <String, Object>{};
    // Same text as tools/build_knowledge.py embed_text().
    for (final r in kb.db.select(
      'SELECT c.id, d.title, c.chapter, c.text FROM chunks c JOIN documents d ON d.doc_id = c.doc_id ORDER BY c.id',
    )) {
      final title = [r['title'], r['chapter']].whereType<String>().where((s) => s.isNotEmpty).join(' — ');
      final text = title.isEmpty ? r['text'] as String : '$title. ${r['text']}';
      final v = await e.embed(EmbeddingInput.text(text), taskType: TaskType.retrievalDocument);
      out[r['id'] as String] = {'text': text, 'v': [for (final x in v) double.parse(x.toStringAsFixed(6))]};
    }
    await File(p.join(dir, 'kb_vectors.json')).writeAsString(jsonEncode({
      'model': embedderFileName,
      'task': 'retrievalDocument',
      'chunks': out,
    }));
    debugPrint('KBVEC: ${out.length}');
    await e.close();
    kb.close();
  }, timeout: const Timeout(Duration(minutes: 10)));
}
