#!/usr/bin/env bash
# Demo for the report video (Mi 9T Pro): hybrid answer, no-diacritics thanks,
# home pin on the map, "zaprowadź mnie do domu". Screen recorded in 170 s parts.
cd "$(dirname "$0")"; export SERIAL=d1529237
A="$HOME/Android/Sdk/platform-tools/adb -s $SERIAL"; PKG=pl.edu.bezpiecznik.bezpiecznik
rm -f log.txt; $A shell rm -f /sdcard/demo_*.mp4
(while true; do $A shell input keyevent KEYCODE_SHIFT_LEFT; sleep 10; done) & KEEP=$!
(i=0; while true; do i=$((i+1)); $A shell screenrecord --bit-rate 6000000 --time-limit 170 /sdcard/demo_$i.mp4; done) & REC=$!
trap 'kill $KEEP $REC 2>/dev/null; $A shell pkill -INT screenrecord' EXIT
T0=$(date +%s.%N); st(){ echo "$(echo "$(date +%s.%N) - $T0" | bc) $1" >> steps.txt; }; rm -f steps.txt
sleep 2
./drive.sh tap Menu >/dev/null; sleep 2; ./drive.sh tap "Nowy czat" >/dev/null; sleep 20
st "Pytanie bez polskich znaków: syreny. Hybryda dokłada stronę o schronie"; ./ask.sh d1 "Co robic gdy wyja syreny?"; sleep 4
st "„Dzieki” bez polskich liter: już nie „dzieci”"; ./ask.sh d2 "Dzieki"; sleep 3
st "Profil: Jestem w domu, zapisz tę pozycję"; ./drive.sh tap Menu >/dev/null; sleep 2; ./drive.sh tap Ustawienia >/dev/null; sleep 2; ./drive.sh tap "Profil domu" >/dev/null; sleep 3
for i in 1 2 3 4 5 6; do $A shell input swipe 540 1800 540 600 300; sleep 0.7; done; sleep 1
./drive.sh shot d3; ./drive.sh tap "Jestem w domu" >/dev/null; sleep 3; ./drive.sh shot d4
$A shell input keyevent KEYCODE_BACK; sleep 1; $A shell input keyevent KEYCODE_BACK; sleep 2
st "W czacie: zaprowadź mnie do domu"; ./ask.sh d5 "Zaprowadz mnie do domu"; sleep 3
st "Prowadzenie do domu: linia, odległość, kompas"; ./drive.sh tap "Prowadź do domu" >/dev/null; sleep 6; ./drive.sh shot d6
./drive.sh tap Kompas >/dev/null; sleep 5; ./drive.sh shot d7
$A shell input keyevent KEYCODE_BACK; sleep 2; ./drive.sh tap "Zakończ" >/dev/null; sleep 2
kill $REC; $A shell pkill -INT screenrecord; sleep 3
for f in $($A shell ls /sdcard/ | grep -o 'demo_[0-9]*\.mp4'); do $A pull /sdcard/$f "$f" >/dev/null; done
echo DEMODONE >> log.txt
