# Animacje GIF w kartach

**Priorytet:** brak w rankingu (Lottie: „Później”) · **Obszar:** Pierwsza pomoc · **Status:** częściowo · **Offline:** tak
**Opis w specyfikacji:** [szablon `animation`](../03-ekrany/szablony-czatu.md) · **Źródło pomysłu:** zakres MVP, ranking

## Po co

Ułożenie dłoni przy RKO albo opatrunku łatwiej pokazać niż opisać. Animacja pomaga osobie, która nie ma czasu czytać.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- Model jest: `AnimationPanel` (pola `animationId`, mapa wariantów) w `app/lib/czat/templates/panel_model.dart`.
- Renderer to tylko zaślepka: w `app/lib/czat/templates/template_registry.dart` `animation` jest na liście zaślepek (`placeholder_panel.dart`).
- Brak katalogu `assets/animations/` w `app/assets/` i brak jakichkolwiek plików GIF.
- Karty w `app/assets/cards/` nie używają szablonu `animation` (brak wpisu `"animation"` w żadnym z plików kart, sprawdzone grepem).

## Zakres

- Widget odtwarzający GIF w pętli z plików `assets/animations/{animation_id}.gif`, z pierwszą klatką `{animation_id}.png` jako stanem początkowym i przy ograniczonym ruchu.
- Wybór animacji według wariantu (dorosły, dziecko, niemowlę), jak w kontrakcie.
- Pozyskanie i weryfikacja grafik. To blokuje resztę.
- Nie robimy: Lottie (ranking mówi „później”, to samo pole, renderer wybiera po rozszerzeniu).

## Dane i zależności

Grafiki muszą pochodzić z zweryfikowanego źródła z licencją pozwalającą na użycie. Zakres MVP podaje powód odroczenia: brak zweryfikowanych grafik. Wpisać do [licencji](../04-dane/licencje.md). Zależy od kart ratunkowych, bo animacje występują tylko w kartach sprawdzonych przez człowieka.

## Ryzyka i otwarte pytania

- Rozmiar GIF-ów w APK. Rekomendacja: zmierzyć przed dodaniem, ustalić budżet na animację.
- Animacja sprzeczna z tekstem karty to ryzyko medyczne. Rekomendacja: przegląd każdej animacji przez ratownika albo instruktora PRC.
- Dostępność: animacja nie może być jedyną treścią kroku. Rekomendacja: zawsze podpis tekstowy.

## Gotowe, gdy

- Test widgetu: panel z `animation_id` pokazuje GIF, panel z wariantami zmienia animację po zmianie wariantu.
- Brak pliku GIF nie psuje karty (pokazany podpis).
- Zmierzony rozmiar APK po dodaniu animacji i test płynności na Mi 9T Pro.
- Każda animacja ma wpis o źródle i licencji.
