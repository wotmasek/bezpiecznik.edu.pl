# Plan 72 h z reguł

**Priorytet:** P0 (#9) · **Obszar:** Profil i ustawienia · **Status:** częściowo · **Offline:** tak
**Opis w specyfikacji:** [plan 72 h](../02-funkcje/04-profil-i-plan/plan-72h.md), [reguły planu](../04-dane/kontrakty-tresci.md#reguły-planu-72-h) · **Źródło pomysłu:** ranking, zakres MVP

## Po co

Plan na pierwsze 72 godziny kryzysu, dopasowany do profilu domu: niemowlę, insulina, wysokie piętro, zwierzę. W MVP pytania o plan obsługuje zwykła ścieżka AI ze źródeł. Po MVP plan ma powstawać z reguł, bez swobodnego tekstu modelu.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- Jest profil domu: `app/lib/profil/` (`profile_model.dart`, `profile_store.dart`).
- Brak pliku `assets/plan_rules.json` w `app/assets/`.
- Brak routera intencji planu: w `app/lib/czat/intent/` są tylko `kit_*`, `map_answer.dart`, `shelter_intent.dart`.
- Szybka akcja „Ewakuacja” daje listę plecaka i mapę najbliższego schronu, a komentarz w `kit_intent.dart` mówi, że reguły planu są po MVP.
- Brak wydruku i eksportu PDF planu.

## Zakres

- `assets/plan_rules.json`: scenariusze (blackout, alarm, ewakuacja, powódź) i reguły łączące pole profilu ze źródłem. Treść punktu to dosłowny wyciąg ze źródła, przygotowuje człowiek.
- Router intencji: cechy wiadomości plus profil wybierają wariant, odpowiedź ma `origin: rules`, bez modelu.
- Układ odpowiedzi: pierwsza godzina, pierwsza doba, doby 2 i 3, lista braków czytana z profilu.
- Wydruk planu (PDF, druk).
- Nie robimy: planu generowanego swobodnie przez model.

## Dane i zależności

Reguły ze źródeł z [bazy wiedzy](../04-dane/zrodla-wiedzy.md). Lista braków zależy od stanu plecaka w profilu (`supplies.kit[]`), czyli od [plecak-lista.md](plecak-lista.md). Profil: pola zwierząt, transportu i zapasów są po MVP.

## Ryzyka i otwarte pytania

- Reguły dla chorób i leków to treść medyczna. Rekomendacja: każdy punkt ze źródłem, przegląd człowieka, brak reguły bez źródła.
- Wybór wariantu przy niejasnej wiadomości. Rekomendacja: zapytać użytkownika o scenariusz zamiast zgadywać.
- Wydruk: biblioteka do PDF i licencja. Nie sprawdzono, do wyboru przy implementacji.

## Gotowe, gdy

- Test jednostkowy: walidator `plan_rules.json` odrzuca regułę bez `source_id`.
- Testy routera: zestaw zdań (blackout, powódź, ewakuacja) wybiera właściwy wariant, zdania spoza planu go nie wybierają.
- Test jednostkowy: profil z niemowlęciem i blackoutem daje punkt o niemowlęciu, profil bez niemowlęcia go nie ma.
- Eval: pytania o plan 72 h w zestawie testowym dają odpowiedź z regułami i źródłami.
- Test na Mi 9T Pro w trybie samolotowym: plan dla profilu testowego i wydruk do PDF.
