# Ryzyka i otwarte kwestie

| Ryzyko | Skutek | Jak ograniczamy |
|---|---|---|
| AI poda instrukcję spoza źródeł | Zagrożenie dla zdrowia, utrata zaufania | Przypisy i oznaczenia „bez źródła”, reguły bezpieczeństwa w kodzie, karty ratunkowe bez AI, [bramka jakości](../05-technologia/testy-odpowiedzi.md) |
| Brak dostępu do danych schronów PSP | Niepełna mapa | Wniosek do KG PSP; do tego czasu punkty przepisane ręcznie ze źródłem; OSM jako niepotwierdzone |
| Punkt na mapie nie istnieje lub jest zamknięty | Użytkownik idzie w złe miejsce | Status potwierdzony / niepotwierdzony, data weryfikacji, dostępność całodobowa |
| Licencje treści | Brak prawa do publikacji | Zgody wydawców przed publikacją ([licencje](../04-dane/licencje.md)) |
| Nieaktualne źródła | Instrukcje według starych wytycznych | Data przy każdym źródle, aktualizacje bazy |
| Zużycie baterii przez AI | Telefon rozładowany w blackoucie | Tryb kryzysowy, tryb bez AI poniżej progu baterii |
| Wolny model na słabszym telefonie | Długie czekanie na odpowiedź | Żywa rozmowa w silniku, krótkie odpowiedzi, kontekst 4096, tryb bez AI, karty ratunkowe bez modelu |
| Teksty kryzysowe bez przeglądu specjalisty | Niewłaściwa reakcja na osobę w kryzysie | Przegląd przez klinicystę albo wolontariusza telefonu zaufania przed wydaniem (otwarte) |
| Duże paczki do pobrania | Użytkownik nie pobierze danych przed kryzysem | Mapa uproszczona i karty w instalacji, reszta w tle przez Wi-Fi |
| Wymagania sklepów | Odrzucenie aplikacji | Sprawdzenie zasad Google Play i App Store przed publikacją |
| Utożsamienie z aplikacją rządową | Zarzut dublowania „Gdzie się ukryć” | Jasne pozycjonowanie: „oni mówią gdzie, my co zrobić teraz” |

## Otwarte kwestie

- Bramka jakości jest czerwona (2026-11-30): przypadki `major` 62% przy progu 90% ([testy odpowiedzi](../05-technologia/testy-odpowiedzi.md#stan)).
- Przegląd tekstów kryzysowych (myśli samobójcze, samookaleczenie, panika) przez klinicystę albo wolontariusza telefonu zaufania przed wydaniem. Panika jest dziś w tej samej grupie co myśli samobójcze (116 123 i 112).
- GPU: wyłączone, czy dać opcję w ustawieniach (FLOAT32 powyżej 2048 tokenów). Decyzja właściciela.
- Wątki CPU (2/3/4/6) na Pixelu 9 i telefonie 6 GB: do zmierzenia.
- Źródło danych o punktach poboru wody w gminach.
- Źródło wiarygodnych danych o AED.
- Format i harmonogram aktualizacji paczek.
- Hosting paczek danych (model, baza wiedzy, mapy, manifest) na tym samym statycznym serwerze co APK: do potwierdzenia ([dystrybucja](../05-technologia/dystrybucja.md)).
- Instalacja APK z nieznanych źródeł jest uciążliwa dla użytkowników: instrukcja i ewentualna późniejsza dystrybucja przez sklepy.
