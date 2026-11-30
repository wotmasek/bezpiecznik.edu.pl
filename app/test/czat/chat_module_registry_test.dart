import 'package:bezpiecznik/czat/answer_router.dart';
import 'package:bezpiecznik/czat/chat_module.dart';
import 'package:bezpiecznik/czat/templates/panel_model.dart';
import 'package:bezpiecznik/czat/ui/answer_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _Module implements ChatModule {
  _Module(this.id, this.takes);

  @override
  final String id;
  final bool Function(String) takes;
  final asked = <String>[];

  @override
  Future<AssistantAnswer?> tryAnswer(String question) async {
    asked.add(question);
    return takes(question) ? AssistantAnswer(panels: [ChatTextPanel(id)]) : null;
  }
}

class _Pipeline implements AnswerService {
  final asked = <String>[];

  @override
  Stream<AnswerEvent> answer(String question, ChatContext ctx) async* {
    asked.add(question);
    yield AnswerReady(AssistantAnswer(panels: [ChatTextPanel('pipeline')]));
  }
}

void main() {
  Future<AssistantAnswer> ask(RoutedAnswerService r, String q) async =>
      ((await r.answer(q, const ChatContext(chatId: 't')).toList()).last as AnswerReady).answer;

  String text(AssistantAnswer a) => (a.panels.whereType<ChatTextPanel>().first).text;

  test('first module that takes the turn answers; later ones and the pipeline are not asked', () async {
    final a = _Module('rescue', (q) => q == 'r');
    final b = _Module('map', (q) => q == 'r' || q == 'm');
    final c = _Module('kit', (_) => true);
    final p = _Pipeline();
    final r = RoutedAnswerService(modules: [a, b, c], isRisk: (_) async => false, pipeline: p);
    expect(text(await ask(r, 'r')), 'rescue');
    expect(b.asked, isEmpty);
    expect(text(await ask(r, 'm')), 'map');
    expect(c.asked, isEmpty);
    expect(p.asked, isEmpty);
  });

  test('no module takes the turn -> the pipeline answers', () async {
    final p = _Pipeline();
    final r = RoutedAnswerService(modules: [_Module('map', (_) => false)], isRisk: (_) async => false, pipeline: p);
    expect(text(await ask(r, 'x')), 'pipeline');
    expect(p.asked, ['x']);
  });

  test('risk phrase answered by a non-rescue module gets call first; a rescue answer is left as is', () async {
    final r = RoutedAnswerService(
      modules: [_Module('rescue', (q) => q == 'card'), _Module('map', (_) => true)],
      isRisk: (_) async => true,
      pipeline: _Pipeline(),
    );
    expect((await ask(r, 'pożar, gdzie uciekać')).panels.first, isA<CallPanel>());
    expect((await ask(r, 'card')).panels.first, isA<ChatTextPanel>());
  });
}
