#!/usr/bin/env bash
# Installs an APK over adb; on HyperOS (Xiaomi) the "Installer via USB" dialog that appears is confirmed by tapping its
# "Installer" button where uiautomator finds it (portrait or landscape) — the owner allows this on the test phones.
#   tool/perf/install_apk.sh <apk> <adb serial>
set -uo pipefail
export PATH="/c/dev/android-sdk/platform-tools:$PATH" MSYS_NO_PATHCONV=1
apk=$(cygpath -m "$1" 2>/dev/null || echo "$1"); dev=$2
adb -s "$dev" install -r "$apk" > "${TMPDIR:-/tmp}/install_$$.log" 2>&1 &
pid=$!
while kill -0 $pid 2>/dev/null; do
  if adb -s "$dev" shell dumpsys window 2>/dev/null | grep -m1 mCurrentFocus | grep -q AdbInstallActivity; then
    b=$(adb -s "$dev" shell "uiautomator dump /sdcard/u.xml >/dev/null 2>&1; cat /sdcard/u.xml" | grep -o 'text="Installer"[^>]*bounds="[^"]*"' | grep -o '\[[0-9,]*\]\[[0-9,]*\]' | sed 's/[^0-9]/ /g')
    if [ -n "$b" ]; then set -- $b; adb -s "$dev" shell input tap $(( ($1+$3)/2 )) $(( ($2+$4)/2 )); sleep 3; fi
  fi
  sleep 0.3
done
wait $pid; rc=$?
tail -1 "${TMPDIR:-/tmp}/install_$$.log"; rm -f "${TMPDIR:-/tmp}/install_$$.log"
exit $rc
