# Round 9 — global UX consistency, document canvas, auth/cloud, polish (owner request 2026-10-08 22:00)
Full owner text: `docs/round9/OWNER_REQUEST.md` (38 items + 20-point final report). Rules: shared components for every GLOBAL item,
no redesign of unrelated flows, keep working features, never claim "fixed" without a real-file test.

## Shared layer (done by the orchestrator, commit "Round 9 shared layer")
- `lib/features/tools/document_canvas.dart`
  - `DocumentCanvas(child:, page:, count:, onPage:, counter: true)` — wrap the PAGE AREA of every page tool with it.
    Floats over the page, reserves no height: top-right "n / N" counter + `DocumentFullscreenControl`; for count > 1 and
    onPage != null the side navigation ‹ prev | next › vertically centred on the left/right edges (keys `page-nav-prev`,
    `page-nav-next`, counter key `page-counter`), unavailable side at 35 % opacity. One page → just "1 / 1" + fullscreen.
  - `DocumentFullscreenControl` — the one full-screen / exit control (keys `doc-focus` / `doc-focus-exit`), reads
    `DocumentFocus.of(context).onToggle` (ToolScaffold sets it when `focusable: true`). The header button is gone.
- `ToolScaffold(dirty: bool?)` — THE dirty-state rule: `dirty: false` → primary action hidden, no reserved space;
  `dirty: true` → bar slides up + fades in (AnimatedSwitcher). Use it in every modifying tool instead of
  `hideActionUntilReady`/`canRun` for the "something changed" part (canRun can still gate validity).
- `PreviewFirstLayout` (workspace_ui.dart) now puts the preview in a `DocumentCanvas` (key `page-preview`), 60 % share,
  8 dp side padding; `EditorPageBar` is no longer used by page tools (only AI Study) — do not use it in tools.
- `PinchZoomHint`: width ≤ canvas width − 24 (max 240), text wraps (3 lines), after the first touch a small faint hand
  pulses every ~4 s at the top-right, 44 dp below the corner controls; tap removes it.
- `colorSwatches(...)` (editor_workspace.dart): 20 dp dots, 36 × 44 dp targets, "More colours" at the end. Use it for
  every colour row (no private colour rows).
- Headers: main top bar logo 30 → 39 dp, tool header logo 20 → 26 dp (+30 %), tool header 56 → 52 dp (64 tall).
- Test target: `test/widget/page_tools_layout_test.dart` (geometry passes for all 11 tools; the "no action before a
  change" expectation fails for Watermark, Page Numbers, Stamps, Header & Footer, Grayscale proof, Resize, Crop).

## Work split (parallel agents, each owns its files; progress in `docs/round9/progress_<key>.md`)
| key | items | files (owner) |
|---|---|---|
| editor | 1–6, 11–13, 16, 17, 32, 34, 35 for Edit PDF, Annotate, Sign, Add Image, Whiteout | pdf_editor/*, sign/* |
| boxes | same for Redact (+14, 15), Crop, Add Link / page-box tools, Forms, OCR, Compare, Letterhead, Grayscale, Resize, other pdf_tools page screens | redaction/*, page_organizer/crop_screen.dart, pdf_tools/*, forms/*, ocr/*, compare/* |
| design | same for Watermark, Stamps, Page Numbers (+7 existing numbering), Header & Footer (+8, 9, 10) | watermark/*, core/pdf/sf_ops.dart (numbering metadata) |
| auth | 20, 21, 22, 23 | features/account/*, core/auth/*, core/cloud/*, AndroidManifest |
| platform | 25, 26, 27, 28, 29 | notification code, android res, features/settings/*, tool info sheet |
| look | 19, 30, 31 | brand_mark.dart (intro), assets/intro/*, surfaces.dart backdrop |
Orchestrator: shared layer, merge, full analyze + suite, emulator pass of every page tool (light + dark), QA APK, report.

## Interpretation notes
- Transform tools without canvas edits (Grayscale proof, Resize pages, Compress…): the action appears after the first
  explicit choice (tapping a mode/preset, including the preselected one) — opening the tool is not a change.
- Palm rejection "ON where supported": default ON, active once a stylus has been seen (finger-only phones still draw
  with the finger until a pen touches the screen); pulsing green dot 1.0 → 1.08.
- No physical phone is connected: device checks run on the emulator Paperly_API35; real-phone items are reported as such.
