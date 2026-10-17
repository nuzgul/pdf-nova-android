# Round 20 — progress (lacks-most features)

Request: `OWNER_REQUEST.md`. Branch `claude/bold-mirzakhani-86f077`.

## Plan (decisions)
- **A. Open Office / text files.** "Open with" + "Share to" PDF NOVA for DOCX / XLSX / PPTX (VIEW + SEND) and TXT (VIEW
  only: a SEND of text/plain is a text snippet, not a file). MainActivity keeps the real extension of the incoming
  file; `_openIncoming` converts on the phone (existing Office engine, `textToPdf` for TXT) behind a progress dialog,
  saves the PDF to the library and opens the viewer. Opening counts as reading (free, no operation used, per
  `docs/ADS.md`). "Find all documents on the phone" (All-files access) NOT done: it needs `MANAGE_EXTERNAL_STORAGE`,
  which the manifest avoids on purpose and Google Play reviews with a declaration → owner decision.
- **B. Translate keeping the layout.** The disabled "Preserve exact layout" switch becomes real for a document with the
  on-device engine: paragraphs are read as Edit Text sees them (`editableTextUnits` + paragraph grouping), translated
  with ML Kit one by one, and written back in place with the Edit Text engine (`PdfiumPage.editText`, wrap in the
  paragraph's width, size reduced up to 25 % to fit the paragraph's lines plus the free room below). Scanned pages
  (no text) are kept as they are and counted. Cloud engine: not in layout mode (one request per paragraph would hit
  the AI caps).
- **C. Magic eraser for scans.** Scan review gets an eraser tool: brush over a finger, stain, stamp or handwriting;
  the strokes become the page's `EraseMask` (merged with any object removal) and the existing `_erase` fill grows the
  paper back on reprocess and export. Undo / clear in the eraser screen.

## Log
- 2026-10-17: research + plan.
