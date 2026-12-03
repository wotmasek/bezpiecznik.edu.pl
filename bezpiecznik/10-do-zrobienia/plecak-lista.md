# Plecak ewakuacyjny: lista do odhaczania

**Priorytet:** P1 (#16) · **Obszar:** Profil i ustawienia · **Status:** częściowo · **Offline:** tak
**Opis w specyfikacji:** [plecak ewakuacyjny](../02-funkcje/04-profil-i-plan/plecak-ewakuacyjny.md) · **Źródło pomysłu:** ranking, zakres MVP

## Po co

Użytkownik pakuje plecak etapami. Lista z haczykami pokazuje, co już jest, a co zostało. Stan ma przetrwać zamknięcie czatu.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- Intencja „plecak” działa bez modelu: `app/lib/czat/intent/kit_intent.dart` wykrywa pytanie, `kit_answer.dart` zwraca panel `todo` „Do plecaka” z pozycjami z `app/assets/phrases/kit_psp.json` (lista PSP, źródło przy pozycjach).
- Panel `todo` pokazuje licznik „N z M” i haczyki: `app/lib/czat/templates/todo_panel.dart`.
- Stan haczyków to `scope.done` (zbiór indeksów w `template_registry.dart`), czyli stan widoku. W `app/lib/profil/profile_model.dart` nie ma `supplies.kit[]`. Czy `done` przeżywa restart aplikacji: nie sprawdzono.
- Brak pozycji z profilu (leki, niemowlę, zwierzę) i brak daty ostatniego sprawdzenia. Komentarz w `kit_answer.dart` potwierdza, że pozycji z profilu nie dodaje.

## Zakres

- Pole `supplies.kit[]` w profilu: `{ id, checked, checkedAt }`.
- Panel listy czyta i zapisuje stan w profilu, nie w wiadomości. Kilka wiadomości z plecakiem pokazuje ten sam stan, usunięcie czatu go nie kasuje.
- Pozycje z profilu dołączane do listy podstawowej (leki, niemowlę, zwierzę), każda ze źródłem.
- Data ostatniego sprawdzenia.
- Nie robimy w tym kroku: przypomnień o terminach ważności (spec: później).

## Dane i zależności

Lista PSP (`kit_psp.json`) jest. Pozycje z profilu wymagają reguł ze źródeł, powiązanych z [planem 72 h](plan-72h.md), który czyta braki z `supplies.kit[]`. Zależy od rozszerzenia profilu o zapasy (po MVP).

## Ryzyka i otwarte pytania

- Pozycje dodane z profilu nie mają źródła w liście PSP. Rekomendacja: dodawać tylko te, do których jest oficjalne źródło, resztę pominąć.
- Spec nazywa szablon `bullets` z `checkable`, kod używa `todo`. Rekomendacja: zostać przy `todo` i poprawić spec.
- Zmiana listy PSP w nowej wersji paczki a zapisane `id`. Rekomendacja: trwałe `id` pozycji, nieznane `id` ignorować.

## Gotowe, gdy

- Test jednostkowy: zapis i odczyt `supplies.kit[]`, nieznane `id` nie psuje listy.
- Test widgetu: dwie wiadomości z plecakiem pokazują ten sam stan, usunięcie czatu zostawia stan w profilu.
- Test na Mi 9T Pro: odhaczone pozycje zostają po restarcie aplikacji.
- Pozycje z profilu pojawiają się tylko dla pasującego profilu.
