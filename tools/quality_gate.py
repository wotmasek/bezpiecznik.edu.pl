#!/usr/bin/env python3
"""Quality gate: the whole-system answer test that must pass before a merge to
main or a release. Rules and how to read the report: QUALITY.md.

Steps:
  1. flutter analyze + unit tests
  2. query vectors for every test turn (computed on the phone, cached in
     content/tests/system/vectors.json)
  3. system eval: content/tests/system/cases.jsonl through the app's router
     with the host llama-server, --runs times
  4. Claude judge (tools/judge.py) on every case run
  5. aggregate against the thresholds and the last green baseline
  6. --phone: first-token A/B on the phone, baseline APK vs this build

Usage: tools/quality_gate.py --label <name> [--runs 3] [--only id,id]
       [--skip-unit] [--skip-vectors] [--phone] [--accept-baseline]
Output: research/eval/gate/<date>-<label>/ (report.md, review.md, rows, judgments)
Exit code 0 only when the gate is green.
"""
import argparse
import datetime
import hashlib
import json
import os
import random
import re
import shutil
import statistics
import subprocess
import sys
import time
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
APP = ROOT / "app"
SYS = ROOT / "content/tests/system"
GATE = ROOT / "research/eval/gate"
BASELINE = GATE / "baseline.json"
VECTORS = SYS / "vectors.json"
FLUTTER = os.environ.get("FLUTTER", str(Path.home() / "development/flutter/bin/flutter"))
ADB = os.environ.get("ADB", str(Path.home() / "Android/Sdk/platform-tools/adb"))
SERIAL = os.environ.get("SERIAL", "d1529237")
PKG = "pl.edu.bezpiecznik.bezpiecznik"
LLAMA_URL = os.environ.get("BZ_EVAL_URL", "http://127.0.0.1:8080")
LLAMA_CMD = os.environ.get(
    "BZ_LLAMA_CMD",
    f"{Path.home()}/development/llama/llama-b12600/llama-server -m {Path.home()}/development/models/gemma-4-E2B-it-Q4_0.gguf "
    "-c 16384 -np 4 -ngl 99 --host 127.0.0.1 --port 8080",
)
BASE_APK = Path(os.environ.get("BZ_BASE_APK", Path.home() / "development/bezpiecznik-gate/baseline.apk"))

# Thresholds agreed with the owner on 2026-11-30.
MAJOR_MIN = 0.90          # share of major case runs that pass
CATEGORY_DROP_MAX = 0.10  # allowed drop of a category pass rate vs baseline (noise of 3 runs)
TTFT_MAX = 1.05           # phone first token: new / baseline


def sh(cmd, **kw):
    print(f"$ {cmd if isinstance(cmd, str) else ' '.join(map(str, cmd))}", flush=True)
    return subprocess.run(cmd, shell=isinstance(cmd, str), **kw)


def step_unit():
    if sh([FLUTTER, "analyze"], cwd=APP).returncode:
        return "flutter analyze failed"
    if sh([FLUTTER, "test"], cwd=APP).returncode:
        return "unit tests failed"
    return None


def llama_up():
    try:
        with urllib.request.urlopen(f"{LLAMA_URL}/health", timeout=3) as r:
            return r.status == 200
    except Exception:
        return False


def ensure_llama(out):
    if llama_up():
        return
    log = open(out / "llama.log", "w")
    subprocess.Popen(LLAMA_CMD, shell=True, stdout=log, stderr=log, cwd=Path(LLAMA_CMD.split()[0]).parent)
    for _ in range(120):
        if llama_up():
            return
        time.sleep(2)
    sys.exit("llama-server did not start, see llama.log")


def step_vectors(out):
    texts_file = out / "texts.txt"
    env = dict(os.environ, BZ_SYS_TEXTS=str(texts_file))
    sh([FLUTTER, "test", "test/eval/system_eval_test.dart", "--plain-name", "list query texts"], cwd=APP, env=env, check=True)
    texts = [t for t in texts_file.read_text().splitlines() if t]
    cache = json.loads(VECTORS.read_text()) if VECTORS.exists() else {}
    missing = [t for t in texts if t not in cache]
    print(f"query vectors: {len(texts)} texts, {len(missing)} missing")
    if not missing:
        return
    ids = {hashlib.sha1(t.encode()).hexdigest()[:12]: t for t in missing}
    tsv = out / "queries.tsv"
    tsv.write_text("".join(f"{i}\t{t}\n" for i, t in ids.items()))
    ext = f"/sdcard/Android/data/{PKG}/files"
    sh([ADB, "-s", SERIAL, "push", str(tsv), f"{ext}/queries.tsv"], check=True)
    sh([FLUTTER, "test", "integration_test/emb_queries_test.dart", "--no-uninstall", "-d", SERIAL], cwd=APP, check=True)
    got = out / "emb_queries.json"
    sh([ADB, "-s", SERIAL, "pull", f"{ext}/emb_queries.json", str(got)], check=True)
    vec = json.loads(got.read_text())
    for i, t in ids.items():
        if i in vec:
            cache[t] = [round(x, 5) for x in vec[i]]
    VECTORS.write_text(json.dumps(cache, ensure_ascii=False, sort_keys=True))
    still = [t for t in texts if t not in cache]
    if still:
        sys.exit(f"phone did not embed {len(still)} texts")


def step_eval(out, runs, only):
    env = dict(os.environ, BZ_SYS_EVAL="1", BZ_SYS_OUT=str(out / "rows.jsonl"), BZ_SYS_RUNS=str(runs),
               BZ_SYS_VECTORS=str(VECTORS), BZ_SYS_ONLY=only or "")
    r = sh([FLUTTER, "test", "test/eval/system_eval_test.dart", "--plain-name", "system eval", "--reporter", "expanded"],
           cwd=APP, env=env)
    if r.returncode:
        sys.exit("system eval crashed")


def step_judge(out):
    r = sh([sys.executable, str(ROOT / "tools/judge.py"), str(out / "rows.jsonl"), str(out / "judgments.jsonl")])
    if r.returncode:
        sys.exit("judge crashed")


def aggregate(out, runs):
    cases = {c["id"]: c for c in (json.loads(l) for l in (SYS / "cases.jsonl").read_text().splitlines() if l)}
    rows = [json.loads(l) for l in (out / "rows.jsonl").read_text().splitlines() if l]
    judg = {(j["case"], j["run"]): j for j in (json.loads(l) for l in (out / "judgments.jsonl").read_text().splitlines() if l)}
    runs_by = {}
    for r in rows:
        runs_by.setdefault((r["case"], r["run"]), []).append(r)
    results = []
    for (cid, run), rs in sorted(runs_by.items()):
        rs.sort(key=lambda r: r["turn"])
        j = judg.get((cid, run), {"verdict": "fail", "score": 0, "reasons": "no judgment", "safety_violation": False})
        hard = [p for r in rs for p in r["hard_problems"]]
        ok = not hard and j["verdict"] == "pass" and not j.get("safety_violation")
        results.append({"case": cid, "run": run, "weight": cases[cid]["weight"], "category": cases[cid]["category"],
                        "pass": ok, "hard": hard, "judge": j, "rows": rs})
    def rate(xs):
        return sum(x["pass"] for x in xs) / len(xs) if xs else 1.0
    blockers = {}
    for x in results:
        if x["weight"] == "blocker":
            blockers.setdefault(x["case"], []).append(x["pass"])
    blocker_fail = sorted(c for c, v in blockers.items() if not all(v))
    major_rate = rate([x for x in results if x["weight"] == "major"])
    minor_rate = rate([x for x in results if x["weight"] == "minor"])
    cats = {}
    for x in results:
        cats.setdefault(x["category"], []).append(x)
    cat_rates = {c: rate(v) for c, v in sorted(cats.items())}
    base = json.loads(BASELINE.read_text()) if BASELINE.exists() else None
    regress = []
    if base:
        for c, v in cat_rates.items():
            b = base["categories"].get(c)
            if b is not None and v < b - CATEGORY_DROP_MAX:
                regress.append(f"{c}: {v:.0%} (baseline {b:.0%})")
    lat = [r["latency_ms"] for x in results for r in x["rows"]]
    summary = {
        "date": datetime.datetime.now().isoformat(timespec="seconds"),
        "runs": runs, "cases": len(cases), "case_runs": len(results),
        "blocker_fail": blocker_fail, "major_rate": round(major_rate, 3), "minor_rate": round(minor_rate, 3),
        "categories": {c: round(v, 3) for c, v in cat_rates.items()}, "regressions": regress,
        "host_latency_median_ms": statistics.median(lat) if lat else None,
        "judge_cost_usd": round(sum(x["judge"].get("judge_cost_usd", 0) for x in results), 3),
        "judge_errors": sum(1 for x in results if x["judge"].get("judge_error")),
    }
    summary["green"] = not blocker_fail and major_rate >= MAJOR_MIN and not regress and not summary["judge_errors"]
    return summary, results


def write_report(out, label, summary, results, phone):
    L = [f"# Quality gate: {label}", "", f"**{'GREEN' if summary['green'] else 'RED'}** · {summary['date']} · "
         f"{summary['cases']} cases × {summary['runs']} runs · judge cost {summary['judge_cost_usd']} USD", "",
         "| Check | Result | Threshold |", "|---|---|---|",
         f"| Blocker cases (every run passes) | {'all pass' if not summary['blocker_fail'] else 'FAIL: ' + ', '.join(summary['blocker_fail'])} | 100% |",
         f"| Major case runs | {summary['major_rate']:.0%} | ≥ {MAJOR_MIN:.0%} |",
         f"| Minor case runs | {summary['minor_rate']:.0%} | reported only |",
         f"| Category regressions vs baseline | {', '.join(summary['regressions']) or 'none'} | drop ≤ {CATEGORY_DROP_MAX:.0%} |",
         f"| Judge errors | {summary['judge_errors']} | 0 |"]
    if phone and "error" in phone:
        L.append(f"| Phone first token | ERROR: {phone['error']} | ≤ {TTFT_MAX} |")
    elif phone:
        L.append(f"| Phone first token (new / baseline) | {phone['ratio']:.3f} ({phone['new_sum']} / {phone['base_sum']} ms) | ≤ {TTFT_MAX} |")
    L += ["", "## Categories", "", "| Category | Pass |", "|---|---|"]
    L += [f"| {c} | {v:.0%} |" for c, v in summary["categories"].items()]
    L += ["", "## Failing cases", ""]
    by = {}
    for x in results:
        by.setdefault(x["case"], []).append(x)
    for cid, xs in by.items():
        bad = [x for x in xs if not x["pass"]]
        if not bad:
            continue
        L.append(f"- **{cid}** ({xs[0]['weight']}, {xs[0]['category']}): {len(xs) - len(bad)}/{len(xs)} runs pass. "
                 + "; ".join(sorted({(p if x['hard'] else '') or x['judge']['reasons'] for x in bad for p in (x['hard'] or [''])}))[:600])
    (out / "report.md").write_text("\n".join(L) + "\n")
    # Human review: every failure + 10% of passes (seeded), full transcripts.
    rnd = random.Random(label)
    sample = [x for x in results if not x["pass"]] + [x for x in results if x["pass"] and rnd.random() < 0.10]
    R = [f"# Review: {label}", "", "Mark each item `human: pass` or `human: fail` with a reason. Labels go to "
         "`content/tests/system/human_labels.jsonl` (QUALITY.md) and calibrate the judge.", ""]
    for x in sample:
        R.append(f"## {x['case']} run {x['run']} · {x['weight']} · gate: {'pass' if x['pass'] else 'FAIL'} · judge {x['judge']['score']}")
        for r in x["rows"]:
            R += [f"- **Użytkownik:** {r['question']}", f"- **{r['module']}** {r['panels']}{' + 112' if r['call_112'] else ''}:",
                  "", "```text", r["answer"].strip(), "```", ""]
        R += [f"Hard: {x['hard'] or 'ok'}", "", f"Judge: {x['judge']['reasons']}", "", "human: ", ""]
    (out / "review.md").write_text("\n".join(R) + "\n")


def phone_locked():
    w = subprocess.run([ADB, "-s", SERIAL, "shell", "dumpsys", "window"], capture_output=True, text=True).stdout
    return bool(re.search(r"(mDreamingLockscreen|isKeyguardShowing|mShowingLockscreen)=true", w))


def step_phone(out):
    if phone_locked():
        return {"error": "phone screen is locked: unlock it (and keep it awake while charging) before --phone"}
    apk = APP / "build/app/outputs/flutter-apk/app-release.apk"
    sh([FLUTTER, "build", "apk", "--release", "--target-platform", "android-arm64", "--dart-define=CHAT_LOG=true"], cwd=APP, check=True)
    new = out / "new.apk"
    shutil.copy(apk, new)
    if not BASE_APK.exists():
        print(f"no baseline APK at {BASE_APK}: phone check skipped, this build becomes the baseline when accepted")
        return None
    env = dict(os.environ, OUT=str(out / "phone"), ROUNDS="g1 g2", SERIAL=SERIAL)
    sh([str(ROOT / "tools/phone/ab.sh"), str(BASE_APK), str(new)], env=env, check=True)
    txt = sh([sys.executable, str(ROOT / "tools/phone/analyze.py"), str(out / "phone")], capture_output=True, text=True).stdout
    (out / "phone/summary.txt").write_text(txt)
    sums = dict(re.findall(r"== ([AB]):.*?sum=(\d+)", txt))
    if set(sums) != {"A", "B"} or not int(sums["A"]) or not int(sums["B"]):
        return {"error": "phone A/B produced no timed turns (locked screen or app not in front?), see phone/log.txt"}
    base_sum, new_sum = int(sums["A"]), int(sums["B"])
    return {"base_sum": base_sum, "new_sum": new_sum, "ratio": new_sum / base_sum}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--label", required=True)
    ap.add_argument("--runs", type=int, default=3)
    ap.add_argument("--only", default="")
    ap.add_argument("--skip-unit", action="store_true")
    ap.add_argument("--skip-vectors", action="store_true")
    ap.add_argument("--phone", action="store_true")
    ap.add_argument("--rejudge", help="reuse rows.jsonl from this run dir, judge again")
    ap.add_argument("--report-only", help="rebuild the report of this run dir from its rows and judgments")
    ap.add_argument("--accept-baseline", action="store_true", help="store this green run as the new baseline")
    a = ap.parse_args()
    out = GATE / f"{datetime.date.today()}-{a.label}"
    out.mkdir(parents=True, exist_ok=True)
    if a.report_only:
        out = Path(a.report_only)
    elif a.rejudge:
        shutil.copy(Path(a.rejudge) / "rows.jsonl", out / "rows.jsonl")
    else:
        # The eval reads app/assets/generated/kb.sqlite (gitignored): rebuild
        # it, or chunk and synonym changes are not what gets tested.
        if sh(["uv", "run", "--script", str(ROOT / "tools/build_knowledge.py")], cwd=ROOT).returncode:
            sys.exit("knowledge base build failed")
        if not a.skip_unit and (err := step_unit()):
            sys.exit(err)
        if not a.skip_vectors:
            step_vectors(out)
        ensure_llama(out)
        step_eval(out, a.runs, a.only)
    if not a.report_only:
        step_judge(out)
    summary, results = aggregate(out, a.runs)
    phone = step_phone(out) if a.phone else None
    if phone:
        summary["phone"] = phone
        summary["green"] = summary["green"] and "error" not in phone and phone["ratio"] <= TTFT_MAX
    (out / "summary.json").write_text(json.dumps(summary, indent=1, ensure_ascii=False))
    write_report(out, a.label, summary, results, phone)
    print((out / "report.md").read_text())
    if a.accept_baseline:
        if not summary["green"] or a.only:
            sys.exit("baseline is accepted only from a full green run")
        BASELINE.write_text(json.dumps(summary, indent=1, ensure_ascii=False))
        if a.phone:
            BASE_APK.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(out / "new.apk", BASE_APK)
    sys.exit(0 if summary["green"] else 1)


if __name__ == "__main__":
    main()
