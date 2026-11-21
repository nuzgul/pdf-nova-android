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
  for _ in $(seq 1 60); do # wait until PDF NOVA has focus AND its dock is drawn (icons + labels: many colours; splash ~1)
    a shell dumpsys window 2>/dev/null | grep -m1 mCurrentFocus | grep -q $pkg || { sleep 2; continue; }
    a exec-out screencap -p > "$out/.probe.png"
    python -c "import sys;from PIL import Image;s=Image.open(sys.argv[1]).convert('RGB').crop((40,2150,1040,2300));sys.exit(0 if len(s.getcolors(100000))>200 else 1)" "$out/.probe.png" && break
    sleep 2
  done
  rm -f "$out/.probe.png"; sleep 4
}
for mode in light dark; do
  a shell cmd uimode night $([ $mode = dark ] && echo yes || echo no) > /dev/null
  launch
  if [ "${ONLY:-}" != viewer ]; then # ONLY=viewer: re-shoot just the viewer and reading screens
    shot home-$mode 1
    a shell input tap 413 2220; shot files-$mode
    a shell input tap 667 2220; shot tools-$mode
    a shell input tap 918 2220; shot settings-$mode
  fi
  a shell input tap 413 2220; sleep 2; a shell input swipe 540 1900 540 700 800; sleep 2
  # Open the 9-page "Facture" row (the one the before round opened) wherever the scroll stopped (a fling under load lands ~100 px apart).
  a shell uiautomator dump /sdcard/ui.xml > /dev/null 2>&1; a pull /sdcard/ui.xml "$out/.ui.xml" > /dev/null 2>&1
  xy=$(python -c "import re,sys;s=open(sys.argv[1],encoding='utf-8').read();m=[tuple(map(int,b)) for t,*b in re.findall(r'(?:text|content-desc)=\"(Facture[^\"]*9 pages[^\"]*)\"[^>]*bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]',s)];m=[b for b in m if 600<b[1]<2050];print((m[0][0]+m[0][2])//2,(m[0][1]+m[0][3])//2) if m else print('510 1350')" "$out/.ui.xml")
  rm -f "$out/.ui.xml"; a shell input tap $xy; shot viewer-$mode 5
  a shell input tap 1017 231; sleep 2; a shell input tap 300 1293; shot reading-$mode 5
done
a shell cmd uimode night no > /dev/null
ls "$out"
