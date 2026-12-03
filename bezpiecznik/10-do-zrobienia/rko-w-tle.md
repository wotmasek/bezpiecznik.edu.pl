# Instruktor RKO w tle

**Priorytet:** P0 (#6, instruktor RKO) · **Obszar:** Pierwsza pomoc · **Status:** nie zaczęte · **Offline:** tak
**Opis w specyfikacji:** [instruktor RKO](../02-funkcje/02-pierwsza-pomoc/instruktor-rko.md) · **Źródło pomysłu:** zakres MVP, decyzja właściciela z 2026-11-21

## Po co

Ratownik dzwoni pod 112 i dyspozytor zaczyna prowadzić RKO. Metronom i głos mają grać dalej, gdy telefon przechodzi do rozmowy na głośniku. To pierwszy w kolejce element po MVP.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- Instruktor działa w aplikacji: `app/lib/ratunek/cpr/` (`cpr_engine.dart`, `cpr_session.dart`, `cpr_ports.dart`, `cpr_view.dart`).
- Dźwięk przez `audioplayers` (`AudioCprSound`), głos przez `flutter_tts` (`FlutterTtsCprVoice`), ekran nie gaśnie przez `wakelock_plus` (`WakelockPlusCprWakelock`), wszystko w `cpr_ports.dart`.
- Brak usługi pierwszoplanowej: w `app/android/app/src/main/AndroidManifest.xml` nie ma wpisu `FOREGROUND` i w `pubspec.yaml` nie ma wtyczki do usługi ani `audio_service`.
- W `app/lib/ratunek/cpr/` nie ma obsługi cyklu życia aplikacji (jedyny `WidgetsBindingObserver` w `cpr_view.dart` dotyczy klawiatury).
- Czy dźwięk przerywa się po przejściu do tła na Mi 9T Pro: nie sprawdzono, wymaga testu na telefonie.

## Zakres

- Android: usługa pierwszoplanowa z powiadomieniem „RKO trwa”, która utrzymuje metronom i głos po wyjściu z aplikacji.
- iOS: tryb audio w tle.
- Powiadomienie wraca do aplikacji dotknięciem.
- Sesja kończy się z „Zakończ” albo po zamknięciu powiadomienia.

## Dane i zależności

Wybór wtyczki do usługi pierwszoplanowej i uprawnień. Nie sprawdzono, do wyboru. Zasada „iOS tani od dnia 1”: żadnych rozwiązań tylko na Androida. Zależy od działającego silnika `cpr`.

## Ryzyka i otwarte pytania

- Wymagania Androida dla usług pierwszoplanowych (typ usługi, uprawnienia, wersje systemu). Nie sprawdzono. Rekomendacja: sprawdzić w dokumentacji Androida przed implementacją.
- Głos `flutter_tts` w tle może zostać wstrzymany przez system. Rekomendacja: przetestować, w razie potrzeby grać gotowe nagrania.
- Konflikt zasobów audio z rozmową telefoniczną. Rekomendacja: test z prawdziwym połączeniem na głośniku.

## Gotowe, gdy

- Test na Mi 9T Pro: metronom i głos grają bez przerw przez 5 minut, gdy aplikacja jest w tle i trwa rozmowa na głośniku.
- Powiadomienie „RKO trwa” widoczne, dotknięcie wraca do instruktora, „Zakończ” zatrzymuje dźwięk i usługę.
- Po zakończeniu sesji usługa nie działa dalej (kontrola na telefonie).
- Testy jednostkowe silnika `cpr` nadal przechodzą.
