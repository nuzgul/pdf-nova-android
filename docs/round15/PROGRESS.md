# Round 15 — progress (faster scanning, clean-up, optimisation)

Request: `OWNER_REQUEST.md`; plan: `PLAN.md`. Weekly usage 79 % at start (stop line 90 %).

## Baseline (host, `scan_perf_test` "capture → PDF stage profile", 12 MP photo, JIT, PC loaded by the emulator)
After the shutter (`preparePhoto`): decode 2731 ms (43 %), upright + resize 491 (8 %), detect 1272 (20 %), refine
1332 (21 %), working-JPEG encode 584 (9 %) = 6412 ms. Review preview 2745 ms, quality check 1432 ms. Export per page
8668 ms, of which the full-size decode 2324 ms (27 %); the rest is warp / clean-up / filter / sharpen / encode.
→ about 60 % of the wait after the shutter was pure-Dart image decode / resize / encode.

## Changes
1. **Camera photo capped at ~12 MP** (vendored CameraX plugin, PATCHES.md #2): `ResolutionPreset.max` let CameraX
   use its slow high-resolution sizes for the photo, i.e. 8160 × 6120 on a 50 MP sensor like the S24 FE's (4× the
   decode work and memory of 12 MP, slower shutter). ImageCapture is now bounded at 4096 × 3072 (4:3, normal capture
   rate): 300-DPI A4 needs 3508 px. Preview and analysis unchanged.
2. **Native decode** (`ScanImages.kt`, channel `scanDecode`; `decodeScanNative` in scan_processing.dart): Android
   decodes the JPEG (libjpeg-turbo, DCT-scaled `inSampleSize`), applies EXIF, scales, writes the working JPEG, and
   returns packed RGB. Used after the shutter (`prepareDecoded`: detection + refinement only), for review previews
   (`processScanFile`), the quality check (`assessScanFile`) and the export (`processScanFile[UnlessBlank]`, bounded
   at 4096 px). The pure-Dart path stays as the automatic fallback (non-Android, decoder error, out of memory) and is
   what the host tests run (`_prepare` now = decode + `_findPage`; results unchanged: 73 / 73 scanner tests pass).
3. QA / debug builds log `[scan] takePicture N ms`, `[scan] prepared in N ms (native decode N ms | Dart decode)` and
   `[scan] export page N ms` (logcat tag flutter; `print`, numbers only: release builds silence `debugPrint` on
   purpose, bootstrap.dart `quietReleaseLogs`).
4. **Camera frames the scanner drops are no longer copied** (vendored plugin patch 3, `AndroidCameraCameraX.wantsFrame`):
   the plugin copied every 1280 × 960 YUV frame (~1.8 MB, ~30 a second) to Dart, and the scanner analysed ~7 a second.
   The scanner's gate (`_wantsFrame`: not analysing / capturing / in Google, ≥ 150 ms since the last analysed frame)
   lets the plugin close the others before their planes are fetched; the analysis cadence is unchanged.
   Emulator, scanner open on a static scene, 10 s: before 23 Java GCs, 678 MB of large objects freed.

## Clean-up / optimisation audit
- Dependencies: every package in pubspec.yaml is imported by the app (the vendored camera plugin is the platform
  implementation). Dart files: none unreferenced (round 13 already removed scanner leftovers).
- APK (93 MB arm64): libapp.so (Dart) 20.9 MB, ML Kit translation native lib 16.4 MB, Flutter engine 11.7 MB, ML Kit
  text recognition 11.1 MB, dex 12.7 MB, PDFium 6.4 MB, Tesseract + Leptonica 7.8 MB + eng/ara data 5.5 MB, fonts
  (Lato ×4 2.7 MB, Inter ×4 1.7 MB), intro videos 1.1 MB. Each powers a working feature (offline OCR must stay);
  the big install-size win is shipping an App Bundle (launch roadmap step 2).

## Measurements
- Old Dart path, same CPU (this PC), real 9 MP phone photo (aciclovir_box_on_white_table, 2252 × 4000):
  AOT-compiled package:image work (scratch benchmark): decode 780 ms + upright/resize 390 + work-JPEG encode 340 =
  ~1.5 s; `preparePhoto` warm (JIT): decode 690 + resize 126 + detect 380–500 + refine 515 + encode 175 ≈ 1.9 s →
  the stages the native path replaces are ~53 % of the wait after the shutter on this CPU.
- **A/B on the emulator** (QA release x86_64, fresh app process each run, gallery import of the same 9 MP photo, the
  app's camera restarting in parallel as in real use; QA flag file `qa_dart_decode` forces the old path):
  old Dart decoder 9037 / 8862 ms (decode 4174 / 4141, resize 701 / 483, detect 1240 / 1042, refine 1283 / 1367,
  work-JPEG encode 1418 / 1737) → native 4078 / 4294 ms (native 832 / 1699 ms = decode 115 / 782 at 1/2 scale,
  EXIF + turn 416 / 467, JPEG save 40 / 191, pixel copy 261 / 259; detect 1142 / 869, refine 1829 / 1564).
  **The wait after the shutter is ~53 % shorter (2.1× faster) on a 9 MP photo**, more on 12 MP, and the S24 FE no
  longer captures 50 MP photos (~4× the decode work). Detection + refinement (~2.5 s here) is now the main remaining
  cost. Export of one page (native decode) 5425 ms. Colours verified through the native path (review preview).
- Shutter capture on the emulator (its camera gives 1280 × 960 photos with an EXIF rotation): native 2012 ms
  (native 173 ms: decode 60, turn 65, JPEG 32, copy 16) vs Dart 3135 ms (decode 259, encode 554); upright photo and
  identical corners on both paths (a wrong outline on the hand-held card: the known object weakness, not a
  regression; round 14's Google switch is for that case).
- Frame gate (scanner open, static scene, 10 s): Java GCs 23 → 4, large objects freed 678 MB → 34 MB.

## Not changed (deliberately) / next candidates
- Detection + refinement and the export's warp / clean-up / filter / sharpen stages: tuned for quality over many
  rounds; speeding them up would change results. Candidates if the phone still feels slow: open the corner screen
  with the detected outline while refinement finishes in the background; export two pages in parallel isolates on
  phones with enough memory; warm up the native decoder's first call (EXIF parser class init ≈ 0.4 s on a cold
  emulator process).
- APK size: features, not dead weight (see the audit above); ship an App Bundle.

## Checks
- `flutter analyze` clean on the changed areas; scanner suites 73 / 73 (benchmark, processing, quality, edges,
  geometry, batch, colour, switch) + `native_photo_test` 1 / 1. Emulator: capture screen, live outline, frame gate,
  gallery import → corner screen → review preview (correct colours) → export, all with the new build. No APK for
  the owner (owner's rule); the phone check is open.
