# Feature matrix

Truthful map of every tool. **Tested** legend: `device` = automated test on the Android emulator against the real
engines; `unit` = host unit/widget test of the logic; `release` = exercised in the minified release APK;
`manual` = exercised by hand on the emulator; `—` = not tested.

Columns 3–10: **audit baseline (2026-09-25, before the fix pass)**. Last column: **state after the fix pass**, with how it was verified (details in `docs/TEST_REPORT.md`).

| Feature | Screen / route | Implemented | Functional | Provider | Offline | Cloud | Requires API | Tested | Notes | After fixes |
|---|---|---|---|---|---|---|---|---|---|---|
| PDF Reader | `/viewer` | Yes | Yes | pdfrx (PDFium) | Yes | No | No | manual | search, outline, bookmarks, thumbnails, print || Unchanged. Viewer cache audited (pdfrx 100 MB memory cache + disk thumbnails) |
| Reading mode / Night filter | `/viewer?reading=1` | Yes | Yes | pdfrx | Yes | No | No | manual | || Unchanged |
| Read Aloud | `/read-aloud` | Yes | Yes | Android TTS | Yes | No | No | unit (splitter), manual | needs an installed voice || Unchanged |
| Scan to PDF (+batch, ID, receipt, book) | `/scanner` | Yes | Yes | pure-Dart detection + `image` | Yes | No | No | unit (detection/processing) | detection assumes bright page on darker background; no corner smoothing; book = no dewarp || Edge/Hough quad detector + region fallback, per-side scoring, corner smoothing, ~6.7 fps, receipt/card options, Document filter, photo-safe shadow removal, business-card contact (vCard copy), post-scan actions · unit + robust synthetic tests; live camera not exercised on the emulator |
| Image → PDF | `/image-to-pdf` | Yes | Yes | `pdf` package | Yes | No | No | device (via engine), release | || Picker copies discarded after import |
| Text → PDF | `/text-to-pdf` | Yes | Yes | `pdf` package | Yes | No | No | manual | || Used for the device ad tests (release, 5 exports) |
| Web page → PDF | `/web-to-pdf` | Yes | Yes | Android WebView print | Needs internet | No | No | device, release | || http:// upgraded to https:// (cleartext forbidden in release) |
| Edit text (existing) | `/editor` | Yes | Partly | PDFium | Yes | No | No | device | new glyphs fall back to Inter Regular (style not preserved) || Font traits read (name/weight/italic/flags/colour/matrix/render mode); closest face on replace (Times/Courier variants, Inter + slant, Noto Arabic); preview in source style · unit + device |
| Add text / image / shape | `/editor` | Yes | Partly | PDFium | Yes | No | No | device | selection/resize only bottom-right; no rotate; shapes rect/ellipse/line/arrow only; undo floods on drag || Select on insert, drag anywhere, 8 resize + rotate handles on rotated items, 8 shapes with stroke/fill/opacity, true z-order, duplicate / forward / backward, gesture = 1 undo step, "Move" tab removed · unit + device export (rotated text/image/shapes) |
| Annotate | `/annotate` | Yes | Yes | PDFium annotations | Yes | No | No | device, manual | || Shapes are now page content (fill/opacity/rotation render identically everywhere); markup/ink/notes still annotations |
| Whiteout | `/annotate?tool=whiteout` | Yes | Yes | PDFium | Yes | No | No | device | visual only (labelled) || Resizable via handles |
| Sign | `/sign` | Yes | Yes | PDFium image | Yes | No | No | manual | image signature (labelled) || Signatures get resize/rotate handles; one undo step per drag |
| Fill forms | `/forms` | Yes | Yes | Syncfusion | Yes | No | No | device | || Unchanged |
| Merge / Split / Extract / Organize | `/merge` `/split` `/organize` | Yes | Yes | pdfrx | Yes | No | No | device | || Unchanged |
| Crop pages | `/crop` | Yes | Yes | PDFium CropBox | Yes | No | No | device | || Unchanged |
| Compress | `/compress` | Yes | Yes | Syncfusion / raster | Yes | No | No | device | || Unchanged |
| Flatten / Repair | `/flatten` `/repair` | Yes | Yes | Syncfusion / pdfrx | Yes | No | No | device | || Unchanged |
| PDF → JPG / PNG / Text | `/pdf-to-image` `/pdf-to-text` | Yes | Yes | pdfrx | Yes | No | No | manual | || Unchanged |
| Insert pages | `/insert-pages` | Yes | Yes | PDFium | Yes | No | No | device | blank pages, pages of another PDF (with range) or new scans at any position || New |
| Remove blank pages | `/remove-blank` | Yes | Yes | PDFium render + ink test | Yes | No | No | device + emulator UI | pages with <0.15 % ink; review/keep before removing || New |
| Grayscale / B&W | `/grayscale` | Yes | Yes | PDFium render → JPEG | Yes | No | No | device + emulator UI | raster at 200 dpi, text layer re-applied (searchable) || New |
| Resize pages | `/resize-pages` | Yes | Yes | PDFium transform | Yes | No | No | device | A4/Letter/Legal/A5/A3, margin; annotations not moved || New |
| Extract images | `/extract-images` | Yes | Yes | PDFium image objects | Yes | No | No | device | original pixels, duplicates skipped || New |
| Table of contents | `/toc` | Yes | Yes | Syncfusion bookmarks | Yes | No | No | unit | add/rename/indent/reorder || New |
| Letterhead / background | `/letterhead` | Yes | Yes | PDFium XObject/image behind content | Yes | No | No | device | PDF or image; first page only option || New |
| PDF/A archive | `/pdfa` | Yes | Yes | Syncfusion PDF/A-2b | Yes | No | No | unit + device | raster pages + invisible text; links/forms not kept (stated) || New |
| Find & replace | `/find-replace` | Yes | Partly | PDFium text objects | Yes | No | No | device + emulator UI | matches split across text runs are counted but not replaced (stated); following runs on the line close up || New |
| Create fillable form | `/create-form` | Yes | Yes | Syncfusion form fields | Yes | No | No | unit + emulator UI | text, paragraph, checkbox, signature; unrotated pages || New |
| Add links | `/add-links` | Yes | Yes | Syncfusion link annotations | Yes | No | No | unit + emulator UI | website, email, phone, page || New |
| Double-sided scan / blank backs / book split | `/scanner?mode=duplex` | Yes | Yes | scan session + gutter finder | Yes | No | No | unit (order) | backs interleave after their fronts; blank sides skipped on export; book photo → two pages || New |
| **Office → PDF** | `/convert` | UI + HTTP client | **No** | Remote (none deployed) | No | Yes | Conversion server | — | tool greyed out ("needs cloud service") || **Yes on-device** for DOCX/XLSX/PPTX (basic layout, stated up front); DOC/XLS/PPT/ODF/RTF + high fidelity via PDF NOVA Cloud (Gotenberg) when configured, else "This conversion requires PDF NOVA Cloud." · unit + device |
| **PDF → Office** | `/convert?dir=from_pdf` | UI + HTTP client | **No** | Remote (none deployed) | No | Yes | Conversion server | — | greyed out || **Yes on-device**: DOCX (editable text only), XLSX (detected tables), PPTX (pages as pictures), each stated before converting · unit + device + release UI (PDF → DOCX); PPTX to open in PowerPoint pending |
| Protect / Unlock / Metadata | `/protect` `/unlock` `/metadata` | Yes | Yes | Syncfusion / pdfrx | Yes | No | No | device | || Unchanged |
| Redact (true) | `/redact` | Yes | Yes | raster + verify | Yes | No | No | device | || Unchanged |
| Watermark / Page numbers / Header-footer / Stamps | `/design` | Yes | Yes | Syncfusion | Yes | No | No | device, unit | || Stamps rotate/resize on the canvas |
| OCR text / Searchable PDF | `/ocr` | Yes | Yes | ML Kit (Latin) + Tesseract (Arabic) | Yes | No | No | device, release | Arabic digits weak (fast model) || "No text" errors now say which case (OCR found nothing / no text layer / no tables) |
| Receipt extraction | `/receipt` | Yes | Yes | regex parser | Yes | No | No | unit | || Invoice number: first keyword match that contains a digit |
| Compare PDFs | `/compare` | Yes | Yes | Myers word diff | Yes | No | No | unit | || Unchanged |
| Extract tables | `/tables` | Yes | Yes | column heuristic | Yes | No | No | unit, manual | || Same detector feeds PDF → XLSX |
| **Summarize** | `/ai/summary` | UI | **No (not a summary)** | local TF-IDF sentence picking | Yes | — | — | unit | shows 7 verbatim sentences || **Structured, type-aware** (12 types, key facts with page chips, "Not specified", key sentences) on-device; written overview/key points with Cloud AI (map→reduce for long docs) · unit + device + release UI |
| **Find action items** (Home) | `/ai/summary?focus=actions` | UI | **No (looks like summary)** | keyword filter | Yes | — | — | — | same card as summary || Renamed **Tasks & Deadlines** (`/ai/tasks`, tool + Home chip + post-scan): Task / Responsible / Deadline / Amount / Source; exact empty message · unit + device + release UI |
| Ask PDF | `/ai/ask` | Yes | Retrieval only | BM25 passages | Yes | — | — | unit, manual | no written answers || "Found in the document" facts + passages on-device; cited written answers with Cloud AI · unit |
| **Translate** | `/ai/translate` | HTTP client only | **No** | none | No | Yes | AI backend | — | greyed out || Real screen (text / page / document → EN FR AR ES DE IT, save as PDF); "Cloud translation isn't configured yet." without Cloud AI · widget + release UI |
| **AI Study** | `/ai/study` | HTTP client only | **No** | none | No | Yes | AI backend | — | greyed out || Real screen (notes, flashcards, scored quiz, Q&A, glossary, explain; page / range / document); needs Cloud AI (says so) · unit (mock) |
| **Ask across PDFs** | `/ai/multi` | Local retrieval only | **No** | none | — | Yes | AI backend | — | greyed out || Balanced multi-document retrieval with document · page labels; written answers with Cloud AI · unit |
| Premium (Play Billing) | `/premium` | Yes | Needs Play products | in_app_purchase | — | Play | Play Console products | unit (gate) | || Unchanged (needs Play product ids) |
| Rewarded ad (+2 credits) | reward sheet | Yes | Yes | AdMob | No | — | AdMob ids | unit, widget | || Verified in release on device with Google test units: offer → ad → +2 via callback → export continues; 90 s interstitial cooldown after it |
| Interstitial ads | success "Done" | Yes | **Effectively never** | AdMob | No | — | AdMob ids | unit (policy) | one per install; only via Done; see ADS_AUDIT.md || **Working**: 30 s session rule (once/session) + 3/5/7 count rule at safe transitions, preloaded, premium/config suppression · unit + widget + release on device (session ad after 30 s, count ads after #3 and #5 Done/Back, none before save) |
| Global search | `/search` | Yes | Partly | Drift + title match | Yes | No | No | — | no tool keywords/accents; stream per keystroke || Tools first + instant, files debounced 200 ms, keywords in 6 languages, accent/case/Arabic-diacritic folding, from Home/Files/Tools · unit + release ("shrink" → Compress) |
| Auto-purge temp files | Settings | Yes | Partly | startup sweep | Yes | No | No | — | deletes all of `cache/work` at startup, no age rule, misses picker cache || TemporaryFileManager: managed dirs only, 24 h rule at start/resume, picker copies discarded at once, real size readout, never library/signatures/originals · unit |

## UX and feature-quality pass (2026-09-26)

| Feature | What changed | Verified |
|---|---|---|
| Splash | App name reveals left to right with one faint brand-colour sweep (~780 ms); reduced motion → still frame; name from `AppConfig.appName` | release UI |
| Tool cards / info sheet | Title 1 line, description 2 lines (card height follows text size); info button (48 dp, own TalkBack node) and long-press open a sheet: icon, name, full description, typical use, Open tool; tap still opens the tool. All 61 descriptions rewritten in 6 languages | widget + release UI |
| Popular Tools | Edit PDF, Scan to PDF, Find & Replace, Office to PDF, then Compress, Split, OCR, PDF → JPG | unit + release UI |
| Visible storage | `Documents/PDF NOVA/{PDF,Scans,Signed,Word,Excel,PowerPoint,CSV,Images,Converted,Exports}` (MediaStore, no permission); picked folder (SAF, persisted); app-only; Settings shows the real place; folder name configurable with migration | unit + release (files listed with adb) |
| Redact | Preview boxes: draw, move, resize, delete; search matches become boxes; "Apply redactions" does the permanent removal; terms re-verified only when all their boxes were kept | widget (editor) + device engine |
| Add Link | Long-press / slide / double-tap text or long-press a picture → Copy, Highlight, Add link (target guessed from the text); custom areas; existing links editable/removable; move/resize/delete before saving | unit + widget |
| Create form | Same editor: fields move/resize/delete | widget |
| Sign PDF | Large pad (~2/3 of the space), gesture owned by the pad (no scrolling while signing), Undo/Clear/Place; animated switch to placing and back when the signature is deleted | widget |
| Header & Footer | Left/centre/right zones for header and footer: text (tokens), page number, Page X of Y, total, date, file name, logo; live preview; font, size, colour, margin, logo size, range, different first page, mirrored even pages | unit (model + export) |
| Scanner | White outside the photo, thin border desk remnants whitened (never large areas), faint text kept by the Document filter | unit (synthetic black-table scans) |
| PDF → Word | Editable text with fonts, sizes, bold/italic, colours, alignment, spacing, line pitch, tables (source font, bold header), pictures, page size/margins, header/footer with PAGE/NUMPAGES | unit + device + Word 16 (opens without repair, 2 pages, table, picture, fields; edited text saved and reopened) |
| PDF → PowerPoint | Page graphics as slide background + editable text boxes in place | unit + device + PowerPoint 16 (2 slides, A4, fonts/sizes/bold kept) |
| PDF → Excel | Amounts stored as numbers, columns sized | unit |
| Cloud conversion | `CloudOfficeConversionProvider` offered only for what `GET /v1/convert/capabilities` reports; Worker converts through Adobe PDF Services once `ADOBE_CLIENT_ID`/`ADOBE_CLIENT_SECRET` are set | Worker deployed; capabilities endpoint live (empty until keys) |
| AI Study | 15 modes (notes, key concepts, glossary, explain simply, section summary, outline, mind map, formulas, compare, flashcards, quiz, practice, exam mode, likely questions, memory review) + Ask me tutor; whole-document coverage; outline/summary/mind map merged across parts; page sources; copy/share/regenerate/save sets | unit + widget + live backend (compare, assess) |

## Round 6 tool QA (2026-10-03)

Every tool's engine was run end to end on host PDFium / Syncfusion with real input files and the options its screen
passes; the written output was reopened by independent readers (list and test files in docs/PDF_ENGINE.md →
"End-to-end tests"). Status per tool: docs/TOOL_STATUS.md. Defects found and fixed in this pass:

| Area | Defect (before) | Fix | Regression test |
|---|---|---|---|
| Merge, split, extract, organize, insert, remove blank, redact, repair | Shared fonts / pictures copied for every page (30-page 41 KB file → Organize 639 KB, merge of two 1.28 MB, 5-page split 107 KB) | `assemblePdf`: one PDFium import per source, then move/rotate (43 KB / 85 KB / 25 KB) | organize_e2e "shared fonts and pictures stay shared" |
| Compress Light | Syncfusion never recompressed loaded streams: every test file came out bigger → always "not smaller" | smaller of Syncfusion and PDFium rebuild (uncompressed report 198,769 → 181,316 B) | optimize_e2e "compress Light" |
| Text → PDF, Repair (text only), AI / translation saves | `pw.MultiPage` default limit: more than 20 pages threw | `maxPages: 5000` | create_convert_e2e (70 pages), optimize_e2e (60 pages) |
| Watermark, page numbers, stamps, header & footer | Drawn in unrotated space: sideways along an edge on /Rotate 90 pages | `displayedSpace` transform | design_e2e rotated-page tests |
| Wrong password (all tools, organize add-file) | pdfrx retried `() => pw` forever (endless spinner on Android; "corrupt PDF" after ~30 s on Windows) | `passwordOnce` | security_e2e "wrong password" |
| Protect AES-256 | Revision 5 (deprecated; single SHA-256 password check) | AES-256 revision 6 | security_e2e "protect AES-256" |
| Extract images | Transparent logos / signatures lost their mask (filled rectangle) | masked bitmap at the picture's own size, PNG with alpha | create_convert_e2e "extract images" |
| Annotate → Flatten on save | Pen / marker strokes stayed ink annotations (Syncfusion's flattener has no ink type) | strokes written as page content when flattening | editor_e2e "Annotate" |
| Re-editing a PDF NOVA-edited file | Text set in a renamed bundled face read back as family "Nv Inter Bol" → nearest fallback | `normalizeFontName` strips the "Nv" prefix | editor_e2e "Edit Text" |
| Tool flow (item 24) | Cancel only took effect when the engine call returned; no limit on a hung call | Cancel ends the wait at once; stall watchdog (10 min without progress) with a clear message | tool_scaffold_flow_test |
| Edit PDF multi-select | Not available | Long-press adds/removes objects; drag moves all, Delete removes all (one undo step each) | editor_multiselect_test (widget), editor_e2e history |
| PDF → Word | A landscape page after a two-column portrait page came back with the first page's size (section opened by the column break kept the old size) | the section that starts on a page takes that page's size | create_convert_e2e "PDF -> Word keeps each section page size" |
| XLSX → PDF | Default-width columns printed 5 % wider than Excel (51.55 pt vs 49.06 pt) | default width = base + 5 px, no round-up to 8 px | test/core/office_to_pdf_test.dart (calibrated value), Office QA NCC 0.13 → 0.28 |
| Remove metadata | Incremental save: the removed author / keywords were still in the file's earlier revision | full rewrite (one revision) | security_e2e "metadata" (raw bytes) |
