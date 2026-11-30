#!/usr/bin/env bash
# A/B on a phone: same scripted chats on two release builds (built with
# --dart-define=CHAT_LOG=true), ABAB. Used by tools/quality_gate.py --phone.
# Usage: [OUT=dir] [ROUNDS="r1 r2"] [SERIAL=...] tools/phone/ab.sh A.apk B.apk
#   -> $OUT/logs/<round>-<A|B>.log (logcat [czat] lines) + $OUT/log.txt
H="$(cd "$(dirname "$0")" && pwd)"; export SERIAL=${SERIAL:-d1529237}
export OUT=${OUT:-$H/out}; mkdir -p "$OUT"; cd "$OUT"
A="$HOME/Android/Sdk/platform-tools/adb -s $SERIAL"; PKG=pl.edu.bezpiecznik.bezpiecznik
mkdir -p logs
(while true; do $A shell input keyevent KEYCODE_SHIFT_LEFT; sleep 10; done) & KEEP=$!
trap 'kill $KEEP 2>/dev/null' EXIT
new() { "$H/drive.sh" tap Menu >/dev/null; sleep 2; "$H/drive.sh" tap "Nowy czat" >/dev/null; sleep ${1:-25}; echo "=== NEW CHAT ===" >> log.txt; }
run() { # $1 label $2 apk
  $A install -r "$2" >/dev/null && $A shell am force-stop $PKG && $A logcat -c
  $A logcat -v epoch -s flutter > logs/$1.log & LC=$!
  $A shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 45
  echo "##### $1" >> log.txt
  new; "$H/ask.sh" $1-1 "Jak przygotowac sie na brak pradu?"; "$H/ask.sh" $1-2 "A ile wody?"; "$H/ask.sh" $1-3 "Dzieki"
  new; "$H/ask.sh" $1-4 "Co robic gdy wyja syreny?"
  new; "$H/ask.sh" $1-5 "Jak zatamowac krwotok?"
  new; "$H/ask.sh" $1-6 "Poklocilem sie z mama"; "$H/ask.sh" $1-7 "Dzieki ze mnie wysluchales"
  kill $LC; $A shell dumpsys meminfo $PKG | awk '/TOTAL PSS:/{print "PSS_KB",$3}' >> logs/$1.log
}
A_APK=$(realpath "$1"); B_APK=$(realpath "$2")
for r in ${ROUNDS:-r1 r2}; do run $r-A "$A_APK"; run $r-B "$B_APK"; done
echo ALLDONE >> log.txt
