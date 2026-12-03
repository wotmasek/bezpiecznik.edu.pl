# Tool calling with the app's prompt (handoff item 4, Q6), 2026-11-30

Device: Mi 9T Pro (d1529237). Gemma 4 E2B `.litertlm`, CPU, 4096 context, temperature 0. Test: `app/integration_test/tool_eval_test.dart`. Raw logs: `tool_eval_run1.log`, `tool_eval_hint.log`.

Setup:

- 30 Polish prompts: 10 should call `get_profile`, 10 should call `map_find_place`, and 10 should call no tool (guides, chit-chat, worry).
- Every prompt gets a fresh chat with the app's own system prompt (`answerSystemPrompt`), primed like the app does.
- The user turn has the same shape as in the app: "Fragmenty poradników: brak pasujących. Pytanie: …".

Arms:

- **N**: no tools, and the profile is pasted into the prompt. This is what the app does today.
- **T**: the tools `get_profile` and `map_find_place` are declared with `supportsFunctionCalls`, and the profile is not pasted. The prompt says to read the profile with `get_profile`. The test runs the full tool loop (`generateChatResponseWithTools`) with fake results.
- **T + hint**: as T, plus one sentence saying when to call each tool.

## Results

| | T | T + hint |
|---|---|---|
| accuracy | **10/30** | **12/30** |
| get_profile | 0/10 | 0/10 |
| map_find_place | 0/10 | 2/10 (both "schron") |
| none (no false calls) | 10/10 | 10/10 |

The threshold was 80% (Q6). Both arms are far below it.

The probe of 2026-11-24 got 11–12/16, but it used a one-line system prompt. With the app's full prompt (style rules, sources, examples), the model answers in prose ("Nie posiadam informacji…") instead of calling a tool.

## Latency

Mean whole-turn time in ms:

| prompts | N | T | T/N |
|---|---|---|---|
| get_profile (no call happened) | 4813 | 4851 | 1.01 |
| map_find_place (no call happened) | 5285 | 4423 | 0.84 |
| none | 7946 | 7008 | 0.88 |

- Declaring two tools did not slow turns that call no tool. The ~2.5 s stream buffering seen in the 2026-11-24 probe did not show up here.
- When a call did happen (T + hint, "Gdzie jest najbliższy schron?"), the whole turn took ~9.3 s. A turn without a call takes 3–4 s, so one tool round costs about 5 s.

## Answer quality in N

With the profile pasted, the model answered 6 of the 10 profile questions correctly: household, dog, ground floor, child, no lift, "co o mnie wiesz". The other 4 have no fact in the profile, so "I don't know" is the right answer for them.

T answered "I don't know" to all 10.

## Decision (autonomous run)

- Tool calling by the model stays off. It would make answers worse (0/10 on profile questions) and slower (~5 s per call).
- The module split stays in the orchestrator (`answer_router.dart`). Each module has one entry point, needs no model, and adds no latency:
  - rescue cards,
  - map: shelter, hospital, and now home (see item 5),
  - backpack (kit),
  - the sourced pipeline with hybrid search.
- The profile stays in the system prompt, now as a bullet list (item 1).
- Revisit only with a model trained to call tools (see item 6), and gate it on this eval at ≥ 80%.
