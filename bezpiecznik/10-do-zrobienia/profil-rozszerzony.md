# Profil rozszerzony: zwierzęta, transport, zapasy

**Priorytet:** P0 (ranking #8, profil domu) · **Obszar:** Profil i ustawienia · **Status:** częściowo · **Offline:** tak
**Opis w specyfikacji:** [profil domu](../02-funkcje/04-profil-i-plan/profil-domu.md) · **Źródło pomysłu:** zakres MVP

## Po co

Plan 72 h i plecak mają dotyczyć twojego domu: czy masz auto, jak długo wystarczy woda, czy są zwierzęta z transporterem.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- `app/lib/profil/profile_model.dart`: zwierzęta jako zbiór rodzajów (pies, kot, inne) i pole `notes` (do 300 znaków).
- Transport, zapasy, liczba zwierząt, transporter (`hasCarrier`), zapas w dniach (`supplyDays`): grep po `app/lib` nie znalazł tych pól w modelu profilu.
- Edycja: `profile_form.dart`, zapis: `profile_store.dart` (`profile.sqlite`, tabela `profile(key, json)`).

## Zakres

- Pola z [ekranu profilu](../03-ekrany/ekran-4-profil.md): Transport (`car`, `bike`, `none`, "Brak" wyklucza resztę), Zapasy (m.in. woda w litrach 0-1000, data sprawdzenia), transporter przy zwierzętach, liczba zwierząt.
- Walidacja zakresów, zapis, wczytywanie starych profili bez nowych pól.
- Dołączenie nowych faktów do kontekstu modelu i do planu 72 h.
- Nie robimy: logiki planu ([ranking](../02-funkcje/ranking.md), plan 72 h osobno) ani modułu profilu poza polami ([modul-profilu.md](./modul-profilu.md)).

## Dane i zależności

Zależy od `profile_model.dart`, wspólnej migracji JSON i od planu 72 h. Brak danych zewnętrznych.

## Ryzyka i otwarte pytania

- Zgodność wsteczna JSON: stare profile muszą się wczytać. Rekomendacja: wszystkie nowe pola opcjonalne.
- Eksport niezaszyfrowanego pliku z danymi o zdrowiu: ostrzeżenie już w specyfikacji ([szyfrowanie-bazy.md](./szyfrowanie-bazy.md)).

## Gotowe, gdy

- Testy jednostkowe modelu: serializacja, zakresy (np. zapas 400 dni odrzucony), stary JSON.
- Test widżetu formularza: nowe sekcje, "Brak" odznacza pozostałe transporty.
- Na Mi 9T Pro: wypełnienie, restart, dane zostają. Wiadomość czatu uwzględnia nowe fakty.
