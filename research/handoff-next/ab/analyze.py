"""A/B summary (optional 2nd arg: rounds, e.g. r3,r4) from logs/<round>-<A|B>.log ([czat] turn_ms lines).
Time to first token as the user sees it = turn_ms - (total - ttft): everything
before the first token (risk check, search incl. embedding, prefill)."""
import re, sys, glob, statistics as st
pat = re.compile(r'turn_ms=(\d+) search_ms=(\d+) chunks=(\d) ttft=(\d+)ms total=(\d+)ms tokens=(\d+)')
rows = {}
rounds = sys.argv[2].split(',') if len(sys.argv) > 2 else None
for f in sorted(glob.glob(sys.argv[1] + '/logs/*.log')):
    label = f.split('/')[-1][:-4]
    if rounds and label.split('-')[0] not in rounds: continue
    turns = [tuple(map(int, m.groups())) for m in pat.finditer(open(f).read())]
    pss = re.search(r'PSS_KB (\d+)', open(f).read())
    rows[label] = (turns, int(pss.group(1)) // 1024 if pss else None)
for b in 'AB':
    first, search, tps, n = [], [], [], 0
    for label, (turns, pss) in rows.items():
        if not label.endswith(b): continue
        for turn, s, c, ttft, total, tok in turns:
            first.append(turn - (total - ttft)); search.append(s)
            if total > ttft and tok > 5: tps.append((tok - 1) * 1000 / (total - ttft))
        print(f'{label}: first-token ms {[t - (tot - tt) for t, s, c, tt, tot, k in turns]}, search ms {[s for _, s, *_ in turns]}, PSS {pss} MB')
    print(f'== {b}: turns={len(first)} first-token mean={st.mean(first):.0f} median={st.median(first):.0f} '
          f'sum={sum(first)}; search mean={st.mean(search):.0f}; decode tok/s median={st.median(tps):.1f}\n')
