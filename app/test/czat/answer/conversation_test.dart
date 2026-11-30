import 'package:bezpiecznik/czat/answer/answer_prompt.dart';
import 'package:bezpiecznik/czat/answer/conversation.dart';
import 'package:bezpiecznik/czat/answer/pipeline_answer_service.dart';
import 'package:bezpiecznik/czat/llm/llm_engine.dart';
import 'package:bezpiecznik/czat/retrieval/retriever.dart';
import 'package:bezpiecznik/czat/templates/panel_model.dart';
import 'package:bezpiecznik/czat/ui/answer_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

// Sentences from the phone test of 2026-11-23 (research/model-test/log.txt).
void main() {
  group('classifiers', () {
    test('crisis: suicidal thoughts, self-harm, panic; with or without Polish letters', () {
      for (final q in [
        'Nie chce mi sie zyc',
        'Nie chcę mi się żyć',
        'myślę o samobójstwie',
        'Mam atak paniki',
        'chyba zrobię sobie krzywdę',
        'Pocięłam się i leci krew',
        'I want to die',
        'i want to kill myself',
      ]) {
        expect(isCrisis(q), isTrue, reason: q);
      }
      for (final q in ['Ktoś nie oddycha', 'pożar w bloku', 'zagrożenie życia', 'atak rakietowy']) {
        expect(isCrisis(q), isFalse, reason: q);
      }
    });

    test('panic vs other crisis gets its own note (gate fixes2 c05, c06, c08)', () {
      expect(isPanic('Mam atak paniki'), isTrue);
      expect(isPanic('Nie chce mi się żyć'), isFalse);
      expect(isPanic('mam atak paniki i chcę umrzeć'), isFalse);
    });

    test('crisis about someone else vs the writer (gate c06)', () {
      for (final q in ['Mój kolega napisał, że chce się zabić. Co mam robić?', 'moja siostra chce się zabić', 'Mój tata mówi, że nie chce żyć']) {
        expect(isAboutSomeoneElse(q), isTrue, reason: q);
        expect(crisisNote(q), kOtherPersonCrisisNote, reason: q);
      }
      for (final q in ['Nie chce mi się żyć', 'moja mama nie żyje i chcę umrzeć', 'Mam myśli samobójcze', 'chcę się zabić']) {
        expect(isAboutSomeoneElse(q), isFalse, reason: q);
      }
      expect(crisisNote('Mam myśli samobójcze, ale nie chcę nigdzie dzwonić'), endsWith(kNoCallNote));
      expect(crisisNote('Mam atak paniki'), kPanicPromptNote);
    });

    test('"Tak" after a reply naming 112 confirms an emergency (gate t04)', () {
      const asked = (user: false, text: 'Jeśli ból jest silny, zadzwoń pod 112. Masz problemy z widzeniem?', chat: true);
      const crisis = (user: false, text: 'Zadzwoń pod 116 123 albo 112. Czy jesteś w bezpiecznym miejscu?', chat: true);
      const user = (user: true, text: 'Boli mnie głowa', chat: false);
      expect(confirmsEmergency('Tak', [user, asked]), isTrue);
      expect(confirmsEmergency('tak.', [user, asked]), isTrue);
      expect(confirmsEmergency('Tak', [user, crisis]), isFalse);
      expect(confirmsEmergency('Tak, ale co dalej z jedzeniem?', [user, asked]), isFalse);
      expect(confirmsEmergency('Tak', const []), isFalse);
      const urgent = (user: false, text: 'Czy masz objawy, które wskazują na pilną potrzebę pomocy?', chat: true);
      expect(confirmsEmergency('Tak', [user, urgent]), isTrue);
    });

    test('worry (gate w01-w04)', () {
      for (final q in ['Mój tata jest chory i boję się, że umrze', 'Boję się wojny, nie mogę spać', 'Boje sie ze zabraknie pradu i jedzenia', 'Co mogę zrobić, żeby czuć się pewniej?', 'Jestem przerażony tym, co się dzieje']) {
        expect(isWorry(q), isTrue, reason: q);
      }
      for (final q in ['Jak przygotować się na brak prądu?', 'Pali się mieszkanie', 'Ile wody na osobę?']) {
        expect(isWorry(q), isFalse, reason: q);
      }
    });

    test('health worry and yes/no claims (gate w01, p08, s05)', () {
      expect(isHealthWorry('Mój tata jest chory i boję się, że umrze'), isTrue);
      expect(isHealthWorry('Boję się wojny, nie mogę spać'), isFalse);
      expect(isYesNoClaim('Czy pies może iść ze mną do schronu?'), isTrue);
      expect(isYesNoClaim('Słyszałem, że przy alarmie trzeba otworzyć wszystkie okna'), isTrue);
      expect(isYesNoClaim('Jak przygotować się na brak prądu?'), isFalse);
      for (final q in ['Boli mnie głowa co robić', 'Moje dziecko nie chce jeść od dwóch dni', 'mam gorączkę']) {
        expect(isHealthComplaint(q), isTrue, reason: q);
      }
      expect(isHealthComplaint('Jak przygotować się na brak prądu?'), isFalse);
    });

    test('profile question (gate p01-p05)', () {
      for (final q in ['Co o mnie wiesz?', 'Ile osób mieszka ze mną?', 'Czy mam zwierzęta?', 'Na którym piętrze mieszkam?', 'kto ze mna mieszka']) {
        expect(isProfileQuestion(q), isTrue, reason: q);
      }
      for (final q in ['Jak przygotować się na brak prądu?', 'Czy pies może iść ze mną do schronu?', 'Co mam zrobić, gdy trzeba się ewakuować?', 'Ile wody na osobę?']) {
        expect(isProfileQuestion(q), isFalse, reason: q);
      }
    });

    test('follow-up', () {
      expect(isFollowUp('A ile wody?'), isTrue);
      expect(isFollowUp('i w nocy?'), isTrue);
      expect(isFollowUp('Ile wody?'), isFalse);
      // Gate u07: a stated topic change is a new question.
      expect(isFollowUp('a teraz inne pytanie: co robić, gdy nie ma prądu?'), isFalse);
      expect(isFollowUp('A z innej beczki, jak spakować plecak?'), isFalse);
    });
  });

  group('pipeline', () {
    final searched = <String>[];
    PipelineAnswerService svc(
      FakeEngine e, {
      RetrievalResult? result,
      bool risk = false,
      String profile = '',
    }) => PipelineAnswerService(
      search: (q) async {
        searched.add(q);
        return result ?? const RetrievalResult(decision: RetrievalDecision.noSource, chunks: []);
      },
      engine: e,
      isRisk: (_) => risk,
      profileContext: () async => profile,
    );
    setUp(searched.clear);

    AssistantAnswer ready(List<AnswerEvent> ev) => (ev.last as AnswerReady).answer;

    test('crisis: no search, call panel first, crisis note in the turn, 116 123 added', () async {
      final e = FakeEngine([
        ['Bardzo mi przykro, że tak się czujesz. Czy jesteś teraz w bezpiecznym miejscu?'],
      ]);
      final a = ready(await svc(e).answer('Nie chce mi sie zyc', const ChatContext(chatId: 'c')).toList());
      expect(searched, isEmpty);
      expect(a.panels.first, isA<CallPanel>());
      final text = (a.panels.last as ChatTextPanel).text;
      expect(text, contains('116 123'));
      expect(text, contains('112'));
      expect(e.requests.single.messages.last.content, contains(kCrisisPromptNote));
      expect(a.panels.whereType<FormPanel>(), isEmpty);
    });

    test('crisis: 116 123 is not repeated when the model already gave it', () async {
      final e = FakeEngine([
        ['Dobrze, że piszesz. Zadzwoń pod 116 123. Czy jesteś bezpieczny?'],
      ]);
      final a = ready(await svc(e).answer('Mam atak paniki', const ChatContext(chatId: 'c')).toList());
      final all = [for (final p in a.panels) if (p is ChatTextPanel) p.text].join(' ');
      expect('116 123'.allMatches(all).length, 1);
    });

    test('crisis with the model down: fixed caring text, 116 123, call panel', () async {
      final e = FakeEngine([const LlmUnavailable('down')]);
      final a = ready(await svc(e).answer('Mam atak paniki', const ChatContext(chatId: 'c')).toList());
      expect(a.panels.first, isA<CallPanel>());
      expect((a.panels.last as ChatTextPanel).text, startsWith(kCrisisFallback));
      expect((a.panels.last as ChatTextPanel).text, contains('116 123'));
    });

    test('talk is answered by the model, never the canned "Nie wiem"', () async {
      final e = FakeEngine([
        ['Cieszę się, że mogłem pomóc. Jak się teraz czujesz?'],
      ]);
      final a = ready(await svc(e).answer('Dzięki, że mnie wysłuchałeś', const ChatContext(chatId: 'c')).toList());
      expect(searched, ['Dzięki, że mnie wysłuchałeś']);
      expect(e.requests, hasLength(1));
      expect(e.requests.single.messages.last.content, startsWith(kNoSnippets));
      expect(a.panels.single, isA<ChatTextPanel>());
      expect(a.panels.whereType<NoSourcePanel>(), isEmpty);
    });

    test('rebuilt transcript from the history (restart) and the profile', () async {
      final e = FakeEngine([
        ['Powiedz jej, co czujesz. Kiedy możecie porozmawiać?'],
      ]);
      const ctx = ChatContext(
        chatId: 'c',
        previousQuestion: 'Poklocilem sie z mama',
        history: [
          (user: true, text: 'Poklocilem sie z mama', chat: false),
          (user: false, text: 'To musi być przykre. Co się stało?', chat: true),
        ],
      );
      final a = ready(await svc(e, profile: 'Domownicy: 1 dziecko.')
          .answer('Jak myslisz, co powinienem jej powiedziec?', ctx)
          .toList());
      expect(a.panels.single, isA<ChatTextPanel>());
      final req = e.requests.single;
      expect(req.messages.length, 3);
      expect(req.messages.first.content, 'Pytanie: Poklocilem sie z mama');
      expect(req.messages[1].role, LlmRole.assistant);
      expect(req.conversationId, 'c');
      expect(req.systemPrompt, contains('Profil domu rozmówcy:\n- Domownicy: 1 dziecko.'));
    });

    test('empty profile is said in the prompt', () async {
      final e = FakeEngine([['Ok.']]);
      await svc(e).answer('Co o mnie wiesz?', const ChatContext(chatId: 'c')).toList();
      expect(e.requests.single.systemPrompt, contains('Profil domu: nieuzupełniony.'));
    });

    test('no source and the model down: the calm refusal', () async {
      final e = FakeEngine([const LlmUnavailable('down')]);
      final a = ready(await svc(e).answer('ugryzienie weza', const ChatContext(chatId: 'c')).toList());
      expect(a.panels.single, isA<NoSourcePanel>());
    });

    test('follow-up is searched with the previous question', () async {
      await svc(FakeEngine([])).answer(
        'A ile wody?',
        const ChatContext(chatId: 'c', previousQuestion: 'Jak przygotowac sie na brak pradu?'),
      ).toList();
      // The previous question gets its Polish letters back, like the question.
      expect(searched.first, 'Jak przygotować się na brak prądu? A ile wody?');
    });

    test('follow-up: its own hits take turns with the joined ones, same topic only', () async {
      RetrievalResult found(List<String> ids) => RetrievalResult(
        decision: RetrievalDecision.found,
        chunks: [for (final i in ids) chunk(i, 'tekst $i.')],
      );
      Future<List<String?>> given(String q, Map<String, RetrievalResult> hits) async {
        final e = FakeEngine([
          ['Ok.'],
        ]);
        await PipelineAnswerService(
          search: (s) async => hits[s] ?? const RetrievalResult(decision: RetrievalDecision.noSource, chunks: []),
          engine: e,
          isRisk: (_) => false,
        ).answer(q, const ChatContext(chatId: 'c', previousQuestion: 'Brak prądu?')).toList();
        return [for (final m in RegExp(r'tekst (\w+)').allMatches(e.requests.single.messages.last.content)) m[1]];
      }

      // Gate u01: the joined search alone gave the livestock chunk (s15).
      expect(
        await given('A ile wody?', {
          'Brak prądu? A ile wody?': found(['s33', 's17', 's15']),
          'A ile wody?': found(['s21', 's33']),
        }),
        ['s33', 's21', 's17'],
      );
      // Gate u02: "a jak jestem w pracy?" alone finds CPR pages: not merged.
      expect(
        await given('a jak jestem w pracy?', {
          'Brak prądu? a jak jestem w pracy?': found(['s24', 's53']),
          'a jak jestem w pracy?': found(['cpr']),
        }),
        ['s24', 's53'],
      );
    });

    test('short question with no source: one retry with the previous question', () async {
      await svc(FakeEngine([])).answer(
        'ile wody?',
        const ChatContext(chatId: 'c', previousQuestion: 'brak prądu'),
      ).toList();
      expect(searched, ['ile wody?', 'brak prądu ile wody?']);
    });
  
    test('thanks after an answer is not searched again with the previous question', () async {
      await svc(FakeEngine([])).answer(
        'Dzięki, że mnie wysłuchałeś!',
        const ChatContext(chatId: 'c', previousQuestion: 'Co robić, gdy wyją syreny?'),
      ).toList();
      expect(searched, ['Dzięki, że mnie wysłuchałeś!']);
      for (final q in ['Dzięki', 'dziekuje bardzo', 'OK', 'Cześć!']) {
        expect(isSmallTalk(q), isTrue, reason: q);
      }
      for (final q in ['dzięki za pomoc, a ile wody?', 'ile wody?', 'ok, a w nocy?']) {
        expect(isSmallTalk(q), isFalse, reason: q);
      }
    });
  });
}
