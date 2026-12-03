# Sygnały alarmowe (syreny)

**Priorytet:** P2 (#21) · **Obszar:** Alarm · **Status:** częściowo · **Offline:** tak
**Opis w specyfikacji:** [sygnały alarmowe](../02-funkcje/05-alarm/sygnaly-alarmowe.md) · **Źródło pomysłu:** ranking, zakres MVP

## Po co

Przy alarmie pierwsze pytanie brzmi: „Co oznacza ten sygnał?”. Użytkownik chce porównać to, co słyszy, z wzorcem i dowiedzieć się, co robić.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- Szybka akcja „Alarm / schron” jest w `app/lib/czat/ui/quick_actions.dart`. Zapytanie `kAlarmQuery` („sygnały alarmowe syreny alarm schron”) idzie do wyszukiwania w bazie wiedzy: `app/lib/czat/answer/pipeline_answer_service.dart`.
- Odpowiedź to fragmenty ze źródeł z bazy wiedzy. Czy baza zawiera opisy sygnałów z Poradnika bezpieczeństwa: nie sprawdzono.
- Brak nagrań sygnałów: w `app/assets/audio/` są tylko `cpr_breath.wav`, `cpr_click.wav`, `sos.wav`.
- Brak listy sygnałów z odtwarzaniem.

## Zakres

- Lista sygnałów alarmowych i komunikatów ostrzegawczych z Poradnika bezpieczeństwa. Przy każdym: co oznacza, co zrobić teraz, źródło i strona.
- Odtwarzanie każdego sygnału do porównania ze słyszanym.
- Przycisk „Co oznacza ten sygnał?” na pustym nowym czacie.
- Przy alarmie powietrznym przejście do [najbliższego schronu](../02-funkcje/03-mapa/punkty-schronienia.md).
- Nie robimy: nagrań własnych lub syntezowanych udających oficjalne.

## Dane i zależności

Opisy i nagrania wyłącznie z oficjalnych źródeł. Licencja nagrań jest „Do potwierdzenia” w [licencjach](../04-dane/licencje.md) (trzeba sprawdzić pochodzenie i warunki).

## Ryzyka i otwarte pytania

- Brak nagrań na prawach do ponownego użycia. Rekomendacja: wniosek do wydawcy nagrań, do czasu zgody sam opis tekstowy ze źródła.
- Użytkownik rozpozna sygnał błędnie i zareaguje źle. Rekomendacja: przy każdym odtworzeniu dopisek, że to nagranie wzorcowe, a nie alarm.
- Odtwarzanie na pełnej głośności może wystraszyć. Rekomendacja: ostrzeżenie i pierwsze odtwarzanie na ustawionej głośności urządzenia.

## Gotowe, gdy

- Test jednostkowy: każdy sygnał ma opis, źródło i stronę.
- Test widgetu: przycisk odtwarza nagranie, brak pliku pokazuje sam opis.
- Wpis w licencjach o pochodzeniu i warunkach każdego nagrania.
- Test na Mi 9T Pro w trybie samolotowym: lista i odtwarzanie działają.
