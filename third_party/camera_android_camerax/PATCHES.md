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

To re-apply on a newer upstream version: copy the package again, then port the three hunks marked `PDF NOVA patch`.
