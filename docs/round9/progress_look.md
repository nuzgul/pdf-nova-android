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

## #30 Richer background — done (previews reviewed by eye; no device check)
- `decor.dart`: new primitives `_rings` (concentric, fading), `_split` (ring in gapped arcs), `_ticks` (dial ticks), `_fan`
  (hairlines whose length swells and ebbs), `_flow` (bundle of 2-3 parallel long curves), a neutral grey for line work
  (`textTertiary`), overlapping "lens" discs, an accent-red arc + bead (2 per main tab). Home / Tools are the richest, Files
  and Settings keep to the edges, `workflow` (every tool screen) stays corner-only. No stars / sparkles / document icons.
- Previews: `docs/round9/look/old_*.png` (before) and `new_*.png` (after): home, tools, files, settings, workflow x light, dark,
  bare and `_ui` (behind sample cards), 412x915 logical at dpr 2. Re-make: `R9LOOK=docs/round9/look R9LOOK_PREFIX=new flutter test test/widget/r9_look_snap_test.dart`.
- Readability: worst-0.5 %-pixel contrast of textSecondary, old vs new renders: home light 7.78 / 7.78, dark 9.22 / 9.21; tools 7.96 / 7.94,
  9.67 / 9.48; files 7.94 / 7.89, 9.60 / 9.49; settings 8.33 / 8.32, 9.89 / 9.88; workflow 8.24 / 8.24, 10.09 / 10.07 (the busiest pixels
  are the soft glows, unchanged). `r9_look_test.dart` keeps primary >= 7:1, secondary >= 4.5:1 there.
- Share of pixels the background touches (host render): light home 24.9 %, tools 19.2 %, files 21.9 %, settings 13.7 %, workflow 11.9 %;
  dark 13.2 / 10.2 / 9.6 / 2.9 / 4.4 %. The tool background stays the quietest (test asserts workflow < home, tools and < 20 %).

## #31 Motion — done
- Only the main tabs move: home / tools = the orbit ring turns (60 s) + a pair of long hairlines drifts (34 s); files / settings = the orbit
  only. The old "breathing" discs and the floating ring are gone (`_Motion.breathe` deleted). `workflow` / `banner` have no moving shape, so
  `PdfNovaDecor` starts no timer for them (`_wanted` needs at least one moving shape) even when motion is forced on.
- Unchanged guards (r5): reduced motion / accessible navigation, battery saver, app in background, jank, TickerMode (route not visible).
  Moving layers = own RepaintBoundary + Transform only; static layers `CustomPaint(isComplex: true)`, `shouldRepaint` false.

## #36 Performance — proven headless, not profiled on a device
- `test/widget/r9_look_test.dart`: 8 s (160 ticks) of main-tab motion -> static layer painted 1x, moving layers 2x (once each), screen content
  above 1x; a deliberate repaint of the content is detected (2x) and does not re-record the background. Workflow style: no timer, no
  Transform, `hasScheduledFrame` false after 3 s. Reduced motion and TickerMode-off: activeCount 0, no frames scheduled.
- Host numbers (flutter_tester, software raster, so only relative): build + paint per 50 ms motion tick about 1.9 ms; one full-screen
  background picture at dpr 2.625 incl. read-back: home 12-16 ms, tools 10-16, files 10-16, settings 6-10, workflow 6-9 (first frame only; cached after).
  Old vs new on the same host (3 rounds x 10 raster+read-back, dark, dpr 2.625): home old 9.7-15.7 ms vs new 19.2-23.9 ms; workflow old 5.1-7.6 ms vs
  new 9.4-14.1 ms. So the richer static picture costs roughly 1.5-2x more to rasterise (software, noisy). It is recorded once and sits on its own
  layer, so the cost is per repaint of that layer, not per frame, but whether the GPU re-tessellates it every composited frame (Impeller) is NOT
  measured: if a phone shows jank, the existing jank guard (more than 10 % slow frames in 2 s) already switches the motion off for the session.
- `perf_budget_test.dart` (static layer repaints 0 in 1 s) and `r5_ui_test.dart` (background motion group) still pass; the r5 reduced-motion test now uses
  `home` (workflow no longer moves at all).
- Not done: frame timing on a real phone / emulator (not allowed in this round).
