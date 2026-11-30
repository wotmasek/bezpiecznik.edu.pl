# Trasa samochodowa

**Priorytet:** P1 (ranking #18) · **Obszar:** Mapa · **Status:** zbadane · **Offline:** tak
**Opis w specyfikacji:** [Trasy](../02-funkcje/03-mapa/trasy.md) · **Źródło pomysłu:** ranking, rozmowa z 2026-11-30

## Po co

Dojazd do szpitala, punktu ewakuacji albo innego województwa, gdy nawigacje online nie działają.

## Stan dziś

Sprawdzone 2026-11-30, gałąź `auto/next`: brak. Pomiar grafu samochodowego dla Polski jest w `research/handoff-next/map/poland-offline-size.md`.

## Zakres

- Ten sam plik grafu i silnik co [trasa piesza](trasy-piesze.md), z profilem samochodowym (flaga `car` na krawędzi).
- Kierunki ruchu (`oneway`), zakazy skrętu (relacje OSM `restriction`), klasa drogi i limit prędkości do szacowania czasu.
- Komunikat ze specyfikacji: „Trasa nie zna bieżących utrudnień, zamkniętych dróg ani objazdów.”
- Poza zakresem: korki, objazdy, prowadzenie głosem.

## Dane i zależności

- Graf samochodowy osobno: 86,7 MiB do pobrania (zstd), ale w grafie wspólnym z pieszym kosztuje tylko ok. 1,5% więcej. Rekomendacja: jeden graf z flagami.
- Zakazy skrętu i prędkości nie były w pomiarze. Doliczyć.
- Długie trasy (do innego województwa) mogą wymagać przyspieszenia (np. hierarchii skrótów), czyli większego pliku. Najpierw zmierzyć zwykły A\*.
- Zależy od: [trasy pieszej](trasy-piesze.md) (silnik), [mapy Polski](mapa-polski.md) i [paczek regionów](paczki-regionow.md) dla tras między województwami.

## Ryzyka i otwarte pytania

- Kolejność: najpierw trasa piesza, potem samochodowa (rekomendacja z 2026-11-30). Czeka na decyzję właściciela.
- Błędne zakazy skrętu w OSM mogą prowadzić pod prąd. Komunikat o braku gwarancji jest obowiązkowy.

## Gotowe, gdy

- Na ~200 parach w regionie czas i długość trasy różnią się od GraphHoppera (profil `car`) o ≤ 10%.
- Testy: jednokierunkowa, zakaz skrętu, brak połączenia.
- Mi 9T Pro: trasa 50 km liczy się w czasie podanym w raporcie (cel do ustalenia po pomiarze).
