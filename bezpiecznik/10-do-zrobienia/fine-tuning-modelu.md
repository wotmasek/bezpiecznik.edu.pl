# Fine-tuning modelu czatu

**Priorytet:** brak w rankingu (technologia) · **Obszar:** Dane i technologia · **Status:** częściowo (zablokowane przez miejsce na dysku) · **Offline:** tak (model w telefonie)
**Opis w specyfikacji:** [Lokalne AI](../05-technologia/lokalne-ai.md) · **Źródło pomysłu:** handoff `docs/10-next/next-steps.md` punkt 6, rozmowa z 2026-11-30

## Po co

Model Gemma 4 E2B w części przypadków pomija fakt z fragmentu (m01), nie pisze „112” (m06, m07) i nie umie wołać narzędzi przy pełnym prompcie (10/30). Douczenie (LoRA) na naszym stylu i zestawach ma poprawić te przypadki bez zmiany rozmiaru modelu.

## Stan dziś

Sprawdzone 2026-11-30:

- Środowisko: `~/development/ft` (.venv z litert-torch, torch, tensorflow-cpu). Wagi HF: `~/development/models/gemma-4-E2B-it-hf` (10 GB).
- Eksport `export_hf` działa, ale wymaga `--externalize_embedder=True`. Pliki tymczasowe przekroczyły 17 GB przy 22 GB wolnego. Eksport przerwany, zanim zapełnił dysk.
- LoRA i ewaluacja: nie zaczęte.

## Zakres

1. Eksport bazowy bez douczenia i porównanie z obecnym `.litertlm` (jakość i szybkość na telefonie).
2. LoRA r8 na zestawie: styl odpowiedzi, cytowanie, „112” przy zagrożeniu, opcjonalnie wywołania narzędzi.
3. Merge, eksport, eval rozmów ×3 i A/B na Mi 9T Pro.

Zalecane flagi eksportu: `--quantization_recipe=dynamic_wi8_emb4_afp32 --cache_length=4096 --prefill_lengths=128,1024 --externalize_embedder=True --bundle_litert_lm=True`.

## Dane i zależności

- Ok. 30 GB wolnego miejsca na komputerze (dziś 24 GB).
- GPU RTX 5080 16 GB na komputerze.
- Zestaw treningowy do przygotowania. Nie może zawierać pytań z zestawów eval.

## Ryzyka i otwarte pytania

- **Miejsce na dysku:** właściciel decyduje, co usunąć.
- Licencja Gemma na wagi pochodne: sprawdzić przed dystrybucją.
- Douczenie może zepsuć odmowy i bezpieczeństwo. Eval odmów i zagrożenia życia musi przejść w 100%.
- Szybkość: model po eksporcie nie może być wolniejszy o więcej niż 5% (A/B na telefonie).

## Gotowe, gdy

- Eval rozmów ×3 lepszy od bazy (41–45/49), m01, m06, m07 przechodzą, odmowy bez zmian.
- Eval narzędzi (`app/integration_test/tool_eval_test.dart`) ≥ 80%, jeśli douczamy wywołania.
- A/B na Mi 9T Pro: pierwszy token i dekodowanie w granicy 5%.
