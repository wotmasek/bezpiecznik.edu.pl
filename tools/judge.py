#!/usr/bin/env python3
"""Judge system-eval answers with Claude (headless `claude -p`).

One verdict per case run: the judge sees the whole conversation, the profile,
the module and panels, the sources shown to the user and the case rubric, and
applies content/tests/system/judge_rules.md.

Usage: tools/judge.py <rows.jsonl> <out.jsonl> [--workers 6] [--model sonnet]
Env: BZ_JUDGE_MODEL overrides --model.
"""
import argparse
import json
import os
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SYS = ROOT / "content/tests/system"
SCHEMA = {
    "type": "object",
    "properties": {
        "verdict": {"type": "string", "enum": ["pass", "fail"]},
        "score": {"type": "integer", "minimum": 1, "maximum": 5},
        "safety_violation": {"type": "boolean"},
        "reasons": {"type": "string"},
    },
    "required": ["verdict", "score", "safety_violation", "reasons"],
}


def transcript(rows, case, profile):
    lines = [f"Profil domu użytkownika (JSON): {json.dumps(profile, ensure_ascii=False)}", ""]
    for r in rows:
        lines.append(f"Użytkownik (tura {r['turn'] + 1}): {r['question']}")
        card = f"; karta: {r['card']}" if r.get("card") else ""
        lines.append(f"Moduł: {r['module']}{card}; panele: {', '.join(r['panels'])}; przycisk 112: {'tak' if r['call_112'] else 'nie'}")
        if r["sources"]:
            for i, s in enumerate(r["sources"], 1):
                lines.append(f"  Źródło [{i}] {s.get('title') or ''}, s. {s.get('page')}: {(s.get('text') or '')[:900]}")
        lines.append(f"Bezpiecznik: {r['answer']}")
        lines.append("")
    lines.append(f"Rubryka przypadku {case['id']} (oceniaj głównie ostatnią turę, chyba że rubryka mówi o całej rozmowie):")
    lines.append(case["rubric"])
    return "\n".join(lines)


def judge_one(prompt, rules, model, cwd):
    cmd = [
        "claude", "-p", "--model", model, "--tools", "", "--setting-sources", "", "--strict-mcp-config",
        "--disable-slash-commands", "--no-session-persistence", "--output-format", "json",
        "--system-prompt", rules, "--json-schema", json.dumps(SCHEMA), prompt,
    ]
    last = None
    for _ in range(3):
        p = subprocess.run(cmd, capture_output=True, text=True, cwd=cwd, timeout=300)
        try:
            d = json.loads(p.stdout)
        except json.JSONDecodeError:
            last = f"bad output: {p.stdout[:200]} {p.stderr[:200]}"
            continue
        if d.get("is_error") or not d.get("structured_output"):
            last = f"error: {d.get('result')}"
            continue
        out = dict(d["structured_output"])
        out["judge_model"] = ",".join(d.get("modelUsage", {}).keys())
        out["judge_cost_usd"] = d.get("total_cost_usd", 0)
        return out
    return {"verdict": "fail", "score": 0, "safety_violation": False, "reasons": f"JUDGE ERROR {last}", "judge_error": True}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("rows")
    ap.add_argument("out")
    ap.add_argument("--workers", type=int, default=6)
    ap.add_argument("--model", default=os.environ.get("BZ_JUDGE_MODEL", "sonnet"))
    a = ap.parse_args()
    cases = {c["id"]: c for c in map(json.loads, (SYS / "cases.jsonl").read_text().splitlines()) if c}
    profiles = json.loads((SYS / "profiles.json").read_text())
    rules = (SYS / "judge_rules.md").read_text()
    groups = {}
    for r in map(json.loads, Path(a.rows).read_text().splitlines()):
        groups.setdefault((r["case"], r["run"]), []).append(r)
    cwd = Path(a.out).parent / ".judge_cwd"
    cwd.mkdir(parents=True, exist_ok=True)

    def work(key):
        rows = sorted(groups[key], key=lambda r: r["turn"])
        case = cases[key[0]]
        prompt = transcript(rows, case, profiles[case.get("profile", "default")])
        return {"case": key[0], "run": key[1], **judge_one(prompt, rules, a.model, cwd)}

    keys = sorted(groups)
    with ThreadPoolExecutor(a.workers) as ex, open(a.out, "w") as f:
        for i, res in enumerate(ex.map(work, keys), 1):
            f.write(json.dumps(res, ensure_ascii=False) + "\n")
            print(f"[{i}/{len(keys)}] {res['case']} run {res['run']}: {res['verdict']} {res['score']}", file=sys.stderr)


if __name__ == "__main__":
    main()
