# Moduł odpowiedzi o profil

**Priorytet:** brak osobnej pozycji (rozszerza Profil domu, P0 #8) · **Obszar:** Czat i AI · **Status:** częściowo · **Offline:** tak
**Opis w specyfikacji:** [Profil domu](../02-funkcje/04-profil-i-plan/profil-domu.md), [agent i moduły](../05-technologia/agent-i-moduly.md) · **Źródło pomysłu:** rozmowa z 2026-11-30, eval rozmów

## Po co

Pytania o własny dom („ile osób ze mną mieszka?”, „czy mam zwierzęta?”, „na którym piętrze mieszkam?”) mają dostać odpowiedź z profilu: szybko, bez cytowania poradnika i bez zgadywania.

## Stan dziś

Sprawdzone 2026-12-03, gałąź `auto/m8`:

- Profil trafia do promptu jako lista (`app/lib/czat/answer/answer_prompt.dart`, `app/lib/profil/profile_model.dart` `toPromptContext`).
- **Zrobione:** czyste pytanie o profil (`isProfileQuestion` w `app/lib/czat/answer/conversation.dart`) pomija wyszukiwanie. Model odpowiada z samego profilu, a prompt każe wymienić fakty w drugiej osobie, bez `[n]`, i przyznać, czego w profilu nie ma.
- Nie zrobione: osobny moduł w rejestrze, stała odpowiedź „Nie mam tego w profilu” z przyciskiem do profilu, pomiar pierwszego tokenu.
- Przed zmianą (2026-11-30): wyszukiwarka doklejała fragment poradnika, więc odpowiedź dostawała źródło i zbaczała („Masz pieszego psa”, „Nie wiadomo, na którym piętrze… Profil wskazuje parter”).
- Eval rozmów (`research/eval/hyb*.jsonl`): p02, p03, p04 odpadają w części przebiegów, głównie przez doklejone źródło.
- Narzędzie modelu `get_profile` zmierzone na telefonie: 0/10 wywołań (`research/handoff-next/tools/results.md`). Model sam po profil nie sięgnie.

## Zakres

- Detektor czystych pytań o profil w orkiestratorze (`answer_router.dart`), jak dom i plecak.
- Bez wyszukiwania. Model dostaje sam profil, bez fragmentów, i krótką instrukcję. Pierwszy token szacunkowo ok. 1 s zamiast 4–5 s.
- Brak danej w profilu: stała odpowiedź „Nie mam tego w profilu” i przycisk do profilu. Bez zgadywania.
- Pytania mieszane („mam psa, co spakować?”) idą dalej zwykłą ścieżką z poradnikami. Profil zostaje w prompcie.
- Wariant do decyzji: szablon bez modelu („W domu: 1 dorosły, 1 dziecko, pies. Parter, bez windy.”).

## Dane i zależności

- Tylko profil z telefonu. Bez nowych danych.
- Wzorzec modułu: `app/lib/czat/intent/` (dom, schron, plecak).

## Ryzyka i otwarte pytania

- **Sposób odpowiedzi** (decyzja właściciela): szablon (natychmiast, zawsze zgodny, sztywny) albo model z samym profilem (naturalny, ok. 1 s). Rekomendacja: model z samym profilem i sprawdzeniem faktów w evalu.
- Fałszywe trafienia detektora („mój sąsiad ma psa”, „czy pies może do schronu?”) zabrałyby poradnik. Testy negatywne są ważniejsze od pozytywnych.

## Gotowe, gdy

- Zestaw ~40 pytań: czyste o profil, mieszane, podobne niebędące o profil, pusty profil, brakujący fakt. Detektor: 0 fałszywych trafień na negatywnych.
- Eval rozmów ×3: p01–p04 przechodzą we wszystkich przebiegach, wynik ogólny nie spada poniżej 41/49.
- Mi 9T Pro: pierwszy token na pytaniu o profil zmierzony A/B. Reszta tur bez spowolnienia > 5%.
