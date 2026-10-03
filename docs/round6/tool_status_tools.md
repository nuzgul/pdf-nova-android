## Tools (worker "tools", round 6)

Evidence = host end-to-end tests: real input file → the engine call the screen makes with its options → output written
to disk → reopened by an independent reader (PDFium / Syncfusion / package:image / package:archive / OpenSSL) → content
verified. Test files are under `test/e2e/` unless another path is given. Emulator runs this round: integration_test/engine_test.dart 13/13 and test/e2e/device/tools_device.dart 4/4 (flutter drive). "emulator" = device run on emulator-5554
(x86_64); no physical phone yet. Rows marked *(other worker)* are outside this worker's area: their r6 rows supersede.

| Tool / feature | Status | Evidence (test file or device run) | Limits / reason |
|---|---|---|---|
| Merge (`merge`) | ✅ Production ready | emulator: integration_test/engine_test.dart 13/13 + test/e2e/device/tools_device.dart 4/4 (shared resources, order, rotation on Android PDFium); organize_e2e: 3 files incl. encrypted + Letter → order, sizes, text (PDFium + Syncfusion), photos, links; size regression | Bookmarks, form fields (AcroForm) and document properties of the inputs are not carried into the merged file |
| Split (`split`) | ✅ Production ready | organize_e2e: ranges "1-2, 3", every page; outputs reopened | Same as merge (pages only) |
| Extract pages (`extract_pages`) | ✅ Production ready | organize_e2e: pages 2,1 from an encrypted source | — |
| Organize: reorder / rotate / duplicate / delete / blank / add file (`organize`) | ✅ Production ready | organize_e2e: order, /Rotate 1/2 additive, blank page, page of another file; displayed orientation checked | — |
| Insert pages (`insert_pages`) | ✅ Production ready | organize_e2e: ruled blanks, page of another PDF, photo page, "fit to this document" | Insert-from-scanner path not run here (scanner) |
| Remove blank pages (`remove_blank`) | ✅ Production ready | organize_e2e: detection finds exactly the inserted blank pages; output order | Ink threshold heuristic (0.15 %) |
| Crop pages (`crop_pages`) | ✅ Production ready | organize_e2e: CropBox all / one page; later edits land where placed | Cropping hides, does not delete (stated in the tool) |
| Resize pages (`resize_pages`) | 🟡 Works with limitations | organize_e2e: A4 → Letter / A5 / Legal with margin; text + photo inside | Links / form fields keep their old positions (stated) |
| Table of contents (`toc`) | ✅ Production ready | organize_e2e: nested entries read back; heading detection | Detection is a size/bold heuristic |
| Compress (`compress`) | 🟡 Works with limitations | optimize_e2e: Light smaller on an uncompressed file, "not smaller" honest, Balanced/Max smaller on 300 dpi scans + pixels kept, cancel | Light gains are small on already-optimised files (often "not smaller"); Balanced/Max rasterise pages (text not selectable, stated) and can't shrink text/vector PDFs |
| Flatten (`flatten`) | 🟡 Works with limitations | optimize_e2e: filled form + highlight + note burned in, no fields left; editor_e2e: Annotate → Flatten on save burns everything in | Ink annotations made by other apps stay annotations (Syncfusion has no ink type); still shown, nothing lost |
| Repair (`repair`) | ✅ Production ready | optimize_e2e: file with cut xref/trailer diagnosed, rebuilt (Syncfusion + PDFium read it), raster and text-only modes, 60-page text-only | Badly damaged files may only come back as page images (stated) |
| Grayscale / B&W (`grayscale`) | ✅ Production ready | optimize_e2e: gray / B&W / auto, no colour pixel left, text layer searchable, one page only | Pages are re-rendered at 200 dpi (stated) |
| PDF/A (`pdfa`) | 🟡 Works with limitations | optimize_e2e: pdfaid part 2 + OutputIntents, words searchable in PDFium + Syncfusion | Archive copy is page pictures + invisible text (links/forms dropped, stated); not checked with a PDF/A validator (veraPDF) |
| PDF → JPG / PNG (`pdf_to_jpg`, `pdf_to_png`) | ✅ Production ready | create_convert_e2e: size = page × dpi, quality changes size, PNG lossless, picture content where drawn | Screen-only options (gray, ZIP) not driven headless |
| PDF → Text (`pdf_to_text`) | ✅ Production ready | create_convert_e2e: every page in order; image-only page handed to OCR | OCR quality: scan_ocr_ai rows |
| Extract images (`extract_images`) | ✅ Production ready | emulator (tools_device.dart) + create_convert_e2e: photo once at 1200×800; transparent PNG keeps alpha at its own size (fixed this round) | — |
| Image → PDF (`image_to_pdf`) | ✅ Production ready | create_convert_e2e: auto orientation, EXIF rotation, crop + turn, margins, Letter landscape fill, fit-to-image | — |
| Text → PDF (`text_to_pdf`) | ✅ Production ready | create_convert_e2e: Letter, 14 pt, justified, Arabic, 70 pages (20-page cap fixed), Inter embedded | — |
| Create PDF / templates (`create_pdf`) | ✅ Production ready | test/core/templates_test.dart: all 60 templates render; title + body in the text layer | — |
| Web → PDF (`web_to_pdf`) | 🟡 Works with limitations | Not rerun this round (Android WebView only; integration_test/web_test.dart in earlier rounds) | Needs internet; device-only engine |
| Office → PDF (`office_to_pdf`) | 🟡 Works with limitations | create_convert_e2e + Office QA (test/core/conversion_visual_test.dart, r6/office_qa/report.md): DOCX NCC 0.77–0.94, PPTX 0.72–0.97, XLSX 0.84–0.89 (grid 0.28: default column width fixed this round; Excel centred that table without a page-setup reason), word recall 95–100 %, page sizes equal | On-device "basic layout" (stated); some chart types are labelled placeholders; DOC/XLS/PPT/ODF need PDF NOVA Cloud (☁, not configured) |
| PDF → Word / Excel / PowerPoint (`pdf_to_office`) | 🟡 Works with limitations | create_convert_e2e: words of Office's PDF found DOCX 95.5–100 %, PPTX 100 %, XLSX 89.7–100 %; Office render-back NCC DOCX 0.40–0.92, PPTX 0.96–0.99; mixed page sizes kept (fixed this round, regression test) | XLSX = cell data (layout not reproduced, NCC ~0.2, stated "basic"); charts come back as pictures/shapes (docx_charts NCC 0.40) |
| Protect (`protect`) | ✅ Production ready | security_e2e: AES-256 (revision 6, fixed) refused without / with wrong password by PDFium + Syncfusion; AES-128 + permission bits; re-protect | — |
| Unlock (`unlock`) | 🟡 Works with limitations | security_e2e: not listed, not in implementedTools | Kept inactive by the owner's rule |
| Redact (`redact`) | ✅ Production ready | security_e2e: searched term + PII + drawn box gone from PDFium text, Syncfusion text, inflated content streams, 0 text objects; black / white boxes; verification failure; untouched page keeps text + link | Redacted pages become pictures (text no longer selectable, stated) |
| Metadata (`metadata`) | ✅ Production ready | security_e2e: read, remove chosen fields, spoof, EXIF found and stripped; removed values gone from the file bytes (one revision, fixed this round) | — |
| Watermark (`watermark`) | ✅ Production ready | design_e2e: text 45°, tiled 2×3, logo, multiply, page range; rotated pages upright (fixed) | — |
| Page numbers (`page_numbers`) | ✅ Production ready | design_e2e: Page N of M bottom centre, Roman from page 2, Times, custom pattern; rotated + cropped pages | — |
| Header & footer (`header_footer`) | ✅ Production ready | design_e2e: zones, tokens, logo, different first page, mirrored even pages; rotated page (fixed) | — |
| Stamp (`stamp`) | ✅ Production ready | design_e2e: framed stamp at the dragged place, page 1 only; rotated page | — |
| Letterhead (`letterhead`) | ✅ Production ready | design_e2e: generated header (page 1 only), PDF and picture letterheads behind every page, frame preset | — |
| Find & replace (`find_replace`) | 🟡 Works with limitations | forms_links_e2e: counts, case adaptation, whole word, regex, one occurrence, comments | A match split across text runs is counted but not replaced (stated) |
| Add links (`add_links`) | ✅ Production ready | forms_links_e2e: web / mail / tel / page links, underline look, moved link, highlight; read back by PDFium | — |
| Fill forms (`fill_forms`) | ✅ Production ready | forms_links_e2e: text, checkbox, radio, combo, multi-list read back; PDFium draws the value; flatten | Signature / button fields are listed as not fillable (stated) |
| Create form (`create_form`) | ✅ Production ready | forms_links_e2e: 5 field kinds at the drawn places, then filled | Unrotated pages |
| Sign (`sign`) | ✅ Production ready | editor_e2e: transparent signature image over text (text still visible), placed where set | Image signature, labelled "not a digital signature" |
| Certificate signature (`cert_sign`) | ✅ Production ready | security_e2e: CAdES SHA-256, ByteRange covers the file, `openssl cms -verify` OK, tampered copy fails | Visible box drawn in unrotated space on a turned last page |
| Compare (`compare`) | ✅ Production ready | forms_links_e2e: two contract versions → exactly the changed words per page | Word-level text diff (no visual diff) |
| Extract tables (`extract_tables`) | 🟡 Works with limitations | forms_links_e2e: table on every page, XLSX read back, CSV | Column heuristic: simple grid tables |
| Tool flow: progress / cancel / timeout (item 24) | ✅ Production ready | tool_scaffold_flow_test: page progress, Cancel ends at once without engine cooperation, 10-min stall watchdog with a clear message, engine error message, nothing saved | — |
| Wrong password on any tool | ✅ Production ready | security_e2e + emulator (tools_device.dart): fails fast with "incorrect password" (endless retry fixed) | Viewer password sheet: request to orchestrator (not this worker's file) |
| Edit PDF — Edit Text (existing) | ✅ Production ready | editor_e2e: new glyphs keep font / size / colour / bold / italic / position (Helvetica, Helvetica-Bold, Times-Italic, Courier exact; subset Inter → full Inter); test/core/pdf_font_edit_test.dart | Fonts not bundled: metric-compatible or nearest substitute, shown in the inspector |
| Edit PDF — Add Text | ✅ Production ready | editor_e2e: sans / serif bold / mono italic, colour, size, right align, underline, 90° rotation, Unicode | — |
| Edit PDF — Add Image | ✅ Production ready | editor_e2e: placement, opacity, rounded corners, border, crop | — |
| Edit PDF — Highlight / Underline / Strike-out | ✅ Production ready | emulator (engine_test, tools_device: flatten on save) + editor_e2e: 3 markup annotations read by Syncfusion, yellow rendered, flattened on save | — |
| Edit PDF — Draw (pen / marker) | ✅ Production ready | editor_e2e: ink annotations, marker with Multiply as content, flatten on save | — |
| Edit PDF — Shapes, Line, Arrow | ✅ Production ready | editor_e2e: 4 filled shapes, 40 % rotated square, line, arrow head, check, cross | — |
| Edit PDF — Link | ✅ Production ready | forms_links_e2e (Add Links tool) | — |
| Edit PDF — Whiteout | 🟡 Works with limitations | editor_e2e: covered pixels, colour, feather + grain | Visual only: text stays in the file (labelled; Redact removes it) |
| Edit PDF — Redaction | ✅ Production ready | security_e2e (Redact tool) | See Redact |
| Edit PDF — Annotations (sticky note, stamp) | ✅ Production ready | editor_e2e: note text read by Syncfusion, stamp as page text | — |
| Edit PDF — Signatures | ✅ Production ready | editor_e2e + test/widget/sign_ux_test.dart | — |
| Edit PDF — Select & Move, Move | ✅ Production ready | editor_e2e (gesture = one undo step, export at new place); test/widget/focused_edit_test.dart | — |
| Edit PDF — Multi-select | ✅ Production ready | test/widget/editor_multiselect_test.dart (long-press, group drag, saved positions, group delete, undo); editor_e2e history | New this round; long-press hint shown in the selection bar |
| Edit PDF — Undo / Redo / Delete | ✅ Production ready | editor_e2e history; editor_multiselect_test; test/core/editor_model_test.dart | — |
| Edit PDF — Resize / Rotate | ✅ Production ready | editor_e2e (resize to 100×100 exported); test/core/editor_model_test.dart geometry | — |
| Edit PDF — Zoom | ✅ Production ready | test/widget/focused_edit_test.dart (focus zoom, pinch zoom never draws) | UI only |
| Edit PDF — Font controls, Colours | ✅ Production ready | editor_e2e: inspector overrides (size 18, colour, bold) and Add Text styles in the output | — |
| Edit PDF — Save | ✅ Production ready | editor_e2e: new file, original byte-identical | — |
| Edit PDF — Scanned page → Edit Text (OCR fallback) | ✅ Production ready | editor_e2e (recognised line rewritten over a paper patch, scan kept); test/widget/ocr_edit_test.dart; test/core/editable_ocr_test.dart | OCR accuracy on device: scan_ocr_ai rows |
| Scan (+ duplex, high-speed, ID, receipt, book) *(other worker)* | 🟡 Works with limitations | scan_ocr_ai worker (r6 item 10) | Camera flows need a device |
| OCR / Searchable PDF / Receipt extract *(other worker)* | 🟡 Works with limitations | scan_ocr_ai worker (r6 item 11) | — |
| Ask PDF / Summarize / Tasks / Translate / AI Study / Ask across PDFs *(other worker)* | ☁ Needs backend/service | scan_ocr_ai worker (r6 item 13) | Written answers need Cloud AI |
| Reader / Reading mode / Read Aloud *(other worker)* | 🟡 Works with limitations | perf / scan_ocr_ai workers | — |
