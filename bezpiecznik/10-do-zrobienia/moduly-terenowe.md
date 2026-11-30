# Moduły terenowe

**Priorytet:** P2 · **Obszar:** Czat i AI · **Status:** nie zaczęte · **Offline:** tak
**Opis w specyfikacji:** [kompas](../02-funkcje/03-mapa/kompas.md) (temat Orientacja) · **Źródło pomysłu:** ranking (#25)

## Po co

Rozszerza bazę wiedzy o przetrwanie w terenie. Działa na tych samych zasadach co reszta: tylko oficjalne źródła, cytat i strona, odmowa, gdy źródło milczy.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next. W `app/lib/czat` i `tools/` nie ma osobnego modułu terenowego. Treści źródeł w `content/sources` nie przeglądano pod kątem tych tematów.

## Zakres

| Temat | Zakres |
|---|---|
| Schronienie w terenie | Ochrona przed zimnem, wiatrem i deszczem |
| Rozpalanie ognia | Bezpieczne rozpalanie, ochrona przed pożarem |
| Woda | Pozyskiwanie i uzdatnianie wody |
| Orientacja | Praca z [kompasem](../02-funkcje/03-mapa/kompas.md) i GPS, sygnalizacja |

Rośliny i grzyby jadalne: odrzucone. Ryzyko zatruć jest zbyt wysokie. Jedyna treść na ten temat: „Nie jedz roślin ani grzybów, jeśli nie masz 100% pewności.”

## Dane i zależności

Potrzebne oficjalne źródło z odpowiednią licencją (np. materiały PSP, Akademii Pożarniczej lub wojska). Pipeline wiedzy: `tools/build_knowledge.py`.

## Ryzyka i otwarte pytania

- Warunek: moduł zostaje dodany dopiero wtedy, gdy istnieje dla niego oficjalne źródło z licencją. Rekomendacja: bez źródła nie zaczynać.

## Gotowe, gdy

- Źródło wybrane, licencja zapisana w [licencjach](../04-dane/licencje.md).
- Zestaw testowy zawiera pytania terenowe i odpowiedzi mają cytat ze stroną.
- Pytanie o rośliny lub grzyby daje tylko ostrzeżenie (test).
