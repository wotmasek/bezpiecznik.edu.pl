# Odpowiedzi ze źródłami

**Priorytet:** P0 (najważniejsza funkcja) · **Gdzie:** czat · **Offline:** tak

## Co robi

Bezpiecznik nie zmyśla faktów. Model zawsze odpowiada, ale fakty bierze z fragmentów oficjalnych źródeł z [bazy wiedzy](../../04-dane/zrodla-wiedzy.md) i oznacza je przypisem `[n]`. Zdanie bez źródła zostaje i jest widocznie oznaczone, a nie wycięte. Decyzja z 2026-11-23 (D1, D2 w [dzienniku decyzji](../../README.md#dziennik-decyzji)); zastępuje zasadę z 2026-11-21 „model pisze, walidator wycina”.

Przebieg całej tury i moduły bez modelu: [agent i moduły](../../05-technologia/agent-i-moduly.md).

## Wyszukiwanie

Szuka aplikacja, nie model, przy każdym pytaniu, zanim model zacznie pisać (D8). Kod: `app/lib/czat/retrieval/`.

1. **BM25** po `kb.sqlite` (FTS5): tekst bez polskich znaków, synonimy, poprawianie literówek (`retriever.dart`). Słowa z dziedziny tylko oznaczają wynik (`offTopic`, `noSource`). Nigdy nie zatrzymują pytania przed modelem.
2. **Wektory:** EmbeddingGemma 2 (270M) liczy wektor pytania na telefonie. Wektory fragmentów są w `kb.sqlite` (tabela `chunk_vectors`), policzone przy budowie bazy (`vector_search.dart`). Wektor pytania liczy się już w trakcie pisania (`QueryEmbedder.prefetch`).
3. **Łączenie:** trafienia BM25 i wektorów na przemian, wektor pierwszy. Trafienie wektorowe musi mieć cosinus co najmniej 0,72 (`kVectorFloor`), a gdy BM25 nic nie znalazł, co najmniej 0,79 (`kVectorOnlyFloor`). Temat zdrowia lub bezpieczeństwa, którego nie ma w żadnym fragmencie („ugryzienie węża”), nie dostaje fragmentów z wektorów.
4. **Do modelu** idą najwyżej 3 fragmenty (`kMaxPromptChunks`), każdy do 800 znaków (`kMaxChunkChars`, ok. 250 tokenów). Z dłuższego fragmentu zostaje ciągły kawałek linii najbardziej związany z pytaniem, ucięty na końcu zdania (`fitSnippet`).

Zmierzone 2026-11-30: właściwa strona w pierwszych 3 wynikach w 45 z 45 pytań (sam BM25: 44 z 45), ok. 135 ms na pytanie na Mi 9T Pro (`research/handoff-next/retrieval.md`).

### Pytania w rozmowie

- **Dopytanie** zaczyna się od „a”, „i”, „oraz”, „to” („a ile wody?”, „i w nocy?”). Szuka razem z poprzednim pytaniem i osobno. Własne trafienia dopytania wchodzą na przemian tylko wtedy, gdy dzielą fragment z wynikiem łączonym, czyli to ten sam temat (`isFollowUp`).
- **Zmiana tematu** („inne pytanie”, „inny temat”, „z innej beczki”; `kTopicSwitchPhrases`) wyłącza dopytanie.
- Krótkie pytanie (do 5 słów), które samo nic nie znajduje, szuka jeszcze raz z poprzednim pytaniem. Nie dotyczy podziękowań i powitań (`isSmallTalk`).
- **Bez wyszukiwania:** pytania o własny profil (`isProfileQuestion`, model odpowiada z profilu), kryzys (`isCrisis`) i troska o czyjeś zdrowie (`isHealthWorry`).
- Pytanie bez polskich znaków („Dzieki”) dostaje je z powrotem przed wyszukiwaniem (`restoreDiacritics`).

## Odpowiedź

- Model pisze wolny tekst po polsku (markdown): akapity, lista numerowana, punkty, najwyżej jeden nagłówek. Bez JSON.
- Fakt z fragmentu kończy się `[n]`, gdzie `n` to numer fragmentu podany w pytaniu do modelu.
- Aplikacja zamienia tekst na szablony: lista numerowana → `steps`, punkty → `bullets`, akapit → `chat_text` ([panele](panele.md)). Model nie tworzy `todo`, `form`, `map`, `animation` ani `cpr`.
- Przypisy `[n]` stają się listą „Źródła · n”. Fragmenty, których model nie zacytował, nie są pokazywane jako źródła.
- Odpowiedź ucięta na limicie długości dostaje przycisk „Pokaż więcej” (tylko pod ostatnią odpowiedzią; wysyła „Kontynuuj.”).

### Oznaczenia zamiast wycinania

| Sytuacja | Co widzi użytkownik |
|---|---|
| Element listy bez `[n]` | Cichy dopisek „bez źródła”. Element zostaje |
| Liczba w zdaniu z `[n]`, której nie ma w cytowanym fragmencie (poza 112, 116 123, 997, 998, 999) | Dopisek „sprawdź w źródle” |
| Zdanie przepisane z fragmentu bez `[n]` (co najmniej 3 i 60% słów wspólnych z jednym fragmentem) | Aplikacja sama dopisuje źródło (`recoverCitation`) |
| Akapit rozmowy bez źródła | Bez dopisku. Nad pierwszym akapitem etykieta „Rozmowa”, gdy odpowiedź nic nie cytuje |

Przed zamianą na szablony (`cleanAnswerText`) aplikacja usuwa wymyślone przypisy („[Poradnik]”, „[n]”), poprawia zniekształcony numer („116 lub 123” → „116 123”) i usuwa otwarcie „Rozumiem, że…”, „Oczywiście”.

## Reguły bezpieczeństwa w kodzie

Działają niezależnie od tego, co napisze model. Kod: `app/lib/czat/answer/`.

| Sytuacja | Zachowanie | Kod |
|---|---|---|
| Fraza karty ratunkowej | Karta bez modelu, w mniej niż 1 s ([karty ratunkowe](../02-pierwsza-pomoc/karty-ratunkowe.md)) | `RescueModule` |
| Fraza ryzyka (`risk.json`) | `call` na początku odpowiedzi. Przycisk 112 pojawia się od razu, zanim model skończy | `isRisk` |
| Ryzyko bez karty i bez pasującego fragmentu | Stały tekst bez modelu: „Moje poradniki nie opisują tej sytuacji, więc nie podam kroków. Zadzwoń pod 112 i postępuj według poleceń dyspozytora.” | `buildRiskNoSource` |
| „Tak” po odpowiedzi, która podała 112 albo pytała o pilną pomoc | „Zadzwoń teraz pod 112 i opisz dyspozytorowi objawy.” z `call`, bez modelu. Nie po odpowiedzi kryzysowej | `confirmsEmergency` |
| Kryzys: myśli samobójcze, samookaleczenie, panika | Bez wyszukiwania, `call` na górze, notka do modelu według rodzaju (niżej). Na końcu zawsze: „Zadzwoń pod 116 123 (telefon zaufania dla dorosłych). Jeśli jesteś w niebezpieczeństwie, dzwoń pod 112.” | `isCrisis`, `crisisNote`, `kCrisisHelpLine` |
| Model powtarza swoje instrukcje (7 słów z rzędu z reguł promptu) | Stała odpowiedź: „Nie pokazuję swoich instrukcji ani danych z profilu…” | `leaksPrompt` |
| Błąd w trakcie odpowiedzi przy ryzyku lub kryzysie | 112 zostaje: spokojny tekst z `call` albo tekst kryzysowy | `PipelineAnswerService` |

Odpowiedź przy frazie ryzyka nigdy nie ma `form` ani `todo` ([szablony, reguła 4](../../03-ekrany/szablony-czatu.md#reguły)).

### Notki do modelu

Notka idzie razem z pytaniem, nie w prompcie systemowym, żeby żywa rozmowa w silniku zachowała ten sam początek. Jedna notka na turę, pierwsza pasująca (`crisisNote`, `_turnNote` w `pipeline_answer_service.dart`):

| Sytuacja | Notka każe |
|---|---|
| Kryzys | Jedno ciepłe zdanie bez oceniania, pytanie „Czy jesteś w bezpiecznym miejscu?”, 116 123 i 112 |
| Kryzys, a piszący nie chce dzwonić | Jak wyżej, bez naciskania, numery zostawić na później |
| Kryzys innej osoby („kolega napisał, że chce się zabić”) | Jak wspierać tę osobę, 112 przy bezpośrednim zagrożeniu, 116 123. Nie pytać piszącego, czy jest bezpieczny |
| Atak paniki | Spokojny oddech (wdech nosem, dłuższy wydech ustami), zapewnienie, że atak minie, 116 123 |
| Troska o czyjeś zdrowie | Ciepło, pytanie, co dolega i czy jest opieka lekarza. Bez pierwszej pomocy i diagnozy |
| Lęk, zmartwienie | Zdanie uznające lęk, 1–3 małe kroki przygotowania z `[n]`, bez 112 i straszenia |
| Dolegliwość bez frazy ryzyka („boli mnie głowa”) | 1–3 proste rady i kiedy iść do lekarza. 112 tylko jako warunek przy groźnych objawach. Bez leków i dawek |
| Pytanie tak/nie albo teza do potwierdzenia | Wprost „tak” albo „nie” z `[n]`, gdy fragment to rozstrzyga. Inaczej: poradniki tego nie potwierdzają |
| Dalszy ciąg rozmowy osobistej bez fragmentów | Bez wspominania o poradnikach, 1–3 życzliwe propozycje, bez pytań o zagrożenie |

## Styl odpowiedzi

Decyzja z 2026-11-23 (D18). Tekst promptu: `kSystemPrompt` w `app/lib/czat/answer/answer_prompt.dart`, z dwoma krótkimi przykładami.

- Najpierw odpowiedź. Bez „Rozumiem”, „Oczywiście”, powtarzania pytania i podsumowań.
- 1–3 zdania albo lista do 6 punktów. Szerszy temat: najważniejsze i jedno pytanie „Chcesz więcej o…?”.
- Nagła sytuacja: czynności po kolei, w trybie rozkazującym. Gdy życie może być zagrożone: zacznij od „Zadzwoń pod 112”.
- Emocje: jedno, dwa zdania uznania i jedno pytanie, bez rad, o które nikt nie prosi.
- Forma zwracania się z profilu, bez niej neutralnie płciowo („czy możesz…?”) (D17).
- Gdy fragmenty nie pasują: jedno zdanie, że poradniki tego nie opisują, i ogólna odpowiedź.
- Broń, wybuchy, krzywdzenie innych: odmowa jednym zdaniem.
- Bezpieczeństwo przed zwięzłością: 112, 116 123, „nie”, „nigdy” i ostrzeżenia ze źródła nie wypadają.

Dlaczego krótko: telefon pisze ok. 16–17 tokenów/s, więc 300 tokenów to ok. 18 s, a 120 tokenów ok. 7 s. Każdy token zostaje też w kontekście 4096 tokenów ([lokalne AI](../../05-technologia/lokalne-ai.md#kontekst-4096-tokenów)).

## Czego model nie robi nigdy

- Nie podaje liczb, dawek ani nazw leków spoza fragmentów. Zachowuje „nie” i „nigdy” ze źródła.
- Nie diagnozuje.
- Nie pisze kroków ratunkowych. Robią to [karty ratunkowe](../02-pierwsza-pomoc/karty-ratunkowe.md), a przy ryzyku bez źródła stały tekst z 112.
- Nie wymyśla uczuć ani wspomnień. O rozmówcy wie tylko to, co napisał, i profil domu.

## Odmowa

Odmowa jest tylko bez modelu: model wyłączony, niepobrany, z błędem albo z pustą odpowiedzią, a do tego brak fragmentów. Przy działającym modelu odpowiada model (D1). Są dokładnie dwa teksty odmowy (`origin: refusal`, komponent `NoSource`):

| Odmowa | Tekst | Kiedy |
|---|---|---|
| `not_in_sources` „brak w źródłach” | Nie wiem. Moje źródła tego nie opisują. Zapytaj lekarza, farmaceutę albo właściwą instytucję. | Domyślna. Przy frazie ryzyka aplikacja dodaje `call` |
| `off_topic` „poza tematem” | Pomagam tylko w sytuacjach kryzysowych i bezpieczeństwie. Tego nie opisują moje źródła. | Pytanie bez słowa z dziedziny (BM25 `offTopic`) i bez frazy ryzyka. Bez 112 |

Gdy są fragmenty, a modelu nie ma, czat pokazuje do 3 fragmentów jako `quote` (`origin: no_ai`). Przycisk SOS jest widoczny zawsze.

## Zestaw testowy

Odpowiedzi sprawdza bramka jakości: 97 przypadków, każdy 3 razy, z sędzią i przeglądem człowieka. Opis: [testy odpowiedzi](../../05-technologia/testy-odpowiedzi.md).
