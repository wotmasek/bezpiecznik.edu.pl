# Karty: oparzenie i wstrząs

**Priorytet:** P0 (#3, karty ratunkowe) · **Obszar:** Pierwsza pomoc · **Status:** częściowo · **Offline:** tak
**Opis w specyfikacji:** [karty ratunkowe](../02-funkcje/02-pierwsza-pomoc/karty-ratunkowe.md) · **Źródło pomysłu:** zakres MVP

## Po co

Oparzenie i wstrząs to zagrożenia, w których liczą się pierwsze minuty. Karta daje instrukcję natychmiast, bez modelu i sieci.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- Karty w `app/assets/cards/`: `rko.json`, `choking.json`, `bleeding.json`, `unconscious.json`, `aed.json`, `fire.json` (Pożar, od 2026-11-30). Utrata przytomności, AED i pożar są więc gotowe.
- Brak kart oparzenia i wstrząsu: nie ma ich w `app/assets/cards/` ani w `app/assets/phrases/cards_index.json` (grep po „oparz” i „wstrz” bez trafień).
- Wszystkie istniejące karty mają `verify: true`: teksty to parafrazy po polsku, nie podpisane przez ratownika (`app/assets/cards/README.md`).

## Zakres

- Karta „Oparzenie” (termiczne, chemiczne) i karta „Wstrząs” (rozpoznanie i postępowanie) w formacie [karty ratunkowej](../04-dane/kontrakty-tresci.md#karta-ratunkowa).
- Frazy wykrywające w `cards_index.json`, przygotowane przez człowieka.
- Teksty dosłownie z wytycznych pierwszej pomocy ERC 2025, bez parafrazy modelu. Każdy krok z jednym fragmentem źródła.
- Komunikat „Ta instrukcja nie zastępuje połączenia z 112.” i przycisk 112.
- Nie robimy: generowania treści przez AI.

## Dane i zależności

Zadanie człowieka: wybór dosłownych fragmentów z PDF ERC 2025 (`guide-erc-2025-kluczowe-pierwsza-pomoc.pdf` jest w `app/assets/generated/`) i lista fraz. Skrypt kart: `app/assets/cards/tools/build_cards.py`. Nowe fragmenty muszą mieć rekordy w `sources.json`.

## Ryzyka i otwarte pytania

- Treść medyczna musi sprawdzić ratownik medyczny albo instruktor PRC, zanim `verify` zniknie. Rekomendacja: do tego czasu karty z `verify: true`.
- Frazy mogą kolidować z kartami RKO i utraty przytomności (np. „nie reaguje” przy wstrząsie). Rekomendacja: ustalić priorytety w `cards_index.json` i dodać testy kolizji.
- Czy oparzenia chemiczne mają osobny wariant. Rekomendacja: wariant, zgodnie ze spec.

## Gotowe, gdy

- Test: loader wczytuje obie karty, każdy krok ma istniejące `source_id`.
- Test detekcji: zestaw fraz uruchamia właściwą kartę, a frazy RKO i utraty przytomności nadal mają pierwszeństwo.
- Eval: pytania o oparzenie i wstrząs dają kartę, a nie odpowiedź modelu.
- Test na Mi 9T Pro w trybie samolotowym: karta otwiera się z czatu, przycisk 112 działa.
- Podpis ratownika lub instruktora PRC w repozytorium, dopiero wtedy zdjęcie `verify`.
