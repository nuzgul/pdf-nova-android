# Scanner architecture

CamScanner is used as a *functional* reference only (what a good scanner does). No code, UI, branding, assets
or algorithms were taken from it. Everything below is PDF NOVA's own implementation of standard, published
computer-vision techniques: Sobel, Hough transform, Otsu, homography warp and background division.

## Pipeline

```
camera (YUV420, CameraX, ResolutionPreset.max,        gallery / "Open with" photo
        screen + capture locked to portrait)              │ file_picker → private copy
   │ Y plane only, every 150 ms                           │
   ▼                                                      │
downsampleLuma (426×320, sensor orientation) →            │
   detectCandidates (top 3, seeded with the tracker's     │
   leaders, turned: text priors on the sideways axis,     │
   sized against the visible rect) → PageTracker          │
   │ capture: the leader's RAW quad → upright, re-ordered │
   │ + its confidence (hint, hintConfidence)              │
   ▼                                                      ▼
preparePhoto (isolate, one pipeline for both):
   decode + EXIF → upright working copy (≤ 2000 px, no EXIF)
   → detectCandidates on a 560-px copy; the hint is a PRIOR (confidence ≥ 0.6: rank − 0.5·min(dist, 0.15)),
     never an answer; nothing ≥ minScore → no detection → the crop editor opens on the full frame
   → refineOutline on the working copy: straight passes → guard → corner pass → curve passes (bend)
   ▼
crop editor (after each page except batch): 4 corners (up to 15 % outside the photo), loupe → ScanEdit.quad
   ▼
processScan (isolate, full-resolution original):
   decode + EXIF → homography warp (quad → whole output, real proportions, 2–6 px inset, outside-photo = white)
   → trim ≤ 3 px/side → illumination stage (_flatten) → filter → adjustments → sharpen → JPEG
   ▼
quality check (assessScanPhoto, advisory "Retake?" banner) → PDF assembly → optional OCR layer
```

Files: `lib/core/scanner/edge_detect.dart` (detector, refinement, homography), `page_tracker.dart` (live
tracking and the auto-capture gate), `scan_processing.dart` (preparePhoto, warp, illumination, filters),
`scan_quality.dart` (retake advice), `business_card.dart`; `lib/features/scanner/*` (camera UI, session),
`lib/features/scan_review/*` (crop editor, review, export).

### Detection: multi-cue candidates

`detectCandidates` works on a few hundred px of luma (+ optional chroma) and returns ranked `Detection`s with
their per-term scores (debug) and stage timings.

1. **Maps** (`_Frame`): illumination-flattened luma (division by a 1/16-scale max-filter background, so a shadow
   or lamp gradient no longer hides the page/desk step), Sobel gradients with a **local** threshold per 32 px tile
   (a faint page edge on a quiet light desk is an edge in its own tile even next to a keyboard), 5×5 texture,
   "paperness" (bright × smooth × neutral chroma), the raw 3×3 luma (a light desk keeps a 10–20 level raw step
   that flattening equalises).
2. **Candidates**, tagged by source: Hough line pairs of the two dominant orientations (`hough`); three-side
   completions from the page-aspect prior, the fourth side slid to its best support (`complete`); blobs of three
   segmentations (Otsu on flattened luma, Otsu on paperness, local-mean threshold) as hull corners and minimum-
   area rectangles (`blob-*`, `rect-*`); the tracker's previous leaders (`seed`). Deduplicated on a 1 % grid, hard
   geometry gate (convex, corners ≤ 15 % outside, area ≥ minArea of the visible frame, sides ≥ 8 %, angles
   60–120 degrees, aspect ≤ maxAspect); the 120 with the best edge support are scored.

### Scoring (`_score`)

| Term | Weight | Meaning |
|---|---|---|
| sides | 3 | soft-min over the 4 sides of 0.6 × edge inliers + 0.4 × outside/inside contrast: flattened luma step (only where a raw step of the same sign confirms it), raw step on smooth surfaces, chroma step, texture outside vs smooth inside (unless the outside is ink on paper); a step with ink just inside and paper-bright smooth outside is a text row or heading inside the page and does not count. Ink beyond a side (the page goes on) and edges crossing just inside it (clutter, text) cut it; a side along the frame border counts 0.45, a completed side 0.4 |
| interior | 2 | 1 − share of samples darker than half the paper level (its 75th percentile, so a half-desk quad sees its desk) |
| corner | 1 | edge inliers on both sides near each corner, minus overrun (a line that continues past the corner) |
| geometry | 1 | right-ish angles + metric aspect (Zhang–He) near A4 / Letter (mode-specific) |
| fill | 1 | covers ≥ 25 % of the visible frame |
| text | 0.5 | ink in rows parallel to the top side (a blank page is neutral; `turned`: the left side) |
| layout | 1 | ink centred left–right (a page + desk-strip quad has all its ink on one side; `turned`: top–bottom of the frame) |

score = weighted mean − ½ (mean − min(sides, interior)): one invisible side does not veto a page whose other cues
are strong, but a bright, big quad full of clutter cannot win. `realSides` counts sides with real evidence.

Mode options (`detectOptionsFor`): document 8 % min area, aspect ≤ 2.4, A4/Letter prior; receipt 3.5 %, ≤ 8, no
prior; ID/business card 3.5 %, ≤ 2.2, ID-1 prior.

### Live tracking and the auto-capture gate (`PageTracker`)

Analysis runs in one long-lived isolate per open scanner (`LiveAnalyzer`, scanner_screen.dart), at most every 150 ms
(a phone's release build: several frames a second; the emulator's debug build: about one a second after a 2–4 s JIT
warm-up). The UI isolate only copies the camera's Y plane once into a `TransferableTypedData` (the plugin reuses its
buffer) and sends it without another copy; downsampling (426 × 320), detection and sharpness run in the isolate
(UI-isolate work per analysed frame 4.4 ms → 0.5 ms, host JIT, `test/core/scan_perf_test.dart`). The
frame is the camera sensor's, a quarter turn from upright: `detectCandidates(turned: true)` reads the scorer's
text-row and centred-text priors along the quad's other axis (read the upright way, they had favoured a page plus
the shadow strip under it over the page). The top-3 detections of each frame (those ≥ minScore) are associated
with tracks by corner distance (< 6 %; a second outline within 6 % of an already-matched track in the same frame
is a variant of it). Each track keeps exponentially decayed **evidence** (τ ≈ 5 frames) = the detector's
confidence × the share of sides it really saw (a side completed from the aspect prior is a guess). The leader
changes only when another track has led by more than 0.1 for 3 frames (a new page snaps, no sliding across the
screen); the drawn corners glide (α 0.4); a track survives 2 missed frames.

`confidence` = the leader's average evidence × its margin, both per frame of the leader's history (a rival seen in
every frame counts in full from the first frame, one seen once fades):

- over the best **genuinely different** outline: (Δ + 0.05) / 0.2, full at 0.15 ahead;
- over a **same-page variant** — a track sharing three corners with the leader within 3 % (a bottom side on the
  shadow line, a top side on a heading): only the fourth corner is in doubt, so the leader must win it by 0.03.
  Counting variants as full rivals kept every light-desk page at 0.15–0.2; ignoring them made a weak-edged page
  "ready" with one corner 7 % off (the device recording of weakEdges).

**Ready** (auto-capture, "Document detected") = confidence ≥ 0.6, all corners inside the part of the frame the
preview shows (2 % margin), the leader still within 2.5 % for 0.4 / 0.8 / 1.4 s (fast / balanced / careful;
`hold` = (frames − 1) × 200 ms, at least two frames: a slow phone waits as long as a fast one), and sharpness
(Laplacian variance) > 40. The preview is `BoxFit.cover`: the screen records the preview's box at layout and
`coverVisible(viewAspect, previewAspect, analysisAspect, sensor)` turns it into the visible rect of the analysis
frame — on a 20:9 phone only the middle 75 % of the upright width (sensor y 0.13–0.87). The manual shutter is
always available. A capture passes the leader's raw quad (not the smoothed one) and the confidence.

### Refinement (`refineOutline`, working copy ≤ 2000 px)

1. **Straight passes** (reach 3 % then 1.2 % of the diagonal): edge points along each side (`_EdgeProbe.edgeAt`:
   7-px order statistics inside vs outside on flattened and raw luma, drawn coloured lines skipped), total-least-
   squares line; a side's new line is taken only if its evidence does not drop and it moves ≤ 2 %.
2. **Guard**: refined vs detected on a 560-px copy with the scorer's edge terms (sides, interior, corner; not the
   text layout, which swings on a 1 % move); moves under 1 % are not judged (the scorer cannot resolve them).
3. **Corner pass** (`_refineCorners`): each corner moves to where lines through the nearest quarter of its two
   sides meet (≥ 50 % of 24 samples within 2 px, ≤ 10 degrees from the side, ≤ 2 % of the diagonal). Fixes
   curled or dog-eared corners and sides visible only near their ends; a corner without local evidence keeps
   the full-side intersection.
4. **Curve passes**: a cubic per side in the page's unit square; corners move where the curves meet (≤ 2 % per
   pass) only for a real bow. A curve that leaves its line at one end only (a cable next to a weak corner), that
   shifts the whole side, or whose ends stay within 0.6 % of the line moves no corner. The last pass stores the
   bend (Coons patch) used by the warp.

### Illumination and quality

The illumination stage (`_flatten` in scan_processing.dart) divides each pixel by the paper level under it (cell
90th percentile, closing, penumbra-aware region growing, inpainting under content, per-channel tint within 6 %),
so shadows and lamp gradients go while ink, highlights and stamps keep their colour; then the filter (Original,
Auto, Document, Color, Grayscale, B&W with a Sauvola-style threshold). `assessScanPhoto` flags blur, dark,
bright, cut-off, extreme perspective, low confidence and a dark border band; it only suggests a retake.

### Corners after each page

Every capture and every single-photo import opens the crop editor with the corners detected on the full photo
(mode-specific options), or the full frame when nothing is found. Four draggable corners, the outline drawn as
the processor will cut it (curved sides included), a 3× loupe centred on the dragged corner with its two sides,
"Full page" and "Detect edges". A corner may go up to 15 % past the photo's border (a page cut off by the
frame): its handle stays pinned on the border, the outline runs through the real point, and the warp paints the
part nobody photographed white. Apply returns exactly the quad `processScan` warps (`ScanEdit.quad`, single source
of truth); back keeps the detected corners. Batch skips this step; several imported photos go straight to review,
where each page's Crop button opens the same editor.

### Modes

| Mode | Behaviour |
|---|---|
| Document / Batch | Multi-page; batch auto-captures each new page |
| Double-sided | Fronts first, then tap the pill, turn the pile over and scan the backs; each back lands after its front (`duplexBackIndex`). Export skips blank sides by default (also for batch) |
| Receipt | Elongated detection; grayscale + cleanup; "Extract receipt data" shortcut after export |
| ID card | Front then back; optional one-page ID-1 layout |
| Business card | Single shot → on-device OCR → name, title, company, phones, emails, websites, address. **"Copy contact"** puts a vCard on the clipboard. Nothing is saved to the address book, and no contacts permission is requested |
| Book | Curved page edges followed (Coons patch) + shadow flattening near the spine. "Two pages per photo" (default on) splits the spread at the gutter shadow (`findGutter` + `subOutline`); both halves share the photo |
| Whiteboard | Color filter + background normalisation (glare/gradient flattening) |

### After a scan

Optional OCR builds an invisible, verified text layer, so the image, the recognised text and its word boxes are
all kept in the PDF and it is searchable. When text exists, the success screen offers **optional** next steps:
Summarize and Ask PDF (Tasks & Deadlines is added with the AI work). Receipts also get "Extract receipt data".
None of them run automatically.

### Files and cleanup

Camera captures (`cache/CAP*.jpg`) are moved into the session folder and deleted from the camera cache
immediately. Gallery picks are copied, and the picker's own copy is discarded right away. The user's gallery
photo is never touched. Session photos and previews live in `cache/work/scans` and are deleted when the session
ends; anything left is removed by the 24 h sweep (`docs/TEMP_FILE_POLICY.md`).

## OpenCV evaluation

| | opencv_dart / dartcv4 2.x | Google ML Kit Document Scanner | Pure Dart (chosen) |
|---|---|---|---|
| Licence | Apache-2.0 (OpenCV Apache-2.0) | ML Kit terms, Google Play services | Ours |
| Android integration | Native-assets build hook that compiles or downloads OpenCV per ABI | Play services module, Google's own full-screen UI | None |
| Size | Several MB per ABI even with module tree-shaking | Downloaded on demand by Play services | ~0 |
| UI control | Full | None (can't show PDF NOVA's camera, modes, auto-capture rules) | Full |
| Build risk here | High: this machine's NDK/linker setup already needed workarounds; native-assets hooks add another native toolchain step | Low | None |
| Testability | Native library needed in host tests | Device only | Deterministic host tests with synthetic frames |
| Speed | Fastest | n/a | 15–45 ms per frame at analysis size, enough for 6–7 fps |

**Decision:** pure Dart, behind one function (`detectDocument`) with a stable `Detection`/`Quad` contract, so an
OpenCV-backed detector can be dropped in later without touching the UI or the session model. Revisit if
profiling on low-end devices shows analysis over ~120 ms per frame, or if page-curl dewarping becomes a
requirement (that is where OpenCV's remap and contour tools would pay off).

## Tests and benchmark

- `test/core/edge_detect_test.dart`, `edge_detect_robust_test.dart`: corners of a skewed sheet, empty scene, tiny
  object, low contrast with a lighting gradient, thumb over an edge, textured desk, receipt strip, time budget,
  and the `PageTracker` gate (steady + confident only; a stable low-confidence quad, an ambiguous pair, completed
  sides, a corner off screen or a blurred frame are not ready; a same-page variant blocks only while it is within
  0.03; the hold is a time; `coverVisible`; glide, hold, snap, outlier frames).
- **Live replay** (`test/core/scanner_live_replay_test.dart`, fixtures `test/fixtures/scanner/live/live_<scene>.json`):
  ~6 s of the scanner's analysed frames recorded on the emulator with a still poster (per frame: time, sharpness,
  visible rect, the ranked outlines with confidence, real sides and terms), replayed through `PageTracker` with
  the screen's settings at all three speeds. Positives must be ready within 3 s with the quad within 2 % of the
  poster's truth; negatives never ready; known misses must never be ready with a wrong quad. Record a scene:

      ZOOM=0.8 tool/emu_scan.sh <poster.jpg> imagefile
      flutter test integration_test/scanner_device_test.dart -d emulator-5554 --flavor prod --no-uninstall         --dart-define=SCAN_RECORD=<scene>
      adb exec-out run-as com.pdfnova.app cat code_cache/qa/live_<scene>.json > live_<scene>.json
      # + "truth" from <TMPDIR>/emu_poster_truth.json for a positive

  The recordings are only valid for the detector that made them: re-record after changing `edge_detect.dart` —
  the test re-detects whiteOnWhite's recorded analysis frame (`live_whiteOnWhite.png`) and fails when the ranking
  no longer matches the recording.

  Result 2026-10-03 (recorded on the emulator's debug build: one frame every 0.5–0.9 s after a 2–4 s warm-up;
  ready time from the first recorded frame, balanced / careful / fast; error = ready quad vs truth, % of the long
  edge). Before = the same camera frames through the detector and tracker as they were at the start of this pass:

      scene                | after: ready             | error | before
      whiteOnBlack         | 1.19 / 2.22 / 1.19 s     | 0.31  | ready 3.35 s (5 frames needed), 0.39 %
      whiteOnWhite         | 1.33 / 1.85 / 0.64 s     | 0.33  | never: conf 0.19, leader 8.4 % off (bottom on the shadow line)
      partlyShadowed       | 0.96 / 1.50 / 0.96 s     | 0.41  | ready 3.72 s, 0.40 %
      weakEdges            | never (known miss)       | –     | never: conf 0.22
      colouredDocument     | never (known miss)       | –     | never: conf 0.21, leader 9.0 % off
      light_desk_preview   | never (known miss)       | –     | never: conf 0.55, leader 12.2 % off
      deskOnly (negative)  | never: conf 0.68, sharpness 5.7, outside | | never
      cutPage (negative)   | never: conf 0.09, outside | | never
      blurred (negative)   | never: conf 0.73, sharpness 9.7 | | never

  The known misses are the live detector's ranking at 426 × 320, not the tracker: weakEdges has its right outline
  and one with the top-left corner 7 % down (on the heading) at .6866 vs .6905; colouredDocument prefers the outline
  below the dark header band; on light_desk_preview no candidate within 2 % exists (the page's right side is
  invisible there). Treating a 3-corner variant as no rival at all made weakEdges ready with the 7 % quad, hence
  the 0.03 variant margin. deskOnly's monitor-stand trapezoid reaches confidence 0.68: only its blur (the crop is
  an upscaled screenshot) and the visible-rect check keep it out — a sharp desk-only scene on a phone is untested.
- `test/core/scanner_geometry_test.dart`: real homography, manual corners used exactly, nine page positions within
  0.6 %, page off the frame, live hint vs printed rule, curled pages (flattened lines), wood grain, light desk.
- `test/core/scan_processing_test.dart`, `scan_edges_test.dart`, `scan_quality_test.dart`: filters, illumination,
  trim and white fill outside the photo, retake signals.
- `test/widget/crop_editor_test.dart`: corners dragged past the photo border stay there in the session
  (`ScanEdit.quad` x = −0.15) and `processScan` produces the 1.15 × wider page with the missing part white.
- **Benchmark** (`test/core/scanner_benchmark_test.dart`, scenes in `scanner_scenes.dart`, metrics in
  `scanner_metrics.dart`): the ten SPEC scenes (synthetic photos of real content) plus the real light-desk
  screenshot and any `$PDFNOVA_EXTRA_SCENES`, through detectOnStill / preparePhoto (with the WRONG live outline
  as hint) / processScan. Gates: corner error ≤ 1 % (real photos 2 %) of the long edge, background in the output
  ≤ 0.5 %, paper p5 ≥ 230, ink contrast ≥ 60, no dark corner triangles (a corner whose block is the page's own
  dark content is skipped), corners on the right page corners, page proportions within 3 % of A4 (synthetic pages).

      PDFNOVA_EXTRA_SCENES=<dir> PDFNOVA_BENCH_OUT=<table.txt> PDFNOVA_BENCH_DUMP=<dir> \
        flutter test test/core/scanner_benchmark_test.dart

  Result 2026-10-03, round 6 (host; `asp%` = output proportions vs A4 for the synthetic pages, gate 3 %, added in
  round 6 — before the focal-length fix strongPerspective was 14.5 % and colouredDocument 6.6 %):

      scene                 | det | conf | err%  | noHint% | bg%   | p5  | ink | tri | asp%
      whiteOnBlack          | yes | 1.00 | 0.01  | =       | 0.00  | 255 | 166 | -   | 0.0
      whiteOnWhite          | yes | 0.84 | 0.10  | 0.10    | 0.00  | 255 | 92  | -   | 0.0
      partlyShadowed        | yes | 1.00 | 0.02  | =       | 0.00  | 254 | 105 | -   | 0.0
      strongPerspective     | yes | 0.99 | 0.07  | =       | 0.00  | 255 | 157 | -   | 0.0
      slightlyRotated       | yes | 1.00 | 0.06  | =       | 0.00  | 255 | 115 | -   | 0.0
      weakEdges             | yes | 0.80 | 0.12  | =       | 0.00  | 255 | 102 | -   | 0.0
      printedArabic         | yes | 1.00 | 0.02  | =       | 0.00  | 255 | 116 | -   | 0.0
      handwriting           | yes | 1.00 | 0.07  | =       | 0.00  | 255 | 125 | -   | 0.0
      colouredDocument      | yes | 0.94 | 0.35  | =       | 0.02  | 255 | 198 | -   | 0.0
      manualCornerAdjust    | yes | 0.99 | 0.06  | 0.06    | 0.00  | 255 | 102 | -   | 0.0
      light_desk_preview    | yes | 0.72 | 1.33  | 1.33    | 0.48  | 247 | 109 | -   | -
      camscanner_preview    | yes | 0.73 | 0.74  | 0.74    | 1.10  | 246 | 131 | -   | -    (bg gate fails; r4 run)

  The two real rows are 388 × 535 / 380 × 496 phone screenshots upscaled to 2000 px: one screenshot px is 0.2 % of
  the long edge and about 0.25 % of background, and the hand-traced truths are ±2–3 px. CamScanner's own preview
  (benchmark only, never in the repo) is at 0.74 % corner error; its 1.10 % background is the top-right corner,
  3.5 px off where the page edge meets a light desk under a cable.

## Device tests

`integration_test/scanner_device_test.dart` scans a real page through the real camera stack (CameraX →
ImageAnalysis stream → live detector → capture → crop → review → `processScan`) and leaves the evidence in the
app's `code_cache/qa/`: `scan_live.png` (camera screen with the live outline), `scan_photo.jpg` (the capture),
`scan_crop.png`, `scan_review.png`, `scan_out.jpg` (the processed page). It reads what the live detector saw
through the test hook `ScannerScreen.debugState` (a `ValueNotifier<ScannerDebugState?>` holding the analysis
frame size, preview size, sensor orientation, the smoothed quad in the upright preview frame, its confidence,
the stability flag and the capture count, the preview's on-screen box and the visible rect; updated after every
analysed frame in debug/profile builds, never in release). `--dart-define=SCAN_RECORD=<scene>` records ~6 s of
frames through `ScannerScreen.debugRecord` (after 2 warm-up frames) to `qa/live_<scene>.json` + the gray frame
`qa/live_<scene>.pgm` and stops; `--dart-define=SCAN_AUTO=true` opens the scanner with auto-capture on, waits up
to 15 s for it and logs `AUTO-CAPTURE fired ≈ X s after the first analysed frame` (or captures by hand). Run and
pull:

    tool/emu_scan.sh <poster.png> [imagefile|wall|table]      # restart the AVD with the poster in the camera
    flutter test integration_test/scanner_device_test.dart -d emulator-5554 --flavor prod --no-uninstall
    adb exec-out run-as com.pdfnova.app cat code_cache/qa/scan_out.jpg > scan_out.jpg

`tool/emu_scan.sh` stops the running emulator, starts the AVD `Paperly_API35` (its name predates the rename) with the chosen `-camera-back` mode, waits
for boot, unlocks the PIN and grants the camera permission. Only `imagefile` is known to work on the Windows host:
the emulator shows the file unrotated and the app's upright 3:4 frame is the left 3:4 of it, so the script puts
the poster upright (EXIF applied) into the left 720x960 of a 1280x960 canvas, scaled to cover it and centre-
cropped. (A letterbox margin was tried first: its straight grey edge became the page's left and right sides.)
`ZOOM=<z>` shrinks that picture so the whole page lies inside the part of the frame the 20:9 screen shows (the
posters fill the frame; the preview shows its middle 75 %); the margin is the poster's border smeared outward,
fading into a heavy blur — a plain blur or a feathered paste left a straight seam the detector took for a side. The
script writes the poster's truth mapped into the frame to `<TMPDIR>/emu_poster_truth.json`. The virtual scene's `wall` poster slot (the TV
screen) rendered as a checkerboard placeholder for every image there, SDK default included. The emulated camera
tops out at 1280x960, so analysis, preview and capture all arrive at 1280x960 (sensor 90°); the vendored
`camera_android_camerax` (`third_party/`, see its PATCHES.md) bounds the ImageAnalysis stream to 1280x960 for
the `max`/`ultraHigh`/`veryHigh` presets, which only shows on hardware with a bigger sensor. The test asserts
the pipeline runs end to end, not the detection result: the quads it logs (live leader, raw hint, confidence,
crop) are for the human reading the images.

Emulator results 2026-10-03, auto-capture ON (`SCAN_AUTO=true`; posters with `ZOOM` so the page is fully on
screen; crop quad error against the poster's truth mapped into the upright frame, % of the long edge; the emulated
camera delivers a soft 960x1280 photo, and the debug build is slow: first analysed frame ~3 s after the scanner
opens, photo detection + refinement 4–9 s):

| Poster | Live gate | Auto-capture | Crop quad | Output |
|---|---|---|---|---|
| whiteOnWhite (white page on a white desk, ZOOM 0.76) | confidence 0.69, ready on the 2nd analysed frame | fired ≈ 4 s after opening (≈ 1 s after the first frame's result); crop screen 12 s after the first frame | 0.13 % | page only, no desk |
| partlyShadowed (cast shadow, ZOOM 0.88) | confidence 0.76, ready on the 2nd frame | fired ≈ 4 s after opening; crop screen 7 s after the first frame | 0.05 % | page only |
| cutPage (negative: two corners outside the frame) | confidence 0.09, corners outside the visible preview, status "Hold steady…" | none in 15 s (captured by hand) | – | – |

Earlier runs (before this pass, page filling the frame): whiteOnWhite confidence 0.19 and light_desk_preview 0.15,
neither ready; light_desk_preview is still a known miss live (see the replay table) and its crop on the emulator
was 4.29 % (bottom side on the screenshot's baked-in cyan line). A real phone and a real desk are still to be
tested.
