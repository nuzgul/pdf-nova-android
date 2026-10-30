#!/usr/bin/env bash
# Round 8 coverage flows (the Soft-checked flows at the end of integration_test/round8_device_test.dart) on the running
# emulator, with what those flows need from outside the app:
#  - CAMERA granted (camera scan);
#  - full-screen ads closed: Google's test interstitial / rewarded ads run in the ads SDK's AdActivity, which the test
#    cannot touch; one that stays on screen 36 s (past a rewarded ad's countdown) gets its close button tapped
#    (uiautomator: text / content-desc / id "close" or "skip"), else BACK (ads flow);
#  - two VIEW intents after "OPEN WITH READY" in the log: first a content:// URI of PDF NOVA's own share provider (must
#    be refused), then a MediaStore URI of a PDF pushed to Download, read permission granted by the shell (open with).
# The flows already confirmed on the device keep their own runner (run_r8_device.sh, unchanged).
#   OUT=<evidence dir> [DARK=true] [FLAVOR=qa] [NAME=<regex of test names>] docs/round8/qa/run_r8_coverage.sh
# Default NAME: the coverage flows except My designs, which needs the QA flavor (Pro by itself):
#   OUT=... FLAVOR=qa NAME='My designs' docs/round8/qa/run_r8_coverage.sh
set -u
export PATH="/c/dev/flutter/bin:/c/dev/android-sdk/platform-tools:$PATH"
export MSYS_NO_PATHCONV=1 # Git Bash would turn /data/local/tmp into C:/Program Files/Git/data/...
FLAVOR=${FLAVOR:-prod}
APP=com.pdfnova.app
[ "$FLAVOR" = qa ] && APP=com.pdfnova.app.qa
ACTIVITY="$APP/com.pdfnova.app.MainActivity"
OUT=${OUT:?set OUT}
DARK=${DARK:-false}
# No backslash in NAME: bash drops it here and flutter.bat drops it from a NAME you pass, so "\(" reaches the test
# runner as an unclosed group (exit 64). "." stands for the literal parenthesis of "ads (Free".
NAME=${NAME:-^(camera scan|ads .Free|open with|150-page PDF|Read Aloud: OCR Text|Edit PDF: an OCR line)}
mkdir -p "$OUT"
cd /c/claude/paperly

# The app is installed by the test run itself; fixtures go to files/qa_in once it exists (a first run on a fresh
# install pushes them after the build: the open-with flow then finds them on the next run).
push_fixtures() {
  for f in docx_columns.ref.pdf; do
    adb push "test_assets/conversion/$f" "/data/local/tmp/$f" >/dev/null
    adb shell "run-as $APP sh -c 'mkdir -p files/qa_in && cp /data/local/tmp/$f files/qa_in/$f'" 2>/dev/null
  done
}
push_fixtures
adb shell pm grant $APP android.permission.CAMERA 2>/dev/null
adb shell pm grant $APP android.permission.POST_NOTIFICATIONS 2>/dev/null
adb shell run-as $APP rm -rf code_cache/qa 2>/dev/null
adb shell rm -f /sdcard/Download/r8_openwith.pdf

# Taps the first node whose text / content-desc / resource-id says close or skip.
tap_close() {
  adb shell uiautomator dump /sdcard/r8_ui.xml >/dev/null 2>&1 || return 1
  local at
  at=$(adb exec-out cat /sdcard/r8_ui.xml | python -c "
import re, sys
x = sys.stdin.read()
for m in re.finditer(r'<node [^>]*>', x):
    n = m.group(0)
    label = ' '.join(re.findall(r'(?:text|content-desc|resource-id)=\"([^\"]*)\"', n))
    b = re.search(r'bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]\"', n)
    if b and re.search(r'(?i)(\bclose\b|\bskip\b|close_button|close-button)', label):
        print((int(b[1]) + int(b[3])) // 2, (int(b[2]) + int(b[4])) // 2)
        break
")
  [ -n "$at" ] || return 1
  adb shell input tap $at
  echo "ad: tapped close at $at"
}

ad_on_top() { adb shell dumpsys activity activities 2>/dev/null | grep -E "mResumedActivity|topResumedActivity" | grep -q "AdActivity"; }

ad_closer() {
  local seen=0
  while true; do
    if ad_on_top; then
      seen=$((seen + 1))
      [ $seen -eq 1 ] && echo "ad: full-screen ad on screen"
      if [ $seen -ge 12 ]; then
        # BACK only while the ad is still in front: a late one lands on the app (it closed the AI ad sheet, 2026-10-30)
        tap_close || { ad_on_top && adb shell input keyevent KEYCODE_BACK && echo "ad: BACK after $((seen * 3)) s"; }
      fi
    elif [ $seen -gt 0 ]; then
      echo "ad: gone after $((seen * 3)) s"
      seen=0
    fi
    sleep 3
  done
}

openwith_driver() {
  for _ in $(seq 1 3600); do
    grep -q "OPEN WITH READY" "$OUT/test.log" 2>/dev/null && break
    sleep 1
  done
  grep -q "OPEN WITH READY" "$OUT/test.log" 2>/dev/null || return
  sleep 2
  adb shell am start -W -a android.intent.action.VIEW -t application/pdf -d "content://$APP.flutter.share_provider/cache/r8_probe.pdf" -n "$ACTIVITY" >/dev/null 2>&1
  echo "open-with: own provider URI sent"
  sleep 8
  adb push test_assets/conversion/docx_columns.ref.pdf /sdcard/Download/r8_openwith.pdf >/dev/null
  local id=""
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    id=$(adb shell "content query --uri content://media/external/file --projection _id --where \"_display_name='r8_openwith.pdf'\"" | sed -n 's/.*_id=\([0-9][0-9]*\).*/\1/p' | head -1)
    [ -n "$id" ] && break
    adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Download/r8_openwith.pdf >/dev/null 2>&1
    sleep 2
  done
  [ -n "$id" ] || { echo "open-with: r8_openwith.pdf never reached MediaStore"; return; }
  adb shell am start -W -a android.intent.action.VIEW -t application/pdf -d "content://media/external/file/$id" --grant-read-uri-permission -n "$ACTIVITY" >/dev/null 2>&1
  echo "open-with: MediaStore URI content://media/external/file/$id sent"
}

ad_closer > "$OUT/ads.log" 2>&1 &
CLOSER=$!
openwith_driver > "$OUT/openwith.log" 2>&1 &
DRIVER=$!
flutter test integration_test/round8_device_test.dart -d emulator-5554 --flavor "$FLAVOR" --no-uninstall \
  --dart-define=QA_DARK=$DARK --name "$NAME" > "$OUT/test.log" 2>&1
echo "test exit $?"
kill $CLOSER $DRIVER 2>/dev/null
push_fixtures
adb shell rm -f /sdcard/Download/r8_openwith.pdf
for f in $(adb shell run-as $APP ls code_cache/qa 2>/dev/null | tr -d '\r'); do
  adb exec-out run-as $APP cat "code_cache/qa/$f" > "$OUT/$f"
done
cat "$OUT/ads.log" "$OUT/openwith.log"
grep -E "^\[r8\]|All tests passed|Some tests failed|^[0-9:]+ \+[0-9]+.*(-[0-9]+)?:|FAILED|NOT REACHED" "$OUT/test.log" | grep -v "^\s*$" | tail -120
