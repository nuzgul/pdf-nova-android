#!/usr/bin/env bash
# Round 9 device QA: runs integration_test/round9_device_test.dart on the running emulator (prod debug build), pulls
# its screenshots, then checks the quick-actions notification the app posts by default (round 9 #25): in dumpsys and
# a screenshot of the expanded shade (the new monochrome small icon, #26).
#   OUT=<evidence dir> [DARK=true] [NAME=<test name filter>] docs/round9/qa/run_r9_device.sh
set -u
export PATH="/c/dev/flutter/bin:/c/dev/android-sdk/platform-tools:$PATH"
export MSYS_NO_PATHCONV=1
APP=com.pdfnova.app
OUT=${OUT:?set OUT}
DARK=${DARK:-false}
mkdir -p "$OUT"
cd /c/claude/paperly
[ -f android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java ] && grep -q integration_test android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java && rm android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java
adb shell pm grant $APP android.permission.POST_NOTIFICATIONS 2>/dev/null
adb shell run-as $APP rm -rf code_cache/qa 2>/dev/null
adb shell svc power stayon true
flutter test integration_test/round9_device_test.dart -d emulator-5554 --flavor prod --no-uninstall \
  --dart-define=QA_DARK=$DARK ${NAME:+--plain-name "$NAME"} > "$OUT/test.log" 2>&1
echo "test exit $?"
for f in $(adb shell run-as $APP ls code_cache/qa 2>/dev/null | tr -d '\r'); do
  adb exec-out run-as $APP cat "code_cache/qa/$f" > "$OUT/$f"
done
if adb shell dumpsys notification --noredact 2>/dev/null | grep -q "pkg=$APP user.*channel=quick_actions"; then
  echo "notif: quick actions posted by default (channel quick_actions)"
else
  echo "notif: quick actions NOT posted"
fi
adb shell cmd statusbar expand-notifications
sleep 2
adb exec-out screencap -p > "$OUT/notification_shade${DARK:+_$DARK}.png"
adb shell cmd statusbar collapse
grep -E "^\[r9\]|All tests passed|Some tests failed|FAILED|^[0-9:]+ \+[0-9]+.*(-[0-9]+)?:" "$OUT/test.log" | tail -120
