# Lokalne AI

## Rola

Lokalny model językowy prowadzi rozmowę i układa odpowiedź z fragmentów oficjalnych źródeł. Nie jest źródłem wiedzy: fakty bierze z fragmentów i oznacza je `[n]`. Zawsze odpowiada, także na rozmowę i pytania spoza poradników (D1). Zasady: [odpowiedzi ze źródłami](../02-funkcje/01-czat/odpowiedzi-ze-zrodlami.md). Przebieg tury: [agent i moduły](agent-i-moduly.md).

## Model

**Wybrany model: Gemma 4 E2B** (Google DeepMind, kwiecień 2026, licencja Apache 2.0). Decyzja D14.

| Cecha | Wartość |
|---|---|
| Rozmiar | ≈ 2,3 mld efektywnych parametrów, plik `gemma-4-E2B-it.litertlm` 2,59 GB ([wymagania systemowe](wymagania-systemowe.md)) |
| Uruchomienie | `flutter_edge_ai` z silnikiem LiteRT-LM (`flutter_edge_ai_litertlm`), plik `.litertlm`, bez sieci |
| Procesor | CPU. GPU tylko w buildzie z `--dart-define=LLM_BACKEND=gpu` (opcjonalnie `LLM_FP32=true`), bo na GPU przy float16 wyniki psują się po ~2048 tokenach ([LiteRT-LM #4001](https://github.com/google-ai-edge/LiteRT-LM/issues/4001)), a na telefonie demo A55 GPU dawało śmieci |
| Kontekst | 4096 tokenów (`kModelContextTokens`), patrz [niżej](#kontekst-4096-tokenów) |
| Odpowiedź | Wolny tekst (markdown) z przypisami `[n]`, do 450 tokenów (`kAnswerMaxTokens`). Bez JSON i bez narzędzi |
| Temperatura | 0,6 (`kAnswerTemperature`), jedna dla każdej tury (D15) |
| Tryb myślenia | Wyłączony, bo wydłuża czas odpowiedzi |
| Wejście audio | Obsługiwane (klip do 30 s, mono 16 kHz). Głosówki w P2: [rozmowa głosowa](../10-do-zrobienia/rozmowa-glosowa.md) |

Limit 450 tokenów jest jeden dla każdej tury, bo silnik kontynuuje żywą rozmowę tylko przy tym samym prompcie systemowym, temperaturze i limicie. Krótkie odpowiedzi wymusza prompt ([styl](../02-funkcje/01-czat/odpowiedzi-ze-zrodlami.md#styl-odpowiedzi)).

**Temperatura 0,3 sprawdzona i odrzucona** (bramka jakości 2026-11-30, `research/eval/gate/2026-11-30-temp03/`): bez zysku (przebiegi major 67% wobec 62% przy 0,6, różnica w granicach szumu 3 przebiegów, oba daleko od progu 90%), a błędy stały się systematyczne: blokujące s03 i t04 padały we wszystkich 3 przebiegach, a przy 0,6 tylko w części. Zostaje 0,6.

## Żywa rozmowa

Decyzja D7. Każdy czat ma jedną rozmowę w silniku (`LiveConversation`, `app/lib/czat/llm/live_conversation.dart`). Silnik trzyma stan (pamięć KV) między turami i czyta tylko nową wiadomość, a nie całą historię.

- **Rozgrzewka:** przy otwarciu czatu aplikacja daje modelowi do przeczytania prompt systemowy w ukrytej turze (`warmUp`), zanim padnie pierwsze pytanie.
- **Ten sam początek:** prompt systemowy (z profilem) zostaje na cały czat. Zmiana profilu działa od następnego czatu.
- **Po restarcie** aplikacji rozmowę odbudowuje historia czatu. Silnik otwiera ją wtedy raz od nowa.
- **Przycinanie:** prompt systemowy i historia mieszczą się w 2600 tokenach (`kTranscriptBudgetTokens`). Gdy przekroczą, starsze pytania tracą bloki fragmentów, a potem odpadają najstarsze pary pytanie–odpowiedź (`trimTranscript`).
- Klonowanie przeczytanego promptu systemowego między czatami (`Session.clone()` w LiteRT-LM) nie jest dostępne bez forka wtyczki: istnieje tylko w surowych wiązaniach FFI (sprawdzone 2026-11-30).

## Kontekst 4096 tokenów

Decyzja D6: 4096 tokenów na każdym telefonie. RAM może go tylko obniżyć, nigdy podnieść. Polski tekst poradników to ok. 0,31 tokenu na znak, więc 4096 tokenów to ok. 13 300 znaków, mniej więcej 7 stron maszynopisu. Odpowiedź mieści się w tym samym oknie.

| Część | Tokeny | Zasada |
|---|---|---|
| Prompt systemowy z profilem | ≤ 600 | Czytany raz na czat. Test: `answer_prompt_test.dart` |
| Bieżąca tura | ok. 800 | 3 fragmenty po ≤ 800 znaków, pytanie, notka |
| Historia | reszta | Prompt, tura i historia razem ≤ 2600 (`kTranscriptBudgetTokens`), przycinane jak wyżej |
| Odpowiedź | ≤ 450 | `kAnswerMaxTokens`. Dłuższa: „Pokaż więcej” |
| Zapas | ok. 1000 | Znaczniki szablonu czatu, notki tury |

Dlaczego nie więcej: koszt zależy od zarezerwowanego kontekstu, nawet pustego. Na Pixelu 9 pierwsze słowo przy tym samym prompcie 1,6K tokenów: 7,7 s przy 4096, 11,5 s przy 8192, 24–27 s przy 16384. Telefon czyta prompt w tempie ok. 100–250 tokenów/s, więc ponowne czytanie 4K tokenów co turę kosztowałoby 17–20 s. Dlatego żywa rozmowa daje więcej niż większy kontekst. Pomiary: [wymagania systemowe](wymagania-systemowe.md#pomiar-kontekstu-na-pixelu-9-cpu-2026-11-23).

## Embeddingi

**EmbeddingGemma 2 Text 270M** (Apache 2.0, `litert-community/embeddinggemma-2-text-270m-litert-lm`), przez `flutter_edge_ai_litertlm` na CPU. Paczka do pobrania obok modelu czatu. Wektory fragmentów liczy się przy budowie bazy i zapisuje w `kb.sqlite` (`chunk_vectors`). Na telefonie liczy się tylko wektor pytania: ok. 135 ms na Mi 9T Pro, +ok. 320 MB pamięci z załadowanym embedderem, bez zmiany szybkości modelu czatu. Wybór 2026-11-30: trafienie w top 3 45/45 (hybryda) wobec 44/45 (sam BM25).

## Wyszukiwanie

Hybrydowe: BM25 i wektory, łączone na przemian, z progami podobieństwa. Szczegóły: [odpowiedzi ze źródłami](../02-funkcje/01-czat/odpowiedzi-ze-zrodlami.md#wyszukiwanie). Bez pobranego embeddera działa sam BM25.

## Kontekst w zapytaniu

- Prompt systemowy: zasady stylu i źródeł, profil domu jako lista faktów (po jednym w wierszu; fakt w długim zdaniu model pomijał).
- Tura: do 3 ponumerowanych fragmentów z wydawcą i stroną, pytanie, ewentualnie [notka tury](../02-funkcje/01-czat/odpowiedzi-ze-zrodlami.md#notki-do-modelu).
- Pozycja, kompas, bateria i pora dnia nie trafiają do modelu. Mapę i dom obsługuje [moduł mapy](agent-i-moduly.md#rejestr).

## Szybkość: co sprawdzono

| Zmiana | Wynik |
|---|---|
| Żywa rozmowa i rozgrzewka promptu systemowego | Wdrożone. Największy zysk |
| Kontekst 4096 zamiast 2048 | Wdrożone. +ok. 0,4 GB RAM |
| `cacheDir` (pamięć podręczna wag XNNPACK) | Wdrożone: wtyczka podaje folder aplikacji domyślnie |
| Wyszukiwanie hybrydowe | Wdrożone. Na Mi 9T Pro suma czasów do pierwszego słowa na tych samych 12 turach +2,5% (bez tury 1: −0,7%), w granicy 5% |
| Krótszy prompt: 2 fragmenty po 400 znaków zamiast 3 | Odrzucone: tracił główne przypadki w każdym przebiegu |
| Klonowanie promptu systemowego | Niedostępne bez forka wtyczki |
| Wątki CPU (2/3/4/6), silnik w głównym procesie | Do zmierzenia |

Odrzucone na stałe: **llama.cpp** (kilka razy wolniejsze czytanie promptu i więcej RAM na telefonach w danych edge-llm-bench), **Gemma 4 E4B** (Edge Gallery wymaga 12 GB RAM), **NPU** (brak modelu E2B na Tensor G4, Snapdragony i MediaTeki).

**Alternatywy na później** (wysokie ryzyko jakości po polsku, nie zaczęte): Gemma 3 1B jako „tryb szybki” dopiero po polskim evalu; Bielik 1.5B / 4.5B wymaga zmiany silnika na llama.cpp. Douczenie E2B: [fine-tuning modelu](../10-do-zrobienia/fine-tuning-modelu.md).

## Tryb bez AI

Gdy model nie działa, jest wyłączony („Tryb bez AI”) albo nie odpowiada, czat pokazuje do 3 fragmentów źródeł jako `quote`. Karty ratunkowe, mapa, plecak i SOS nigdy nie zależą od modelu.
