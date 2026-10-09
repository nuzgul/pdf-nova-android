#!/usr/bin/env bash
# Round 9 device QA: runs integration_test/round9_device_test.dart on the running emulator (prod debug build), pulls
# its screenshots, then checks the quick-actions notification the app posts by default (round 9 #25): in dumpsys and
# a screenshot of the expanded shade (the new monochrome small icon, #26).
#   OUT=<evidence dir> [DARK=true] [NAME=<test name filter>] [DEVICE=<adb serial>] docs/round9/qa/run_r9_device.sh
set -u
export PATH="/c/dev/flutter/bin:/c/dev/android-sdk/platform-tools:$PATH"
export MSYS_NO_PATHCONV=1
APP=com.pdfnova.app
OUT=${OUT:?set OUT}
DARK=${DARK:-false}
export ANDROID_SERIAL=${DEVICE:-emulator-5554} # every adb call below targets it
mkdir -p "$OUT"
cd /c/claude/paperly
[ -f android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java ] && grep -q integration_test android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java && rm android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java
adb shell pm grant --user 0 $APP android.permission.POST_NOTIFICATIONS 2>/dev/null
adb shell run-as $APP rm -rf code_cache/qa 2>/dev/null
case $ANDROID_SERIAL in emulator-*) adb shell svc power stayon true ;; esac # never change a real phone's settings
# The app posts the quick-actions notification by itself at start (#25); flutter force-stops the app after the
# test, which clears it, so it is checked while the test runs: the first time it is seen, the shade is captured.
notif_watch() {
  for _ in $(seq 1 600); do
    if adb shell dumpsys notification --noredact 2>/dev/null | grep -q "pkg=$APP user.*channel=quick_actions"; then
      echo "notif: quick actions posted by default (channel quick_actions) at $(date +%T)"
      adb exec-out screencap -p > "$OUT/status_bar.png"
      adb shell cmd statusbar expand-notifications
      sleep 2
      adb exec-out screencap -p > "$OUT/notification_shade.png"
      adb shell cmd statusbar collapse
      return
    fi
    sleep 3
  done
  echo "notif: quick actions NOT posted during the test"
}
notif_watch > "$OUT/notification.log" 2>&1 &
WATCH=$!
flutter test integration_test/round9_device_test.dart -d $ANDROID_SERIAL --flavor prod --no-uninstall \
  --dart-define=QA_DARK=$DARK ${NAME:+--plain-name "$NAME"} > "$OUT/test.log" 2>&1
echo "test exit $?"
kill $WATCH 2>/dev/null
cat "$OUT/notification.log"
for f in $(adb shell run-as $APP ls code_cache/qa 2>/dev/null | tr -d '\r'); do
  adb exec-out run-as $APP cat "code_cache/qa/$f" > "$OUT/$f"
done
grep -E "^\[r9\]|All tests passed|Some tests failed|FAILED|^[0-9:]+ \+[0-9]+.*(-[0-9]+)?:" "$OUT/test.log" | tail -120
