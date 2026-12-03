# Build iOS

**Priorytet:** brak w rankingu · **Obszar:** Dane i technologia · **Status:** częściowo · **Offline:** tak
**Opis w specyfikacji:** [dystrybucja](../05-technologia/dystrybucja.md) · **Źródło pomysłu:** zakres MVP

## Po co

Część użytkowników ma iPhone'y. Zasada "iOS tani od dnia 1" ma zapewnić, że port nie wymaga przepisywania aplikacji.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- Jest katalog `app/ios` (Runner, Runner.xcodeproj, Info.plist, AppDelegate.swift, SceneDelegate.swift). To szkielet z `flutter create`, bez sprawdzonego builda.
- Brak CI: katalogu `.github` w repo nie ma.
- Obowiązuje reguła zakresu MVP: żadnych pluginów tylko na Androida. Wsparcie iOS każdej wtyczki z `app/pubspec.yaml` (m.in. `maplibre_gl`, `flutter_edge_ai_litertlm`, `torch_light`, `vibration`, `geolocator`) nie sprawdzono.

## Zakres

- Sprawdzić wsparcie iOS każdej wtyczki, w szczególności silnika modelu LiteRT-LM i `maplibre_gl` z MBTiles.
- Zbudować `flutter build ios --no-codesign` w CI na maszynie macOS.
- Potem TestFlight (konto deweloperskie, podpis).

- Nie robimy: wydania w App Store w tym kroku.

## Dane i zależności

Wymaga macOS (runner CI lub własny Mac) i konta Apple Developer na TestFlight: koszt nie sprawdzony.

## Ryzyka i otwarte pytania

- Silnik modelu na iOS: nie sprawdzono. Rekomendacja: sprawdzić pierwszy, bo decyduje o sensie portu.
- Specyfikacja zaznacza, że PMTiles z lokalnego pliku nie jest potwierdzone na iOS. Rekomendacja: zostać przy MBTiles.
- Pamięć modelu 2,6 GB na iPhone'ach: wymagania do ustalenia.

## Gotowe, gdy

- Raport wsparcia iOS dla każdej wtyczki z `pubspec.yaml`, zapisany w repo.
- CI buduje `--no-codesign` bez błędów dla commitu na gałęzi głównej.
- Wersja w TestFlight uruchamia się na fizycznym iPhonie i przechodzi ścieżkę: czat, mapa, panel 112 (ręcznie).
