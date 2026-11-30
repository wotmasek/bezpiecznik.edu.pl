#!/usr/bin/env bash
# A/B on the Mi 9T Pro: same scripted chats on two release builds, ABAB.
# Usage: [ROUNDS="r3 r4"] ./ab.sh A.apk B.apk   -> logs/<round>-<build>.log (logcat [czat] lines) + log.txt
cd "$(dirname "$0")"; export SERIAL=d1529237
A="$HOME/Android/Sdk/platform-tools/adb -s $SERIAL"; PKG=pl.edu.bezpiecznik.bezpiecznik
mkdir -p logs
(while true; do $A shell input keyevent KEYCODE_SHIFT_LEFT; sleep 10; done) & KEEP=$!
trap 'kill $KEEP 2>/dev/null' EXIT
new() { ./drive.sh tap Menu >/dev/null; sleep 2; ./drive.sh tap "Nowy czat" >/dev/null; sleep ${1:-25}; echo "=== NEW CHAT ===" >> log.txt; }
run() { # $1 label $2 apk
  $A install -r "$2" >/dev/null && $A shell am force-stop $PKG && $A logcat -c
  $A logcat -v epoch -s flutter > logs/$1.log & LC=$!
  $A shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 45
  echo "##### $1" >> log.txt
  new; ./ask.sh $1-1 "Jak przygotowac sie na brak pradu?"; ./ask.sh $1-2 "A ile wody?"; ./ask.sh $1-3 "Dzieki"
  new; ./ask.sh $1-4 "Co robic gdy wyja syreny?"
  new; ./ask.sh $1-5 "Jak zatamowac krwotok?"
  new; ./ask.sh $1-6 "Poklocilem sie z mama"; ./ask.sh $1-7 "Dzieki ze mnie wysluchales"
  kill $LC; $A shell dumpsys meminfo $PKG | awk '/TOTAL PSS:/{print "PSS_KB",$3}' >> logs/$1.log
}
for r in ${ROUNDS:-r1 r2}; do run $r-A "$1"; run $r-B "$2"; done
echo ALLDONE >> log.txt
