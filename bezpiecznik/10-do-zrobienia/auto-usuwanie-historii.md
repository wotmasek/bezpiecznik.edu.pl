# Automatyczne usuwanie historii czatów

**Priorytet:** brak w rankingu · **Obszar:** Profil i ustawienia · **Status:** częściowo · **Offline:** tak
**Opis w specyfikacji:** [Ustawienia](../03-ekrany/ekran-3-ustawienia.md), [Panel boczny](../03-ekrany/panel-1-boczny.md) · **Źródło pomysłu:** zakres MVP

## Po co

Rozmowy o zdrowiu i rodzinie zostają na telefonie. Użytkownik chce, żeby stare czaty znikały same, bez ręcznego sprzątania.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- Ręczne usuwanie jednego czatu jest: `app/lib/czat/drawer/chat_drawer.dart` woła `chatStore.deleteChat`, metoda w `app/lib/czat/data/chat_store.dart`.
- „Usuń wszystkie dane” kasuje wszystkie czaty: `app/lib/ustawienia/data_wipe.dart`.
- Brak ustawienia progu (w `app/lib/ustawienia/` nie ma `chatAutoDelete` ani podobnego) i brak zadania, które usuwa stare czaty.

## Zakres

- Wiersz „Usuwanie historii” w Ustawieniach: Nigdy, Po 24 godzinach, Po 7 dniach, Po 30 dniach. Domyślnie Nigdy.
- Usuwanie czatów, których ostatnia wiadomość jest starsza niż próg: przy starcie aplikacji i co godzinę, gdy jest aktywna.
- Wybór progu, który usunąłby istniejące czaty, wymaga potwierdzenia z liczbą czatów.
- Nie robimy: usuwania w tle przy zamkniętej aplikacji, osobnego progu dla pojedynczych czatów.

## Dane i zależności

Ustawienie `settings.chats.autoDelete` w magazynie ustawień. Ta sama ścieżka usuwania co ręczne (`deleteChat`), więc po usunięciu odświeża się lista w panelu bocznym.

## Ryzyka i otwarte pytania

- Spec ma dwie nazwy klucza: `settings.chatAutoDelete` (tabela) i `settings.chats.autoDelete` (lista kluczy). Rekomendacja: użyć drugiej i poprawić pierwszą.
- Czat, w którym trwa generowanie odpowiedzi, nie może zostać usunięty w trakcie. Rekomendacja: pomijać czat o statusie `generating`.
- Usuwanie jest nieodwracalne. Rekomendacja: potwierdzenie przy skracaniu progu, jak w specyfikacji.

## Gotowe, gdy

- Test jednostkowy: czaty starsze niż próg są usuwane, młodsze zostają, próg „Nigdy” nic nie usuwa.
- Test widgetu: wybór krótszego progu przy istniejących starych czatach pokazuje potwierdzenie z ich liczbą.
- Test na Mi 9T Pro: ustawienie „Po 24 godzinach”, czat z wiadomością sprzed ponad doby znika po ponownym uruchomieniu aplikacji.
- Profil i ustawienia nie są kasowane razem z czatami.
