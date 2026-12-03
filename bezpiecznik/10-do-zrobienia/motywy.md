# Motywy: Kryzysowy, Jasny, Systemowy

**Priorytet:** P1 (ranking #20, ustawienia: motyw) · **Obszar:** Profil i ustawienia · **Status:** nie zaczęte · **Offline:** tak
**Opis w specyfikacji:** [ekran 3: Ustawienia](../03-ekrany/ekran-3-ustawienia.md) · **Źródło pomysłu:** zakres MVP

## Po co

Przy niskiej baterii i na ekranach OLED czarne tło oszczędza energię. W słońcu część osób woli jasny motyw.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- Tylko motyw ciemny: `brightness: Brightness.dark` w `app/lib/wspolne/theme/bz_theme.dart`, tokeny w `bz_tokens.g.dart` (generowane przez `tools/gen_tokens.py`).
- Karta "Wygląd" ma tylko rozmiar tekstu. Wiersz "Motyw" jest ukryty zgodnie z MVP. Brak `settings.theme`.
- System projektowy ([08-design-system](../08-design-system/README.md), [tokeny](../08-design-system/tokens.json), [ruch](../08-design-system/motion.md)) opisuje tylko paletę ciemną. Palety jasnej nie znaleziono.

## Zakres

- Wiersz Motyw: Systemowy, Jasny, Ciemny, Kryzysowy, zapis `settings.theme`.
- Kryzysowy: czarne tło, wyższy kontrast, brak animacji (przełącznik ograniczenia ruchu nieaktywny), ciemny styl mapy.
- Jasny: osobna paleta i jasny styl mapy ([mapa offline](../05-technologia/mapa-offline.md)).
- Nie robimy: motywów użytkownika.

## Dane i zależności

Tokeny i generator, styl mapy w `assets`. Zależy od [ustawienia-rozszerzone.md](./ustawienia-rozszerzone.md).

## Ryzyka i otwarte pytania

- Jasna paleta musi spełnić kontrast. Rekomendacja: zmierzyć każdą parę tokenów narzędziem, nie na oko.
- Podwojenie stylów mapy (jasny, kryzysowy): koszt utrzymania i rozmiar. Rekomendacja: kryzysowy jako wariant ciemnego.
- Karty ratunkowe i panel 112 muszą wyglądać poprawnie w każdym motywie.

## Gotowe, gdy

- Test widżetów: każdy motyw buduje ekrany bez wyjątków, wybór przetrwa restart.
- Raport kontrastu wszystkich par tokenów w motywie Jasnym (wynik wpisany tutaj).
- Na Mi 9T Pro: przełączenie na żywo, mapa zmienia styl, w Kryzysowym brak animacji.
