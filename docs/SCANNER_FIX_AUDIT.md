# Scanner fix audit (2026-09-25)

Report: live camera outline correct, but after capture the corners were wrong, and the final scan kept table
and background, was badly cropped, and didn't look flat. Evidence: three phone screenshots (camera, crop screen,
result), then instrumentation and tests on the emulator and host.

## Current pipeline (before the fix)

```
camera (ResolutionPreset.veryHigh)  → live detection on the analysis frame → outline drawn → capture
photo (≤ 1920×1080)                 → NEW detection on a 400 px copy of the photo (live outline discarded)
crop screen                         → corners shown on the photo, user drags them (ScanEdit.quad)
processScan                         → img.copyRectify(quad) → size = average of opposite sides → filter → JPEG
gallery                             → same detection → same processScan
```

## Problems found and root causes

| # | Symptom | Root cause (confirmed how) |
|---|---|---|
| 1 | Corners "jump" after capture; the top edge cut the title, and the bottom-right corner sat on the table | The live outline was thrown away at capture. A second, independent detection on the photo picked a different candidate: on screenshot 2 the printed double rule under the title beat the real top edge, a paper-on-light-box edge with low contrast. Code: `ScanSessionNotifier._detect` called `detectOnStill` without any hint. |
| 2 | Not flat: rows unevenly spaced, content distorted | `img.copyRectify` (image package) is a **bilinear blend of the four corners, not a perspective transform**. The source code was read to confirm. Test: a page tilted 40° put the page-centre mark at **64.6 %** of the height instead of 50 %. |
| 3 | Table slivers along the edges | Corners were only as precise as the 400 px detection copy (≈5 px error on a 2 MP photo, ≈10 px on 12 MP) and there was no inset, so background pixels were blended in. |
| 4 | Page proportions off | Output size = average of opposite sides; under tilt the far side is shorter, so A4 came out squashed (0.90 instead of 1.41 at 40°). |
| 5 | Low detail | `ResolutionPreset.veryHigh` caps preview, analysis **and photo** at 1920×1080 (camera_android_camerax 0.7.4 source, `_getResolutionSelectorFromPreset`). Screenshot 2 shows that 9:16 photo. |
| 6 | Live outline never appeared at all in one build | The `Isolate.run` closure inside the State captured the `CameraController` (unsendable), so every frame threw. Fixed earlier the same day; the same bug broke scan export. |
| 7 | The filter washed large coloured areas white | Per-channel normalisation treated any large bright colour as a colour cast. A test showed a pastel-green logo coming out 255/255/255. |

Not a cause (audited): the crop screen's normalised ↔ screen mapping (contain-fit rect, same upright image as
the processor), the EXIF handling (`bakeOrientation` applies all 8 orientations and clears the tag; the working
copy is written without EXIF), and the single source of truth (`ScanEdit.quad` is written by the crop screen and
read by `processScan`; the debug log prints both and they match).

## Fixes

**Coordinates, one canonical space.** Every quad is normalised (0..1) to the **upright** image, with corners always
TL, TR, BR, BL (`Quad.ordered`: clockwise around the centroid, starting nearest the top-left).
- Camera frame → upright: `_toPreview` (sensor orientation), then **re-ordered**. After rotating, the sensor's
  top-left is the photo's top-right; without re-ordering the hint would have rotated the page 90°.
- Frame → photo: `mapBetweenStreams` (both taken as centred crops of a 4:3 sensor; identity when the aspects match,
  e.g. 16:9 frame → 4:3 photo maps x into the central 75 %).
- Upright → working copy → full-resolution: the same normalised values (pure scaling).
- Scanner screen and capture locked to portrait (`lockCaptureOrientation(portraitUp)`), so preview, frame and
  photo share one orientation.

**After capture: detect again, guided by what the user saw** (`preparePhoto`, used by camera *and* gallery):
decode + EXIF → upright working copy (≤ 2000 px) → detection on a 560 px copy with the live outline as a
**hint** (candidates are penalised by their distance from it; if none is good enough the hint itself is used) →
**edge refinement** on the working copy (`refineQuad`): along each side, the strongest step where the darkest pixel
inside is brighter than the brightest outside. A printed rule has paper beyond it, so it fails. A line is fitted
with an outlier pass and the corners are intersected. Result on a 12 MP photo: **within 1 px** of the true corners.

**Real perspective transform** (`_warp`): unit-square → quad homography (Heckbert 1989), bilinear sampling
straight from the original, full-resolution photo; the quad **is** the output canvas (no original canvas, no
padding); 2–6 px inset (0.2 % of the short side) for the anti-aliased seam.

**Proportions** (`pageAspect`): the real width/height from the perspective outline (Zhang & He 2007). The focal
length comes from the vanishing points; with only one (a page tilted straight away) a typical phone lens is
assumed (0.75 × the long edge). Limited to ×/÷ 1.8 of the side ratio. With a telephoto lens and a pure tilt,
proportions can be off by up to ~10 %.

**Enhancement:** the background is estimated with a max filter and blur at 1/16 scale. Brightness is corrected
locally (shadows), fading to global over dark content. Colour is corrected locally only where the background is
within 6–14 % of the paper's colour (lamp casts); elsewhere only the page-wide white balance applies, so logos,
photos and highlights keep their colour. The Document tone curve then makes paper white and ink darker. Auto
now normalises lighting too. B&W stays an adaptive (integral-image mean) threshold.

**High resolution:** `ResolutionPreset.max` (the photo uses the full sensor; CameraX keeps preview and analysis at
supported sizes). Previews and the crop screen use the ≤ 2000 px working copy; export warps the original.

**UI:** "Detecting page…" in the camera after capture, "Flattening and enhancing…" while the preview renders,
"We couldn't process this page. Adjust the corners and try again." if processing fails (the photo is kept).
Press and hold a page in review to compare it with the original photo. The loupe while dragging a corner is
now centred exactly on it, with a crosshair and the two sides.

**Debug builds only:** camera overlay (preview, frame, sensor orientation), `[scan]` log lines (frame size,
live outline, photo size, EXIF, upright size, mapped hint, detected and refined corners in normalised and
full-resolution pixels, the corners applied in the crop screen), and stage images in
`cache/work/scan_debug/<page>/` (01 original, 02 upright, 03 quads: yellow live, red detector, green used,
04 warped, 05 enhanced). All of it is compiled out of release builds.

## Test results

Host (`flutter test`, 146 + tests): `test/core/scanner_geometry_test.dart` renders phone photos of an A4 page with
a pinhole camera (independent of the app's homography) and runs the real pipeline:

| Check | Result |
|---|---|
| 40° tilt, true corners → centre mark at output centre | < 1.2 % (old warp: 14.6 % off, same test) |
| A4 proportions after warp | within 8 % in every scene (1.41 target) |
| Manual corners on an inner rectangle → exactly that region comes out | centre mark < 1.5 % |
| Detection + refinement: centred, near left/right/top/bottom edge, turned ±12°, 35° tilt, sideways 25° | corners < 0.6 %, no table pixels in the output's outer 1.5 % |
| Page running off the frame | corners on the frame edge, no table in the output |
| Faint top edge + bold printed rule, with the live outline as hint | corners < 0.8 % (the rule is not chosen) |
| 16:9 frame → 4:3 photo mapping, round trip | exact |
| Corner ordering (shuffled, rotated, self-crossing) | always TL, TR, BR, BL, convex |
| Document filter: shadow → white, uneven warm cast removed, pastel logo stays green, photo keeps tones | pass |

Emulator (debug build), gallery import of a 3000×4000 photo of A4 on a dark table (strong perspective, warm lamp):

```
[scan] photo 3000×4000 exif 1 → upright 3000×4000, work 1500×2000
[scan] detected (0.252,0.212) (0.774,0.253) (0.909,0.892) (0.107,0.829) score 0.99
[scan] refined full-res px (760,859) (2330,1009) (2720,3560) (329,3330)   ← true corners (760,860) (2330,1010) (2720,3560) (330,3330)
[scan] crop applied: … = page corners now: …   (same values: one source of truth)
```

Output: 1201×1723 (h/w 1.435, A4 1.414), no pixel darker than 149 in the outer ring of the warped page, white
paper after the Document filter. Camera capture: preview/frame 1024×768, photo 1392×1856 (both 4:3, identity
mapping); the corners on the crop screen equal the live outline, refined by ≤ 0.2 %. Export of the scan succeeded.

Timing (host, JIT debug, 12 MP photo): preparation 2.0 s; export per page 3.9 s (was 7.7 s before the byte-level
filters); review preview 0.7 s (was 1.9 s). Release builds are AOT-compiled and faster.

Not verified here: a physical phone with real paper (the emulator camera shows a synthetic room). The device
steps to run: acceptance tests 1–5 of the request, with a debug build for the `[scan]` log and stage images.

## Round 2 (same day): pages that aren't flat, harder desks

Report after round 1: "still some background, image not flat enough". Causes found with new test scenes
(`scanner_geometry_test.dart`: curled page, light desk, wood grain):

| Symptom | Root cause | Fix |
|---|---|---|
| Curled or bulging paper: lines still bowed, desk visible along bowed edges | Every side was a straight line | `refineOutline` fits a cubic per side and the warp follows it: homography of the corners + a Coons patch of the side offsets (`coons`, `ScanEdit.bend`). The crop screen draws the curved outline and keeps it for small corner moves (dropped past 3 %) |
| A strongly curled page detected at a ruled line | Candidate scoring looked for the edge within 2 px of each straight side, nearest first | Scoring searches across each side up to 6 % of its length for the most edge-like spot (strongest paper-vs-background difference). Printed lines have paper on both sides and lose |
| Refined corners off on textured desks | Min/max edge test broken by one bright grain pixel | 7 samples each side, second-darkest inside vs second-brightest outside; coarse then fine passes |
| Thin strip of desk left after all that | No last check | `_trimEdges`: up to 1.5 % per side of rows/columns that are clearly not paper |
| Sheet proportions slightly off | Estimate only | Snap to A4 / Letter / Legal / ID-1 within 3.5 % |

Results: curled page (1.2 cm bulge) line bow 0.95 % → 0.32 % (the metric's pixel resolution); strongly curled +
18° tilt + rotation on wood grain: corners within 0.1 %, flat, no desk (emulator, 3000×4000 import); light desk
and wood grain corners within 0.6 %. 158 host tests pass.

## Round 6 (2026-10-03): retest, three defects fixed

| Symptom (found by) | Root cause | Fix |
|---|---|---|
| Strongly tilted pages came out 14.5 % too short, the coloured page 6.6 % too tall (new `asp%` column of the benchmark; the batch device test's page 4) | `pageAspect` estimated the focal length from both vanishing points even when one pair of sides was nearly parallel (`|k − 1|` 0.001–0.03): 0.07 % of corner noise moved it to 0.44 or 1.17 × the long edge | The vanishing-point focal length is used only when both `|k − 1| > 0.1`; otherwise the phone-lens default (0.75 × long edge). Benchmark gate: proportions within 3 % of A4 for the synthetic pages — all 10 at 0.0 % |
| Save scan of a batch with one handwritten page: the whole PDF saved without a text layer (batch device test) | One page failing the text-layer verification failed the document | `searchableLayer`: verified page by page, the readable words of a failing page kept, the rest dropped; the result screen says which pages are not searchable |
| Automatic OCR on a coloured Latin page read the stamp and photo as Arabic and replaced the Latin text (recall 30 %) | Tesseract's lines had no confidence, so any "Arabic" it saw won | hOCR `x_wconf` → line confidence; Automatic ignores Tesseract lines under 0.6 (guesses 0.29–0.56, printed Arabic 0.66–0.92 on the emulator) |

Live analysis now runs in one long-lived isolate (`LiveAnalyzer`): the UI isolate only copies the camera's Y plane
(4.4 ms → 0.5 ms of UI-isolate work per analysed frame, host JIT; detection time unchanged). Results: see
docs/SCANNER_ARCHITECTURE.md → "Round 6".
