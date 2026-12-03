# Panele w czacie

**Priorytet:** P0 · **Gdzie:** odpowiedzi w czacie · **Offline:** tak

## Co robi

Odpowiedź Bezpiecznika nie jest ścianą tekstu, tylko zestawem gotowych paneli w jednym wyglądzie. Model pisze zwykły tekst z przypisami `[n]`, a aplikacja zamienia go na panele: lista numerowana → `steps`, punkty → `bullets`, akapit → `chat_text`. Pozostałe panele wstawiają karty ratunkowe, moduły (mapa, plecak) i reguły bezpieczeństwa, nie model ([odpowiedzi ze źródłami](odpowiedzi-ze-zrodlami.md)). Decyzja D13: wygląd z 2026-11-21 zostaje.

## Typy paneli

| Panel | Zawartość | Kto wstawia | Przykład |
|---|---|---|---|
| `steps` | Numerowane kroki po kolei (lista jak w ChatGPT, bez odhaczania, długa lista zwinięta) | Model (lista numerowana), karta | Co zrobić w pierwszej godzinie blackoutu |
| `bullets` | Lista punktowana bez kolejności | Model (punkty), karta | Czego nie robić przy powodzi |
| `chat_text` | Akapity rozmowy z przypisami `[n]` | Model | „Kłótnia z bliską osobą potrafi długo ciążyć. O co poszło?” |
| `todo` | Lista do odhaczenia, tylko do przygotowań | Moduł plecaka | Co spakować do plecaka |
| `form` | 1–3 pytania wyboru przed odpowiedzią | Dziś nikt (renderer gotowy) | „Kto mieszka w domu?” przed planem na brak prądu |
| `map` | Miniatura mapy z najbliższym punktem albo domem, odległością i przyciskiem „Prowadź” | Moduł mapy, „Alarm / schron”, „Ewakuacja” | Najbliższy schron 450 m |
| `animation` | Krótka animacja (GIF) | Karta | Ułożenie dłoni przy RKO |
| `call` | Jeden przycisk „Zadzwoń 112” przypięty nad polem wpisywania | Aplikacja przy frazie ryzyka, kryzysie, karcie | Po opisie wypadku |
| `signal` | Dźwięk SOS, latarka, stroboskop | Dziś nikt (renderer gotowy; sygnał działa z panelu SOS) | Zagubienie w terenie |
| `quote` | Cytat, dokument, strona, data wydania; okno PDF z podświetlonym fragmentem, do rozwinięcia na pełny ekran | Tryb bez AI | Fragmenty źródeł, gdy model nie działa |
| `cpr` | Instruktor RKO przypięty nad polem wiadomości na czas działania | Karta RKO | „Ktoś nie oddycha” |

Wygląd i pola: [../../03-ekrany/szablony-czatu.md](../../03-ekrany/szablony-czatu.md)

## Zasady

- Fakt z poradnika ma przypis `[n]`. Punkt bez źródła zostaje, z dopiskiem „bez źródła”.
- Panel `call` pojawia się zawsze, gdy sytuacja może zagrażać życiu. Pilnuje tego aplikacja, nie model.
- Kroki są krótkie: jeden czasownik, jedna czynność.
- Przy frazie ryzyka nie ma `todo` ani `form`.
- W [trybie bez AI](czat.md#tryb-bez-ai) odpowiedź to fragmenty źródeł jako `quote`.
