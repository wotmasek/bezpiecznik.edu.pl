# Narzędzia modelu (agent z narzędziami)

**Priorytet:** brak w rankingu (technologia) · **Obszar:** Czat i AI · **Status:** zbadane · **Offline:** tak
**Opis w specyfikacji:** [Agent i moduły](../05-technologia/agent-i-moduly.md) · **Źródło pomysłu:** decyzje D3, D4, D9, D12 z 2026-11-23

## Po co

Model sam decyduje, kiedy sięgnąć po profil, mapę, kartę ratunkową albo formularz, zamiast reguł na frazach. Nowa funkcja to nowe narzędzie, a nie nowe frazy.

## Stan dziś

Sprawdzone 2026-11-30, gałąź `auto/next`:

- Moduły czatu działają bez modelu: `ChatModule` w `app/lib/czat/chat_module.dart`, rejestr w `answer_router.dart` (ratunek → mapa → plecak). Wyszukiwanie robi aplikacja przy każdym pytaniu.
- Próba na telefonie (`research/tool-probe/results.md`): 11–12 z 16 dobrych wyborów, żadnego złego narzędzia, `show_form` nigdy nie wywołany. Narzędzia są stałe na cały czat (`openChat(tools:)`), jedno wywołanie to ok. +4,5 s.
- Eval 30 pytań na telefonie (`app/integration_test/tool_eval_test.dart`, `research/handoff-next/tools/results.md`): 10/30 i 12/30. Próg: 80%. `get_profile`: 0/10.
- Model-side narzędzia są więc wyłączone.

## Zakres

Gdy model przejdzie eval (≥ 80% na telefonie):

- Trzy rodzaje narzędzi (D4): **dane** (model czyta: profil, gdzie jestem, najbliższe miejsce, trasa), **interakcja** (model pokazuje: formularz 1–3 pytań, lista do odhaczenia, karta ratunkowa, cytat, prowadzenie; formularz czeka na odpowiedź użytkownika), **akcja** (przycisk „Zadzwoń 112”, „Powiadom bliskich”; wykonuje tylko dotknięcie użytkownika, D12).
- Najwyżej 2–3 narzędzia na turę i 2 wywołania na odpowiedź (D9). Płaskie schematy, argumenty `enum`, opis jednym polskim zdaniem.
- Jeden stały zestaw do 5 narzędzi na czat; aplikacja dopuszcza wywołanie według sytuacji (frazy ryzyka: nigdy formularz).
- Wyszukiwanie zostaje po stronie aplikacji. Model może szukać drugi raz z lepszym zapytaniem.
- Każde narzędzie: nigdy nie rzuca (błąd wraca jako tekst), wynik w budżecie tokenów, źródła z numerami nadaje aplikacja, sprawdzone argumenty, działa offline, testy bez modelu.
- Zepsute wywołanie to zwykły tekst odpowiedzi, bez ponawiania w pętli. Tekst przed wywołaniem jest czyszczony.

Szkic kontraktu, gdy przyjdzie czas (dziś nie w kodzie):

```dart
enum ModuleKind { data, interaction, action }

abstract class AgentTool {
  String get name;                       // snake_case, np. 'get_profile'
  String get description;                // jedno zdanie po polsku, ≤ 120 znaków
  Map<String, Object?> get parameters;   // płaski schemat JSON
  ModuleKind get kind;
  Future<ToolResult> run(Map<String, Object?> args, TurnContext ctx);
}
```

Nie robimy: przełączania zestawu narzędzi w trakcie czatu (wymaga ponownego otwarcia rozmowy, czyli ponownego czytania promptu).

## Dane i zależności

- `flutter_edge_ai`: `Tool`, `openChat(tools:, supportsFunctionCalls: true)`, pętla `maxToolTurns`. `responseFormat` nie łączy się z `tools` (dla odpowiedzi w markdownie bez znaczenia). Osiągnięcie `maxToolTurns` kończy strumień bez błędu, więc limit pilnuje aplikacja.
- Zależy od lepszego modelu albo [fine-tuningu](fine-tuning-modelu.md) z wywołaniami narzędzi.

## Ryzyka i otwarte pytania

- Mały model opisuje narzędzie zamiast je wywołać i ignoruje pola wymagane. Rekomendacja: narzędzia tylko jako pomoc, rdzeń zostaje w modułach aplikacji.
- Każde wywołanie to kolejne przejście modelu (sekundy). Rekomendacja: zmierzyć A/B pierwszego słowa i całej odpowiedzi.

## Gotowe, gdy

- Eval narzędzi na telefonie (`tool_eval_test.dart`, 30 pytań) ≥ 80% w dwóch przebiegach.
- Bramka jakości zielona, testy bezpieczeństwa bez zmian ([testy odpowiedzi](../05-technologia/testy-odpowiedzi.md)).
- Mi 9T Pro: pierwsze słowo nie wolniej niż +5% na turach bez narzędzia.
