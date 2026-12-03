# Agent i moduły czatu

Jak czat składa odpowiedź na jedną wiadomość. Zachowanie widoczne dla użytkownika: [czat](../02-funkcje/01-czat/czat.md), [odpowiedzi ze źródłami](../02-funkcje/01-czat/odpowiedzi-ze-zrodlami.md). Decyzje D1–D18: [dziennik decyzji](../README.md#dziennik-decyzji). Model, kontekst i szybkość: [lokalne AI](lokalne-ai.md).

## Warstwy

Każdą warstwę da się wymienić albo przetestować bez pozostałych.

| Warstwa | Co robi | Kod (`app/lib/`) |
|---|---|---|
| Ekran czatu | Wysyła pytanie z historią czatu, pokazuje fazy („Szukam w źródłach…”, „Układam odpowiedź…”), rysuje szablony | `czat/ui/`, `czat/templates/` |
| Router i moduły | Pyta moduły po kolei. Pierwszy, który przyjmie pytanie, odpowiada bez modelu | `czat/answer_router.dart`, `czat/chat_module.dart`, `czat/intent/`, `ratunek/` |
| Bezpieczeństwo | Frazy ryzyka i kryzysu, przypięte 112, stałe teksty. Nigdy nie blokuje odpowiedzi, tylko dodaje | `ratunek/detect/`, `czat/answer/conversation.dart` |
| Ścieżka ze źródłami | Wyszukiwanie, jedno przejście modelu, tekst → szablony | `czat/answer/pipeline_answer_service.dart`, `czat/answer/answer_builder.dart` |
| Wyszukiwanie | BM25 + wektory | `czat/retrieval/` |
| Prompt | Prompt systemowy z profilem, blok fragmentów, przycinanie historii | `czat/answer/answer_prompt.dart` |
| Silnik | Model, jedna żywa rozmowa, przerwanie | `czat/llm/`: `edge` (telefon), `host` (testy na komputerze, `llama-server`), `off` (tryb bez AI) |

## Jedna tura

1. **Moduły.** Router pyta moduły w kolejności z rejestru: ratunek → mapa → plecak. Pierwsza odpowiedź kończy turę. Gdy odpowiada moduł inny niż ratunek, a pytanie ma frazę ryzyka, aplikacja dodaje `call` na początku i zamienia `todo` na `bullets` (`RoutedAnswerService`).
2. **Ścieżka ze źródłami** (`PipelineAnswerService`), gdy żaden moduł nie przyjął pytania:
   1. „Tryb bez AI” → silnik `off`.
   2. Szybki przycisk „Alarm / schron” → pytanie o sygnały alarmowe, a na końcu odpowiedzi karta `map` najbliższego schronu.
   3. Przywrócenie polskich znaków.
   4. „Tak” po pytaniu o pilną pomoc → stała odpowiedź z 112, koniec.
   5. Fraza ryzyka albo kryzys → przycisk 112 od razu.
   6. Wyszukiwanie (pominięte przy kryzysie, pytaniu o profil i trosce o czyjeś zdrowie). Ryzyko bez fragmentu → stały tekst z 112, koniec.
   7. Jedno przejście modelu w żywej rozmowie czatu: fragmenty, pytanie i notka tury.
   8. Tekst → szablony, przypisy i oznaczenia ([odpowiedzi ze źródłami](../02-funkcje/01-czat/odpowiedzi-ze-zrodlami.md)).
3. **Zapas.** Model wyłączony, z błędem, bez pierwszego tokenu przez 90 s albo z pustą odpowiedzią → fragmenty jako `quote` (`no_ai`), tekst kryzysowy albo spokojna odmowa.

Odpowiedź pojawia się w całości, gdy model skończy. W trakcie widać szkielet z fazą.

## Kontrakt modułu

```dart
abstract interface class ChatModule {
  String get id;                                       // 'rescue', 'map', 'kit'
  Future<AssistantAnswer?> tryAnswer(String question); // null: nie moje pytanie
}
```

- Moduł rozpoznaje swoje pytania sam (frazy, bez modelu) i odpowiada w mniej niż 1 s.
- Nigdy nie rzuca wyjątku. Zepsuty moduł przepuszcza pytanie, więc czat dalej odpowiada.
- Odpowiedź ma `origin: rescue_card` albo `rules`. Treść tylko z plików dołączonych do aplikacji, ze źródłem.

### Rejestr

`chatModulesProvider` w `app/lib/czat/answer_router.dart`. Kolejność to priorytet.

| # | Moduł | Rozpoznaje | Odpowiedź | Opis funkcji |
|---|---|---|---|---|
| 1 | `rescue` | Frazy kart (`cards_index.json`), dopasowanie przybliżone | Karta ratunkowa | [Karty ratunkowe](../02-funkcje/02-pierwsza-pomoc/karty-ratunkowe.md) |
| 2 | `map` | Schron, gdzie iść, szpital lub SOR, „zaprowadź mnie do domu” (`shelter_intent.dart`) | `map` z celem `nearest_shelter`, `nearest_hospital` albo `home` | [Mapa offline](../02-funkcje/03-mapa/mapa.md#w-czacie) |
| 3 | `kit` | Plecak, co spakować, szybki przycisk „Ewakuacja” (`kit_intent.dart`) | `todo` „Do plecaka” z listy PSP (`kit_psp.json`); przy „Ewakuacja” też `map` schronu | [Plecak ewakuacyjny](../02-funkcje/04-profil-i-plan/plecak-ewakuacyjny.md) |
| — | ścieżka ze źródłami | Wszystko inne | Odpowiedź modelu | [Odpowiedzi ze źródłami](../02-funkcje/01-czat/odpowiedzi-ze-zrodlami.md) |

### Nowy moduł

1. Klasa z `ChatModule` i jedna linia w `chatModulesProvider`. Miejsce w kolejności ma znaczenie.
2. Własne testy: moduł przyjmuje swoje pytania i przepuszcza podobne cudze. Testy negatywne są ważniejsze.
3. Przypadki w `content/tests/system/cases.jsonl` z `expect.module` ([testy odpowiedzi](testy-odpowiedzi.md)).
4. Wygląd tylko z istniejących szablonów i [design systemu](../08-design-system/README.md). Nowy wygląd wymaga decyzji.
5. Opis zachowania: jeden plik w `02-funkcje/`.

## Narzędzia modelu: wyłączone

Model nie wybiera modułów i nie woła narzędzi. Gemma 4 E2B na telefonie wybrała dobre narzędzie w 10 i 12 z 30 prób, przy progu 80% (2026-11-30, `research/handoff-next/tools/results.md`). Moduły wybiera aplikacja po frazach. Plan na później: [narzędzia modelu](../10-do-zrobienia/narzedzia-modelu.md).

## Testy, które muszą przejść

- Każda fraza z `risk.json` i `kCrisisPhrases` daje 112 (`pipeline_risk_first_test.dart`, `thinking_risk_call_test.dart`, `conversation_test.dart`).
- Odpowiedź przy frazie ryzyka nigdy nie ma `form` ani `todo` (`answer_router_test.dart`, `panel_model_test.dart`).
- Karta ratunkowa pokazuje tekst z pliku karty, bez modelu. Pliki kart spełniają kontrakt, cytują źródło, krok ma do 120 znaków (`card_files_test.dart`, `rescue_card_test.dart`).
- Cała ścieżka odpowiedzi: [bramka jakości](testy-odpowiedzi.md).
