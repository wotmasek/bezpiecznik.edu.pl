# Najbliższy adres w panelu 112

**Priorytet:** brak osobnej pozycji (część panelu alarmowego, P0 #5) · **Obszar:** Alarm · **Status:** zbadane · **Offline:** tak
**Opis w specyfikacji:** [Panel alarmowy](../02-funkcje/05-alarm/panel-alarmowy.md), [Panel 2](../03-ekrany/panel-2-kontakt-ze-sluzbami.md) · **Źródło pomysłu:** zakres MVP („Najbliższy adres offline w Panelu 2”), rozmowa z 2026-11-30

## Po co

Dyspozytor 112 pyta o adres. Współrzędne są trudne do przeczytania pod presją. „Najbliższy adres: Wojska Polskiego 12, Szczecin (ok. 20 m)” jest gotowy do przeczytania i do SMS-a dla bliskich.

## Stan dziś

Sprawdzone 2026-11-30, gałąź `auto/next`: panel pokazuje współrzędne i informację o AML. Adresu nie ma. Indeks adresów zmierzony dla Polski (`research/handoff-next/map/poland-offline-size.md`).

## Zakres

- Wyszukanie najbliższego adresu do pozycji (GPS albo wpisanej ręcznie, [Gdzie jestem bez GPS](gdzie-jestem-bez-gps.md)) z odległością.
- Wiersz w „Więcej” w panelu 112 i w SMS „Powiadom bliskich”.
- Gdy najbliższy adres jest dalej niż ok. 150 m: „W pobliżu: ul. X” albo sama miejscowość, bez udawania dokładności.

## Dane i zależności

- Ten sam indeks co [Gdzie jestem bez GPS](gdzie-jestem-bez-gps.md), z indeksem przestrzennym (R-tree w SQLite). Rozmiar dla Polski: 169 MiB do pobrania, 766 MiB po instalacji. Dla regionu niezmierzone.
- OpenStreetMap, ODbL.

## Ryzyka i otwarte pytania

- Adres z OSM może być niekompletny albo błędny. Zawsze pokazywać obok współrzędne.
- Pozycja wpisana ręcznie musi być w panelu oznaczona jako „wpisana”, nie z GPS.

## Gotowe, gdy

- Test na 50 losowych punktach w Szczecinie: adres zgodny z OSM w 100%, odległość w raporcie.
- Mi 9T Pro: wynik w < 100 ms, w trybie samolotowym.
- Widżet panelu 112 pokazuje adres, odległość i współrzędne. Bez danych pokazuje same współrzędne.
