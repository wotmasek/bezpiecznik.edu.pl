# Bezpiecznik: rules for agents working in this repo

- **Quality gate:** before any merge to `main` or any release, `tools/quality_gate.py` must be green (QUALITY.md). Every new feature and every fix runs the full gate. Never lower a threshold or delete or weaken a case to make the gate pass; change a case only when its expectation is wrong, and say so in the commit.
- Every reported bug becomes a case in `content/tests/system/cases.jsonl` before it is fixed.
- Product spec (Polish): `bezpiecznik/`. Backlog, one file per feature: `bezpiecznik/10-do-zrobienia/`.
