#!/usr/bin/env bash
# Round 8 device QA (spec W): runs integration_test/round8_device_test.dart on the running emulator and pulls its
# screenshots. Pushes the Office fixtures and Word's own PDFs (test_assets/conversion) into the app's files/qa_in,
# grants POST_NOTIFICATIONS, and while the test waits ("QUICK ACTIONS ON" in its log) opens the notification shade
# and taps the quick-actions notification's Sign button with uiautomator; after the test it taps the notification's
# X and checks the notification is gone. The app (com.pdfnova.app, prod debug) must be installed already: any
# earlier integration test run installs it.
#   OUT=<evidence dir> [DARK=true] [NAME=<test name filter>] docs/round8/qa/run_r8_device.sh
set -u
export PATH="/f/dev/flutter/bin:/f/dev/android-sdk/platform-tools:$PATH"
export MSYS_NO_PATHCONV=1 # Git Bash would turn /data/local/tmp into C:/Program Files/Git/data/...
APP=com.pdfnova.app
OUT=${OUT:?set OUT}
DARK=${DARK:-false}
mkdir -p "$OUT"
cd /f/claude/paperly

for f in docx_text_styles.ref.pdf docx_columns.ref.pdf docx_text_styles.docx xlsx_invoice.xlsx xlsx_invoice.ref.pdf; do
  adb push "test_assets/conversion/$f" "/data/local/tmp/$f" >/dev/null
  adb shell "run-as $APP sh -c 'mkdir -p files/qa_in && cp /data/local/tmp/$f files/qa_in/$f'"
done
adb shell pm grant $APP android.permission.POST_NOTIFICATIONS
adb shell run-as $APP rm -rf code_cache/qa 2>/dev/null

# Centre of the node with resource id $1 (package ${2:-$APP}) in a fresh uiautomator dump, tapped. The dump fails
# now and then while the shade animates: three tries.
tap_id() {
  local at="" pkg=${2:-$APP}
  for _ in 1 2 3; do
    adb shell uiautomator dump /sdcard/r8_ui.xml >/dev/null 2>&1
    at=$(adb exec-out cat /sdcard/r8_ui.xml | python -c "
import re, sys
x = sys.stdin.read()
m = re.search(r'resource-id=\"$pkg:id/$1\"[^>]*?bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]\"', x)
print('' if not m else '%d %d' % ((int(m[1]) + int(m[3])) // 2, (int(m[2]) + int(m[4])) // 2))")
    [ -n "$at" ] && break
    sleep 2
  done
  [ -n "$at" ] || { echo "notif: no $pkg:id/$1 on screen"; return 1; }
  adb shell input tap $at
  echo "notif: tapped $pkg:id/$1 at $at"
}
# Our notification only (the QA build, com.pdfnova.app.qa, has its own).
posted() { adb shell dumpsys notification --noredact 2>/dev/null | grep -q "pkg=$APP user.*channel=quick_actions"; }

# The QA build's notification (left on by an earlier check) would be a second row of the same buttons: its X hides it.
if adb shell dumpsys notification --noredact 2>/dev/null | grep -q "pkg=$APP.qa user.*channel=quick_actions"; then
  adb shell cmd statusbar expand-notifications
  sleep 2
  tap_id qa_close $APP.qa
  adb shell cmd statusbar collapse
fi

notification_driver() {
  for _ in $(seq 1 900); do
    grep -q "QUICK ACTIONS ON" "$OUT/test.log" 2>/dev/null && break
    sleep 1
  done
  grep -q "QUICK ACTIONS ON" "$OUT/test.log" || { echo "notif: the test never switched it on"; return; }
  sleep 2
  posted && echo "notif: posted (channel quick_actions)" || echo "notif: NOT in dumpsys"
  adb shell cmd statusbar expand-notifications
  sleep 2
  adb exec-out screencap -p > "$OUT/notification_shade.png"
  tap_id qa_sign || { adb shell cmd statusbar collapse; return; }
  # Sign opened in the app (the test says so and then waits): the notification's X removes it.
  for _ in $(seq 1 60); do
    grep -q "Sign opened from the notification" "$OUT/test.log" 2>/dev/null && break
    sleep 1
  done
  adb shell cmd statusbar expand-notifications
  sleep 2
  tap_id qa_close
  sleep 2
  posted && echo "notif: still posted after X" || echo "notif: X removed it"
  adb shell cmd statusbar collapse
}

notification_driver > "$OUT/notification.log" 2>&1 &
DRIVER=$!
flutter test integration_test/round8_device_test.dart -d emulator-5554 --flavor prod --no-uninstall \
  --dart-define=QA_DARK=$DARK ${NAME:+--plain-name "$NAME"} > "$OUT/test.log" 2>&1
echo "test exit $?"
kill $DRIVER 2>/dev/null
for f in $(adb shell run-as $APP ls code_cache/qa 2>/dev/null | tr -d '\r'); do
  adb exec-out run-as $APP cat "code_cache/qa/$f" > "$OUT/$f"
done
cat "$OUT/notification.log"
grep -E "^\[r8\]|All tests passed|Some tests failed|^[0-9:]+ \+[0-9]+.*(-[0-9]+)?:|Expected|Actual|reason" "$OUT/test.log" | grep -v "^\s*$" | tail -80
