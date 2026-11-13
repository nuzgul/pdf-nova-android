# PDF NOVA — tool status (current)

Legend: ✅ Production ready (only with a real end-to-end test: real input → action → options → save/export → reopen →
verify) · 🟡 Works with limitations · 🔴 Broken · ☁ Needs backend/service. Only principal status changes are recorded
here (owner rule 2026-10-11); evidence and older per-round detail: `docs/history/tool_status_rounds6-8.md`,
`docs/round8/qa/LEDGER.md`, round reports.

## Changes since the round 8 audit (principal)
- Scan (all modes) 🟡: detector + processing reworked for documents AND coloured planar objects (round 11: multi-cue
  detection, AUTO paper / colour document / object profiles, live outline, QA diagnostics). Documents good; objects held
  over a busy desk still weak (10-photo real benchmark: 3/10 right on capture, 4/10 live — `docs/round11/progress_scan.md`).
  Round 14 (owner's choice): ours stays the scanner; Google's ML Kit scanner takes over for objects — automatically
  when the live outline is an aimed coloured / dark object held ~0.75 s (single-page modes), or from the "Google"
  button right of the shutter; its pages go through our review + processing (`docs/round14/PROGRESS.md`). Round 15:
  scanning faster (photo ≤ 12 MP, native decode; emulator 9 MP photo 9.0 → 4.2 s after the shutter,
  `docs/round15/PROGRESS.md`). Not yet re-tested on the phone.
- Edit Text ✅ (host + emulator): style-preserving edits and a 40-family font library (round 11); phone re-test pending.
- Round 20 (2026-10-18), host-tested, no phone run yet: "Open with" / "Share to" for DOCX / XLSX / PPTX (+ TXT open)
  🟡 (same Office engine limits); Translate "Preserve exact layout" 🟡 (on-device engine only; native-text pages; text
  in form XObjects / annotations and scanned pages stay untranslated); scan Magic eraser 🟡 (fills with the paper
  around; what it hid is not recovered). `docs/round20/PROGRESS.md`.
- Physical phone (S24 FE) used since 2026-10-09: page tools layout 0 failures, flows pass (round 9/10).

## Round 8 final audit (2026-10-08, code at 60bd9d1, docs on top) — every tool in the registry

This table supersedes the status column of the older (archived) rows where they differ. Evidence ids (E*, D*) are in
`docs/round8/qa/LEDGER.md`. "Device" = emulator Paperly_API35 (x86_64, API 35), prod debug build, light + dark, unless
another build is named; no physical phone has been tested. Host = `flutter test`; the ledger confirms all 147 host test
files at a commit with no relevant change since (3 env-gated files cannot run here). Release smoke = the QA release APK
of this audit (see "Release smoke test" in the round 8 PROGRESS log).

| Tool (registry id) | Status | Round 8 evidence | Limits / reason |
|---|---|---|---|
| Reader (`reader`) | ✅ Production ready | device: open with (D16/D17, landscape page whole after d9280d2), 150-page viewer + page jump (D16/D17); large_pdf_viewer_test | No phone frame timings |
| Read Aloud (`read_aloud`) | ✅ Production ready | read_aloud_ocr_test; device: Read Aloud OCR Text joins the session, nothing saved, 100 % of the words (D16/D17) | Voices depend on the phone's TTS engine |
| Reading mode (`reading_mode`) | 🟡 Works with limitations | round3_test (Reading Mode → Original Page → back) | Host only, no device run in round 8 |
| Create PDF + templates (`create_pdf`) | ✅ Production ready | templates_test, phase4_test (+1 free +3 Pro per category); my_designs_e2e_test; device: My designs on the QA flavor (D18) | My designs: first page of a design only, A4 output |
| Scan (`scan`) | 🟡 Works with limitations | device: camera scan (D16/D17 at 0582b9c), posters whiteOnBlack / colouredDocument / penOnPage / whiteOnWhite (D15 light + dark, D19 dark), fingerOnEdge + penOnPage light at 60bd9d1 (D20); scanner_benchmark_test, scan_quality_test (E16) | The light_desk_preview poster fails on the emulator (outline takes in the desk, aspect 0.805; app warns "Retake this page?"); scan_objects.dart changed after D16/D17, so the camera-scan flow and the dark posters are owed a rerun at 60bd9d1; no phone camera |
| Duplex / High-speed / ID / Receipt / Book scan (`duplex_scan`, `high_speed_scan`, `id_scan`, `receipt_scan`, `book_scan`) | 🟡 Works with limitations | same scanner engine and review as Scan; scanner_batch_test (round 6 emulator, batch) | Modes not driven on a device in round 8; camera flows need a phone |
| Image → PDF (`image_to_pdf`) | ✅ Production ready | round 6 e2e (unchanged in round 8, host files confirmed) | — |
| Text → PDF (`text_to_pdf`) | ✅ Production ready | round 6 e2e | — |
| Web → PDF (`web_to_pdf`) | 🟡 Works with limitations | round 6 e2e | Basic HTML layout (round 6 row) |
| Edit PDF — Edit Text (`edit_text`) | ✅ Production ready (round 22 exact engine: host suite, device test and hands-on pass on the Redmi Note 13; in Play build 14, internal + closed) | exact_edit_fidelity_test + integration_test/exact_edit_device_test (149 pixel-measured scenarios: a plain retype changes only its letters / its line, `docs/round22/REPORT.md`), edit_style_e2e_test, edit_text_preview_test, editor_e2e_test; device: native text replaced once with style kept, Arabic, OCR line on a scan, Object controls at 1x and pinched (D16/D17) | Lines grouped, not paragraphs |
| Annotate (`annotate`) | ✅ Production ready | editor_e2e_test, compact_toolbars_test, round8_gaps_test (#11 28 dp dots + More colours) | No device run of Annotate itself in round 8 |
| Add Image (`add_image`) | ✅ Production ready | editor_e2e_test, page_tools_layout_test, object_controls_test | Host only in round 8 |
| Whiteout (`whiteout`) | 🟡 Works with limitations | editor_e2e_test, round3_test (X) | Visual cover only: the text stays in the file (labelled; Redact removes it) |
| Find & Replace (`find_replace`) | 🟡 Works with limitations | round 6 e2e | Round 6 limits unchanged |
| Add Links (`add_links`) | ✅ Production ready | forms_links_e2e, page_tools_layout_test | — |
| Sign (`sign`) | ✅ Production ready | sign_screen_test, sign_ux_test, edit_sign_layout_test; device: draw, place, Apply & save, reopened (D16/D17; dark pad fixed cb8b607) | Image signature, not a certificate (stated in the app) |
| Certificate sign (`cert_sign`) | ✅ Production ready | round 6 e2e (OpenSSL verify) | Host only |
| Fill forms (`fill_forms`) | ✅ Production ready | forms_focus_test, round 6 e2e | Host only in round 8 |
| Create form (`create_form`) | ✅ Production ready | forms_focus_test, round 6 e2e | Host only in round 8 |
| Merge / Split / Organize / Extract / Crop / Insert / Remove blank / TOC (`merge`, `split`, `organize`, `extract_pages`, `crop_pages`, `insert_pages`, `remove_blank`, `toc`) | ✅ Production ready | organize_e2e (round 6, host files confirmed); round 6 emulator engine_test | Round 6 limits (bookmarks / AcroForm not carried by merge) |
| Resize pages (`resize_pages`) | 🟡 Works with limitations | organize_e2e, page_tools_layout_test | Links / form fields keep their old positions |
| Compress (`compress`) | 🟡 Works with limitations | round 6 e2e | Round 6 limits |
| Flatten (`flatten`) | 🟡 Works with limitations | round 6 e2e | Round 6 limits |
| Repair (`repair`) | ✅ Production ready | round 6 e2e | — |
| Grayscale (`grayscale`) | ✅ Production ready | round 6 e2e, page_tools_layout_test | — |
| PDF → JPG / PNG / Text, Extract images (`pdf_to_jpg`, `pdf_to_png`, `pdf_to_text`, `extract_images`) | ✅ Production ready | round 6 e2e | — |
| PDF/A (`pdfa`) | 🟡 Works with limitations | round 6 e2e | Round 6 limits (not a certified validator) |
| Excel → PDF (`excel_to_pdf`, new #54) | 🟡 Works with limitations | create_convert_e2e_test, round8_gaps_test #54; device: xlsx_invoice converted through the UI, 96.4 % of Excel's own PDF words, reopened (D16/D17) | Basic layout engine (no charts / conditional formats); Office visual QA env-gated (needs Microsoft Office) |
| Word / PowerPoint → PDF (`office_to_pdf`) | 🟡 Works with limitations | office_to_pdf_test, ooxml_test; device: docx_text_styles, 97.0 % of Word's own PDF words (D16/D17) | Same engine limits; Arabic widths ~10 % off without the OFL fonts (owner decision pending) |
| PDF → Word / Excel / PowerPoint (`pdf_to_office`) | 🟡 Works with limitations | pdf_to_office_fidelity_test, conversion_ui_stall_test; device: 17 blocks, 100 % of the words (D16/D17) | Layout rebuilt, not pixel-identical |
| Protect (`protect`) | ✅ Production ready | security_e2e | — |
| Redact (`redact`) | ✅ Production ready | redact_screen_test, security_e2e_test; device: no text, no trace in the bytes, black box (D16/D17; dark button 4.98:1 after fb6e58f) | — |
| Metadata (`metadata`) | ✅ Production ready | round 6 e2e | — |
| Watermark / Stamps (`watermark`, `stamp`) | ✅ Production ready | page_tools_layout_test, round8_gaps_test #49, design_e2e | Stamps tool's stamp has resize + tilt, no delete X |
| Page Numbers (`page_numbers`) | ✅ Production ready | page_tools_layout_test; device: 150 pages numbered and reopened (D16/D17) | — |
| Header & Footer (`header_footer`) | ✅ Production ready | hf_preview_test; device: header + footer on every page, reopened (D16/D17) | — |
| Letterhead (`letterhead`) | ✅ Production ready | page_tools_layout_test, my_designs_e2e_test; device: My designs letter (D18, QA flavor) | My designs is Pro |
| OCR / Searchable PDF (`ocr`, `searchable_pdf`) | ✅ Production ready | round 6 emulator ocr_accuracy_test (6 languages); ocr_cache_test; device: OCR in Read Aloud and Edit Text (D16/D17) | Arabic recall 94.4 % |
| Receipt extract (`receipt_extract`) | 🟡 Works with limitations | round 6 | Round 6 limits |
| Extract tables (`extract_tables`) | 🟡 Works with limitations | round 6 e2e | Round 6 limits |
| Compare (`compare`) | ✅ Production ready | round 6 e2e, r5_ui_test (deleted pill contrast) | "Replaced" pill ~2.5:1 in dark (flagged, not fixed) |
| Ask PDF / Summarize / Tasks / Translate / AI Study / Ask across PDFs (`ask_pdf`, `summarize`, `tasks`, `translate`, `study`, `multi_ai`) | ☁ Needs backend/service | ai_ad_gate_test (Free: two rewarded ads per use; Ask PDF + AI Study Pro; Pro no ads), ai_provider_test; device AI gate with Google test ads passed on its own in round 2 (D13 isolated C) | Answers come from the Worker (Workers AI until the owner sets GROQ_API_KEY); live AI env-gated; the two-ad unlock is granted only after the Worker verifies AdMob's signed SSV callback (2026-10-08, docs/ads/SSV_PROTOCOL.md); server-side enforcement on /v1/ai waits for Play credentials (REQUIRE_AI_UNLOCK) |
| Free plan ads: Home / Files / Tools slot, interstitial, rewarded reset (#64 / #65) | 🟡 Works with limitations | ad_slot_test, monetization_coordinator_test, credit_repository_test, tool_monetization_test, rewards_flow_test (15), ad_privacy_row_test; Worker test/rewards.test.ts (15) | 2026-10-08: real AdMob app + 4 units (docs/ads/ADMOB.md), AdConfig dev/qa/production, rewarded reset to 3 only after a server-verified SSV callback (live; AdMob console's signed test callback verified and stored once). Not yet seen end to end: the new units answered no fill (code 3) on the emulator at 18:51 and 19:05 while the AdMob app is "review required" (no store link). GDPR message in AdMob not created (owner) |
| Cloud drives: Google Drive / Dropbox / OneDrive (#17) | ☁ Needs backend/service | cloud_clients_test, cloud_flow_test, cloud_states_test (fakes) | Each shows "Configuration required" until the owner's OAuth client ids exist |
| Account (#18) | ☁ Needs backend/service | account_profile_sheet_test, vault_account_test, account_sync_test | Firebase project exists; no real sign-in tested (QA types no passwords); Microsoft / Facebook apps missing |
| Pro purchase / restore (#19) | ☁ Needs backend/service | entitlement_state_test, premium_screen_test, backend npm test | No real Play purchase (needs Play Console products + PLAY_SERVICE_ACCOUNT_JSON + PLAY_PACKAGE_NAME) |
| Quick-actions notification (#21) | ✅ Production ready | quick_actions_notification_test; device: posted, Sign button opens Sign, X removes it (D16/D17) | — |
| Unlock PDF | not active | kept out of the registry (owner rule) | — |
