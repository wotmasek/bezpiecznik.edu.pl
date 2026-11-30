# Mapa uproszczona całej Polski

**Priorytet:** P0 (ranking #10, mapa offline) · **Obszar:** Mapa · **Status:** częściowo · **Offline:** tak
**Opis w specyfikacji:** [mapa offline](../02-funkcje/03-mapa/mapa.md) · **Źródło pomysłu:** zakres MVP

## Po co

Poza województwem z paczki użytkownik widzi dziś pustą mapę. Uproszczona Polska daje orientację w całym kraju, także w trasie.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- Kod wozi tylko `zachodniopomorskie.mbtiles` (`mapTilesAsset` w `app/lib/mapa/map_assets.dart`, plik ok. 105 MB). Brak mapy Polski.
- Budowa: `tools/build_tiles.sh` (Planetiler, jedno województwo).
- Prototyp w worktree `../Bezpiecznik-aio` (gałąź feat/all-in-one, niezatwierdzony, wstrzymany przez właściciela 2026-11-21): Planetiler Polska z0-10 scalona z regionem z11-14 w jeden mbtiles. Nie sprawdzono na telefonie: wygląd poza regionem i RAM przy pierwszym otwarciu.

## Zakres

- Zbudować mbtiles Polski z0-10 i scalić z paczką województwa tak, by styl działał bez zmian.
- Sprawdzić rozmiar, czas otwarcia i RAM na Mi 9T Pro.
- Wskaźnik, czy jesteś na obszarze mapy szczegółowej (ze specyfikacji).
- Nie robimy: szczegółowych map innych województw (to [paczki-regionow.md](./paczki-regionow.md)).

## Dane i zależności

- OSM z Geofabrik, ODbL. Rozmiar mapy Polski: nie zmierzono w tej gałęzi.
- Zależy od decyzji o dystrybucji: w APK czy jako paczka ([serwer-paczek.md](./serwer-paczek.md)).

## Ryzyka i otwarte pytania

- Rozmiar APK. Rekomendacja: Polska jako osobna paczka pobierana na starcie, nie w APK, o ile rozmiar jest znaczący.
- RAM przy pierwszym otwarciu scalonego pliku: do zmierzenia przed decyzją.
- Wygląd z0-10 przy dużym przybliżeniu poza regionem: do oceny na telefonie.

## Gotowe, gdy

- Plik mapy Polski zbudowany skryptem w `tools/`, rozmiar wpisany w tym pliku.
- Na Mi 9T Pro: mapa poza województwem pokazuje drogi i miejscowości, pierwsze otwarcie bez zabicia aplikacji, RAM zmierzony.
- Test, że brak szczegółów poza regionem nie powoduje błędu stylu.
