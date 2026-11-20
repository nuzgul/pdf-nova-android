#!/usr/bin/env bash
# Installs an APK over adb; on HyperOS (Xiaomi) the "Installer via USB" dialog that appears is confirmed by tapping its
# "Installer" button at INSTALL_TAP (default "310 2106": the Redmi Note 13 in portrait) — the owner allows this on the test
# phones. No uiautomator: it would switch the app's accessibility semantics on and skew the measurements.
#   tool/perf/install_apk.sh <apk> <adb serial>   (DEVICE_USER=0: only the main user, e.g. the S24 with Dual App / Secure Folder)
set -uo pipefail
export PATH="/c/dev/android-sdk/platform-tools:$PATH" MSYS_NO_PATHCONV=1
apk=$(cygpath -m "$1" 2>/dev/null || echo "$1"); dev=$2
for attempt in 1 2 3; do # HyperOS sometimes ignores the first tap: the dialog then times out and refuses
  adb -s "$dev" install ${DEVICE_USER:+--user "$DEVICE_USER"} -r "$apk" > "${TMPDIR:-/tmp}/install_$$.log" 2>&1 &
  pid=$!
  while kill -0 $pid 2>/dev/null; do
    if adb -s "$dev" shell dumpsys window 2>/dev/null | grep -m1 mCurrentFocus | grep -q AdbInstallActivity; then
      sleep 1; adb -s "$dev" shell input tap ${INSTALL_TAP:-310 2106}; sleep 2
    fi
    sleep 0.3
  done
  wait $pid
  out=$(tail -1 "${TMPDIR:-/tmp}/install_$$.log"); rm -f "${TMPDIR:-/tmp}/install_$$.log"
  echo "$out"
  case "$out" in *Success*) exit 0 ;; *USER_RESTRICTED*) continue ;; *) exit 1 ;; esac
done
exit 1
