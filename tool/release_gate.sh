#!/usr/bin/env bash
# Release gate (round 23): one command before every release. Exit 0 = ship-able; exit 1 = a check or a budget broke.
# Git Bash, from the project root:
#   tool/release_gate.sh                       host: analyze, full suite (RUNS times, 0 flakes allowed), wall-clock budgets alone, fuzz corpus
#   DEVICE=9dabaeae tool/release_gate.sh       + phone budgets: cold start, 0 dropped frames over 500 pages, peak memory,
#                                                APK size (builds a release QA APK and a profile test app)
# DEVICE_USER=0 installs for the main user only (S24: Dual App / Secure Folder users).
# Budgets (override by env): COLD_START_MS=700  PEAK_MB=250 (in integration_test/baseline_test.dart)  APK_MB=95.
# On HyperOS each USB install waits for a tap on "Installer" (docs/HANDOFF.md: the owner allows tapping it).
set -uo pipefail
export PATH="/c/flutter/bin:/c/dev/android-sdk/platform-tools:$PATH"
export MSYS_NO_PATHCONV=1
RUNS=${RUNS:-1}
COLD_START_MS=${COLD_START_MS:-700}
APK_MB=${APK_MB:-95}
LOG=${LOG:-build/release_gate}
mkdir -p "$LOG"
failures=()
step() { echo "== $*"; }
fail() { echo "FAIL: $*"; failures+=("$*"); }

step "1/5 flutter analyze"
if flutter analyze >"$LOG/analyze.log" 2>&1 && grep -q "No issues found" "$LOG/analyze.log"; then echo "analyze clean"; else fail "flutter analyze (see $LOG/analyze.log)"; fi

step "2/5 full host suite x$RUNS (fuzz corpus runs in step 3)"
[ -f build/native_assets/windows/pdfium.dll ] || fail "host PDFium missing (build/native_assets/windows/pdfium.dll): PDF tests would be skipped"
for i in $(seq 1 "$RUNS"); do
  if flutter test --exclude-tags "fuzz || perf" -r compact >"$LOG/suite_$i.log" 2>&1; then
    echo "run $i: $(tr '\r' '\n' < "$LOG/suite_$i.log" | grep -oE '[0-9:]+ \+[0-9]+ ~[0-9]+: All (other )?tests passed' | tail -1)"
  else
    fail "suite run $i: $(grep -o '+[0-9]* ~[0-9]* -[0-9]*' "$LOG/suite_$i.log" | tail -1) (see $LOG/suite_$i.log)"
  fi
done

step "2b/5 wall-clock budgets alone (perf tag: UI freeze during conversions, edge detection fps, AI index / tool search)"
if flutter test --tags perf --concurrency=1 -r compact >"$LOG/perf.log" 2>&1; then echo "perf budgets: $(tr '\r' '\n' < "$LOG/perf.log" | grep -oE '\+[0-9]+: All tests passed' | tail -1)"; else fail "perf budgets (see $LOG/perf.log)"; fi

step "3/5 fuzz corpus (PDF, images, Office, txt: truncated / mutated / malicious)"
if flutter test test/fuzz -r expanded >"$LOG/fuzz.log" 2>&1; then grep "fuzz:" "$LOG/fuzz.log" | cut -c1-160; else fail "fuzz corpus (see $LOG/fuzz.log)"; fi

if [ -n "${DEVICE:-}" ]; then
  [ -f android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java ] && grep -q integration_test android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java && rm android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java
  step "4/5 release QA APK: size and cold start on $DEVICE"
  if flutter build apk --release --flavor qa --target-platform android-arm64 --obfuscate --split-debug-info=build/symbols \
      --dart-define=PDFNOVA_API_BASE_URL=https://pdf-nova-api.paperly-api-worker.workers.dev --dart-define=PDFNOVA_AI_MAX_CHARS=9000 \
      --dart-define-from-file=config/firebase_qa.json >"$LOG/build.log" 2>&1; then
    apk=build/app/outputs/flutter-apk/app-qa-release.apk
    mb=$(( $(stat -c %s "$apk") / 1048576 ))
    echo "APK ${mb} MB (budget ${APK_MB})"; [ "$mb" -le "$APK_MB" ] || fail "APK ${mb} MB > ${APK_MB} MB"
    tool/perf/install_apk.sh "$apk" "$DEVICE" | grep -q Success || fail "install on $DEVICE"
    tool/perf/cold_start.sh "$DEVICE" > "$LOG/cold_start.log"
    med=$(awk '/^median/ {print $2}' "$LOG/cold_start.log")
    echo "$(head -1 "$LOG/cold_start.log") -> median $med (budget $COLD_START_MS)"
    [ "${med:-99999}" -lt "$COLD_START_MS" ] || fail "cold start median ${med} ms >= ${COLD_START_MS} ms"
  else
    fail "release QA build (see $LOG/build.log)"
  fi
  step "5/5 phone budgets: 500-page scroll (0 dropped frames), 150-page open / save / OCR, peak memory"
  # drive.sh confirms HyperOS's install dialog while it has focus (as tool/perf/install_apk.sh does). After a signing-key
  # switch (the release APK above) the first install is a fresh one, whose dialog sometimes ignores automatic taps.
  if tool/perf/drive.sh "$DEVICE" "$LOG/device.log" integration_test/baseline_test.dart --dart-define=PDFNOVA_BUDGETS=true ${DEVICE_USER:+--device-user="$DEVICE_USER"} \
      && grep -q "All tests passed" "$LOG/device.log"; then
    grep "BASELINE" "$LOG/device.log" | sed 's/.*BASELINE/BASELINE/' | cut -c1-220
  else
    grep "BASELINE\|Expected\|Actual\|Which\|reason" "$LOG/device.log" | cut -c1-220
    fail "phone budgets (see $LOG/device.log)"
  fi
  git checkout -- lib/l10n/generated 2>/dev/null # the build rewrites line endings
else
  step "4-5/5 phone budgets skipped (set DEVICE=<adb serial>)"
fi

if [ ${#failures[@]} -eq 0 ]; then echo "RELEASE GATE: PASS"; exit 0; fi
echo "RELEASE GATE: FAIL (${#failures[@]})"; printf ' - %s\n' "${failures[@]}"; exit 1
