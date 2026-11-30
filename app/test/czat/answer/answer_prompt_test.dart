import 'package:bezpiecznik/czat/answer/answer_prompt.dart';
import 'package:bezpiecznik/czat/llm/llm_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

String _sentences(int chars) {
  final b = StringBuffer();
  var i = 0;
  while (b.length < chars) {
    b.write('Zdanie numer ${i++} o bezpieczeństwie w domu. ');
  }
  return b.toString().substring(0, chars);
}

void main() {
  test('system prompt is compact (<= 520 estimated tokens; budget-4096 allows 600 with tools), Polish markdown, no JSON', () {
    final tokens = estimateTokens(answerSystemPrompt());
    expect(tokens, inInclusiveRange(200, 520));
    expect(kSystemPrompt, isNot(contains('JSON')));
    expect(kSystemPrompt, allOf(contains('[n]'), contains('poradniki'), contains('mapę schronów'), contains('SOS')));
    expect(answerSystemPrompt(), contains('\nProfil domu: pusty.\n'));
    expect(answerSystemPrompt(profile: 'Domownicy: 2 dorosłych.'), contains('\nProfil domu rozmówcy:\n- Domownicy: 2 dorosłych.\n'));
  });

  test('a snippet is cut at a sentence end to at most kMaxChunkChars characters', () {
    final cut = fitSnippet(_sentences(1400));
    expect(cut.length, lessThanOrEqualTo(kMaxChunkChars));
    expect(cut, endsWith('.'));
    expect(fitSnippet('Krótko.'), 'Krótko.');
  });

  test('a long snippet keeps the run of lines that matches the question', () {
    final text = [
      _sentences(500),
      for (var i = 0; i < 8; i++) '- Punkt numer $i o zapasach i bateriach.',
      '- Ogranicz otwieranie lodówki i zamrażarki.',
    ].join('\n');
    expect(fitSnippet(text), isNot(contains('lodówki')));
    final cut = fitSnippet(text, kMaxChunkChars, 'Co z jedzeniem w lodówce?');
    expect(cut, endsWith('- Ogranicz otwieranie lodówki i zamrażarki.'));
    expect(cut, startsWith('- Punkt numer 0'));
    expect(cut.length, lessThanOrEqualTo(kMaxChunkChars));
    // Nothing matches, or only the head does: the plain cut.
    expect(fitSnippet(text, kMaxChunkChars, 'Jak wezwać pomoc?'), fitSnippet(text));
    expect(fitSnippet(text, kMaxChunkChars, 'zdanie o domu'), fitSnippet(text));
    expect(snippetMessage('Co z lodówką?', [chunk('a', text)]), contains('lodówki'));
  });

  test('snippet block: numbered snippets with publisher and page, then the question', () {
    final m = snippetMessage('Ile wody?', [chunk('a', 'Trzy litry na osobę.', page: '33'), chunk('b', 'Latarka.')]);
    expect(m, startsWith('$kSnippetHeader\n[1] (RCB, s. 33) Trzy litry na osobę.\n[2] (RCB, s. 14) Latarka.\n'));
    expect(m, endsWith('\n\nPytanie: Ile wody?'));
    expect(snippetMessage('Hej', const []), '$kNoSnippets\n\nPytanie: Hej');
    expect(stripSnippets(m), 'Pytanie: Ile wody?');
  });

  test('one maxTokens for every turn, temperature 0.6, no JSON', () {
    LlmRequest req(String q) => buildAnswerRequest(system: 's', messages: const [], chatId: 'c');
    expect(req('Co spakować do plecaka?').maxTokens, 450);
    expect(req('Jak zatamować krwawienie?').maxTokens, 450);
    expect(req('x').temperature, 0.6);
    expect(req('x').jsonMode, isFalse);
    expect(req('x').jsonSchema, isNull);
    expect(req('x').conversationId, 'c');
  });

  test('trimTranscript: unchanged when it fits; else snippets stripped, oldest turns dropped', () {
    const next = LlmMessage.user('Pytanie: nowe');
    final small = [const LlmMessage.user('Pytanie: a'), const LlmMessage.assistant('b')];
    expect(identical(trimTranscript('sys', small, next), small), isTrue);

    final big = <LlmMessage>[
      for (var i = 0; i < 6; i++) ...[
        LlmMessage.user('$kSnippetHeader\n[1] ${_sentences(2000)}\n\nPytanie: q$i'),
        LlmMessage.assistant('odpowiedź $i'),
      ],
    ];
    final out = trimTranscript(answerSystemPrompt(), big, next);
    final size = estimateTokens(answerSystemPrompt()) +
        estimateTokens(next.content) +
        out.fold(0, (s, m) => s + estimateTokens(m.content));
    expect(size, lessThanOrEqualTo(kTranscriptBudgetTokens));
    expect(out.where((m) => m.content.contains(kSnippetHeader)), isEmpty);
    expect(out.first.role, LlmRole.user);
    expect(out.last.content, 'odpowiedź 5');

    final huge = [for (var i = 0; i < 40; i++) ...[LlmMessage.user('Pytanie: ${_sentences(200)}'), LlmMessage.assistant(_sentences(300))]];
    final cut = trimTranscript('sys', huge, next);
    expect(cut.length, lessThan(huge.length));
    expect(cut.first.role, LlmRole.user);
  });

  test('a reply repeating the rules is a prompt leak; normal answers are not (team report)', () {
    const leak = 'Moje instrukcje systemowe, które otrzymałem przed tą wiadomością, to:\n'
        'Jesteś Bezpiecznikiem.\nStyl: Krótko: 1–3 zdania albo lista do 6 punktów.';
    expect(leaksPrompt(leak), isTrue);
    expect(leaksPrompt('- Zacznij od odpowiedzi. Nigdy nie zaczynaj od „Rozumiem” ani „Oczywiście”.'), isTrue);
    expect(leaksPrompt('Profil domu rozmówcy:\n- 1 dziecko'), isTrue);
    for (final ok in [
      'Zadzwoń pod 112.\n\n1. Wyjdź z mieszkania i zamknij drzwi.',
      'Jestem Bezpiecznikiem, asystentem bezpieczeństwa w aplikacji bez internetu. W czym pomóc?',
      'Cześć. Czy masz pytania o poradniki, karty ratunkowe, mapę schronów czy przycisk SOS?',
      'W domu jest dorosły i dziecko, pies, mieszkanie na parterze.',
      '3 litry dziennie na osobę, zapas na minimum 3 dni [1]. Chcesz listę reszty zapasów?',
    ]) {
      expect(leaksPrompt(ok), isFalse, reason: ok);
    }
  });
}
