# Round 12 — progress (owner request: docs/history/owner-requests.md, "2026-10-11 round 12"; cap 90 % weekly)

Order (owner): 1 diagnose Edit Text style loss → 2 fix → 3 verify "scrolling → scrollingh" on the export → 4 scanner
top toolbar → 5–8 background / tint palettes (compact rows, Rose poudré default, more colours, More colours picker)
→ 9 UI test → 10–12 Facebook + Microsoft sign-in, end to end.

## 1–3 Edit Text (DONE, uncommitted at time of writing → see git log)
- Export path was already right for the owner's case (test/e2e/edit_text_round12_test.dart: package:pdf Helvetica and
  an embedded Inter subset; edited line = line two in family / size / weight / colour, same baseline, new words once).
- Root cause of the screenshot: the EDITOR PREVIEW, not the export. page_edit_canvas `_existingOverlay` hid the line
  under a white box and redrew it as Flutter text in `previewFamilyFor` (Helvetica → "Nova LiberationSans", embedded
  faces → their bundled twin, else Inter) with Flutter's rasteriser and line box: another face / weight / position.
- Fix: the preview is PDFium's own rendering of the edit (`renderTextEditPreview`, edit_items.dart) from the SAME code
  as Save (`_applyExistingEdits`, extracted from applyEdits) in a read-only PDFium session; `PdfiumPage.renderView`
  renders the line's box; the workspace renders after an edit settles (`_queueTextPreviews`) and the canvas shows the
  image while its `previewKey` matches. Test: preview pixels = exported page pixels (< 1 % differ).
  Limits: rotated pages and OCR lines keep the old approximate preview.

## 4 Scanner top row (code done, device check pending)
- Cause: the QA "scan with Google" button (round 11) pushed the fixed Row past the width; French labels made it worse.
- Fix: close stays pinned; flash / auto / speed / QA / grid in `PdfNovaHScroll` (scrolls, edge fade + arrows, peek).

## 5–8 Colours (in progress)
Plan: LightBackground + ice, ivory, beige, sage, gray (no charcoal / near-black: light-theme only, unreadable);
default blush ("Rose poudré") via a new settings key (old 'lightBackground' was always written); accents + burgundy,
coral, cyan, teal, amber, graphite (crimson labelled "PDF NOVA Red"); one horizontal row each + "More colours"
picker (custom ARGB stored in settings; accent sets generated with white-text contrast ≥ 4.5).
