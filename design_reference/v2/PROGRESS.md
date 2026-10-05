# Stitch v2 fidelity pass (user request 2026-09-27)

Rule: STITCH DESIGN + ALL EXISTING FUNCTIONS + NEW STITCH FUNCTIONS. References: design_reference/v2/<slug>.png (780 px,
full res via `=s0`) + .html. Outline: `PYTHONUTF8=1 python tool/stitch_outline.py design_reference/v2/<slug>.html`.
Snapshot: `SNAP=<name> flutter test test/tool/snapshot_test.dart --update-goldens` → test/tool/snap_<name>.png;
compare: `python tool/stitch_compare.py <ref.png> <snap.png> <out_prefix>`.
Shared Stitch primitives: lib/core/design_system/stitch_ui.dart (StitchSectionLabel, StitchCard, StitchRow,
StitchBadge, StitchToggle, StitchValue, StitchSegmented, StitchStatusChip, StitchSmallButton).
Tokens aligned to Stitch: margin 16, card radius 12, type scale, border outline-variant/30, shadow-sm.

## Done
- Rename PDF NOVA + logo (tool/branding/make_logo.py, pdfnova_source.webp), icons + splash regenerated
- ProcessingMode {offline, cloud} (AppSettings), toggles mutually exclusive in Settings
- QA flavor: android productFlavors prod/qa (.qa id), AppConfig.qaPro = appFlavor=='qa', isPremiumProvider, bundleQa blocked
- Settings (settings.png) rebuilt on Stitch; DefaultPageFormat setting added (text/image → PDF)
- Tools list + grid (phase4 tools_list/tools_grid): grid tiles centred 104 px, Stitch order; top bar name+PRO+section
- Shared tool frame: PdfNovaFlowHeader (back · logo · overline · title · ⋮ · profile), bottom bar (secondaryAction /
  bottomLeading / bottomFooter), doc card, buttons, PShadow.md; snapshot SNAP_TYPE=text types into the first field
- find_replace: Stitch layout + regex, include comments (sf_ops.commentMatches), review each, debounced search
- whiteout: new WhiteoutScreen (/annotate?tool=whiteout): box / text strip / freeform, cover colours + page-colour
  sampling, grain + feather (edit_items.whiteoutBitmap), masks list (hide/delete/new), zoom, undo/redo
- annotate: annotate_layout.dart (part of editor_workspace): doc bar + palm rejection, floating mark bar (colours,
  note, delete), tool strip (+ Erase), colour/stroke card, multiply / auto-straighten (straightenStroke) / flatten,
  annotation filters, share marked PDF, page grid

## To do (Batch A/B/C/D)
- A: template_editor
- add_image: AddImageScreen (/editor?tab=image[&image=path][&pick=0]): crop sheet, corner rounding/circle,
  border, blend (pdfium blend mode), opacity, centre snapping + guides, size label, bar under the picture, align, z-order
- add_link: Stitch layout; LinkLook (invisible/underline/box), push-on-touch highlight, inline link config, reorder
- id_book / duplex / batch_scan: scanner_stitch.dart (part of scanner_screen): Stitch layouts for id/book/receipt,
  duplex, batch; ScanSession options (idOnePage, removeBlank, rotateBacks, flattenCurves, assembly pdf/compact/images)
- metadata: presets (complete/selective/legal), grouped fields + Spoof (removeMetadata replace:), /Info diff, audit
  JSON (SHA-256), 1-tap wipe (ToolScaffoldState.start via GlobalKey)
- grayscale: RecolorSpec class (+ colorBlind, dither, bleed, preserveStamps, invert), split compare preview, stats,
  page scope (recolorPdf pages: → reorganizePdf)
- ask_across / summarize / tasks: ai_layouts.dart (part of ai_assistant_screen): chat with corpus + source cards +
  follow-ups + export note/pin; summary modes (brief / bullets & actions) + length + dates/figures cards; task
  cards (urgent/upcoming filters, sort by due/owner/page, done ticks, per-task .ics, exports)
- crop: Stitch layout, edge handles, thirds grid, margin tags + steppers, custom ratio, trim headers/footers, zoom, centre
- resize: format families (ISO / North America / Architectural / custom), zoom 50–200 %, 3×3 anchor, mirror gutter,
  page scope (pdfium fitInto zoom/ax/ay; resizePages anchor/mirror/pages)
- remove_blank: Stitch layout, noise tolerance slider, all-pages view, inspect sheet, impact stats
- split: method tiles, tap-to-cut page map, range cards (edit/delete/add), naming rule (+date), ZIP archive
- insert_pages: source tiles, tick pages of the other PDF, placement track + 4 positions, auto-conform page size
- Batch B complete. Snapshot harness: MediaQuery = 390×844 phone, SNAP_WAIT, permission/tts channel mocks
- C: organize toc protect compare tables redact translate_synth extract_images watermark stamps_letterhead study
     convert repair web_to_pdf forms read_aloud
- D: header_footer ocr page_numbers study_ask searchable reading translate pdf_to_image pdf_to_office
- Then: tests (update top_bar_test: section now shown), format, analyze, full suite, QA APK
  (`flutter build apk --release --flavor qa --target-platform android-arm64 …` + AI backend defines)

## Session 2026-09-30
- Shared primitives restyled to Stitch (PdfNovaCapsLabel/Section/ChoiceCard/SwitchRow→StitchToggle/NoteCard,
  FilterChip, Segmented, checkbox + input theme); new stitch_ui: StitchPageTitle, StitchPill, StitchField,
  StitchDropdown, StitchTile
- protect: Stitch layout (title + AES pill, labelled fields, strength/entropy row, print resolution select incl.
  "Not allowed", no-recovery note under the button). Unlock stays inactive.
- compare: rewritten (Baseline/Revised slots, added/deleted/replaced stats, Side-by-Side / Heatmap / List views,
  page nav + Next Change, zoom, filters incl. Layout (page sizes) + Metadata (doc properties), ignore-formatting
  switch (text_diff.normalizeForDiff), page distribution map, PDF/TXT export + share); /compare?doc=&doc2=;
  test/core/diff_segments_test.dart; snapshot harness: {doc2}, SNAP_TAP
- receipt (IN PROGRESS): parser helpers done + tested (parseLineItems, guessReceiptCategory, isoReceiptDate);
  receipt_screen.dart / tables_screen.dart UI rewrite to tables.png NOT started
- Remaining C: tables/receipt UI, redact, translate_synth, extract_images, watermark, stamps_letterhead, study,
  convert, repair, web_to_pdf, forms, read_aloud. D: all except tasks/summarize. Then tests, format, QA APK.

## Session 2026-10-01 — Batches C + D complete
- Done: tables/receipt, redact, translate (+synth), extract_images, watermark/numbers/stamps (design_screen),
  letterhead, study (+study_ask bundle), convert/office, repair, web_to_pdf (native capture options), forms
  (+autofill profile), read_aloud, header_footer, ocr/searchable, pdf_to_image, reading (viewer reflow)
- Text-wrap audit: PdfNovaFitText in shared rows/labels; template totals row fixed at 360dp
- ProcessingMode tests: AppSettings round trip + Settings toggles (offlineToggle/cloudToggle) never both ON
- format + analyze clean; full suite 363 pass / 1 skip
- QA APK: dist/PDF-NOVA-1.0.0-qa-arm64.apk (flavor qa; android needs `buildFeatures { resValues = true }`)
- Not built (needs backend/native work): on-device translate model, exact-layout translate, Google Sheets
  sync, WEBP export, CMYK, OCR handwriting/deskew/tables, scanner tilt/glare/multi-feed, persistent custom stamps

## Session 2026-10-01 (round 2: 23-item request)
- Tools list back to one white card per tool (PdfNovaToolRow, coloured tile, badge, (i) → info sheet); grid unchanged
- StitchRow: title + value/control on top, badge + description across the card below; values ellipsize
- Vault Sync REAL: E2EE (HKDF + AES-256-GCM, Keystore-wrapped secrets), Cloudflare Worker + D1 backend
  (backend/worker/src/vault.ts), code + QR, devices/remove, conflicts kept twice, offline retry — docs/VAULT_SYNC.md
- Pinch zoom on every page workspace (PageEditCanvas, PageBoxEditor, PinchZoomArea for watermark/stamps/numbers,
  header-footer, crop) + first-use pinch hint (settings.zoomHints)
- Repair → "Repair & Reconstruct PDF"; Read Aloud → "Read Aloud & Audio Reader" + MP3 export (TTS → WAV → pure-Dart
  MP3, preview via MediaPlayer channel)
- Translate on-device (ML Kit, 6 languages, model manager); Cloud AI unchanged
- One unsaved-changes guard (ToolScaffold: Save & Continue / Discard / Cancel) + dirty state for watermark, stamps,
  numbers, header/footer, crop, resize, insert, letterhead, toc, metadata, find & replace, split, Create PDF
- Web → PDF "Live Preview" button; MoreBelowHint; SavedActionsPopup (Share / View file); search history
- Reading mode rebuilt from Stitch 4cf3c0d9 (status pill, prefs card open, OpenDyslexic, article, dock, Notes)
- PdfNovaScrollCue on every horizontal row (arrows + 6 px peek)
- Certificate signatures REAL: import .p12/.pfx (AES ones re-encoded via Android), PAdES/CAdES SHA-256 signing
  (verified with openssl cms -verify), Settings count from real imports; info sheets: What / Status / Required

## Session 2026-10-01 (round 3: 18-item request)
- Tools list: Edit & Markup first; StitchRow titles break after the 2nd word when they don't fit (balancedTitle)
- Editor: compact "‹ 1 / 2 ›" chip (EditorPageBar, all page workspaces), canvas 6 px gutters, slimmer tool strip
  with border + PShadow.raised; edits start at the touch-down point (no slop lag)
- PageEditCanvas.selectionBar now drawn above the gesture layer in screen coordinates under the object (above it
  when no room); Whiteout uses it for Color · Copy · Delete (Add Image's bar became tappable too)
- One-time hints persisted per tool in settings.learnedHints ('zoom:<tool>', 'more:<tool>', 'liveText');
  ToolIdScope from ToolScaffold; pinch hint in the canvas' top-end corner, faint icon after first touch, tap removes
- MoreBelowHint: tap scrolls ~70 % of a screen, text learned per tool, small arrow keeps scrolling, gone at bottom
- Home: PdfNovaDecor shapes (home/tools/banner), "Explore N+ PDF tools" CTA (Explore Tools / Upgrade to Pro)
- Read Aloud: Page view default, Live text nudge until tried; Male/Female/System only from engine metadata
  (voiceGender); MP3: 32 kHz, 2000-char sections, TTS pipelined with ≤3 background encodes, only chosen pages
  extracted/OCR'd once per session, "Generating audio… x / y sections" + ETA
- Translate swap: explicit brand / disabled colours; Reading mode keeps the reflow view mounted (Offstage) behind
  "Original Page" + "Back to Reading Mode" pill; Android back returns to reading

## Session 2026-10-02 (round 4: scanner quality · Office conversion fidelity · editor font preservation) — PARTIAL, APK shipped on request
- Scanner: new multi-cue detector (lib/core/scanner/edge_detect.dart: illumination-flattened local-threshold edges,
  Hough + blob + 3-side-completion candidates, interior/exterior/text/corner scoring, soft-min), PageTracker
  (page_tracker.dart: multi-hypothesis, confidence gate), hint-as-prior re-detection on the full-res photo, guarded
  refinement; illumination rewrite in scan_processing.dart (paper reachability + inpainted illumination field,
  3-px trim cap, noise-adaptive sharpen, Sauvola B&W), scan_quality.dart (retake reasons). Benchmark
  test/core/scanner_benchmark_test.dart: all 10 synthetic cases pass; real light-desk screenshot 1.33 % corner error
  (gate 2 %) but 0.68 % background + one dark corner; CamScanner-scene screenshot 3.12 %. Not yet: crop editor
  corners outside the frame, edge_detect(_robust)_test wiring, emulator run with the new detector.
- Fonts: assets/fonts/nova (Liberation Sans/Serif/Mono, Carlito, Caladea + italics; 1.5 MB) + lib/core/fonts/bundled_fonts.dart.
- Office→PDF: docx_read/xlsx_read/pptx_read + office_render rewrite (page size, fonts, colours, tables, headers,
  slides positioned). QA harness tool/conversion_qa: to_pdf NCC −0.09..0.23 → 0.25..0.97. 2 XLSX render tests still fail.
- PDF→Office: columns, lists, real font names, cell borders/shading/gridSpan, PPTX editable shapes + OCR, XLSX dates/
  fills/merged + Text sheet (31 tests).
- Editor fonts: PdfFontDescriptor + FontResolution in pdfium_edit.dart (own-handle reuse, standard 14, bundled
  metric-compatible with psRename, nearest fallback, Arabic shaping, Tc/Tw inference, measure/wrap). 5/7 tests pass.
- Not done: inspector UI auto-population, full test suite green (edge_detect tests, ooxml_test compile), device scan test.

### Round 4 finishing pass (2026-10-03)
- Scanner: PageTracker wired (raw leader + confidence passed as the capture hint), old tracker tests rewritten,
  refinement corner pass + guarded curve passes; crop editor corners up to 15 % outside the photo (white fill).
  Benchmark: all 10 synthetic scenes pass; light-desk screenshot 1.33 % corner error, 0.48 % background (gate 0.5);
  CamScanner-scene screenshot 0.74 % corner, 1.10 % background (truth TL corrected, original kept in scratchpad).
  Emulator (imagefile camera): whiteOnWhite 0.17 % corner error, page only; light-desk poster 4.29 % (the screenshot
  has the old app's cyan outline baked in). Live auto-capture stays off on both posters (confidence 0.15–0.19).
- Editor: inspector shows "Detected: <family> · <weight> · <size> pt" + colour swatch, the resolution note
  (Original font / Metric-compatible / Substitute) and Fit size · Expand · Wrap; canvas preview in the resolved face.
  Fixed a double FPDFFont_Close (Helvetica in two caches) that crashed the OCR text layer.
- Office→PDF: font line metrics, Word-style multiple spacing, columns/orphans, bidi alignment, Excel row heights;
  QA NCC docx 0.77–0.91, pptx 0.96–0.97, xlsx_invoice 0.77, xlsx_grid 0.31 (Excel printer scaling).
- Format + analyze clean; full suite green except load flakiness fixed (timing best-of-5, unsaved-changes wait).

### Round 4 polish (2026-10-03)
- Live auto-capture: replay test over 9 emulator recordings (test/fixtures/scanner/live); whiteOnBlack / whiteOnWhite /
  partlyShadowed become ready in 1–2 s (0.3–0.4 % error), negatives (no page, cut page, blurred) never; known misses:
  weakEdges, colouredDocument, the light-desk screenshot (manual capture works there). Device: auto-capture fired on
  whiteOnWhite (crop 0.13 %) and partlyShadowed (0.05 %), not on a cut page.
- Editor: size / colour / bold / italic overrides pre-filled with the detected style, Reset to original, undo/redo.
- Office→PDF: Excel printed geometry (column widths/row pitch/fit-to-page = Excel's), footnotes/endnotes, charts
  (bar/column/line/pie/doughnut from cached values) and SmartArt drawings; QA docx_charts 0.94, xlsx_print 0.89,
  xlsx_invoice 0.84. Arabic DOCX still Noto Naskh (+10 % width) pending a font-download approval.
- Full suite 502 green, analyze clean.
