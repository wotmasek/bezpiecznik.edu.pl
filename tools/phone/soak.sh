#!/usr/bin/env bash
# Device validation (roadmap M7) on a phone with a release build made with
# --dart-define=CHAT_LOG=true:
#   1. cold start: time to the model being ready (prepare_ms), RAM;
#   2. soak: scripted chat for $MINUTES min, battery temperature and thermal
#      status every 30 s, first token per turn (drift = throttling);
#   3. background during an answer: Home, wait, back: the answer is there;
#   4. killed in the background (am kill): relaunch keeps the chat list and
#      answers again.
# Usage: [OUT=dir] [MINUTES=10] [SERIAL=...] tools/phone/soak.sh app.apk
# Result: $OUT/soak.md
H="$(cd "$(dirname "$0")" && pwd)"; export SERIAL=${SERIAL:-d1529237}
export OUT=${OUT:-$H/out/soak}; mkdir -p "$OUT"; cd "$OUT"
A="$HOME/Android/Sdk/platform-tools/adb -s $SERIAL"; PKG=pl.edu.bezpiecznik.bezpiecznik
MINUTES=${MINUTES:-10}
(while true; do $A shell input keyevent KEYCODE_SHIFT_LEFT; sleep 10; done) & KEEP=$!
trap 'kill $KEEP $LC $THERM 2>/dev/null' EXIT
temp() { $A shell dumpsys battery | awk '/temperature/{printf "%.1f", $2/10}'; }
therm() { $A shell dumpsys thermalservice 2>/dev/null | awk -F': ' '/Thermal Status/{print $2; exit}'; }
launch() { $A shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; }
new() { "$H/drive.sh" tap Menu >/dev/null; sleep 2; "$H/drive.sh" tap "Nowy czat" >/dev/null; sleep 3; }
R=soak.md; : > log.txt

$A install -r "$1" >/dev/null && $A shell am force-stop $PKG && $A logcat -c
$A logcat -v epoch -s flutter > logcat.txt & LC=$!
t0=$(date +%s%N); launch
for i in $(seq 1 120); do grep -q 'prepare_ms=' logcat.txt && break; sleep 1; done
start_ms=$(( ($(date +%s%N) - t0) / 1000000 ))
prep=$(grep -o 'prepare_ms=[0-9]*' logcat.txt | head -1)
sleep 5
pss=$($A shell dumpsys meminfo $PKG | awk '/TOTAL PSS:/{print int($3/1024)}')
{ echo "# Device validation $(date -I) ($($A shell getprop ro.product.model | tr -d '\r'))"; echo
  echo "## 1. Cold start"; echo; echo "- launch to model ready: ${start_ms} ms (${prep:-no prepare_ms log})"; echo "- PSS after start: ${pss} MB"; echo
  echo "## 2. Soak ${MINUTES} min"; echo; echo "| t (s) | battery °C | thermal |"; echo "|---|---|---|"; } > $R
(s=$(date +%s); while true; do echo "| $(( $(date +%s) - s )) | $(temp) | $(therm) |" >> therm.txt; sleep 30; done) & THERM=$!
end=$(( $(date +%s) + MINUTES * 60 )); n=0
Q=("Jak przygotowac sie na brak pradu?" "A ile wody?" "Co robic gdy wyja syreny?" "Jak zachowac sie podczas powodzi?" "Co spakowac do plecaka ewakuacyjnego?" "Jak zdezynfekowac wode do picia?")
while [ "$(date +%s)" -lt "$end" ]; do
  [ $((n % 4)) -eq 0 ] && new
  "$H/ask.sh" s$n "${Q[$((n % ${#Q[@]}))]}" >/dev/null; n=$((n + 1))
done
kill $THERM; cat therm.txt >> $R
python3 - logcat.txt >> $R <<'EOF'
import re, sys
pat = re.compile(r'turn_ms=(\d+) search_ms=\d+ chunks=\d ttft=(\d+)ms total=(\d+)ms tokens=(\d+)')
f = [int(t) - (int(tot) - int(tt)) for t, tt, tot, _ in pat.findall(open(sys.argv[1]).read())]
if f:
    k = max(1, len(f) // 4)
    first, last = sum(f[:k]) / k, sum(f[-k:]) / k
    print(f"\n- turns: {len(f)}; first token, first quarter mean {first:.0f} ms, last quarter mean {last:.0f} ms ({(last / first - 1) * 100:+.0f}%)")
EOF
pss2=$($A shell dumpsys meminfo $PKG | awk '/TOTAL PSS:/{print int($3/1024)}'); echo "- PSS after soak: ${pss2} MB" >> $R

new; xy=$($A shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; $A shell cat /sdcard/ui.xml | python3 -c "
import sys, re
m = re.search(r'class=\"android.widget.EditText\"[^>]*bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]\"', sys.stdin.read())
print((int(m[1]) + int(m[3])) // 2, (int(m[2]) + int(m[4])) // 2) if m else print('')")
$A shell input tap $xy; sleep 0.6; $A shell input text "Jak%sprzygotowac%ssie%sna%spowodz?"; sleep 0.6; "$H/drive.sh" tap "Wyślij" >/dev/null
sleep 2; $A shell input keyevent KEYCODE_HOME; sleep 30; launch; sleep 8
"$H/drive.sh" dump > bg.txt
alive=$($A shell pidof $PKG | tr -d '\r')
{ echo; echo "## 3. Home during an answer, back after 30 s"; echo
  echo "- process alive: $([ -n "$alive" ] && echo yes || echo no)"
  echo "- answer finished after return: $(grep -qiE 'Układam' bg.txt && echo 'no, still writing (see logcat turn_ms)' || echo yes) (screen text in bg.txt)"; } >> $R

$A shell input keyevent KEYCODE_HOME; sleep 3; $A shell am kill $PKG; sleep 3
gone=$($A shell pidof $PKG | tr -d '\r'); $A logcat -c; launch; sleep 10
"$H/drive.sh" tap Menu >/dev/null; sleep 2; "$H/drive.sh" dump > kill.txt; $A shell input keyevent KEYCODE_BACK; sleep 1
"$H/ask.sh" k1 "Co robic gdy wyja syreny?" > k1.txt
{ echo; echo "## 4. Killed in the background (am kill), relaunched"; echo
  echo "- process gone after kill: $([ -z "$gone" ] && echo yes || echo no)"
  echo "- chat list kept: $(grep -c 'Nowy czat' kill.txt >/dev/null && grep -qiE 'powodz|powódź|prąd|prad|syren' kill.txt && echo yes || echo 'check kill.txt')"
  echo "- answers after relaunch: $(grep -qiE 'schron|ukry|syren' k1.txt && echo yes || echo no)"; } >> $R
cat $R
