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
- A done (515cf2b): manifest VIEW (docx/xlsx/pptx/txt) + SEND (pdf/docx/xlsx/pptx); `MainActivity.extensionOf` names
  the cached copy by its type; `lib/features/files/incoming_files.dart` (`incomingToPdf`); `_openIncoming` converts
  behind a "Converting…" dialog, saves as `SourceType.converted`, opens the viewer. Test `test/core/incoming_files_test.dart`.
- B done (fca1b48): `lib/features/ai/translate_layout.dart` (`readLayoutBlocks` → `OfflineTranslation.translateAll` →
  `writeTranslatedLayout`), edit_items refactor (`pageTextObjects`, `paragraphsOf`), Translate screen switch enabled
  for a document + on-device engine (bilingual off in that mode), 5 strings × 6 languages. Tests
  `test/core/translate_layout_test.dart` (English → French in place, → Arabic right-aligned, blank kept, fitScale) +
  widget check in `ai_not_configured_test.dart`.
- C done (73da62c): `lib/features/scan_review/magic_eraser.dart` (`paintedMask`, `MagicEraserScreen`), review tool
  button "Magic eraser" (active when the page has an erase mask), "Reset" in the eraser restores the page.
  Tests `test/core/magic_eraser_test.dart` (turn mapping, continuity, merge, pipeline fill, widget) + review row.
- Regression: editor suites 46 pass / 1 known (editor e2e "OCR fallback path", pre-existing); scan review /
  processing 28 pass; `flutter analyze` clean; Android debug build (qa, arm64) compiles with the new manifest / Kotlin.

- 2026-10-18 02:30: QA APK (release, qa flavor, arm64, 89.4 MB) built from ec3b78c → worktree `dist/PDF-NOVA-1.0.0-qa-arm64-round20.apk`, given to the owner; not yet tried on the phone.

- 2026-10-18 (owner, after the first APK): Translate screen — engine cards one sentence + (i) sheet with the details
  (`PdfNovaChoiceCard.onInfo`); order now: language / engine → result → live preview → scope & output; a layout
  translation shows a result card (first page, notes, Open / Share) instead of a snack. Layout engine closer to the
  original: pieces of a line in another look (bold word, link colour) join their line and paragraph instead of being
  translated alone on top; written in the paragraph's main look; size reduced only as much as the real wrap needs
  (3 % steps, floor 72 %); repeated texts (headers / footers) translated once. Tests: translate_layout 6, widget (i). QA APK rebuilt 03:18 from 8c115db (same dist path), given to the owner; phone test open.

## Open / next
- Phone test with a QA APK: open a .docx / .xlsx / .pptx / .txt from Files and from a mail attachment ("Open with" and
  "Share"); translate a real multi-column PDF EN → FR and → AR with "Preserve exact layout" (ML Kit models download);
  magic eraser on a real finger / handwriting photo.
- Owner decisions: (1) "Find all documents on the phone" needs All-files access (`MANAGE_EXTERNAL_STORAGE` + Play
  declaration) — not built; (2) monetisation: all three are free today (opening = reading; on-device translation is
  free AI; the scan export already counts as an operation) — gate any of them behind Pro / rewarded ads?
- Known limits: layout translation skips text inside form XObjects / annotations and scanned pages; a translation
  that can't fit even at 75 % size runs below its paragraph; no zoom while painting in the eraser.
# Round 20 — feature-gap quick wins (2026-10-17)

Source: the research `docs/research/feature-gap-2026-10.md` (branch `claude/bold-mirzakhani-86f077`, not merged).
Owner: "Do all of that"; weekly usage was 70 %, so the owner chose quick wins now, no All-files access, and share-link /
request-signatures later (they need the R2 card and an e-mail service).

## Done (host-tested; not yet tried on the phone)
1. **Open with PDF NOVA for Word / Excel / PowerPoint / text**: manifest VIEW (+ SEND without text/plain) for
   docx / xlsx / pptx / txt; `MainActivity.safeName` keeps the extension (or derives it from the MIME type);
   `lib/features/conversion/open_any.dart` converts on the phone (Office engine / `textToPdf`), the PDF is saved to the
   library and opened. Legacy .doc/.xls/.ppt are not offered (cloud-only). Test: `test/core/open_any_test.dart`.
2. **Business card → Add to contacts**: `ContactCard.toContactFields` → `PlatformBridge.addContact` →
   `ContactsContract.Intents.Insert` (contacts app's own form, filled in; no contacts permission). Copy contact stays.
   Test: `test/core/business_card_test.dart`.
3. **Audio summary**: "Save as audio (MP3)" on the summary (Summarize screen + summary cards); the phone's voice engine
   via `exportSpeechMp3`, saved like other exports. Free (on-device TTS; the summary itself is behind the AI gate).
4. **AI citations**: they already opened the cited page; now the viewer also highlights the quote's first words
   (`/viewer?...&find=`; the view stays on the cited page).

## Not done (next rounds)
- Voice questions in Ask PDF; layout-preserving translation; magic eraser for scans; auto-detect form fields;
  handwriting OCR (AI vision); share as link / QR (needs R2 card); request signatures (needs e-mail service + terms);
  "find all documents" list (owner: no All-files access).
- Phone QA of items 1–4 (open a .docx from Files / WhatsApp, Add to contacts on a card scan, MP3 of a summary,
  tap a citation).

## Merged 2026-10-28 (owner: "do all … then merge and push")
Both branches merged into master through `claude/recover-project-handoff-ac9119`. Item 1 above (`open_any.dart`,
`open_any_test.dart`) was dropped: the other branch's `lib/features/files/incoming_files.dart` (progress dialog, empty
text and error mapping, `test/core/incoming_files_test.dart`) does the same. Items 2–4 kept; layout-preserving
translation and the magic eraser come from the other branch. Phone QA of everything still open.
