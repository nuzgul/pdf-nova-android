#!/usr/bin/env bash
# Short clips for the "make it expensive" before / after (premium-ui expensive mode): press, sheet, drag, back.
#   tool/ui/record_expensive.sh <out dir> [serial]   (same QA build / emulator / data rules as capture_expensive.sh)
set -uo pipefail
export PATH="/c/dev/android-sdk/platform-tools:$PATH" MSYS_NO_PATHCONV=1
out=$1; dev=${2:-emulator-5580}; pkg=com.pdfnova.app.qa
mkdir -p "$out"
a() { adb -s "$dev" "$@"; }
rec() { # rec <name> <seconds> : starts a recording in the background
  a shell rm -f /sdcard/$1.mp4
  a shell screenrecord --time-limit "$2" --size 540x1200 --bit-rate 4000000 /sdcard/$1.mp4 &
  RPID=$!; sleep 1.2
}
fin() { wait $RPID 2>/dev/null; sleep 1; a pull /sdcard/$1.mp4 "$out/$1.mp4" > /dev/null; a shell rm -f /sdcard/$1.mp4; }
launch() {
  a shell am force-stop $pkg; sleep 1
  a shell monkey -p $pkg -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1
  for _ in $(seq 1 60); do
    a exec-out screencap -p > "$out/.probe.png"
    python -c "import sys;from PIL import Image;s=Image.open(sys.argv[1]).convert('RGB').crop((40,2150,1040,2300));sys.exit(0 if len(s.getcolors(100000))>200 else 1)" "$out/.probe.png" && break
    sleep 2
  done
  rm -f "$out/.probe.png"; sleep 4
}
a shell cmd uimode night no > /dev/null
launch
# 1. press: hold the "Tools Suite" card 0.8 s, then release (opens Tools).
rec press 5; a shell input motionevent DOWN 797 1175; sleep 0.8; a shell input motionevent UP 797 1175; fin press
# 2. drag: a slow drag then a fling on the Tools grid.
rec drag 6; a shell input swipe 540 1800 540 1100 900; sleep 0.5; a shell input swipe 540 1800 540 600 120; fin drag
# 3. sheet: open a document, open More, close it with Back.
a shell input tap 413 2220; sleep 2; a shell input swipe 540 1900 540 700 800; sleep 2; a shell input tap 510 1350; sleep 5
rec sheet 5; a shell input tap 1017 231; sleep 1.8; a shell input keyevent BACK; fin sheet
# 4. back: from the document back to Files.
rec back 4; a shell input keyevent BACK; fin back
ls -la "$out"/*.mp4 | awk '{print $5, $NF}'
