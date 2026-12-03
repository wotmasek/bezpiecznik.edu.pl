# Ustawienia rozszerzone

**Priorytet:** P1 (ranking #20, ustawienia) · **Obszar:** Profil i ustawienia · **Status:** częściowo · **Offline:** tak
**Opis w specyfikacji:** [ekran 3: Ustawienia](../03-ekrany/ekran-3-ustawienia.md) · **Źródło pomysłu:** zakres MVP

## Po co

Użytkownik ma zarządzać paczkami i regionami, wynieść profil do pliku i kontrolować historię czatów, bez wchodzenia w pliki telefonu.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next. Plik: `app/lib/ustawienia/settings_screen.dart`.

- Jest: karta "Paczki danych" z samym paskiem postępu (`PackProgressStrip`), "Wygląd" z rozmiarem tekstu, "AI i bateria", "Prywatność", "Usuń wszystkie dane" (`data_wipe.dart`).
- Brak: wiersze paczek z rozmiarem, datą i akcjami, lista województw, przełącznik tylko Wi-Fi i interwał sprawdzania regionu, eksport profilu (grep "eksport" w ekranie bez trafień), sekcja Czaty z automatycznym usuwaniem.
- Usuwanie czatów istnieje w `app/lib/czat/drawer/chat_drawer.dart`. Automatyczne usuwanie: nie sprawdzono.

## Zakres

- Paczki danych: wiersze modelu, bazy wiedzy, mapy z akcjami Pobierz, Aktualizuj, Usuń zgodnie ze specyfikacją.
- Regiony: lista i dodawanie ([paczki-regionow.md](./paczki-regionow.md)).
- Eksport profilu do JSON z ostrzeżeniem o braku szyfrowania, nieaktywny przy pustym profilu.
- Sekcja Czaty: historia i automatyczne usuwanie.
- Motyw: osobno ([motywy.md](./motywy.md)).

## Dane i zależności

Zależy od paczek ([paczki-regionow.md](./paczki-regionow.md), [serwer-paczek.md](./serwer-paczek.md)) i `settings_store.dart`.

## Ryzyka i otwarte pytania

- Eksport zawiera dane o zdrowiu w jawnym pliku. Rekomendacja: ostrzeżenie przed eksportem, jak w specyfikacji.
- Automatyczne usuwanie czatów jest opisane osobno w [auto-usuwanie-historii.md](./auto-usuwanie-historii.md). Rekomendacja: tutaj tylko przełącznik i wybór okresu.

## Gotowe, gdy

- Testy widżetów dla każdego wiersza i stanu (pobierz, błąd, plik uszkodzony).
- Test eksportu: JSON zawiera wszystkie pola profilu, przycisk nieaktywny przy pustym profilu.
- Na Mi 9T Pro: ekran przy rozmiarze tekstu 200% bez ucięć, cele dotyku min. 48 dp.
