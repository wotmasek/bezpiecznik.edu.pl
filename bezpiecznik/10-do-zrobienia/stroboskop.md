# Stroboskop ekranu w sygnale ratunkowym

**Priorytet:** P1 (#14, sygnał ratunkowy) · **Obszar:** Alarm · **Status:** częściowo · **Offline:** tak
**Opis w specyfikacji:** [sygnał ratunkowy](../02-funkcje/05-alarm/sygnal-ratunkowy.md) · **Źródło pomysłu:** zakres MVP

## Po co

Gdy nie da się zadzwonić, a wokół jest ciemno lub głośno, migający biały i czerwony ekran zwraca uwagę ratowników. Światło może wywołać napad padaczki światłoczułej, więc potrzebne jest ostrzeżenie.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- Pełnoekranowy ekran sygnału ma stroboskop (biały i czerwony) i okno ostrzeżenia „Ekran będzie migać” z tekstem o padaczce światłoczułej: `app/lib/alarm/signal/signal_screen.dart`, trasa w `app/lib/app_router.dart`.
- Test ostrzeżenia: `app/test/alarm/signal_screen_test.dart` („the screen strobe asks first”).
- Panel `signal` w czacie ukrywa stroboskop: komentarz w `app/lib/alarm/signal/signal_panel.dart` („Screen strobe is hidden (post-MVP)”).
- Nie sprawdzono, czy ekran sygnału jest dostępny z Panelu kontaktu ze służbami w buildzie MVP (komentarz w `contact_panel.dart` mówi, że go otwiera).
- Częstotliwość migania w kodzie: nie sprawdzono.

## Zakres

- Włączyć stroboskop w panelu `signal` w czacie, z tym samym ostrzeżeniem przed każdym włączeniem.
- Sprawdzić częstotliwość migania w kodzie i ograniczyć ją do wartości uznanej za bezpieczną w wytycznych dostępności (wartość do znalezienia i zapisania przy implementacji).
- Zachować: jedno wyraźne wyjście z trybu migania, ekran nie gaśnie, przerwy między sygnałami.
- Nie robimy: licznika baterii (wymaga wtyczki baterii, której nie ma w `pubspec.yaml`).

## Dane i zależności

Wtyczka blokady wygaszania jest już w projekcie (`wakelock_plus`). Zależy od ekranu sygnału i latarki SOS.

## Ryzyka i otwarte pytania

- Ryzyko zdrowotne. Rekomendacja: ostrzeżenie za każdym razem, bez opcji „nie pokazuj więcej”, i ustawienie wyłączające stroboskop w Ustawieniach.
- Zużycie baterii przy jasnym ekranie. Rekomendacja: zmierzyć na Mi 9T Pro i pokazać czas trwania sygnału.

## Gotowe, gdy

- Test widgetu: bez potwierdzenia ostrzeżenia ekran nie miga, po „Anuluj” nic się nie zmienia.
- Test jednostkowy: częstotliwość migania mieści się w ustalonym limicie.
- Test na Mi 9T Pro: ekran nie gaśnie, jedno dotknięcie zatrzymuje miganie, zużycie baterii zmierzone przy 10 minutach sygnału.
