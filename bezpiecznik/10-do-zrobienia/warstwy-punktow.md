# Pozostałe warstwy punktów

**Priorytet:** P0 (ranking #11, punkty schronienia i pomocy) · **Obszar:** Mapa · **Status:** częściowo · **Offline:** tak
**Opis w specyfikacji:** [punkty schronienia](../02-funkcje/03-mapa/punkty-schronienia.md) · **Źródło pomysłu:** zakres MVP

## Po co

Użytkownik w kryzysie szuka nie tylko schronu, ale też szpitala, straży, wody i apteki. W MVP mapa pokazuje tylko schrony.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- `app/assets/generated/points.sqlite` ma tylko rodzaj `shelter` (58 wierszy).
- `tools/build_points.py` zna rodzaje `hospital`, `fire_station`, `pharmacy`, `aed` pod flagą `--include-post-mvp`. Rodzaj `water` nie ma czystego tagu OSM i nie jest mapowany. `hiding_place` i `emergency_shelter` wchodzą tylko przez `tools/data/points_manual.csv`, który ma sam nagłówek.
- Ekran mapy ma jeden przełącznik warstwy: `layerShelterLabel` w `app/lib/mapa/punkty/point_sheet.dart`, stan `_sheltersOn` w `app/lib/mapa/map_screen.dart`. Brak innych warstw i zapisu `map.layers`.

## Zakres

- Zbudować bazę z `--include-post-mvp` i sprawdzić liczności oraz jakość każdego rodzaju.
- Dodać do arkusza Warstwy przełączniki: Szpitale i SOR, Straż PSP i OSP, Punkty poboru wody, Apteki. Zapis stanu w `map.layers`, domyślne wartości wg [ekranu mapy](../03-ekrany/ekran-2-mapa.md).
- Osobne symbole rodzajów, z zachowaniem różnicy potwierdzony i niepotwierdzony.
- Nie robimy: AED (osobno, [aed.md](./aed.md)), schronów PSP spoza OSM, tras do nowych rodzajów ponad to, co daje [trasy-piesze.md](./trasy-piesze.md).

## Dane i zależności

- OSM (ODbL), `confirmed = 0`. Szpitale z rejestru podmiotów leczniczych i woda z gmin to źródła instytucjonalne: nie sprawdzono licencji ani formatu. Opis w [danych mapy](../04-dane/dane-mapy.md).
- Zależy od tego samego potoku `build_points.py` i schematu z [kontraktów treści](../04-dane/kontrakty-tresci.md).

## Ryzyka i otwarte pytania

- Woda: brak źródła. Rekomendacja: warstwa wchodzi dopiero z plikiem CSV od instytucji, bez zgadywania z OSM.
- Domyślne włączenie warstw jest w specyfikacji "do potwierdzenia". Rekomendacja: zostawić zapis ze specyfikacji.
- Zatłoczenie mapy: grupowanie w kółka istnieje dla schronów, trzeba zmierzyć przy kilku tysiącach punktów.

## Gotowe, gdy

- `points.sqlite` zawiera rodzaje szpital, PSP/OSP, apteka, a rozmiar bazy zmierzony i wpisany tutaj.
- Test jednostkowy zapytania po `kind` dla każdej warstwy i test widżetu przełączników z zapisem po restarcie.
- Na Mi 9T Pro: przełączenie warstw i przesuwanie mapy bez zauważalnych przycięć, sprawdzone ręcznie.
- Brak symbolu schronu PSP dla punktu niepotwierdzonego (test).
