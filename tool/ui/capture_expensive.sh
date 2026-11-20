#!/usr/bin/env bash
# Same taps, waits and data for the "make it expensive" before / after screenshots (premium-ui expensive mode).
#   tool/ui/capture_expensive.sh <out dir> [serial]   (QA build installed, emulator Paperly_API35 1080x2400, app theme System)
# Screens: home, files, tools, settings, viewer, reading — light (system night off) then dark (night on).
set -uo pipefail
export PATH="/c/dev/android-sdk/platform-tools:$PATH" MSYS_NO_PATHCONV=1
out=$1; dev=${2:-emulator-5580}; pkg=com.pdfnova.app.qa
mkdir -p "$out"
a() { adb -s "$dev" "$@"; }
shot() { sleep "${2:-3}"; a exec-out screencap -p > "$out/$1.png"; }
launch() {
  a shell am force-stop $pkg; sleep 1
  a shell monkey -p $pkg -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1
  for _ in $(seq 1 60); do # wait until the dock is drawn: its icons and labels give the bottom strip many colours (splash: ~1)
    a exec-out screencap -p > "$out/.probe.png"
    python -c "import sys;from PIL import Image;s=Image.open(sys.argv[1]).convert('RGB').crop((40,2150,1040,2300));sys.exit(0 if len(s.getcolors(100000))>200 else 1)" "$out/.probe.png" && break
    sleep 2
  done
  rm -f "$out/.probe.png"; sleep 4
}
for mode in light dark; do
  a shell cmd uimode night $([ $mode = dark ] && echo yes || echo no) > /dev/null
  launch
  shot home-$mode 1
  a shell input tap 413 2220; shot files-$mode
  a shell input tap 667 2220; shot tools-$mode
  a shell input tap 918 2220; shot settings-$mode
  a shell input tap 413 2220; sleep 2; a shell input swipe 540 1900 540 700 800; sleep 2
  a shell input tap 510 1350; shot viewer-$mode 5
  a shell input tap 1017 231; sleep 2; a shell input tap 300 1293; shot reading-$mode 5
done
a shell cmd uimode night no > /dev/null
ls "$out"
