# scan_ocr_ai — round 6 progress (items 10, 11, 13, 18/19, 20, 24)

Scratch outputs: r6/scan/ (scanner), r6/ocr/ (OCR), r6/ai/ (AI live runs).

## Plan
1. [x] Scanner host retest: scanner_benchmark_test + live replay (baseline numbers).
2. [x] Multi-page batch scene (host test: several scenes → preparePhoto/processScan → PDF → reopen PDFium, page count + content).
3. [x] OCR page cache (item 18): lib/core/ocr/ocr_cache.dart, keyed by file sha1 + page + dpi + enhance + language + engine version;
       used by ocrPdf (Searchable PDF / OCR Text / scanOcr → AI, Read Aloud, conversions) and recognizeForEdit (Edit Text).
       Test: second use performs no recognition; edit → recognised again.
4. [x] AI reuse (item 19): page texts + AiCorpus (chunks + BM25 index) cached per document version (path/size/mtime) in loadCorpus;
       progress already shown (OcrProgress / _loaded). Test.
5. [x] AI live run (item 13) against the live Worker, ≤ ~60 calls: every AI tool on real documents, grounding + page refs.
6. [x] OCR emulator run (item 11): six languages, OCR Text + Searchable PDF (search, selection boxes on words, copy text), accuracy + time/page.
7. [~] Scanner emulator runs (item 10): posters dark desk, light desk, shadows, perspective, rotated, Arabic, handwriting, coloured, batch.
8. [x] Performance (item 20/21): measure scanner live/final + OCR + AI before/after.
9. [x] Item 24 review for owned screens (timeouts, cancel, errors, no eternal spinner).
10. [x] tool_status_scan_ocr_ai.md, docs (SCANNER_ARCHITECTURE, OCR, AI_*), format + analyze, final tests.

## Log
- 17:20 Step 1 done: scanner_benchmark_test + scanner_live_replay_test 41/41 green, numbers identical to SCANNER_ARCHITECTURE (r6/scan/bench_before.txt).
- 17:45 Steps 3+4 done: OcrPageCache in OcrService (ocr_service.dart; SHA-1 of file in isolate, page, language, ocrEngineVersion,
  dpi>=, enhance exact/any; LRU 400), used by ocrPdf (searchable_pdf.dart, enhance now bool? null=any) and recognizeForEdit
  (editable_ocr.dart, boxes rescaled to its render). CorpusCache (doc_index.dart) used by loadCorpus (cloud_gate.dart; key path|size|mtime|ocrLang;
  encrypted docs never cached). Test: test/core/ocr_cache_test.dart 2/2 + editable_ocr/ocr_pipeline/widget ocr_edit 20/20 green.
  Note: host test runner contention on build/native_assets/windows/pdfium.dll with the other worker -> r6/ft.sh retries.
- 18:00 Step 5 (AI live) mostly done: test/core/ai_live_test.dart (3 offline always + 9 live with PDFNOVA_AI_LIVE). Run 1: 8/9 live pass,
  Summarize got one HTTP 502 from the Worker (Workers AI); rerun passed. 21 live calls used so far (logs r6/ai/ai_live_run1..4.md).
  Fixes from the live run: BackendTransport retries once on 502/503/504 (not 429); Key Risks / Conflicts send the whole document
  (askDocument/askAcrossDocuments wholeDocument: true; before: BM25 top-8 missed page 2's late-payment interest); model inline marks
  【1†"…"】 and "(cited)" stripped from answers (withoutModelMarks in ai_models.dart); Try again on failed AI turns (network/AI errors);
  Find amounts: "EUR 4,850.00" (code before the number) was not found, and "2027 EUR" was taken as an amount -> fixed regex,
  dateRe/amountRe/findInCorpus moved to doc_index.dart. Tests: ai_provider_test (+2), ai_response_test (+1), ai_live_test offline 3/3.
- 18:05 Step 8 (perf) scanner part: LiveAnalyzer (scanner_screen.dart): one long-lived analysis isolate, plane copied once into
  TransferableTypedData, downsample + detect off the UI isolate. test/core/scan_perf_test.dart: UI-isolate work per frame 4351 us -> 477 us
  (host JIT); round trip unchanged (~250 ms host JIT, detection-bound). AI corpus 120-page PDF: first 338 ms, again 0 ms (ocr_cache_test).
- Device tests written (waiting for the emulator lock held by tools): integration_test/ocr_accuracy_test.dart (6 languages),
  integration_test/scanner_batch_test.dart (4-page batch -> Save scan -> reopen), scanner_device_test.dart (+SCAN_CONTENT readability,
  export-size processing), scanner_content.dart; runner r6/scan/run_posters.sh + r6/scan/metrics.py.
- 18:05 emulator lock ACQUIRED. tool/emu_scan.sh default AVD fixed: PdfNova_API35 (rename artefact, does not exist) -> Paperly_API35.
- 18:31 Scanner device whiteOnBlack: live conf 1.00, auto-capture, crop err 0.04 %, bg 0.0 %, A4 aspect err 0.1 %, paper 255/p5 255, ink 145,
  readability 86.6 % of 119 words (ML Kit on the 583x824 output of the emulator's 960x1280 photo).
- 18:36 OCR device run 1 (r6/ocr/device1.log, ocr_r6_run1.json): recognition 100/100/94.4/98.6/98.4/95.3 % word recall (en fr ar es de it),
  CER 0.2-5 %, 7.3-11.4 s/page; search 95-100 %; boxes on words 94-100 %; cache hit for AI extraction every language (17-30 ms);
  Ask PDF on the English OCR scan via live backend: GBP 3,184.50 + page 1 (1 live call, total 22).
  DEFECT FOUND: PDFium copy (Select all) of the text layer ran words together (it 73 %, fr 85 % recall vs Syncfusion 95-100 %):
  "dellariunione", "presentidiciotto". Fix: searchable_pdf.dart applyTextLayer writes each word with its trailing space in the
  gap before the next word (left in RTL lines). Host regression test ocr_pipeline_test "words boxed edge to edge ..." green.
- 18:50 First fix stretched each word into the gap (v2 device run: copy fixed but drag-select fell to 63-80 %, IoU 0.76): text-object
  bounds end at the last glyph, so the box must stay the word's own. Final: word + trailing space on the word box. Host test tightened
  (gap case, 1.2 pt). Device run 3 (r6/ocr/device3.log, ocr_r6_run3.json): copy recall = OCR recall in all six languages
  (100/100/94.4/98.6/98.4/95.3), drag-select 90.5-100 %, IoU median 0.80-0.87, search 94.9-100 %. ALL PASS.
- 19:15 Batch device test found 3 defects (r6/scan/batch1-4.log):
  1. Save scan: ONE page failing text-layer verification (handwriting read by Tesseract as "Arabic" in Automatic) dropped the
     layer of ALL pages (saved as plain scan). Fix: searchableLayer() in searchable_pdf.dart verifies page by page, salvages the
     words a failing page's layer gives back, drops the rest; scan export shows "Some pages aren't searchable" (new strings
     scanPartlySearchableTitle / scanOcrPartly, 6 languages, r6/s_scan_ocr_ai_1.py); OCR tool Searchable PDF uses it too.
  2. Automatic merge let Tesseract guesses (conf 0.29-0.56 on handwriting/stamp/photo) replace ML Kit's Latin lines (coloured page
     recall 30 %). Fix: parseHocr reads x_wconf -> line confidence; mergeAuto ignores Tesseract lines < 0.6 (printed Arabic 0.66-0.92).
  3. Output page proportions: colouredDocument 6.6 % and strongPerspective 14.5 % off A4 (benchmark had no aspect check). Cause:
     pageAspect estimated the focal length from a near-infinite vanishing point (|k-1| < 0.03) -> f 0.44/1.17 x long. Fix: VP
     focal estimate only when both |k-1| > 0.1, else 0.75 x long. Benchmark gained an asp% column + 3 % gate: all scenes 0.0 %.
  Tests: ocr_pipeline_test (+3), hocr_test (+confidence), scanner_benchmark 12/12 + 102 scanner tests green.
- 2026-10-07 (new chat, Claude main session): step 2 host test test/core/scan_batch_test.dart (whiteOnBlack, strongPerspective,
  printedArabic, colouredDocument -> processScan -> buildScanPdf (was _buildPdf, now @visibleForTesting) -> PDFium: 4 pages, in order,
  A4 within 3 %) green. Step 7: only whiteOnBlack + batch were run on the emulator; the other scenes stay host-only (benchmark 12/12).
  Step 9: evidence = tool_scaffold_flow_test (cancel, stall, error), editable_ocr_test (cancel), AI 90 s timeout + Try again.
  Step 10: docs/round6/tool_status_scan_ocr_ai.md written, merged into docs/TOOL_STATUS.md. Full suite before the patches: 700 pass, 24 skip.
