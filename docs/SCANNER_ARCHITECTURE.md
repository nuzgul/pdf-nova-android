# Scanner architecture

CamScanner is used as a *functional* reference only (what a good scanner does). No code, UI, branding, assets
or algorithms were taken from it. Everything below is Paperly's own implementation of standard, published
computer-vision techniques: Sobel, Hough transform, Otsu, homography warp and background division.

## Pipeline

```
camera (YUV420, CameraX, ResolutionPreset.max,        gallery / "Open with" photo
        screen + capture locked to portrait)              │ file_picker → private copy
   │ Y plane only, every 150 ms                           │
   ▼                                                      │
downsampleLuma (~320 px) → detectDocument → outline       │
   │ capture: outline → upright, re-ordered (hint)        │
   ▼                                                      ▼
preparePhoto (isolate, one pipeline for both):
   decode + EXIF → upright working copy (≤ 2000 px, no EXIF)
   → detectDocument on a 560 px copy, preferring candidates near the hint (mapBetweenStreams)
   → refineQuad on the working copy (sub-pixel edge fit) → corners TL, TR, BR, BL (normalised, upright)
   ▼
crop screen (always after a page, except batch): drag corners, loupe → ScanEdit.quad (single source of truth)
   ▼
processScan (isolate, full-resolution original):
   decode + EXIF → homography warp: quad → whole output (real page proportions, 2–6 px inset) → rotate →
   background normalisation (shadows, colour cast) → filter → adjustments → JPEG
   ▼
PDF assembly (page = image at chosen DPI; ID cards at ID-1 size) → optional OCR text layer (verified)
```

The post-capture fix (root causes, coordinate spaces, measurements) is in `docs/SCANNER_FIX_AUDIT.md`.

Files: `lib/core/scanner/edge_detect.dart` (detector, smoother, stability), `lib/core/scanner/scan_processing.dart`
(the document image processor, shared by camera and gallery), `lib/core/scanner/business_card.dart`,
`lib/features/scanner/*` (camera UI, session), `lib/features/scan_review/*` (crop editor, filters, export).

### Quad scoring

Every candidate quad is rejected outright unless it is convex, covers at least `minArea` of the frame, has no
side shorter than 8 % of the frame, corner angles between 45° and 135°, and an aspect within `maxAspect`.
Surviving quads get a 0..1 score:

- **Per-side evidence (85 %).** 24 samples along each side, with the corners skipped because they're often out of
  frame or under a thumb. A sample counts 1 when a strong gradient is within 2 px *and* the brightness just
  inside vs just outside the side differs consistently with the rest of that side (paper vs desk). It counts
  0.5 for a gradient alone. Text lines, table rules and folds have edges but the same paper on both sides, so
  they lose. The final value is (mean of sides + weakest side) / 2, so one strong line can't carry a bad quad.
- **Size (15 %).** Larger quads are mildly preferred.

Mode options (`detectOptionsFor`):

| Mode | minArea | maxAspect |
|---|---|---|
| Document, batch, book, whiteboard | 12 % | 2.4 |
| Receipt | 3.5 % | 8 |
| ID card, business card | 3.5 % | 2.2 |

### Live behaviour

- Analysis runs at about 6–7 fps (150 ms throttle), one frame at a time, in a background isolate. The UI thread
  never waits.
- `QuadSmoother` gives the corners an exponential glide (α 0.4). A jump larger than 0.12 snaps to the new page,
  and up to 2 missed frames keep the last outline to avoid flicker.
- Auto-capture fires when the last 5 raw detections move less than 2.5 % and the frame is sharp (Laplacian
  variance). Status reads "Hold steady • capturing page N", then "Capturing…". Batch mode re-arms only after the
  page leaves or moves.
- The manual shutter is always available, detection or not.
- The frame analysis is started from a top-level function (`_analyzeFrame`). An `Isolate.run` closure written
  inside the State captured the State and its `CameraController`, which can't be sent to an isolate: every
  frame threw and the outline never appeared (fixed 2026-09-25). Scan export had the same bug.

### Corners after each page

Every capture and every single-photo import opens the crop screen with the corners detected on the full photo
(mode-specific options), or the full frame when nothing is found. The user drags the corners (3× loupe while
dragging), can reset to the full page or re-detect, and taps Apply; back keeps the detected corners. Batch mode
skips this step so pages can be captured quickly; several imported photos go straight to review, where each
page's Crop button opens the same screen. Batch, book and an ID card still missing its back return to the
camera; the other modes go on to the result.

Measured on the host (JIT, one core): 320×180 frame 15.5 ms, 240×320 18.6 ms, 400×533 still 43 ms. Release
builds run AOT in an isolate.

### Enhancement

| Filter | What it does |
|---|---|
| Original | Warp only |
| Auto | Background normalisation + 1–99 % per-channel levels + light sharpen |
| Document ("magic colour") | Background normalisation (white paper, shadows and colour cast removed, colours of logos/photos/highlights kept), tone curve (paper → pure white, ink darker), saturation ×1.3, sharpen |
| Color | Levels + saturation boost |
| Grayscale | Levels on luminance |
| B&W | Background normalisation + integral-image adaptive threshold |

Background normalisation estimates the paper under each pixel (max filter + blur at 1/16 scale). Brightness is
corrected locally (shadows), fading to one global correction where the estimate is far darker than the paper
(photos, dark boxes, big signatures). Colour is corrected locally only where the background is within 6–14 % of
the paper's colour (lamp casts vary slowly and slightly); elsewhere only the page-wide white balance applies, so
coloured content keeps its colour. Trade-off: an uneven cast stronger than ~14 % is only partly removed. Tests
cover shadows, an uneven warm cast, a pastel logo and a dark photo.

Output is always rendered from the **full-resolution original photo**, never from the preview. Size is set by
Settings → Scan quality (150/200/300 DPI A4 long edge).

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
| UI control | Full | None (can't show Paperly's camera, modes, auto-capture rules) | Full |
| Build risk here | High: this machine's NDK/linker setup already needed workarounds; native-assets hooks add another native toolchain step | Low | None |
| Testability | Native library needed in host tests | Device only | Deterministic host tests with synthetic frames |
| Speed | Fastest | n/a | 15–45 ms per frame at analysis size, enough for 6–7 fps |

**Decision:** pure Dart, behind one function (`detectDocument`) with a stable `Detection`/`Quad` contract, so an
OpenCV-backed detector can be dropped in later without touching the UI or the session model. Revisit if
profiling on low-end devices shows analysis over ~120 ms per frame, or if page-curl dewarping becomes a
requirement (that is where OpenCV's remap and contour tools would pay off).

## Tests

- `test/core/edge_detect_test.dart`: skewed sheet corners, empty scene, tiny object, stability, sharpness.
- `test/core/edge_detect_robust_test.dart`: low-contrast paper under a lighting gradient with noise, a thumb over
  an edge plus printed text lines, a textured desk, receipt strip (found with receipt options, rejected as a
  document), empty noise frame, time budget, smoother behaviour.
- `test/core/scan_processing_test.dart`: still detection plus every filter at full pipeline, rotation, binary
  B&W, and the Document filter (shadow → white, ink dark, photo not washed out).
- `test/core/business_card_test.dart`: field extraction, fax excluded, no invented fields, vCard escaping.
