# Hybrid retrieval (handoff item 2), 2026-11-30

Device: Mi 9T Pro (Snapdragon 855, 6 GB, serial d1529237). Chat model Gemma 4 E2B `.litertlm`, CPU, 4096 context.
Embedder: EmbeddingGemma 2 Text 270M, `litert-community/embeddinggemma-2-text-270m-litert-lm` @ `9be6e8b9`, 164,626,432 B, sha256 `2d079ee2…86fb` (matches the plugin catalog), Apache-2.0. It runs through `flutter_edge_ai_litertlm` 1.21.0 on CPU.

## Cost on the phone (`app/integration_test/emb_bench_test.dart`, `emb/bench.log`)

Rounds A (chat only) and B (embedder loaded, question embedded before each turn), run in A B A B order. Temperature 0, same 4 turns.

| | A1 | B1 | A2 | B2 |
|---|---|---|---|---|
| TTFT "Jak przygotować się na brak prądu?" (3 snippets), ms | 5806 | 5146 | 5071 | 5233 |
| TTFT "A ile wody?" | 3971 | 4365 | 4307 | 4475 |
| TTFT "Dzięki" (no snippets) | 955 | 1097 | 999 | 1137 |
| TTFT "Co robić, gdy usłyszę syreny alarmowe?" | 4789 | 4406 | 4295 | 4457 |
| decode, chars/s (turn 1) | 36.1 | 35.9 | 35.5 | 35.2 |
| RSS, MB | 1781 | 2153 | 1566 | 1886 |

The B TTFT includes the question embedding. Other measurements:

- Question embedding: median 127 ms, p90 129 ms, max 158 ms (72 questions).
- First embedding after a load: ~200 ms.
- Embedder load: 1457 ms the first time (it writes the weight cache), 604 ms after that.
- Embedding all 99 chunks: 47 s.
- The embedder does not slow the chat model. Decode speed and prefill are unchanged.
- The only cost is the ~135 ms embedding. That is +14% on a "Dzięki" turn (about 1 s to the first token) and about +3% on a turn with sources.

**Answer to the 5% rule.** The composer embeds the text while the user types (debounce 350 ms), so the vector is usually ready when they press "Wyślij". Follow-ups such as "A ile wody?" reuse the two cached vectors (their mean). They are not embedded again.

## Quality (host, `app/test/eval/recall_eval_test.dart`)

The vectors were computed on the phone. Questions: `content/tests/questions.jsonl`, 45 answerable questions with hand-marked chunks, plus 27 questions that should get no source (`no_source` or `off_topic`).

| | BM25 (today) | vectors alone | RRF k=60 | interleave, vector first (shipped) |
|---|---|---|---|---|
| hit@3, answerable | 44/45 | 41/45 | 44/45 | **45/45** |
| leaks (a source for a no_source question) | 3 | n/a | 4 | 3 (the same 3 as BM25) |
| conversation eval `main`: every page fact in the top-3 snippets | 10/12 | 12/12 | 10/12 | **12/12** |

- RRF kept BM25's pages and dropped the vector hits that fixed m02 (sirens → shelter) and m11 (cardiac arrest → chest compressions).
- With 3 snippets, interleaving keeps the best vector hit and the best BM25 hit.

### Score floor

- Answerable questions: top cosine min 0.682, p10 0.726, median 0.805.
- no_source and off_topic questions: median 0.698, p90 0.760, max 0.778.

The two ranges overlap, so cosine alone cannot reject a question. The rules are:

- Vector hits are fused only above 0.72.
- A vector-only answer (BM25 found nothing) needs 0.79.
- A topic BM25 marks as `uncovered` (a health word that no chunk has, such as "ugryzienie węża") is never answered by vectors.

## Conversation eval (host llama-server, same weights as the phone, Q4_0 GGUF)

| run | cases | pass |
|---|---|---|
| base (plan/next) ×3 | 47 | 39, 40, 38 |
| + item 1 fixes ×3 | 49 | 41, 41, 40 |
| + hybrid ×3 | 49 | **45, 43, 41** |
| hybrid, 2 snippets ≤ 400 chars ×3 | 49 | 40, 42, 40 (m02, m05, m11 fail again) |
| hybrid, 3 snippets ≤ 400 chars ×3 | 49 | 43, 41, 41 (m05 and m12 fail in every run) |

Results by case:

- m02 and m11 fail in every base run. With hybrid they pass in every run.
- m06 and m07 still fail on "112", but only because the model does not write "112" in the text. The pinned "Zadzwoń 112" button is shown (the risk detector fires), and the eval does not count it.
- m01 is a model miss: the water fact is in snippet [1], but the model leaves it out.
- p02 and p03 are a pre-existing miss: the model cites a snippet when asked about the profile.

Snippet size stays at 3 × 600 characters. Shorter snippets would speed up the first token on sourced turns (about 1 s on the Mi 9T Pro, estimated from the prefill rate), but they lost cases in every run.

## Build path

1. On a phone with the embedder in the app's external files dir, run `flutter test integration_test/kb_vectors_test.dart --no-uninstall -d SERIAL`.
2. `adb pull …/files/kb_vectors.json content/vectors/chunks.json`.
3. `uv run --script tools/build_knowledge.py` writes `chunk_vectors` (float32) to `kb.sqlite`. Each vector is stored only while its embedded text still matches the chunk. Stale chunks are listed and fall back to BM25.

The app loads the embedder from the same directories as the chat model (packs, documents, external files). Without the embedder file, retrieval is BM25 alone.
