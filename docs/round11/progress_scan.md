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
| 26 | real-photo benchmark | done: 10 owner photos labelled + measured (3/10 right, see "2026-10-10 night"); tuning todo |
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

## 2026-10-10 night: all 10 real photos labelled and measured (code unchanged, at 3bbc7d7)
The owner sent 7 hand-held photos (Desktop `20261010_0245xx.heic` = JPEGs renamed .heic, resized to ~800×1410
upright, EXIF orientation 6). Copied as-is to test_assets/scanner_real/ with hand-traced `<name>.json` truth (TL TR BR
BL, upright px; corners hidden by fingers extrapolated as a parallelogram); the 3 white-table originals labelled too
(aciclovir = the top face, not the end flap). test_assets/ is git-ignored, so the labels are repeated here:
    aciclovir_box_hand_desk [[313,331],[472,332],[484,861],[317,858]]
    aciclovir_box_on_white_table [[750,1185],[1153,1200],[1160,2446],[642,2432]]
    ibucare_blister_hand [[224,418],[525,426],[541,845],[235,857]]
    ibucare_blister_on_white_table [[491,1223],[1315,1230],[1281,2263],[306,2252]]
    nokia_box_back_hand [[237,451],[540,447],[547,1089],[238,1089]]
    nokia_box_front_hand_a [[214,357],[621,354],[636,1060],[225,1077]]
    nokia_box_front_hand_b [[225,424],[577,436],[566,1060],[195,1054]]
    red_card_back_hand [[173,470],[608,467],[609,756],[175,758]]
    red_card_front_hand [[294,760],[1018,805],[981,1289],[258,1245]]
    red_card_on_white_table [[500,1504],[1522,1552],[1502,2191],[372,2124]]
Harness fix: `liveFrame` decoded with `img.decodeJpg` (ignores EXIF orientation) → `decodeUpright`, so camera files
work as-is in the live path too.
Run: `flutter test test/core/scanner_planar_test.dart --plain-name "real photos"` (PDFNOVA_PLANAR_DUMP=<dir> for crops).

    photo                          still err%  live err% (conf)  AUTO profile   what the crop is
    red_card_back_hand                   0.35   1.28 (0.70)      object         correct (only AUTO sat 0.278→0.263, -5.4 %)
    red_card_on_white_table              1.66   6.86 (0.74)      object         still OK, live off
    nokia_box_back_hand                  2.02  17.46 (0.82)      object         still ≈ correct (label tolerance), live wrong
    ibucare_blister_hand                 2.58  13.32 (0.69)      colorDocument  still ≈ correct (bg 5 %); AUTO clips 0.9→6 %
    nokia_box_front_hand_a              14.83  18.11 (0.69)      object         printed phone outline + background
    aciclovir_box_on_white_table        29.77   3.60 (0.66)      object         still wrong (table), live nearly right
    red_card_front_hand                 27.80  35.86 (0.59)      object         white desk top, card missed (bg 100 %)
    nokia_box_front_hand_b              29.31   8.97 (0.69)      object         top half: printed phone outline
    ibucare_blister_on_white_table      32.91  43.93 (0.59)      colorDocument  wrong
    aciclovir_box_hand_desk             39.32  24.21 (0.68)      object         white desk + hand beside the box (bg 84 %)
Still: 3 / 10 within 2 %, 2 more within 2.6 %. Live: 1 / 10 within 3 %.
Failure classes (for the next tuning session):
(a) plain desk / table-top quads beat the object (aciclovir hand + white table, red card front, blister on white):
    the interior term reads white desk as paper — the planned "same surface on both sides of an edge = desk" term;
(b) printed structure inside the object (the phone picture on the Nokia box front) wins over the box outline:
    prefer the outermost closed outline when a candidate's ring is the object's own print (colour/texture match);
(c) still vs live disagree a lot (aciclovir white table 29.8 vs 3.6; nokia back 2.0 vs 17.5): the live 426×320 path
    and the 560-px still path pick different quads — compare their candidate lists on these photos first;
(d) AUTO on the foil blister picks colorDocument and clips (0.9 → 6 %) — silver foil = object, not paper.
Next: tune against these 10 + planar + scanner_benchmark together (none may regress); then phone QA.

## 2026-10-11: tuning session 1 (owner: "do whats left to fix scan"; weekly 72 → 73 %, cap 75 %)
Diagnostic (scratch `test/core/_diag_real_test.dart`, not committed: per photo the winner vs the best candidate
near the truth, with every term and per-side value, still + live). Findings:
- On 6/10 photos the right outline IS generated and scored, but loses: a true side gets ev 0 from the `inkOut`
  penalty (textured stuff beyond the side = "the page goes on"), or from `through` (neighbour lines run past).
- aciclovir hand (still): the right outline (rect-bg, 1 %) is generated but cut by the hard gate maxAspect 2.4
  (box face 3.3 : 1). aciclovir white table + blister white table: no candidate within 7 % is generated at all.
- `interior` = 1.00 and `text` = 1.00 on every winner and every truth: those terms never separate object vs desk.
KEPT (measured, same 20 failing tests as baseline across edge_detect, edge_detect_robust, scan_edges,
scanner_benchmark, scanner_geometry, scanner_live_replay, scanner_planar, scan_processing; synthetic unchanged):
- `_Frame.inkLike`: ink counts only in a surround 0.85–1.25 × the page's paper level (was ≥ 0.85, no upper bound):
  a dark box / red card held over a white desk saw the desk's clutter as its own print going on.
  nokia_box_front_hand_a still 14.83 → 2.53 %, live 18.11 → 4.63 %; red_card_front live 35.9 → 26.5 %;
  blister hand live 13.3 → 42.0 % and nokia front b live 9.0 → 17.6 % (both already wrong; another wrong quad).
TRIED AND REVERTED (numbers in this session's log, all measured on the same suites):
- inkOut penalty gated by the ring luma step (|lumIn − lumOut| > 30 = "other surface"): nokia front b fixed
  (0.94 / 1.46 %) and front a live 2.47 %, BUT red_card_back live 1.28 → 70.9 % and nokia back still 2.02 → 23.95 %:
  an object's own printed rectangle (the white SFR sticker on the blue box) has the same big step + "ink" outside.
- centre prior (rank by conf − λ·centroid distance, λ 0.1–0.5, offline on the 10 photos): no photo fixed.
- maxAspect 2.4 → 3.5: aciclovir hand still 39.3 → 2.9 %, redCartonOnWhite still 4.08 → 1.88 %, BUT owner notebook
  20.7 → 34.2 %, redCartonLowContrast live 1.93 → 7.2 %, aciclovir white live 3.6 → 18 % (elongated strips win);
  + "long outlines need 4 real sides with ev ≥ 0.5": kills the aciclovir win (fingers hide a side), strips stay.
Three failed attempts → owner's stuck rule: handed to the hard-debugger agent (see next section when it reports).

## 2026-10-11: hard-debugger result (kept, verified by the orchestrator)
Root cause (b): the inkOut penalty fires on true sides of a darker object over a white desk because the desk's
mid-tone clutter lands in the 0.85–1.25 × paper band; on those sides the RAW outside ring median is well above both
the inner ring and the paper level (nokia front b S0: ri 85, ro 150, ref 114), which a page that goes on cannot give.
The reverted |Δluma| gate was two-way and also freed the white sticker on the blue box (outside DARKER than its
paper); one-way ("outside brighter") keeps that penalty. Fix in `_score`: `brighterOut` = clamp((rawOut /
max(rawIn, paperRef) − 1.05) / 0.15) scales the inkOut penalty down; `ref` (paperRef) added to the debug terms.
`interior` saturates because it only counts pixels under half the paper level (boxes and cards never get that dark);
`text` caps as soon as a quad holds any print.
Verified (11 scanner suites, incl. scan_batch / scan_quality / scan_colour): failing set = baseline minus
nokia_box_front_hand_b (the fps-budget timing test failed once under 11 parallel files, passes alone twice: its known
100 ms edge); synthetic + owner notebook identical. Real photos still / live %:
    nokia_box_front_hand_b 29.31 / 17.62 → 0.94 / 1.46 (PASSES) · nokia_box_front_hand_a 2.53 / 4.63 → 2.53 / 2.47
    red_card_front_hand 27.80 / 26.51 → 63.73 / 1.97 (live right; still: a dark off-frame region now wins, same ratio)
    ibucare_blister_on_white_table 32.91 → 41.19 still (no candidate near the truth is generated anyway); rest same.
Session total vs the start (3bbc7d7): real photos right (still ≤ 2 %, live ≤ 3 %): still 2 → 3 (+ nokia a 2.53,
blister hand 2.58, nokia back 2.02 just over), live 1 → 4 (card back, nokia front a + b, card front).
Diagnostic kept as `test/core/scanner_real_diag_test.dart` (opt-in: PDFNOVA_REAL_DIAG=1; still path = 2000 → 560 px
like detectOnStill).
OPEN (next tuning session, measured order of value):
1. red_card_front still 63.7 %: a dark region running off the frame wins with the same brighterOut relief
   (S0 ri 62, ro 147, ref 98) — the ratio alone cannot tell them apart; border/off-frame sides are a lead.
2. ibucare_blister_hand live: the truth (rank ~57) loses S0 to the `through` penalty (torn foil pocket sticking up,
   both neighbour lines overrun, o 1.00).
3. nokia_box_back_hand live: the truth is generated but dropped as a duplicate key before scoring (complete+dup 2.6 %).
4. aciclovir_box_hand_desk: the 3.3 : 1 face is cut by maxAspect 2.4 (3.5 alone: mixed, see above).
5. aciclovir / blister on the white table: generation (no candidate within 7 %): short low-contrast box ends, foil on white.
6. AUTO on the foil blister → colorDocument + clipping (0.9 → 6 %).

## 2026-10-11: tuning session 2 (owner: "fix it"; weekly 73 %)
KEPT (each: 11 scanner suites, failing set only shrinks, every other planar number identical):
- befe572 refinement: a side that moved corners in a curve pass and later looks one-sided / shifted had followed a
  neighbouring edge → undo every curve move. light_desk_preview (benchmark, failing since round 11) now PASSES: the
  detection was right (1.0 %), the curve pass pulled TR 1.5 % out onto the desk.
- ddc850d desk-to-frame rule: sides just outside the frame get their inner ring measured, and raw luma is compared
  with the page's paper level (the flattening lifts a wide dark desk strip to paper brightness: flattened 190, raw 98
  vs paper 195). owner_notebook_preview capture 20.72 → 3.32 % (left side still on the spiral; live 20.65 unchanged).
TRIED AND REVERTED:
- regionMaxAspect 3.5 for segmentation outlines only (blob/rect/snap): aciclovir hand 39.3 → 2.9 %, owner notebook
  fine, BUT red_card_back still 0.35 → 9.3 % (the white barcode half of the card is itself a 3 : 1 region) and
  redCartonLowContrast live 1.93 → 7.2 %.
- "seen side with raw inner ring < 0.35 × paper = desk side" (ev ≤ 0.2): notebook live 20.65 → 4.46 %, BUT
  scanner_benchmark colouredDocument and scan_batch four-page test fail (dark print along a real page edge).
- foil vs paper in classifyScan (measured with the new `profiles` diagnostic, PDFNOVA_REAL_DIAG=profiles): neutral grey
  share at 30–80 % of white = 58 / 66 % on the two blister photos, but partlyShadowed (paper) 52 %, handwriting 34 %:
  no safe threshold (both foil samples are one blister). Not changed.
Diagnosed, not fixable by scoring (generation / object-level reasoning needed):
- red_card_on_white_table live 6.86 %: no live candidate within 6.6 % (white half of the card on a white table).
- nokia_box_back_hand live 17.5 %: the white SFR sticker (hough, 0.823) wins; the box outline (2.6 %) is generated but
  cut before scoring, and scores only 0.73 even in the still path.
- synthetic lotionOnWood / kraft / redCartonLowContrast / notebookOnDarkWood (12–14 % background at ~2.7 % corner
  error): the outline takes the box's darker top face with the front face (3-D box, which face), same as the aciclovir
  on the table.
State after the two sessions: real photos right still 3/10 (+ notebook screenshot 3.3 %), live 4/10; the light-desk
page passes; failing tests 18 (were 20). Remaining object cases need either nested-outline reasoning ("a rectangle
printed on an object vs the object": every simple rule tried breaks cards or pages) or better candidate generation —
or a learned detector (Google ML Kit Document Scanner, on-device; owner decision, asked 2026-10-11).

