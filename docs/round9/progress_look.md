# Round 9 — agent "look" progress (items 19, 30, 31, 36)

Owner words: `docs/round9/OWNER_REQUEST.md` items 19, 30, 31, 36. Files owned: `assets/intro/*`, `PdfNovaVideoIntro` (brand_mark.dart),
`lib/core/design_system/decor.dart` (the background family lives there, not in surfaces.dart), their tests.

## #19 Startup intro 2.75 s — done
- Both videos re-cut from the owner's originals in Downloads (`PDF_Nova_app_opening_animation_20261005002856.mp4` light,
  `PDF_NOVA_animation_sequence_20261004234533.mp4` dark) with ffmpeg 8.1.1 (WinGet Gyan.FFmpeg):
  `-ss 0 -t 2.75 -an -c:v libx264 -profile:v main -level 3.1 -pix_fmt yuv420p -crf 20 -r 24 -movflags +faststart`.
  ffprobe: light 2.750000 s / 66 frames / 216,804 B, dark 2.750000 s / 66 frames / 230,085 B, both h264 Main 720x1280, no audio stream.
  SSIM against the previous 3.5 s assets over the shared 2.75 s: 0.996 (light) / 0.996 (dark).
- `PdfNovaVideoIntro.length` = 2.75 s, `fade` = 280 ms; backstop timer 2.75 s (was 3.5 + 0.5); the "not ready" guard is 2.75 s
  too (was 3 s). Volume 0 + `mixWithOthers` unchanged. Plays once per cold start: the done flag lives in `_PdfNovaAppState`
  (app.dart, above the navigator), proven by the real-app test.
- Tests: `test/widget/video_intro_test.dart` (fake `VideoPlayerPlatform`): crossfade starts at 2.75 s, backstop at 2.75 s when
  playback stalls, muted + mixWithOthers + asset by theme, tap skips, shipped mp4s are 2.75 s without an audio track, and the real
  `PdfNovaApp` creates exactly one player across theme change, navigation and background/resume.

## #30 #31 #36 Background, motion, performance
- See the sections below (filled in as the work lands).
