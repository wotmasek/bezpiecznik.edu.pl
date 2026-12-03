# Pogoda i ostrzeżenia

**Priorytet:** brak w rankingu (propozycja: P1) · **Obszar:** Alarm, Czat i AI · **Status:** zbadane · **Offline:** częściowo (ostatni stan zapisany w telefonie)
**Opis w specyfikacji:** brak (nowa funkcja) · **Źródło pomysłu:** rozmowa z 2026-11-30

## Po co

Mówi, jakie oficjalne ostrzeżenia obowiązują w powiecie użytkownika i co z nich wynika dla jego domu. Przykład: „Silny mróz, do −16°C w nocy” plus niemowlę albo insulina w profilu daje poradnik „brak prądu zimą” i „przechowywanie leków”. To nie jest aplikacja pogodowa. Prognozę użytkownik ma gdzie indziej.

## Stan dziś

Sprawdzone 2026-11-30, gałąź `auto/next`: brak. Źródła sprawdzone na żywo tego dnia (niżej).

## Zakres

- Moduł w orkiestratorze czatu, jak dom i AED: „jakie są ostrzeżenia?”, „czy będzie burza?” dają kartę bez modelu.
- Karta ostrzeżenia: dosłowna treść, stopień, ważność od–do, biuro IMGW, godzina pobrania. Wygasłe ostrzeżenia znikają.
- Znaczek na ekranie czatu, gdy w powiecie obowiązuje ostrzeżenie.
- Bieżące warunki z najbliższej stacji IMGW (temperatura, wiatr, opad).
- Połączenie z profilem i poradnikami: rodzaj zdarzenia plus cechy domu daje zweryfikowany poradnik. Model niczego nie dopisuje.
- Pobieranie całej Polski i filtrowanie w telefonie po kodzie powiatu (TERYT). Lokalizacja nie wychodzi z telefonu.
- **Etap 2:** powiadomienia w tle dla stopnia ≥ 2 w powiecie użytkownika.
- **Poza zakresem:** prognoza godzinowa, ogólna wyszukiwarka internetowa (odrzucona, patrz [ranking](../02-funkcje/ranking.md)).

## Dane i zależności

| Źródło | Stan 2026-11-30 | Uwagi |
|---|---|---|
| IMGW `danepubliczne.imgw.pl/api/data/warningsmeteo` | Działa, bez klucza, 4 ostrzeżenia (np. „Silny mróz”, stopień 1) z listą kodów TERYT | Pole `teryt` jest listą kodów powiatów |
| IMGW `.../warningshydro` | Działa, 15 ostrzeżeń | Daty typu „9999-12-31” (bezterminowo) trzeba obsłużyć |
| IMGW `.../synop` | Działa, 62 stacje, ok. 14 KB | Najbliższą stację wybieramy w telefonie |
| RSO (gov.pl) | Brak oficjalnego API. Nieoficjalny adres z GitHuba przekierował na stronę główną gov.pl | Do dalszego rozpoznania |
| Alert RCB | Brak API, to SMS i komunikaty od operatorów | Aplikacja nie czyta SMS-ów (uprawnienia, zasady Google Play) |
| Planowane testy syren | Brak źródła w formie danych, ogłaszają je urzędy wojewódzkie | Poza zakresem |
| Prognoza: MET Norway | CC BY 4.0, wolno komercyjnie, wymaga podpisu i identyfikacji aplikacji | Wymaga wysłania współrzędnych. Na razie nie |
| Prognoza: Open-Meteo | Darmowo tylko niekomercyjnie | Odpada |

- Granice powiatów offline (ok. 380 powiatów, uproszczone), żeby znać TERYT pozycji. Rozmiar niezmierzony. Zapas: powiat domu z profilu.
- Regulamin IMGW (`danepubliczne.imgw.pl`) do przeczytania przed wdrożeniem. Prawdopodobnie wymaga podania źródła.

## Ryzyka i otwarte pytania

- Zakres: ostrzeżenia i bieżące warunki, bez prognozy (rekomendacja). Decyzja właściciela.
- Powiadomienia w tle: Android ogranicza pracę w tle, bateria. Rekomendacja: etap 2.
- Nieoficjalne źródła (RSO) mogą zmienić format bez ostrzeżenia. Tylko z testem kontraktu i bezpiecznym brakiem danych.
- Ostrzeżenie pokazane jako aktualne, choć wygasło: zawsze godzina pobrania i ważność na karcie.

## Gotowe, gdy

- Test kontraktu na zapisanych odpowiedziach IMGW (meteo, hydro, synop) i na zepsutych danych (pusta lista, zły format, data 9999).
- Filtr TERYT: test na ostrzeżeniu z 2026-11-30 i punktach w powiatach z listy i spoza niej.
- Mi 9T Pro: karta w czacie w < 300 ms bez sieci (z zapisanego stanu). Pobranie w tle nie wpływa na czas odpowiedzi czatu (A/B, limit 5%).
- Eval rozmów: pytania o pogodę i ostrzeżenia trafiają do modułu, pytania o poradniki nie.
