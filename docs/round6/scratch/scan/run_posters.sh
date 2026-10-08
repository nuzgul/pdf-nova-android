#!/usr/bin/env bash
# Scanner device retest (round 6): for each poster, restart the emulator with it in front of the camera
# (tool/emu_scan.sh imagefile, ZOOM so the page lies inside the visible preview), run the live scan with auto-capture
# and the readability OCR, pull the evidence into r6/scan/dev/<poster>/. Caller holds the emulator lock.
# usage: run_posters.sh poster...   (names of r4/posters/<name>.jpg)
# Env (round 8): P = poster folder, OUT = evidence folder, DEFINES = extra flutter test args (e.g.
# "--dart-define=QA_DARK=true"), OBJECT_<poster>=finger|pen passes SCAN_OBJECT for that poster.
set -u
export PATH="/f/dev/flutter/bin:/f/dev/android-sdk/platform-tools:$PATH"
SP=/c/Users/NazGouL/AppData/Local/Temp/claude/F--claude/abd076c3-a40e-4874-8cde-340314780a22/scratchpad
P=${P:-$SP/r4/posters}
OUT=${OUT:-$SP/r6/scan/dev}
cd /f/claude/paperly
for name in "$@"; do
  D=$OUT/$name; mkdir -p "$D"
  content=$(python -c "import json,sys; print(json.load(open(sys.argv[1])).get('content') or '')" "$P/$name.json")
  echo "=== $name (content ${content:-none}) $(date +%T)"
  ZOOM=${ZOOM:-0.8} TMPDIR="$(cygpath -m "$D")" bash tool/emu_scan.sh "$P/$name.jpg" imagefile > "$D/emu.log" 2>&1 || { echo "emu_scan failed"; tail -5 "$D/emu.log"; continue; }
  # the APK may be installed only now (first run): grant the camera again after the test installs it
  adb shell pm grant com.pdfnova.app android.permission.CAMERA 2>/dev/null
  adb shell run-as com.pdfnova.app rm -rf code_cache/qa 2>/dev/null # no evidence left from the previous poster
  flutter test integration_test/scanner_device_test.dart -d emulator-5554 --flavor prod --no-uninstall \
    --dart-define=SCAN_AUTO=true --dart-define=SCAN_CONTENT="$content" --dart-define=SCAN_OBJECT="$(eval echo \${OBJECT_$name:-})" ${DEFINES:-} \
    > "$D/test.log" 2>&1
  echo "test exit $?"
  for f in scan_out.jpg scan_photo.jpg scan_live.png scan_crop.png scan_review.png scan_review_removed.png scan_export.png scan_saved.png scan_view.jpg; do
    adb exec-out run-as com.pdfnova.app cat "code_cache/qa/$f" > "$D/$f" 2>/dev/null
  done
  grep -E "AUTO-CAPTURE|NO AUTO|live quad|crop quad|READABILITY|processed page|OBJECTS|QUALITY|OCR switch|SAVED|All tests passed|Some tests failed|\[E\]" "$D/test.log" | sed 's/^/  /'
done
