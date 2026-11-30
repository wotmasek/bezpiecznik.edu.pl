import 'templates/panel_model.dart';

/// A chat module: answers a turn on its own (no model, < 1 s) or passes.
///
/// The router asks the modules in registry order ([chatModulesProvider] in
/// `answer_router.dart`); the sourced pipeline answers whatever no module
/// takes. A new feature that answers in the chat is one class implementing
/// this plus one line in the registry, with its own tests. Model-side tool
/// calling stays off (phone eval 2026-11-30: 10/30), so modules are chosen by
/// their own intent detection, not by the model.
abstract interface class ChatModule {
  /// Stable id ('rescue', 'map', 'kit'), used in logs and the quality gate.
  String get id;

  /// The answer for [question], or null when this module does not handle it.
  /// Never throws: a broken module passes, so the chat still answers.
  Future<AssistantAnswer?> tryAnswer(String question);
}
