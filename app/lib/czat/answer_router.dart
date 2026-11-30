import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ratunek/ui/rescue_answer.dart';
import 'answer/pipeline_answer_service.dart';
import 'chat_module.dart';
import 'intent/kit_answer.dart';
import 'intent/map_answer.dart';
import 'ui/answer_service.dart';

/// Answers a turn with the first [ChatModule] that takes it, else with the
/// sourced pipeline (retrieval + model). Spec: ekran-1-czat.md, zakres-mvp.md.
///
/// A risk phrase ("pożar, gdzie uciekać") gets `call` first also when a
/// non-rescue module answers (szablony-czatu.md, rule 2).
class RoutedAnswerService implements AnswerService {
  RoutedAnswerService({required this.modules, required this.isRisk, required this.pipeline});

  /// In priority order; see [chatModulesProvider].
  final List<ChatModule> modules;
  final Future<bool> Function(String question) isRisk;
  final AnswerService pipeline;

  @override
  Stream<AnswerEvent> answer(String question, ChatContext ctx) async* {
    for (final m in modules) {
      final a = await m.tryAnswer(question);
      if (a == null) continue;
      yield AnswerReady(m.id != 'rescue' && await isRisk(question) ? RescueAnswerService.withCallFirst(a) : a);
      return;
    }
    yield* pipeline.answer(question, ctx);
  }
}

final rescueModuleProvider = Provider<RescueModule>(
  (ref) => RescueModule(() => ref.read(rescueAnswerServiceProvider.future)),
);

/// The chat modules in priority order:
/// 1. rescue card for a risk phrase (no model, < 1 s);
/// 2. map: shelter, hospital, home;
/// 3. backpack: `todo` list from the PSP list.
/// Everything else goes to the sourced pipeline.
final chatModulesProvider = Provider<List<ChatModule>>(
  (ref) => [
    ref.watch(rescueModuleProvider),
    ref.watch(mapAnswerServiceProvider),
    ref.watch(kitAnswerServiceProvider),
  ],
);

/// Wired as the default of `answerServiceProvider`.
final routedAnswerServiceProvider = Provider<AnswerService>(
  (ref) => RoutedAnswerService(
    modules: ref.watch(chatModulesProvider),
    isRisk: ref.watch(rescueModuleProvider).isRisk,
    pipeline: ref.watch(pipelineAnswerServiceProvider),
  ),
);
