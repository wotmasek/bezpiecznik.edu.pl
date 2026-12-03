# Szyfrowanie bazy użytkownika (SQLCipher)

**Priorytet:** brak w rankingu · **Obszar:** Dane i technologia · **Status:** nie zaczęte · **Offline:** tak
**Opis w specyfikacji:** [prywatność i bezpieczeństwo](../05-technologia/prywatnosc-i-bezpieczenstwo.md) · **Źródło pomysłu:** zakres MVP

## Po co

Profil zawiera dane o zdrowiu domowników. Gdy telefon wpadnie w cudze ręce lub zostanie zrootowany, baza nie powinna być czytelna.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- Profil i ustawienia to zwykła SQLite w prywatnym katalogu aplikacji: komentarz "Not encrypted (MVP)" w `app/lib/profil/profile_store.dart` i `app/lib/ustawienia/settings_store.dart`.
- `pubspec.yaml` ma `sqlite3`, bez SQLCipher i bez magazynu kluczy. Grep po `app/lib` nie znalazł śladów szyfrowania.
- Czaty: zapis w `app/lib/czat/data/chat_store.dart`, szyfrowania nie sprawdzono osobno.
- Zasada MVP: teksty aplikacji nie obiecują szyfrowania. Specyfikacja w tabeli "Dane na telefonie" mówi jeszcze "szyfrowana baza", co przed wdrożeniem trzeba poprawić.

## Zakres

- Szyfrowanie baz profilu, ustawień i czatów, klucz w bezpiecznym magazynie systemu.
- Migracja istniejących baz bez utraty danych.
- Aktualizacja tekstów prywatności po wdrożeniu.
- Nie robimy: szyfrowania paczek danych (są publiczne).

## Dane i zależności

Biblioteka SQLCipher dla Fluttera i jej licencja: nie wybrano, nie sprawdzono. Zależy od wspólnego dostępu do bazy w [profil-rozszerzony.md](./profil-rozszerzony.md).

## Ryzyka i otwarte pytania

- Klucz w magazynie systemu znika przy reinstalacji i przy wyczyszczeniu danych. Rekomendacja: zaakceptować, "Usuń wszystkie dane" i tak kasuje bazy.
- Rozmiar APK i zgodność iOS: nie zmierzono.
- Spójność z eksportem profilu, który jest jawnym JSON-em ([ustawienia-rozszerzone.md](./ustawienia-rozszerzone.md)).

## Gotowe, gdy

- Plik bazy odczytany bez klucza daje błąd (test).
- Test migracji ze starej bazy z danymi.
- Na Mi 9T Pro: aktualizacja z poprzedniej wersji zachowuje profil, zimny start nie wydłuża się o więcej niż ustalony próg (zmierzyć i wpisać).
- Teksty prywatności zgodne ze stanem faktycznym.
