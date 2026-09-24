# Paperly PDF engine

No single Flutter library covers everything, so the PDF stack is split by responsibility behind
`lib/core/pdf/` services. Every capability below was checked against the package source in the pub cache
(pdfrx 2.6.5 / pdfrx_engine 0.6.1 / pdfium_dart 0.3.1, pdf 3.13.1, syncfusion_flutter_pdf 34.2.9), not assumed.

| Capability | Engine | How |
|---|---|---|
| Rendering, zoom, continuous scroll | **pdfrx** (PDFium, MIT/BSD) | `PdfViewer`, lazy per-page rendering + tile cache |
| Text extraction / search / selection | pdfrx | `PdfPage.loadStructuredText()` (char rects), `PdfTextSearcher` |
| Outline / links | pdfrx | `loadOutline()`, `loadLinks()` |
| Open encrypted PDFs (valid password) | pdfrx | `PdfPasswordProvider` |
| Merge / split / reorder / rotate / delete / duplicate / extract | pdfrx | `document.pages = [...]` across docs, `rotatedBy`, `encodePdf()` |
| Unlock (valid password only) | pdfrx | open with password → `encodePdf(removeSecurity: true)` |
| Image → PDF, scan → PDF, raster pages | **pdf** | JPEG page images written by the pure-Dart `pdf` package in an isolate. (Importing pages from pdfrx `createFromJpegData` documents crashes PDFium in `FPDF_ImportPagesByIndex`, so it is not used.) |
| Edit **existing** text objects | PDFium via `pdfium_dart` | `FPDFTextObj_GetText` / `FPDFText_SetText` / `FPDFPageObj_Transform` / `FPDFPage_RemoveObject` / `FPDFPage_GenerateContent`. If the new text only reuses characters the object already shows, the original (often subset) font is kept; otherwise the object is redrawn with the embedded Inter / Noto Naskh font at the same matrix, size and colour (a subset font would render missing glyphs as blanks). Verified on device with new glyphs. |
| Add text / images / shapes / ink | PDFium | `FPDFPageObj_CreateTextObj`, `FPDFPageObj_NewImageObj`, path objects, `FPDFPage_InsertObject` |
| Annotations (highlight, ink, square, …) | PDFium | `FPDFPage_CreateAnnot`, `FPDFAnnot_AddInkStroke`, `FPDFAnnot_SetColor` |
| Flatten | PDFium | `FPDFPage_Flatten` |
| Form filling | syncfusion_flutter_pdf | `PdfDocument.form.fields`: text, checkbox, radio, combo, list (signature/button fields are listed as not fillable); appearance streams regenerated (`setDefaultAppearance(false)`); optional flatten |
| Password protection (AES-256) | syncfusion_flutter_pdf | `document.security` |
| Metadata read/remove | syncfusion_flutter_pdf | `document.documentInformation` + XMP removal |
| Watermark / page numbers / header-footer / stamps | syncfusion_flutter_pdf | draw on `page.graphics` of existing pages |
| Text → PDF, searchable PDF | **pdf** (Apache-2.0) | `PdfTextRenderingMode.invisible` OCR layer over page image; Arabic via bundled Noto Naskh Arabic + RTL |
| Print | **printing** | `Printing.layoutPdf` |
| Web page → PDF | Android WebView print | `paperly/web` channel: attached invisible WebView loads the URL, `createPrintDocumentAdapter` → `android.print.PdfConvert` (A4, selectable text) |
| Word diff (compare) / tables | pure Dart | `text_diff.dart` (Myers), `table_extract.dart` (line + column-projection heuristic) over `loadStructuredText` |

## True redaction (`core/pdf/redaction.dart`)
Text objects in real PDFs rarely align with the user's selection (one object may hold a whole paragraph, glyph
positions depend on the font matrix), so object-level removal can leak partial text. Paperly instead **rasterizes
each page that contains a redaction zone** (200 DPI render via pdfrx, annotations and form widgets included),
burns opaque black boxes into the bitmap, and replaces that page with the image in a **new** document. Pages without
redactions are copied untouched. The original page's text, vectors, images and annotations are not carried over,
and neither are document metadata, bookmarks or attachments (the new document only receives pages).

Marks come from drag-selected areas and/or "find & mark all" (`PdfPageText.allMatches` fragment rects).

`verifyRedaction` re-opens the output and fails the export (`FailureKind.redactionVerificationFailed`, nothing
saved) if any redacted page still has extractable text, or if any searched term still occurs anywhere in the file.
Trade-off shown to the user up front: redacted pages lose selectable text. Whiteout is a separate tool and is
labelled "not secure redaction".

## Compression (honest)
- **Light**: lossless re-save (object stream / Flate recompression, metadata optional) — text stays selectable.
- **Balanced / Maximum**: each page is rendered to JPEG (150 DPI q75 / 100 DPI q55) and rebuilt. Text becomes
  non-selectable; the UI says so before running.
- Result screen shows the real byte sizes of the written file. If the output is not smaller, the original is kept,
  the user is told, and no credit is consumed.

## Threading
PDFium is not thread-safe and its font-mapper callbacks are bound to pdfrx's worker isolate. Direct PDFium edits
(`pdfiumEdit` / `pdfiumRead`) take the native document handle and run the edit function **on that worker** via
`PdfrxEntryFunctions.instance.compute`; calling PDFium from any other isolate aborts with "Cannot invoke native
callback from a different isolate". The functions sent there must be built in top-level code so they capture only
sendable values. Rasterization loops yield per page and report real `page i of n` progress. Pure-Dart work
(Syncfusion, `pdf`, image encoding) runs in `Isolate.run`.

## Large files
The viewer never renders all pages: pdfrx renders visible pages only, at the current zoom, with a bounded cache.
Batch operations (compress/redact/OCR) process one page at a time and release each bitmap before the next.
