#!/usr/bin/env bash
# `flutter drive` of an integration test on a phone in profile mode; on HyperOS the USB-install dialog is confirmed
# (as tool/perf/install_apk.sh does, at INSTALL_TAP) only until the test has connected, so nothing polls the phone
# while it measures.
#   tool/perf/drive.sh <adb serial> <log file> <integration_test/x_test.dart> [extra flutter drive args…]
set -uo pipefail
export PATH="/c/flutter/bin:/c/dev/android-sdk/platform-tools:$PATH"
dev=$1 log=$2 target=$3; shift 3
: > "$log"
(
  while ! grep -qE "Connected to Flutter application|Quitting" "$log" 2>/dev/null; do
    if MSYS_NO_PATHCONV=1 adb -s "$dev" shell dumpsys window 2>/dev/null | grep -m1 mCurrentFocus | grep -q AdbInstallActivity; then
      sleep 1; MSYS_NO_PATHCONV=1 adb -s "$dev" shell input tap ${INSTALL_TAP:-310 2106}; sleep 2
    fi
    sleep 0.5
  done
) &
tapper=$!
flutter drive --profile --flavor qa -d "$dev" --driver=test_driver/integration_test.dart --target="$target" \
  --dart-define-from-file=config/firebase_qa.json "$@" >> "$log" 2>&1
rc=$?
kill $tapper 2>/dev/null
git checkout -- lib/l10n/generated 2>/dev/null # the build rewrites their line endings
exit $rc
