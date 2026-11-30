# Gdzie jestem bez GPS

**Priorytet:** brak w rankingu (propozycja: P1) · **Obszar:** Mapa · **Status:** nie zaczęte · **Offline:** tak
**Opis w specyfikacji:** brak (nowa funkcja) · **Źródło pomysłu:** rozmowa z 2026-11-30

## Po co

GPS nie działa w piwnicy, w schronie, przy zagłuszaniu albo gdy użytkownik nie dał zgody. Użytkownik wie jednak, gdzie jest: „jestem na Wojska Polskiego 12”, „róg Jagiellońskiej i Bohaterów Warszawy”, „przy dworcu Szczecin Główny”. Aplikacja ma znaleźć to miejsce w danych w telefonie i poprowadzić stamtąd.

## Stan dziś

Sprawdzone 2026-11-30, gałąź `auto/next`: brak. Panel 112 i mapa korzystają tylko z GPS. Zmierzony indeks adresów dla Polski: `research/handoff-next/map/poland-offline-size.md`.

## Zakres

- Pole „Gdzie jesteś?” na mapie i rozpoznanie w czacie („jestem na…”, „zaprowadź mnie z… do…”).
- Wyszukiwanie w lokalnym indeksie SQLite FTS5, bez polskich znaków i odporne na literówki: adresy z numerem, ulice, nazwane miejsca (dworzec, szkoła, sklep), miejscowości.
- Skrzyżowania wyliczone z grafu dróg: wierzchołek, w którym spotykają się dwie ulice o podanych nazwach.
- Kolejność kandydatów: odległość od ostatniej znanej pozycji, potem od domu z profilu, potem region paczki.
- **Bez wyboru po cichu:** lista „Czy chodzi o: ul. Wojska Polskiego 12, Szczecin?” i potwierdzenie dotknięciem.
- Po potwierdzeniu pinezka „Tu jestem (wpisane ręcznie)” z godziną, start [trasy pieszej](trasy-piesze.md), [kompas](../02-funkcje/03-mapa/kompas.md) (magnetometr działa bez GPS).
- Druga droga: dotknięcie mapy „Jestem tutaj”.
- Model językowy tylko jako zapas, gdy tekst jest chaotyczny (wydobycie nazwy ulicy). Główna ścieżka jest deterministyczna, bez modelu.

## Dane i zależności

- Indeks dla całej Polski (zmierzony 2026-11-30): 8 979 788 wierszy (adresy 8,6 mln, ulice 263 tys., miejsca 107 tys.), **169 MiB do pobrania, 766 MiB po instalacji**. Za duży, żeby był domyślnie w APK.
- Odchudzenie do zmierzenia: osobne tabele miast i ulic, bez kodów pocztowych w FTS, paczki województw.
- Ten sam indeks daje [najbliższy adres w panelu 112](najblizszy-adres.md).
- Skrzyżowania wymagają nazw ulic na krawędziach grafu ([trasa piesza](trasy-piesze.md)).
- OpenStreetMap, ODbL. Adresy z relacji wielokątów nie były w pomiarze.

## Ryzyka i otwarte pytania

- Pomyłka o kilka kilometrów jest groźna. Dlatego potwierdzenie jest obowiązkowe, a pinezka ręczna wygląda inaczej niż pozycja z GPS.
- Ta sama nazwa ulicy w wielu miejscowościach. Bez miejscowości pytamy o nią.
- Decyzja właściciela: główna ścieżka bez modelu, model tylko jako zapas (rekomendacja).

## Gotowe, gdy

- Zestaw testowy ~100 opisów miejsca w regionie (adresy, skrzyżowania, miejsca, literówki, bez polskich znaków): poprawne miejsce w top-3 w ≥ 90%, w top-1 w ≥ 75%.
- Żadna pozycja nie zostaje ustawiona bez potwierdzenia (test widżetu).
- Mi 9T Pro: wynik wyszukiwania w < 300 ms p90, tryb samolotowy.
