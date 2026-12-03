import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart' show LiteRtEmbeddingBackend;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Query vectors on the phone: reads `queries.tsv` (id, tab, text) from the
/// external files dir, writes `emb_queries.json`. Embedder as in emb_bench_test.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('embed queries', (tester) async {
    final dir = (await getExternalStorageDirectory())!.path;
    await FlutterEdgeAi.initialize(embeddingBackends: const [LiteRtEmbeddingBackend()]);
    await FlutterEdgeAi.installEmbedder().modelFromFile(p.join(dir, 'embeddinggemma-2-text-270m.litertlm')).install();
    final e = await FlutterEdgeAi.getActiveEmbedder(preferredBackend: PreferredBackend.cpu);
    final out = <String, List<double>>{};
    for (final l in await File(p.join(dir, 'queries.tsv')).readAsLines()) {
      final t = l.split('\t');
      if (t.length < 2) continue;
      out[t[0]] = await e.embed(EmbeddingInput.text(t[1]), taskType: TaskType.retrievalQuery);
    }
    await File(p.join(dir, 'emb_queries.json')).writeAsString(jsonEncode(out));
    debugPrint('EMBQ: ${out.length}');
    await e.close();
  });
}
