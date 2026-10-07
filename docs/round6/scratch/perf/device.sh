#!/usr/bin/env bash
# perf worker, round 6: device runs under the shared emulator lock.
#  A. baseline lib (swap.sh before): startup trace x4 + cold start x5, perf_test (profile) + tab screenshots
#  B. my lib (swap.sh after): same, then large_pdf_test (profile)
#  C. size: flutter build apk --release --flavor qa --target-platform android-arm64 --analyze-size (+ HANDOFF defines)
export PATH="/f/dev/flutter/bin:/f/dev/android-sdk/platform-tools:$PATH"
SP="C:/Users/NazGouL/AppData/Local/Temp/claude/F--claude/abd076c3-a40e-4874-8cde-340314780a22/scratchpad/r6"
P="$SP/perf"
OUT="$P/dev"
mkdir -p "$OUT"
LOCK="$SP/emulator.lock"
PHASES="${PHASES:-A B C}"
waited=0
until mkdir "$LOCK" 2>/dev/null; do
  echo "waiting for lock $(date +%T)"; sleep 30; waited=$((waited+30))
  if [ $waited -ge 2400 ]; then echo "LOCK TIMEOUT"; exit 3; fi
done
echo "perf $(date)" > "$LOCK/owner"
echo "LOCK TAKEN $(date +%T)"
STARTED=0
SWAPPED=0
cleanup() {
  [ $SWAPPED = 1 ] && bash "$P/swap.sh" after
  [ $STARTED = 1 ] && adb -s emulator-5554 emu kill
  cd /f/claude/paperly && grep -q integration_test android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java 2>/dev/null && rm -f android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java
  rm -f "$LOCK/owner"; rmdir "$LOCK"; echo "LOCK RELEASED $(date +%T)"
}
trap cleanup EXIT
if ! adb devices | grep -qE "emulator-5554[[:space:]]+device"; then
  (/f/dev/android-sdk/emulator/emulator.exe -avd Paperly_API35 -no-snapshot-save -no-boot-anim > "$OUT/avd.txt" 2>&1 &)
  STARTED=1
  adb wait-for-device
  until adb shell getprop sys.boot_completed 2>/dev/null | grep -q 1; do sleep 3; done
  echo "EMULATOR BOOTED $(date +%T)"; sleep 20
  adb shell input keyevent 82; sleep 1; adb shell input text 1234; adb shell input keyevent 66; sleep 3
fi
adb shell settings put global window_animation_scale 1 >/dev/null 2>&1
cd /f/claude/paperly
PKG=com.pdfnova.app

startup() { # $1 = tag
  for i in 0 1 2 3; do
    flutter run --profile --flavor prod -d emulator-5554 -t lib/main.dart --trace-startup > "$OUT/startup_$1_$i.txt" 2>&1
    cp build/start_up_info.json "$OUT/startup_$1_$i.json" 2>/dev/null
    adb shell am force-stop $PKG; sleep 2
  done
  for i in 1 2 3 4 5; do
    adb shell am force-stop $PKG; sleep 2
    adb shell am start -W -S -n $PKG/.MainActivity 2>&1 | grep -E "TotalTime|WaitTime" | tr '\n' ' ' >> "$OUT/coldstart_$1.txt"; echo >> "$OUT/coldstart_$1.txt"
    sleep 4
  done
  adb shell am force-stop $PKG
}

perfrun() { # $1 = tag
  adb shell rm -rf /sdcard/Android/data/$PKG/files/qa
  flutter drive --profile --flavor prod -d emulator-5554 --driver=test_driver/integration_test.dart --target=integration_test/perf_test.dart > "$OUT/perf_$1.txt" 2>&1
  cp build/integration_response_data.json "$OUT/perf_$1.json" 2>/dev/null
  rm -rf "$OUT/shots_$1"; adb pull /sdcard/Android/data/$PKG/files/qa "$OUT/shots_$1" > /dev/null 2>&1
  grep -E "PERF|passed|failed|Exception" "$OUT/perf_$1.txt" | head -40
}

if echo "$PHASES" | grep -q A; then
  echo "A baseline $(date +%T)"
  bash "$P/swap.sh" before; SWAPPED=1
  startup before
  perfrun before
  bash "$P/swap.sh" after; SWAPPED=0
fi
if echo "$PHASES" | grep -q B; then
  echo "B mine $(date +%T)"
  startup after
  perfrun after
  adb shell rm -rf /sdcard/Android/data/$PKG/files/qa
  flutter drive --profile --flavor prod -d emulator-5554 --driver=test_driver/integration_test.dart --target=integration_test/large_pdf_test.dart > "$OUT/large.txt" 2>&1
  cp build/integration_response_data.json "$OUT/large.json" 2>/dev/null
  rm -rf "$OUT/shots_large"; adb pull /sdcard/Android/data/$PKG/files/qa "$OUT/shots_large" > /dev/null 2>&1
  grep -E "LARGE|passed|failed|Exception|Expected|Actual" "$OUT/large.txt" | head -40
fi
if echo "$PHASES" | grep -q C; then
  echo "C size $(date +%T)"
  grep -q integration_test android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java 2>/dev/null && rm -f android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java
  flutter build apk --release --flavor qa --target-platform android-arm64 --analyze-size \
    --dart-define=PDFNOVA_API_BASE_URL=https://pdf-nova-api.paperly-api-worker.workers.dev --dart-define=PDFNOVA_AI_MAX_CHARS=9000 \
    --dart-define=PDFNOVA_ADMOB_REWARDED_ID=ca-app-pub-3940256099942544/5224354917 \
    --dart-define=PDFNOVA_ADMOB_INTERSTITIAL_ID=ca-app-pub-3940256099942544/1033173712 \
    --dart-define=PDFNOVA_ADMOB_NATIVE_ID=ca-app-pub-3940256099942544/2247696110 > "$OUT/size.txt" 2>&1
  ls -la build/app/outputs/flutter-apk/ >> "$OUT/size.txt" 2>&1
  cp build/app/outputs/flutter-apk/app-qa-release.apk "$OUT/size-analyze.apk" 2>/dev/null
  tail -60 "$OUT/size.txt"
fi
echo "DONE $(date +%T)"
