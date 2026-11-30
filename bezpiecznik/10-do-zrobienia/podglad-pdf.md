# Podgląd źródła: PDF z podświetleniem

**Priorytet:** P1 (#15) · **Obszar:** Czat i AI · **Status:** częściowo · **Offline:** tak
**Opis w specyfikacji:** [szablon `quote` i okno PDF](../03-ekrany/szablony-czatu.md), [kontrakt bazy wiedzy](../04-dane/kontrakty-tresci.md) · **Źródło pomysłu:** ranking, zakres MVP

## Po co

Użytkownik może sprawdzić cytat w oryginale bez wychodzenia z rozmowy. Podświetlony fragment na stronie dokumentu buduje zaufanie do odpowiedzi.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- `SourceRecord` ma pole `rects` i je parsuje: `app/lib/czat/templates/panel_model.dart`.
- `QuotePanelView` pokazuje tekst fragmentu i podpis „dokument · s. N”: `app/lib/czat/templates/quote_panel.dart`. Napis „Powiększ” jest, podgląd PDF to komentarz „post-MVP”.
- Tapnięcie źródła otwiera tylko arkusz z tekstem: `app/lib/czat/templates/source_sheet.dart` (komentarz: bez przeglądarki PDF).
- Renderowanie stron PDF do obrazów istnieje w czytniku poradników: `ChannelPdfPages` w `app/lib/poradniki/guide.dart`, użycie w `guide_reader_screen.dart`.
- Kolumna `rects` jest w `app/assets/generated/kb.sqlite`, ale we wszystkich 99 fragmentach pusta (liczone 2026-11-30).

## Zakres

- Potok danych: skrypt budujący bazę wypełnia `rects` ([x, y, w, h], ułamki 0–1 strony) dla każdego fragmentu.
- Okno w `quote`: wycinek strony `pdf_page` wokół sumy prostokątów, do 200 dp wysokości, podświetlenie tokenem `highlight`.
- Pełnoekranowy `PdfViewer` otwierany z chipu źródła i z „Powiększ”, podświetlenie tylko na stronie docelowej.
- Stany: puste `rects` daje górę strony bez podświetlenia, brak PDF daje sam tekst z dopiskiem.
- Nie robimy: wyszukiwania w PDF, zaznaczania tekstu.

## Dane i zależności

Pliki PDF poradników są w `app/assets/generated/`. Można użyć istniejącego renderowania stron z czytnika poradników. Zależy od potoku bazy wiedzy ([zrodla-wiedzy.md](../04-dane/zrodla-wiedzy.md)).

## Ryzyka i otwarte pytania

- Dokładność `rects` dla dwukolumnowych lub graficznych stron. Rekomendacja: wynik skryptu przejrzeć na próbce stron, przy błędzie wracać do trybu bez podświetlenia.
- Strona obraz czy plik PDF: spec zostawia wybór builderowi. Rekomendacja: reuse `ChannelPdfPages`, o ile obsługuje iOS (nie sprawdzono, komentarz w kodzie mówi o Androidzie).
- Przewijanie palcem po oknie ma przewijać czat (kryterium specyfikacji).

## Gotowe, gdy

- Test jednostkowy skryptu: `rects` dla wybranych fragmentów trafiają w tekst na stronie (kontrola na próbce).
- Test widgetu: `quote` z `rects` pokazuje okno, z pustymi `rects` i bez PDF pokazuje stany awaryjne.
- Test na Mi 9T Pro w trybie samolotowym: podgląd otwiera się, czas otwarcia jest zmierzony i zapisany w pliku.
