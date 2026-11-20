# Premium UI plan — PDF NOVA mobile (resume file for any session)

Audit and direction: `AUDIT.md`. Progress per batch: `PROGRESS.md`. Branch `claude/premium-ui-mobile` (not merged).
Each treatment once, in a token or shared widget. After each batch: `flutter analyze`, the tests below, commit, a line
in `PROGRESS.md`. No business logic, data, billing, ads, analytics, permissions or navigation changes.

## B1 — Foundation (shared widgets / tokens) — user impact: every screen — DONE `fade11c`
| Item | Pattern | Change | Files |
|---|---|---|---|
| F1 | UI-COLOR-009 | Token `PdfNovaColors.barFill` = `glass` at 98 % (the owner's measured dock value); the main dock uses it instead of its inline `.98` | `tokens.dart`, `app/shell.dart` |
| F2 | UI-MOTION-001 + UI-DARK-004 | `Pressable` pressed layer = `textPrimary` at 8 % (dark ink on light = same as today; light ink on dark = visible lift) | `buttons.dart` |
| F3 | UI-BUTTON-003 | `PdfNovaFilterChip` answers in a 48 dp tall box; the visible pill stays 40 dp | `buttons.dart` |
| F4 | UI-COLOR-009 | Favourite star filled colour `premium` (light #D97706 3.19:1 on white; dark unchanged #FBBF24) | `surfaces.dart` (`PdfNovaDocumentRow`, `PdfNovaDocumentCard` if it draws the star) |
| F5 | fundamentals (row content) | `PdfNovaDocumentRow` meta may use 2 lines, so the date is never cut | `surfaces.dart` |
| F6 | UI-PERF-007 + UI-PERF-002 | `PdfNovaListSkeleton`: nothing for 300 ms, then static placeholder rows in the row's shape (no shimmer: restrained, no ticker) | `feedback.dart` |
Verify: new `test/widget/premium_ui_mobile_test.dart` (chip hit box ≥ 48, star contrast ≥ 3:1 both themes, pressed
layer light vs dark, skeleton hidden at 100 ms / shown at 400 ms, barFill alpha); `premium_motion_test`, `r5_ui_test`,
`r6_ui_verify_test`, `perf_budget_test`; re-render `R5SNAP=docs/ui-premium/after`.

## B2 — Screens: Home / Files / Viewer — user impact: the three most used screens — DONE `19a0f73` (S3 open)
| Item | Pattern | Change | Files |
|---|---|---|---|
| S1 | UI-PERF-007 | Home recent list and Files list loading use `PdfNovaListSkeleton` | `home_screen.dart`, `files_screen.dart` |
| S2 | UI-COLOR-009 | Viewer dock and page scrubber use `barFill` (no ghosting of page text) | `pdf_viewer_screen.dart` |
| S3 | UI-BUTTON-003 | "1 / 2" go-to-page pill answers in a 48 dp box — **NOT DONE, owner decision**: the 72 dp title bar holds title (27) + pill (24); a 48 dp box needs either (a) the title block to open Go to page too, or (b) the bar to grow ~8 dp, or (c) the block to sit ~8 dp above the icons' centre. The scrubber (44 dp wide) is the other way to change page | `pdf_viewer_screen.dart` |
Verify: viewer tests `round19_test`, `round3_test`, `large_pdf_viewer_test`; home / files tests that touch loading;
viewer render before / after (`R5SNAP_ONLY=viewer R5SNAP_H=844`). Device: ghosting on a real phone → pending list.

## Later batches — done 2026-11-20 (owner: "finish everything"), see PROGRESS
- **B3 Reading view brand** (A8): dark-paper reading view takes its accent from the user's accent (dark palette, made
  readable on the paper) instead of fixed lavender. Touches a Stitch-approved look → owner's OK.
- **B4 Minimum text 11 px** (A9): 29 badge / micro labels at 9–10 px raised to `PType.labelSm` (11 px) where they fit;
  check each in render (tool tiles, scanner, organize, split, Pro pill).
- **B5 Restrained depth** (A10): drop the red bloom glow on selected chips and the viewer Edit PDF button (proposal; the
  owner approved the current look).
- **B6 Further screens**: Tools, Settings, tool scaffolds — selector run per group, same direction.

## Pending device check (no device run in this round unless the owner asks)
- Viewer dock / scrubber over real pages (light, dark, sepia paper) on the Redmi Note 13 or S24 FE QA build.
- Pressed layer visibility on dark cards at real speed.
- Skeleton timing on a slow first open (large library).
