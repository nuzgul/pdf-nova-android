# Round 10 — perf: Edit PDF shape drawing (agent "perf")

Task: the phone run (progress_phone.md A2) saw Edit PDF shape drawing at ~60 fps (p90 16.6 ms, 11.5 % janky) with one
134 ms hitch, while the Sign pad stays at 120 fps. Find the cause, fix it minimally, prove it on host and phone.

## Host evidence (test/widget, the round 8 debug hooks: element rebuilds, render-object paints)
Before, per pointer move while dragging a new shape (412 × 900 phone, A4 page):
- `_panUpdate` called `setState` on the whole PageEditCanvas: 24 elements rebuilt per move (PdfPageView, PinchZoomHint,
  the gesture detectors…), the canvas's LayoutBuilders laid out again;
- the draft painter (`shouldRepaint => true`) shared the canvas's layer with the rendered page, so the page image
  (RenderImage + its two blurred shadows) was repainted at every move (31 paints / move);
- gesture end: the new shape is auto-selected → focus mode slides the editor chrome away and the canvas grows
  (408 × 486 → 408 × 792); PdfPageView sizes its render from its constraints, so pdfrx rendered the page again at every
  frame of that slide (and again on Done, when it shrinks back). Image replaced: yes.
After the fix: per move 0 rebuilds, 2 paints (the draft's own layer), 0 page-image paints; the page image is the same
`ui.Image` after the canvas grows (not rendered again).

## Fix (lib/features/pdf_editor/page_edit_canvas.dart, comments "(round 10, phone perf)")
1. The stroke / drag frame in progress lives in a `_Draft` ChangeNotifier that is the draft painter's `repaint`
   listenable; pointer moves notify it instead of `setState` (no rebuild), and the painter sits in its own
   RepaintBoundary.
2. The rendered page is built once per page / screen size / theme (`_renderedPage`, cached widget) inside its own
   RepaintBoundary: canvas rebuilds (object drags, new items) neither rebuild nor repaint it.
3. PdfPageView renders for the whole screen (`pageSizeCallback`, ≤ 220 dpi as before) instead of for the canvas, so
   focus mode, the keyboard or a panel swap resizing the canvas never re-render the page.
Regression test: perf_round8_test.dart "Edit PDF: drawing a shape repaints its outline only, never the rendered page;
focus on it does not render the page again" — fails on the old code (page image painted per move, 24 rebuilds).

## Phone (S24 FE R5CX92TT0VB, user 0, QA release, Power saving ON, PDFNOVA_QA_Long.pdf page 1, Shape tool)
Script (session scratchpad `ph/sf_shapes.py`): 4 rectangles, each a 1.5 s `input swipe` → 1.2 s (focus on the new shape)
→ tap Done → 1.2 s; `dumpsys SurfaceFlinger --latency` of the app's BLAST SurfaceView sampled every 0.25 s, deduped by
present time; per-thread CPU from /proc/<pid>/task/*/stat. Per-frame thread cost from `atrace sched gfx view input`
(UI = main thread since Flutter 3.29 merged the platform and UI threads; raster = 1.raster).
Raw: `docs/round10/phone/perf_shapes.txt` (script `docs/round10/phone/sf_shapes.py`). "before" = the QA build the phone
agent measured (installed 12:58), "after" = 610641c (dist/PDF-NOVA-1.0.0-qa-free-testads-arm64.apk, installed 17:26).

| 1.5 s shape drags (4 per run) | frame intervals | > 12.5 ms | > 50 ms | p99 | UI thread / frame | raster / frame |
|---|---|---|---|---|---|---|
| before (r2, 4 drags) | 661 | 3.0 % | 0 | 16.7 ms | 2.93 ms (490 ms / drag) | 3.95 ms |
| before (r1, 4 drags, first after idle) | 654 | 6.3 % | 0 | 16.8 ms | ~3.0 ms (470–530 ms / drag) | ~4.0 ms |
| after (r1 + A + B, 12 drags) | 1957 | 4.1 % (1.0 / 4.2 / 7.3) | 0 | 16.7 ms | **2.27 ms (374 ms / drag, −24 %)** | 4.22 ms |

| exit focus (Done, chrome slides back) | > 12.5 ms | UI thread / window | pdfium worker (DartWorker) / window |
|---|---|---|---|
| before | 1.9 % | 292 ms | 58 ms (page rendered again) |
| after | 1.8 % | 210 ms (−28 %) | **0** |

Reading:
- The app was never at "60 fps" while drawing: in every run (both builds) the first drag after an idle pause starts with
  the panel at 60 Hz (SurfaceFlinger period 16.7 ms; Samsung VRR steps up to 120 Hz after a moment), so draw #0 shows
  10–25 % 16.7 ms intervals; later drags run at 120 Hz with 0–4 %. The phone agent's two drags were exactly that case.
  atrace (before): UI 2.6 ms and raster 3.8 ms median per frame, both well under 8.3 ms; inputs arrive every 8.3 ms.
- The "134 ms hitch" is not a stall: the long intervals (190–210 ms here, both builds) come on leaving focus, between
  two animations. atrace shows no Choreographer callback and both UI and raster threads asleep for those ~200 ms (no frame
  was requested); the 250 ms "idle" cut-off of the A2 method counted that pause as a frame.
- What the fix changes on the phone: −24 % UI-thread time per drag (the per-move rebuild is gone; what is left is input
  handling and the one-off focus rebuild at the drag's end), and no page re-render per focus change (pdfium worker 58 ms
  → 0, no texture re-upload, no visible re-sharpen). Raster cost (~4 ms/frame) is the full Impeller scene and is
  unchanged. Frame pacing during drags is within run-to-run noise (input injection, VRR), before and after.
- after_r2 (31.9 % janky drags) ran right after the install while installd compiled the APK and kswapd swapped
  (122 MB free): discarded; the next runs on the settled phone are r1/A/B above.

## Incidents (phone)
- The phone dropped off adb twice (16:49, 17:03 after my `adb reconnect`); owner replugged it. I restarted the adb
  server once under both locks (emulator reconnected).
- Two of my measurement runs (discarded) went off-screen: a "Done" tap at (863, 2060) landed on the editor's
  "Enregistrer comme nouveau PDF" bar once when focus mode was not active, saving
  `Documents/PDF NOVA/PDF/PDFNOVA_QA_Long edited.pdf` (7.6 KB, 16:33 phone time; may have used one Free operation —
  the bar now says 2 left); after the result screen my undo taps at (744, 160) hit the "Passer à PDF NOVA Premium" pill
  and the drags ran on the paywall (only a plan card got highlighted; no purchase started; closed with BACK). File not
  deleted. Later runs exit focus with a tap on empty page (200, 420) and check the screen first.
- Left: QA app (after build) in Edit PDF on PDFNOVA_QA_Long.pdf, Shape tool, no unsaved shapes. Phone lock released.

## Tests
`flutter analyze` (changed files): no issues. Canvas-related widget/e2e tests (18 files, 162 tests): all pass;
round9_editor_tools_test's Sign case failed once in the parallel batch and passes alone and in its file (11/11).
