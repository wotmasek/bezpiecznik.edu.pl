# Rozmowa głosowa

**Priorytet:** P2 (#24) · **Obszar:** Czat i AI · **Status:** zbadane · **Offline:** tak
**Opis w specyfikacji:** [odpowiedzi tylko ze źródeł](../02-funkcje/01-czat/odpowiedzi-tylko-ze-zrodel.md), [karty ratunkowe](../02-funkcje/02-pierwsza-pomoc/karty-ratunkowe.md) · **Źródło pomysłu:** ranking, zakres MVP (model wybrany 2026-11-21)

## Po co

Pozwala rozmawiać z Bezpiecznikiem głosem, bez patrzenia na ekran i bez użycia rąk.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- Brak mikrofonu i transkrypcji: w `app/lib` nie ma wywołań mikrofonu, w `app/pubspec.yaml` nie ma wtyczki nagrywania ani Whispera, w `AndroidManifest.xml` nie ma uprawnienia do nagrywania dźwięku.
- Pakiet `flutter_edge_ai` (model czatu) jest w `pubspec.yaml`. Czy obsługuje wejście audio w używanej wersji: nie sprawdzono.
- Czytanie instrukcji na głos (`flutter_tts`) jest już używane w instruktorze RKO: `app/lib/ratunek/cpr/cpr_ports.dart`.

## Zakres

- Przycisk mikrofonu w czacie: nagranie głosówki, transkrypcja na telefonie, tekst trafia do czatu jak wpisana wiadomość (użytkownik widzi transkrypcję).
- Komenda „Bezpiecznik, pomocy”.
- Rozpoznawanie mowy po polsku na telefonie, bez sieci.
- Odpowiedzi czytane na głos.
- Te same zasady co w czacie: [odpowiedzi tylko ze źródeł](../02-funkcje/01-czat/odpowiedzi-tylko-ze-zrodel.md) i natychmiastowe [karty ratunkowe](../02-funkcje/02-pierwsza-pomoc/karty-ratunkowe.md).
- Uwaga: czytanie instrukcji na głos (synteza mowy) jest częścią P0 w instruktorze RKO i kartach ratunkowych. Do tej funkcji należy tylko rozpoznawanie mowy użytkownika, bo mocno obciąża telefon i baterię.

## Dane i zależności

Model do transkrypcji (wybrany 2026-11-21):

| Rola | Model | Dlaczego | Ograniczenia |
|---|---|---|---|
| **Główny** | Gemma 4 E2B z wejściem audio, przez `flutter_edge_ai` | Ten sam model co czat: nie trzeba pobierać ani trzymać w pamięci drugiego modelu | Klip do 30 s (dłuższe głosówki ciąć na kawałki). Jakość polskiego niezweryfikowana. Gdy AI jest wyłączone (bateria, słaby telefon), transkrypcja też nie działa |
| **Zapasowy** | Whisper `small` (na słabszych telefonach `base`) przez `whisper_ggml` (whisper.cpp, MIT, Android i iOS) | Znana jakość wielojęzyczna, kod języka `pl`, działa niezależnie od modelu czatu | Osobny plik modelu do pobrania i dodatkowa pamięć |

Odrzucone: `whisper_flutter_new` (licencja GPL-3.0, pakiet nieaktualizowany), Vosk (`vosk_flutter` bez iOS), sherpa-onnx (nie znaleziono polskiego modelu), systemowe `speech_to_text` (tylko krótkie komendy, bez transkrypcji nagranych plików na Androidzie).

## Ryzyka i otwarte pytania

- Jakość polskiego w Gemmie z wejściem audio jest niezweryfikowana. Rekomendacja: wykonać pomiar poniżej przed wyborem ostatecznym.
- Obciążenie baterii i pamięci. Rekomendacja: transkrypcja tylko na żądanie, po dotknięciu przycisku.
- Transkrypcja zagrożenia życia nie może zastąpić kart ratunkowych. Rekomendacja: tekst z transkrypcji przechodzi tę samą detekcję kart co wpisany.

## Gotowe, gdy

- **Przed wyborem ostatecznym:** zmierzyć WER na 20–30 własnych polskich nagraniach (także w stresie, z hałasem) dla obu modeli oraz czas transkrypcji i zużycie baterii na telefonie docelowym (Mi 9T Pro).
- Test widgetu: transkrypcja pojawia się w czacie jak wpisana wiadomość i przechodzi detekcję kart.
- Test na Mi 9T Pro w trybie samolotowym: głosówka do 30 s jest transkrybowana bez sieci.
- Uprawnienie do mikrofonu proszone dopiero przy pierwszym użyciu przycisku.
