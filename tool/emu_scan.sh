#!/usr/bin/env bash
# Restarts the Paperly_API35 emulator (the AVD kept its pre-rename name) with a document in front of its back camera, boots, unlocks (PIN 1234) and
# grants the camera permission, so integration_test/scanner_device_test.dart can scan it.
#
#   tool/emu_scan.sh <poster.png|jpg> [imagefile|wall|table]
#
#   imagefile  (default) `-camera-back imagefile:<file>`: the camera shows a still image, no scene. The emulator
#              (37.1.11) hands the file to the camera UNROTATED and the app's upright 3:4 frame is the LEFT 3:4
#              of it (measured with a lettered grid: a 1280x960 file shows its x=0..720 columns, full height, A
#              top-left). So this script writes <TMPDIR>/emu_poster.png: a 1280x960 canvas whose left 720x960 is
#              the poster upright (EXIF orientation applied), scaled to COVER it and centre-cropped (a letterbox
#              margin would be a straight edge the detector takes for a page side), and passes that. A poster
#              point (u, v) (normalised, upright, poster pw x ph) lands in the app's upright frame at
#              ((u*pw*k - ox) / 720, (v*ph*k - oy) / 960), k = max(720/pw, 960/ph), (ox, oy) the centred crop offset.
#              ZOOM=<z> (< 1) shrinks that 720x960 picture by z, centred; around it its border pixels are smeared
#              outward and fade into a heavy blur (no seam, no straight edge): the scanner's cover-fitted preview shows only
#              the middle ~80 % of the frame width on a 20:9 phone, so a page that fills the frame has corners the
#              user cannot see. When <poster>.json has a "truth" quad, the script writes it mapped into the app's
#              upright frame to <TMPDIR>/emu_poster_truth.json.
#   wall       `-camera-back virtualscene -virtualscene-poster wall=<file>`: the poster on the scene's vertical
#              plane (the TV screen in Toren1BD). On this host the slot renders as a checkerboard placeholder for
#              every image, the SDK's default poster.png included, with both the default and swiftshader_indirect
#              GPU backends: not usable here. Swap it at runtime with `adb emu virtualscene-image wall <file>`.
#   table      the scene's horizontal plane (size 1 1); the scene camera does not look down at it.
#
# Measured on this AVD (hw.camera.back=emulated, 1080x2400): sensor orientation 90°, the emulated camera's output
# sizes are 320x240 .. 1280x720, 1280x960 (dumpsys media.camera), so CameraX gets 1280x960 for the ImageAnalysis
# stream, the preview and the capture JPEG, with and without the vendored plugin's 1280x960 analysis bound (the
# bound only matters on hardware whose sensor is bigger).
#
# Env: GPU=swiftshader_indirect (or angle_indirect) adds -gpu; ZOOM (imagefile, see above); AVD, PIN, APP, TMPDIR
# override the defaults.
# Then: flutter test integration_test/scanner_device_test.dart -d emulator-5554 --flavor prod --no-uninstall
# and pull the results: adb exec-out run-as com.pdfnova.app cat code_cache/qa/scan_live.png > scan_live.png
set -euo pipefail
SDK=${ANDROID_SDK_ROOT:-/f/dev/android-sdk}
AVD=${AVD:-Paperly_API35}
PIN=${PIN:-1234}
APP=${APP:-com.pdfnova.app}
[ $# -ge 1 ] || { sed -n 2,35p "$0"; exit 2; }
POSTER=$(cygpath -w "$(realpath "$1")" 2>/dev/null || realpath "$1") # emulator.exe wants a Windows path
MODE=${2:-imagefile}
export PATH="$SDK/platform-tools:$SDK/emulator:$PATH"
GPU_ARGS=(); [ -n "${GPU:-}" ] && GPU_ARGS=(-gpu "$GPU") # e.g. GPU=swiftshader_indirect

case $MODE in
  wall | table) CAM=(-camera-back virtualscene -virtualscene-poster "$MODE=$POSTER") ;;
  imagefile)
    CANVAS=${TMPDIR:-/tmp}/emu_poster.png
    ZOOM=${ZOOM:-1} python - "$(realpath "$1")" "$CANVAS" <<'PY'
import sys, os, json
import numpy as np
from PIL import Image, ImageOps, ImageFilter
src = Image.open(sys.argv[1])
im = ImageOps.exif_transpose(src).convert('RGB')  # benchmark JPEGs carry EXIF 6
pw, ph = im.size
# Cover, not letterbox: a grey margin inside the frame is a perfect straight edge the detector takes for a side.
im = ImageOps.fit(im, (720, 960), method=Image.LANCZOS)
k = max(720 / pw, 960 / ph); cx, cy = (pw * k - 720) / 2, (ph * k - 960) / 2
z = float(os.environ['ZOOM']); sw, sh, ox, oy = 720, 960, 0, 0
if z < 1:
    small = im.resize((round(720 * z), round(960 * z)), Image.LANCZOS)
    sw, sh = small.size; ox, oy = (720 - sw) // 2, (960 - sh) // 2
    pad = np.pad(np.asarray(small), ((oy, 960 - sh - oy), (ox, 720 - sw - ox), (0, 0)), mode='edge').astype(np.float32)
    blur = np.asarray(Image.fromarray(pad.astype(np.uint8)).filter(ImageFilter.GaussianBlur(40)), dtype=np.float32)
    yy, xx = np.mgrid[0:960, 0:720]  # distance outside the poster: its border pixels smeared outward, fading into a blur
    d = np.maximum(np.maximum(ox - xx, xx - (ox + sw - 1)), np.maximum(oy - yy, yy - (oy + sh - 1))).clip(0, None)
    w = (d / 24).clip(0, 1)[..., None]
    im = Image.fromarray((pad * (1 - w) + blur * w).round().astype(np.uint8))  # no seam, no straight edge
c = Image.new('RGB', (1280, 960), (96, 96, 96)); c.paste(im, (0, 0)); c.save(sys.argv[2])
js = os.path.splitext(sys.argv[1])[0] + '.json'
if os.path.exists(js) and 'truth' in json.load(open(js)):
    m = [[((u * pw * k - cx) / 720 * sw + ox) / 720, ((v * ph * k - cy) / 960 * sh + oy) / 960] for u, v in json.load(open(js))['truth']]
    json.dump({'poster': os.path.basename(sys.argv[1]), 'zoom': z, 'truth': m}, open(os.path.join(os.path.dirname(sys.argv[2]), 'emu_poster_truth.json'), 'w'))
    print('truth in the upright frame', ' '.join('(%.4f, %.4f)' % tuple(p) for p in m))
PY
    CAM=(-camera-back "imagefile:$(cygpath -w "$CANVAS" 2>/dev/null || echo "$CANVAS")") ;;
  *) echo "unknown mode $MODE (wall|table|imagefile)" >&2; exit 2 ;;
esac

# Stop the running emulator (any AVD on the default port) and wait until adb forgets it.
if adb devices | grep -q '^emulator-'; then
  adb -s emulator-5554 emu kill >/dev/null 2>&1 || true
  for _ in $(seq 1 30); do adb devices | grep -q '^emulator-' || break; sleep 1; done
fi
LOG=${TMPDIR:-/tmp}/emu_scan.log
echo "starting $AVD: ${CAM[*]} (log $LOG)"
# -no-metrics -crash-report-mode never: a crash-consent dialog from an earlier run would otherwise block the boot.
nohup emulator -avd "$AVD" -no-snapshot-save -no-boot-anim -no-metrics -crash-report-mode never "${GPU_ARGS[@]}" "${CAM[@]}" >"$LOG" 2>&1 &

adb wait-for-device
for _ in $(seq 1 120); do
  [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ] && break
  sleep 2
done
sleep 5 # the keyguard appears a moment after boot_completed

# Unlock: wake, dismiss the lock screen, type the PIN. Idempotent when already unlocked.
unlocked() { adb shell dumpsys window 2>/dev/null | grep -q 'isKeyguardShowing=false'; }
for _ in 1 2 3; do
  unlocked && break
  adb shell input keyevent KEYCODE_WAKEUP
  sleep 1
  adb shell input keyevent 82
  sleep 1
  adb shell input swipe 540 1900 540 500 300
  sleep 1.5
  adb shell input text "$PIN"
  adb shell input keyevent 66
  sleep 2
done
unlocked || { echo "still locked, see $LOG" >&2; exit 1; }

# The scanner asks for the camera permission at runtime; grant it so the test never sees the system dialog.
if adb shell pm list packages | grep -q "^package:$APP$"; then
  adb shell pm grant "$APP" android.permission.CAMERA || true
fi
echo "ready: $AVD unlocked, back camera = ${CAM[*]}"
