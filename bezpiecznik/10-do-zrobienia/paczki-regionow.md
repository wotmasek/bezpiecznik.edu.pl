# Paczki regionów

**Priorytet:** P1 (ranking #17), wykrywanie w tle P2 (ranking #23) · **Obszar:** Mapa · **Status:** częściowo · **Offline:** częściowo
**Opis w specyfikacji:** [paczki regionów](../02-funkcje/03-mapa/paczki-regionow.md) · **Źródło pomysłu:** ranking / zakres MVP

## Po co

Użytkownik z innego województwa albo w podróży potrzebuje szczegółowej mapy tam, gdzie jest. Aplikacja ma to wykryć i zaproponować pobranie.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- Pobieranie paczek działa: `app/lib/paczki/pack.dart`, `pack_downloader.dart`, `pack_controller.dart`, `pack_progress_strip.dart`.
- Katalog paczek ma trzy wpisy: `map-zachodniopomorskie` (na liście tylko gdy build zna rozmiar, `MAP_PACK_BYTES`; sha256 z `--dart-define`), model AI i embedder (sha256 przypięty w kodzie).
- Brak paczek dla innych województw, brak wykrywania województwa, brak listy 16 województw, brak ustawienia `regionCheckInterval`. W Ustawieniach jest sekcja "Paczki danych" tylko z paskiem postępu.
- W zakresie specyfikacji paczka zawiera też graf dróg i adresy: te części nie istnieją ([trasy-piesze.md](./trasy-piesze.md), [najblizszy-adres.md](./najblizszy-adres.md)).

## Zakres

- Etap 1 (P1): ręczny wybór województwa, lista z rozmiarami, pobranie, aktualizacja, usunięcie.
- Etap 2 (P1): wykrywanie województwa przy starcie i co 1/3/6 h przy aktywnej aplikacji, arkusz `region` z propozycją, domyślnie tylko Wi-Fi.
- Etap 3 (P2): wykrywanie dużej zmiany położenia w tle.
- Nie robimy: serwera i podpisów ([serwer-paczek.md](./serwer-paczek.md)).

## Dane i zależności

- 15 dodatkowych map z Geofabrik (ODbL). Rozmiary: nie zmierzono, zmierzyć przy budowie.
- Zależy od [serwer-paczek.md](./serwer-paczek.md) i od [ustawienia-rozszerzone.md](./ustawienia-rozszerzone.md).
- Wykrywanie wymaga mapowania pozycji na granice województw: źródło granic nie wybrane.

## Ryzyka i otwarte pytania

- Granice województw: skąd i w jakim rozmiarze. Rekomendacja: uproszczone wielokąty w pliku w APK.
- Zgoda na lokalizację w tle (P2): osobny ekran zgody, tylko na życzenie.
- Miejsce na dysku: wymagany komunikat z potrzebnym i wolnym miejscem.

## Gotowe, gdy

- Test jednostkowy wykrywania województwa dla punktów wewnątrz i na granicy.
- Test pobierania z błędną sumą: paczka nieużywana, stan "Plik uszkodzony".
- Na Mi 9T Pro: pobranie drugiego województwa przez Wi-Fi, wznowienie po restarcie, usunięcie.
- Wykrywanie w tle: zużycie baterii zmierzone przez dobę przed włączeniem.
