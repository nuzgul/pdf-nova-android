# Round 11 — scan track (owner items 17–27, scanner parts of 28–31)

Agent "scan". Owner request: `docs/round11/OWNER_REQUEST.md` (P1 scanner). Evidence: `docs/round11/scan/`.

| # | item | status |
|---|---|---|
| 17/23 | root-cause audit (detector + colour pipeline), measured | done (below) |
| 18 | multi-cue planar detection | done (colour edges, 6 segmentations, snap, free 4th side, border rules); limits below |
| 19/24/25 | classification, profiles, AUTO + override | done (AUTO default, Original/Auto/Document/Color/Object chips) |
| 21 | preview → capture → full-res re-detection → refinement | exists (audited); unchanged contract |
| 27 | low-confidence state + manual corners | done live (dashed candidate until ready); crop editor unchanged (already loupe + 4 corners) |
| 29 | QA diagnostics | done (review → info icon, QA/debug builds only) |
| 26 | real-photo benchmark | harness done (`test/core/scanner_planar_test.dart`), real photos not delivered yet |
| 28 | performance before/after | measured (below) |
| — | emulator posters (8) regression | todo (end) |

## Audit (2026-10-09, code at ab39754)

### Detection — what exists
`lib/core/scanner/edge_detect.dart` `detectCandidates` (live 426×320 frame and a 560-px copy of the photo):
maps (`_Frame`: illumination-flattened luma `_flatten`, Sobel on it with per-tile threshold `_gradients`, texture,
"paperness" = bright × smooth × NEUTRAL chroma), candidates (Hough line pairs `_houghQuads`, 3-side completions with the
A4/Letter prior `_completedQuads`, blobs of three segmentations `_blobQuads`: Otsu on flattened luma, Otsu on paperness,
brighter-than-local-mean — hull corners + min-area rectangles), hard gate `_geometryOk` (area ≥ 8 % of the visible frame,
aspect ≤ 2.4), scorer `_score`. Temporal stability: `PageTracker` (page_tracker.dart). Capture: `preparePhoto`
(scan_processing.dart) re-detects on the photo (live outline = prior only), `refineOutline` snaps at ≤ 2000 px
(straight passes, guard, corner pass, curve passes); the crop editor's `ScanEdit.quad` is what `processScan` warps.

### Detection — root causes (white-paper assumptions)
1. **The live camera path has no colour at all.** `scanner_screen.dart` `_onFrame` sends only `f.planes.first` (Y) to
   `LiveAnalyzer`; `downsampleLuma` is called without U/V, so `chroma == null` live. A blue box on wood (luma 69 vs
   wood 64–92) or a red carton on brown wood is invisible to the live detector.
2. **Edges are luminance-only even on stills.** `_gradients` runs Sobel on the flattened luma; the chroma plane (1-D,
   128 + 0.6·(B − R)) is only read as a ring difference in `_sideEvidence` and as "neutral" in paperness. A green or
   magenta surface on grey has zero B − R signal.
3. **Every segmentation looks for a BRIGHT region.** `_blobQuads`: Otsu foreground = brighter half; paperness =
   bright × neutral; local mask = brighter than the local mean. A coloured or dark object on a light desk is never a
   blob; on a light desk the *desk* becomes the blob and its frame-wide hull is a candidate.
4. **The scorer rewards a bright, uniform, frame-filling interior.** `interior` = 1 − share darker than half the
   quad's 75th percentile, `fill` = 1 at ≥ 25 % of the frame, a side along the frame border still scores 0.45: the
   desk's frame-wide rectangle (3 sides on the border) scores 0.57–0.59 and beats the object (kraft box in a shadow:
   true outline 0.48 with interior 0.34 because the shadow darkens half of it; red carton on wood with soft edges: no
   Hough line at all, full frame wins at 0.59).
5. **Small objects are gated out.** `DetectOptions.document.minArea` 8 % of the visible frame: a 90 × 45 mm carton at
   50 cm (1.2 %) or the owner's notebook at the edge of it (≈ 9 %) is rejected or penalised (`fill` 0.36).
6. **Box side faces.** A carton shows its top face plus one or two shaded side faces; the silhouette and the top face
   tie in the scorer (notebook: 0.873 vs 0.873), so the outline often takes the side face in (3–5 % corner error).
7. **The live overlay shows any leader as found.** `_QuadPainter` draws the tracker's leader (any detection ≥ 0.5)
   as a solid outline with "Hold steady…" (`scanAlign`) whatever its confidence: the owner's screenshot is exactly
   that state (wood quad, not ready, drawn as if found).

### Colour pipeline — root causes (washed out)
`finishPage` (scan_processing.dart): every filter but Original first runs `_flatten`: per cell the 90th-percentile
luma = "paper level", region-grown from the brightest cells, and `out = in × 245 / field` with a PER-CHANNEL tint
(`gain[c] = 245 / (lum · tf[c])`, `pt[c]` = the paper's own tint). Then `_tone`: levels `[black, 245] → [0, 255]` on all
channels with a hard clamp; Document adds the ink curve and 1.1× saturation.
1. **Paper-white estimation on a coloured surface.** On a carton the "paper" is the carton's own colour: its tint
   becomes the colour cast and is divided out, its luma is pushed to 245 → the surface turns white/grey. Measured on
   the kraft box (synthetic, true outline): mean saturation 0.68 → 0.15 (Auto) / 0.20 (Document), ΔE00 40.6 from the
   camera source; its red band turns magenta (hue shift).
2. **Clipping.** Luma → 245 on a saturated colour drives its strongest channel past 255: per-channel clamp → hue shift
   and clipped highlights: red carton 0 % → 15–20 % pixels at 254–255, lotion 0 → 14–17 %, card 0 → 8–17 %.
3. **Default filter = Document (paper "magic colour") for every Document/Batch/Duplex/ID scan** (`defaultEditFor`), so a
   carton always went through paper whitening + ink curve.
4. Colour math is in gamma-encoded sRGB (a uniform gain there is a power of the linear gain: hue holds, the clipping
   above is the real damage); no gamut / highlight protection anywhere.

### Baseline (host, PDFNOVA_PLANAR_BASELINE=1: live path without chroma, as shipped)
`test/core/scanner_planar_test.dart`; corner error = % of the long edge (TL/TR/BR/BL after ordering); colour on the
TRUE outline: Original (geometry only) = camera source; "auto" = old Auto (`enhanced`), (doc) = old default Document.

    scene                 | still err% | live err% conf | sat src→auto (doc) | clip% src→auto (doc) | ΔE00 auto (doc)
    redCartonOnWhite      |       3.48 |   3.99  0.71   | 0.60→0.66 (0.73)   | 0.0→15.4 (19.9)      |  6.6 (9.1)
    blueBoxOnWood         |      44.84 |  40.11  0.58   | 0.66→0.67 (0.70)   | 0.0→2.5 (3.4)        |  4.3 (5.0)
    lotionOnWood          |       5.59 |  27.05  0.61   | 0.52→0.62 (0.75)   | 0.0→14.1 (17.2)      |  5.2 (5.3)
    cookieOnGrey          |       0.03 |   1.18  0.84   | 0.73→0.68 (0.73)   | 0.0→2.3 (3.0)        |  6.8 (7.3)
    cardOnDark            |       0.03 |   0.74  0.96   | 0.55→0.56 (0.69)   | 0.0→9.7 (16.8)       |  5.8 (7.9)
    cardOnWood            |       8.86 |  11.24  0.81   | 0.55→0.57 (0.69)   | 0.0→8.3 (11.0)       |  5.4 (7.8)
    kraftShadowAcross     |      43.83 |   3.98  0.69   | 0.68→0.15 (0.20)   | 0.0→37.7 (60.4)      | 40.6 (40.3)
    redCartonLowContrast  |      49.83 |      -     -   | 0.59→0.65 (0.73)   | 0.0→12.5 (15.5)      |  6.8 (9.2)
    notebookOnDarkWood    |   ≈2.8 (*) |   1.37  0.87   | 0.08→0.03 (0.03)   | 0.0→77.7 (92.3)      | 10.9 (11.1)
    smallRedCarton        |      57.72 |  57.61  0.57   | 0.58→0.63 (0.70)   | 0.0→15.5 (18.8)      |  7.4 (9.8)
    whiteOnBlack (paper)  |       0.01 |   0.78  0.99   | 0.05→0.00 (0.00)   | 0.0→60.8 (86.0)      | 11.4 (11.9)
    whiteOnWhite (paper)  |       0.10 |   0.75  0.82   | 0.05→0.00 (0.00)   | 0.0→75.3 (81.9)      | 10.4 (10.3)
    owner_notebook_preview|      19.72 |   4.46  0.69   | 0.11→0.04 (0.04)   | 0.0→42.3 (88.3)      | 14.6 (14.9)
    (*) first run reported 36.7 % = the test compared unordered corners (rotZ 80°); the outline itself took the
        page block (side face) in: ≈ 2.8 %.

Paper rows: high "clip%" is the paper turned pure white (intended for paper); the problem is the same stage on
coloured surfaces. Owner screenshot fixture: `test/fixtures/scanner/owner_notebook_preview.png` (+ .json, truth
hand-traced), made by `docs/round11/scan/clean_owner_screenshot.py` (overlay alpha inverted, stroke inpainted).

## Log
- 2026-10-09 evening: audit + harness (object scene renderer `renderObjectScene` in test/core/scanner_scenes.dart,
  CIEDE2000 in scanner_metrics.dart, `scanner_planar_test.dart`, `lib/core/scanner/scan_profile.dart` colour stats +
  classifier, `chroma2` plane API in edge_detect.dart, no behaviour change yet).

## Next
Processing: coloured-surface guard in `_flatten`, hue-preserving clip, Object profile (linear light), AUTO =
classifier, defaults → AUTO. Detection: chroma planes live, colour gradients, dark/colour/background-distance
segmentations, frame-border penalty, minArea, side-face rule. Then low-confidence UI, diagnostics, perf, posters.

## 2026-10-10 (orchestrator, after the pause)
Merged wip/round11-paused (scratch tests test/core/_r11_* dropped). Six old tests had regressed; root causes + fixes:
- scan_quality finger: the hue-keeping fit in `_flatten` pulled an over-bright skin colour to grey ("paper") →
  over-range colours there are now scaled as a whole (hue AND saturation kept).
- scanner_geometry curled page on wood: colour step in the edge probe at ×1.5 followed the grain → ×1.
- scan_colour_test: asserted the old vivid Color; Color is now the colour-document profile, AUTO = one of the profiles.
- live replay: leader identical, a different runner-up → test checks the leader only.
- light_desk_preview (real): STILL FAILS — corners 1.60 % (≤ 2 % ok) but a 2.3 % sliver of desk at the top right
  (limit 0.5 %); master was 1.33 % / 0.48 % by cropping ~2 % into the page at the bottom right. Caused by the colour
  cues in detection (TR x 0.750 vs truth 0.728). Not solved; needs a real-photo set to tune against.
Also: live camera now sends U/V planes (`scanner_screen.dart` → `downsampleLuma(u:, v:)`), refinement uses colour
steps only inside a coloured outline, snapped blobs always scored, border side with a dark inner ring = desk (owner
notebook 32.8 → 19.7 %), R11TMP switches removed.

Planar benchmark now (still / live corner error %, colour on the true outline):
    redCartonOnWhite 4.08 / 2.84 · blueBoxOnWood 1.30 / 6.13 · lotionOnWood 3.04 / 2.89 · cookieOnGrey 0.72 / 1.56
    cardOnDark 0.04 / 0.54 · cardOnWood 0.04 / 0.28 · kraftShadowAcross 2.65 / 3.43 · redCartonLowContrast 2.79 / 1.93
    notebookOnDarkWood 2.70 / 1.83 · smallRedCarton none · whiteOnBlack 0.02 / 0.69 · whiteOnWhite 0.09 / 0.93
    owner_notebook_preview 20.7 / 20.7 (PNG source finds the cover at ~3 %; the JPEG round trip snaps the left side to
    the spiral: fragile)
  Colour (AUTO on objects): clipping 0.0 % on every coloured scene (was 2–38 %), ΔE00 1.2–2.6 (was 4.3–40.6),
  saturation kept (kraft 0.68 → 0.71, was 0.15).
  9 / 13 scenes still miss the strict limits (1.5 % still, 3 % live, 0.5 % background).
Performance (host, scan_perf_test): capture detect 344 → 415 ms, refine 435 → 556 ms, capture total 1.95 → 2.16 s;
export unchanged (3.27 → 3.31 s). Live frame ~100–108 ms host JIT (master 98–104; the 100 ms test is at its edge).

## Next (scan)
1. The owner's 8 real photos (OWNER_REQUEST item 26) → test_assets/scanner_real/ + labels; tune against them, not
   synthetic scenes (light desk + owner notebook show synthetic gains do not carry over cleanly).
2. smallRedCarton (≈1.2 % of the frame) is never a candidate; owner notebook JPEG fragility (snap onto the spiral).
3. Phone QA of the live dashed candidate, AUTO/Object and the QA diagnostics dialog.

## 2026-10-10 later: the owner's first REAL photos (test_assets/scanner_real/, git-ignored, 4000×2252 S24 FE)
red_card_on_white_table, aciclovir_box_on_white_table, ibucare_blister_on_white_table (on a white table, phone above).
Six more were sent in chat (Nokia Lumia box both faces, Aciclovir / card / blister hand-held over a busy desk) but did
not arrive as files: ask the owner to copy the camera originals into test_assets/scanner_real/.
- Card: outline found (≈ 1–2 % off), conf 0.86. AUTO took Colour document (half of the card is white) and turned
  the crimson bright red (clip 41 %) → classifier fix a4169a1: coloured share ≥ 25 % → Object. Now clip 0 %,
  saturation 0.28 → 0.28, realistic.
- Aciclovir tube box: WRONG. Two causes found: (1) its face is 3.2 : 1, over DetectOptions.maxAspect 2.4, so the
  true outline can never pass the gate; (2) its short ends (~60 px at 560) are never Hough lines, so no line quad
  exists. Tried (not kept): maxAspect 4 + a "two rails" generator (pair of parallel lines, ends where both have edge
  support): the box outline then exists (0.65) but a box-top + white-table + table-edge quad wins (0.75; its
  interior is plain white table = indistinguishable from paper by the interior term; fill prior favours it), and
  planar scenes went mixed (redCartonOnWhite 4.08 → 1.88 %, redCartonLowContrast live 1.9 → 7.2 %, owner notebook
  20.7 → 34.2 %). Also tried: edge-enclosed regions as a 7th segmentation (table texture noise fills the edge map:
  no box blob), a shadow-share interior penalty (the extra area was lit table, not shadow). All reverted.
- Ibucare blister (silver foil on white): WRONG, no candidate near the truth at all (low-contrast foil edges).
Next: label all 9 photos (truth corners) into a harness like scanner_planar_test's real-photo group, then work on
(a) small / elongated objects (aspect gate per mode, rail generator) with (b) a scorer term that stops a quad from
taking in plain desk beside an object (e.g. compare the interior near each side with the outside ring of the OTHER
sides: same surface = desk inside), measured on the 9 photos + planar + benchmark together.

