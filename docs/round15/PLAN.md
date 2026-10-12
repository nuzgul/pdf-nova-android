# Round 15 — plan: faster scanning, then clean-up and optimisation (2026-10-12)

Request: `OWNER_REQUEST.md`. Stop line 90 % weekly (78 % at start). No APK for the owner; emulator builds are fine.

## Where the scan time goes (code read, 2026-10-12; to be measured)
1. Shutter → "Detecting page…" → crop screen: `preparePhoto` (`scan_processing.dart _prepare`, one isolate) decodes the
   FULL camera JPEG in pure Dart (`img.decodeImage`, 9–12 MP), rotates it upright (full size), box-shrinks it to the
   2000-px working copy, detects (560 px), refines (2000 px), then encodes the working copy as JPEG in pure Dart.
   PC: ≈ 2.2 s (HANDOFF); the phone is likely slower.
2. Review: previews (`scanPreviewProvider`, 1200 px) and the quality check (`assessScanPhoto`, 800 px) already read the
   2000-px working copy, but each decodes it again in pure Dart.
3. Export (`scan_export_screen.dart` → `processScan`): every page decodes the full original again in pure Dart, then
   warp → clean-up → filter → sharpen → JPEG encode at 2339 px (PC ≈ 3.3 s a page).

## Order
1. Measure: host profile (`scan_perf_test`), then the emulator (x86_64, real camera path) for capture → crop screen.
2. Native decode for the capture path: Android decodes the photo at the working size (inSampleSize + EXIF rotation +
   scale) and writes the working JPEG natively; Dart gets the pixels and runs the same detector + refinement. The
   pure-Dart path stays as the fallback (tests, non-Android, errors).
3. Export / previews: native decode where it removes a pure-Dart full-size decode; keep the processing identical.
4. Clean-up: unused dependencies, dead files / assets, APK size (`--analyze-size`), only what is proven unused.
5. Verify: scanner suites (no detection regressions), emulator timings before / after, docs.
