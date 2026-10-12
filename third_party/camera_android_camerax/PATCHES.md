# Vendored camera_android_camerax 0.7.4+8

Copied from the pub cache (`camera_android_camerax-0.7.4+8`, BSD-3 licence in `LICENSE`, unchanged `android/`
native code) and wired through `dependency_overrides` in the app's `pubspec.yaml`. Only `lib/src/android_camera_camerax.dart`
differs from upstream:

1. **ImageAnalysis resolution for `ResolutionPreset.max` / `ultraHigh` / `veryHigh`.** Upstream applies the preset's
   `ResolutionSelector` to Preview, ImageCapture *and* ImageAnalysis (`_presetResolutionSelector`, used at the three
   use-case constructors). With `max` that selector is `ResolutionStrategy.highestAvailableStrategy` +
   `preferHigherResolutionOverCaptureRate`, so the frame-callback stream was the full sensor YUV, copied to Dart on
   every frame. The patch adds `_analysisResolutionSelector` (`_getAnalysisResolutionSelector`): a 4:3 selector bounded
   at 1280x960, `closestLowerThenHigher` fallback, used only by `ImageAnalysis`. Preview and ImageCapture are unchanged.

2. **ImageCapture bounded at 4096x3072 (4:3) for `ResolutionPreset.max`** (round 15). Upstream's max selector allows
   CameraX's slow high-resolution sizes (`preferHigherResolutionOverCaptureRate`), so a 50 MP sensor could hand the
   scanner 8160x6120 photos. `_captureResolutionSelector` (`_getCaptureResolutionSelector`) bounds the photo at about
   12 MP, normal capture rate; used by both `ImageCapture` constructors. Preview keeps the preset selector.

3. **Frame gate for the image stream** (round 15): `AndroidCameraCameraX.wantsFrame` (static, null = every frame).
   When the app sets it, the analyzer closes the frames it does not want before `getPlanes()`, so their planes are
   never copied to Dart. The scanner sets it while open (`_wantsFrame`: not analysing, not capturing, ≥ 150 ms since
   the last analysed frame).

To re-apply on a newer upstream version: copy the package again, then port the three hunks marked `PDF NOVA patch`.
