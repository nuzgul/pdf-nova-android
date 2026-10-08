# Round 8 QA ledger: last CONFIRMED pass of every host test file and device flow

Owner's orders (round 8 QA): never skip a test, and never rerun what is tested and confirmed working. A host test file
or device flow is run only if it never passed, failed last time, is new or changed, was not reached, or something it
depends on changed since the commit of its last confirmed pass. Everything else is reported "confirmed at <commit>".

- Host tests to run: `python tool/affected_tests.py --ledger` (`--paths` = the paths only, for `flutter test`).
- Device flows to run: `python tool/affected_tests.py --flows` (deps in `docs/round8/qa/flow_deps.json`).
- After every run, update the rows below (commit = the commit holding exactly the tree that passed) and add the
  evidence. Only real evidence counts; no evidence = "never confirmed". A row stays "never confirmed" while any test
  of the file fails. "env-gated" rows need something this PC does not have; the selector lists them apart.

## Evidence

| id | what | where |
|---|---|---|
| E1 | Full host suite at **9886e99** (all lanes merged): 872 passed, 24 env-gated skipped, 0 failed; `flutter analyze` clean; tree clean (`git status` empty). Supersedes the batch-1 suite at 2588a74 (763 / 24 / 0, PROGRESS "QA batch 1"). | merge agent 2026-10-07 22:56-23:06 UTC; `evidence/E1_full_suite_9886e99_tail.txt` |
| E2 | #68 performance pass, committed as **bb7a5e5**: `test/e2e/` + 10 core conversion / editor files, 160 passed. | perf agent 2026-10-08 00:01 UTC; PROGRESS #68 "e2e + conversion / editor core suites 160/160" |
| E3 | Same pass, **bb7a5e5**: 23 widget files (editor, sign, page tools, Read Aloud, viewer, a11y, my designs, HF, forms), 123 passed. | perf agent 00:02 UTC; PROGRESS #68 "123/123" |
| E4 | **9a62b0c**: scan_quality_test + scanner_benchmark_test, 23 passed (after the Clip-offer fix). | device agent 01:09 UTC |
| E5 | **9a62b0c**: scan_processing_test + scan_adjust_test, 16 passed. | device agent 01:10 UTC |
| E6 | **b8f6fe7**: edit_style_e2e_test 2/2 (Noto Naskh digits). | device agent 01:28 UTC |
| E7 | **b8f6fe7**: editable_ocr, pdf_font_edit, editor_e2e, edit_existing_inspector, ocr_edit, object_controls: 41 passed. | device agent 01:28 UTC |
| E8 | **3732119**: focused_edit_test 4/4, editor_multiselect_test 1/1 (two-finger pinch fix). | device agent 02:04 UTC |
| E9 | **3732119**: object_controls, perf_round8, edit_sign_layout, sign_screen, sign_ux, compact_toolbars, edit_text_preview, ocr_edit, edit_existing_inspector: 48 passed. | device agent 02:05 UTC |
| E10 | **3732119**: round3_test, box_editor_test, editor_e2e_test: 25 passed. | device agent 02:06 UTC |
| E11 | Coverage step, **254bd6e**: scan_review_ui_test 2/2; round8_gaps_test 10 passed / 3 failed (real gaps, see its row). | this step, host |
| D1 | Device, light theme, 11/11 round8_device_test flows "All tests passed" (Paperly_API35, prod debug), quick-actions notification posted, Sign tapped, X removed it. Ran on 3732119 + the then-uncommitted test file and runner; the only differences to **2c16280** are a comment in page_edit_canvas.dart and the Object controls flow (rerun alone on the 2c16280 content: D2), so all 11 light passes are recorded at 2c16280. | `evidence/D1_light_3732119_test.txt`, `D1_light_notification.txt` |
| D2 | Device, light, Object controls flow alone on the **2c16280** content: 1/1. | `evidence/D2_objects_light_2c16280_test.txt` |
| D3 | Device, dark theme (QA_DARK=true), **2c16280**: 11/11 "All tests passed"; notification posted, Sign tapped, X removed it. The previous agent's session was stopped while this run went on (its tool call shows as interrupted), but the run completed: its own log ends "All tests passed!". | `evidence/D3_dark_2c16280_test.txt`, `D3_dark_notification.txt` |
| D4 | Device, scanner_device_test with emulator posters (run_posters.sh), light only: colouredDocument, penOnPage (pen offered + removed), whiteOnBlack passed, but on bb7a5e5 + uncommitted edits of the test and of scan_quality.dart (committed later in 9a62b0c), so not at any commit. Failed: fingerOnEdge x3 (no finger offered: on the emulator photo the finger candidate is flat, shade sigma 3.2 < 6), light_desk_preview x2 (a Clip offered while the outline takes in the desk: fixed in 9a62b0c, not rerun), whiteOnWhite (page aspect 1.476 vs A4 1.414, tolerance 0.06). | `evidence/D4_scanner_*.txt` |
| E12 | Device round 1, host: the 62 selected files at **4463c2c** (clean tree): 61 files / 462 tests pass, `round8_gaps_test` 10 / 13 (the same 3 gaps), 0 skipped. Report: `device_round_1.md`. | `evidence/E12_host_selected_4463c2c.txt` |
| E13 | Batch-fix round 1, host, **every** test file (the l10n change selects all) at **ca89dd7** (clean tree): 904 passed, 24 env-gated skipped, 2 failed (edit_existing_inspector_test: the inspector's blue dot under the scroll arrow after #11's More entry, fixed 7b19fa9; screens_test: the old #20 text, updated 683875f). | `evidence/E13_host_all_ca89dd7.txt` |
| E14 | Batch-fix round 1, host, the 54 files affected since ca89dd7 (both E13 failures included) at **683875f** (clean tree): 378 passed, 13 env-gated skipped, 0 failed; `flutter analyze` clean. | `evidence/E14_host_selected_683875f.txt` |
| D5 | Device round 1, light, prod debug, **4463c2c**: coverage flows camera scan, 150 pages, Read Aloud OCR, edit OCR pass; ads (3 failed checks, 1 step not reached) and open with (error page instead of the viewer) fail. | `evidence/D5_coverage_light_4463c2c_test.txt`, `screens/` |
| D6 | Device round 1, dark (QA_DARK=true), **4463c2c**: the same results. Run 1 ended in an emulator exit after camera scan passed; the other 5 flows passed / failed in run 4; camera scan rerun alone only for its dark screens. | `evidence/D6_coverage_dark_4463c2c_test.txt`, `screens/` |
| D7 | Device round 1, the ads steps from fresh apps (temporary `integration_test/r8_isolated_ads_test.dart` on 4463c2c, Free from the prod gate): light: interstitial after Done PASS, AI two rewarded ads + one request PASS; the slot never fills (AdSlot loads once, before consent; the app's own retries all get Google's `Incorrect native ad response` code 0), so the Files / Tools / Settings slot step stays not reached; dark: not reached (emulator exits in 3 attempts). | `evidence/D7_isolated_ads_test.txt`, `evidence/D7_isolated_ads_source.txt` |
| D8 | Device round 1, My designs on the QA flavor, light + dark, **4463c2c**: import + letter export work, the flow's own check fails (looks for ACME outside the form XObject); the pulled PDF has the letter at 129 pt under the 90 pt band. | `evidence/D8_my_designs_qa_4463c2c.txt` |
| D9 | Device round 1, scanner posters light + dark, **4463c2c**: whiteOnBlack, colouredDocument, penOnPage pass; fingerOnEdge fails (no finger offered; its later steps pass on their own), light_desk_preview fails (outline takes the desk: aspect 0.805), whiteOnWhite fails (aspect 1.476, tolerance 0.06). | `evidence/D9_scanner_posters_4463c2c.txt` |
| D10 | Device round 2, light, prod debug, **90d65a1** (one build: run_r8_coverage.sh + run_r8_device.sh's notification driver verbatim): 16 flows, 15 pass; Object controls fails (the zoomed object's X out of reach). Open with passes (8665711). | `evidence/D10_light_90d65a1_test.txt`, `screens/round2/` |
| D11 | Device round 2, dark (QA_DARK=true), **90d65a1**: the same 16 flows, the same result (15 pass, Object controls fails). | `evidence/D11_dark_90d65a1_test.txt`, `screens/round2/` |
| D12 | Device round 2, Object controls: 7 failing runs (light reruns, a fresh emulator, bisect builds with the editor files / the ads+app files / the whole lib+android+device test of 2c16280: all fail the same way), so no commit since 2c16280 caused it; the steps it did not reach pass on their own, light + dark (temporary isolated test). | `evidence/D12_object_controls_90d65a1.txt`, `evidence/D12_isolated_objects_source.txt` |
| D13 | Device round 2, ads, **90d65a1**: flow light + dark fail (slot: Google's `Incorrect native ad response` to every native request; interstitial check 20 s too early; AI step RewardBusy from that interstitial); on their own: interstitial and AI two ads PASS light + dark, slot never filled (Files / Tools step not reached). Emulator exited twice (ads SDK). | `evidence/D13_ads_90d65a1.txt` |
| D14 | Device round 2, My designs on the QA flavor, **90d65a1**, light + dark: PASS. | `evidence/D14_my_designs_qa_90d65a1.txt` |
| D15 | Device round 2, scanner posters light + dark, **90d65a1** (run_posters.sh): whiteOnBlack, colouredDocument, penOnPage, whiteOnWhite pass (whiteOnWhite aspect 1.413, fixed by ca89dd7); fingerOnEdge fails (no finger offered; its later steps pass on their own), light_desk_preview fails (aspect 0.805), both as in round 1. | `evidence/D15_scanner_posters_90d65a1.txt`, `screens/round2/poster_*` |
| E15 | Batch-fix round 2, host, the 85 files the selector picks (`--ledger --paths`; the design-system fix fb6e58f selects most) at **79c697e** (clean tree): 538 passed, 0 skipped, 0 failed; `flutter analyze` clean. New tests (each fails on the old code): focused_edit_test (focus zoom after the canvas grows), sign_screen_test (dark ink contrast), r5_ui_test (destructive fill), large_pdf_viewer_test (mixed page widths), qa_runner_test (ads wait vs closer). | `evidence/E15_host_selected_79c697e.txt` |
| D16 | Device round 3, light, prod debug, **0582b9c** (= 79c697e code; one build, run_r8_coverage.sh + run_r8_device.sh's notification driver verbatim): the 16 prod flows (all but ads and My designs) "All tests passed!" 16/16. Object controls passes (87144ee: focus zoom 2.01 centred, the X deletes "Delete me"); open with shows the landscape page whole (d9280d2). | `evidence/D16_light_0582b9c_test.txt`, `screens/round3/` |
| D17 | Device round 3, dark (QA_DARK=true), **0582b9c**: the same 16 flows, 16/16 "All tests passed!"; Sign pad ink seen on paper (cb8b607), "Permanently redact" white on #D32F2F, 4.98:1 measured on the screenshot (fb6e58f). | `evidence/D17_dark_0582b9c_test.txt`, `screens/round3/` |
| D18 | Device round 3, My designs on the QA flavor, **0582b9c**, light + dark: PASS. | `evidence/D18_my_designs_qa_0582b9c.txt` |
| D19 | Device round 3, scanner posters, **0582b9c**: dark only (light not run in the time): whiteOnBlack, colouredDocument, penOnPage (second run: the first lost the app 7 s in, at the ads SDK start, like D13's emulator exits), whiteOnWhite pass; fingerOnEdge and light_desk_preview not run (another agent is fixing them) | `evidence/D19_scanner_posters_0582b9c.txt` |
| E16 | Scanner-fix merge check, host, **60bd9d1** (merge of round8-scanner-fix db4b529 into b00e7b3, no conflicts): the 17 files `python tool/affected_tests.py b00e7b3` picks, 110 passed, 13 skipped (the env-gated r5_snap_test 12 + snapshot_test 1), 0 failed; includes scan_quality_test's new "a finger the camera shows softly shaded is still a finger; a flat printed block of skin colour never is". | `evidence/E16_host_scanner_merge_60bd9d1.txt` |
| D20 | Scanner-fix check, device, light, **60bd9d1** (run_posters.sh, OBJECT_fingerOnEdge=finger): fingerOnEdge **passes** ("Finger over the page / Remove", removed, Undo offered; auto-capture 9.7 s; readability 66.4 %; A4 1.415; no text layer). light_desk_preview **fails** as before: aspect 0.805 (tolerance 0.06 of A4), the outline takes in the desk; the review now flags [border] and offers no Clip. penOnPage light **passes** too (objects [pen] only, offered and removed). Dark and whiteOnBlack / colouredDocument / whiteOnWhite not run (deadline). | `evidence/D20_scanner_posters_60bd9d1.txt`, `screens/round3/poster_fingerOnEdge_review_removed_light.jpg` |
| E17 | Final QA, **200baf6** (code = 60bd9d1): `flutter analyze` whole project "No issues found"; `python tool/affected_tests.py --ledger` = 0 to run, 147 confirmed and unaffected, 3 env-gated, so no host file was rerun. | final QA agent 2026-10-08 14:42 |
| D21 | Release smoke, QA flavor **release** x86_64 APK at **200baf6** (code 60bd9d1), light only (owner: Edit PDF, Sign, Scan): Home renders; Edit PDF replaced "Quarterly report" -> "Smoke report", saved, reopened text has it once and no old text; Sign drawn, placed, Apply & save; Scan captured, pen offered + removed, OCR off by default, exported; FATAL 0, one app pid throughout. Redact, Convert and dark not run (owner deadline). | `evidence/D21_release_smoke_x86_64_200baf6.txt` |
| E18 | Compare "Replaced" pill contrast fix, host, **bb2ab12** (run in a clean `git worktree` of that commit: the shared checkout held another session's uncommitted ads edits): the 9 files `python tool/affected_tests.py 3f624f9` picks, 58 passed, 13 skipped (the env-gated r5_snap_test 12 + snapshot_test 1), 0 failed; `flutter analyze` "No issues found". New r5_ui_test "Compare's \"Replaced\" count keeps its white label at WCAG AA in both themes" (real Compare screen, two PDFs, every accent x theme) fails on the old code (crimson dark: white on #FF7A8A 2.50:1). | `evidence/E18_host_compare_pill_bb2ab12.txt` |

## Host test files (test/)

| test file | last confirmed pass | evidence |
|---|---|---|
| `test/core/account_sync_test.dart` | 79c697e | E15 |
| `test/core/ai_live_test.dart` | ca89dd7 | E13; the "live backend" group is env-gated (PDFNOVA_AI_LIVE=<backend URL>): skipped |
| `test/core/ai_prompts_sync_test.dart` | ca89dd7 | E13 |
| `test/core/ai_provider_test.dart` | ca89dd7 | E13 |
| `test/core/ai_response_test.dart` | ca89dd7 | E13 |
| `test/core/android_security_test.dart` | ca89dd7 | E13 |
| `test/core/audio_export_test.dart` | ca89dd7 | E13 |
| `test/core/autofill_profile_test.dart` | ca89dd7 | E13 |
| `test/core/billing_test.dart` | ca89dd7 | E13 |
| `test/core/bundled_fonts_test.dart` | ca89dd7 | E13 |
| `test/core/business_card_test.dart` | ca89dd7 | E13 |
| `test/core/certificates_test.dart` | ca89dd7 | E13 |
| `test/core/cloud_clients_test.dart` | 79c697e | E15 |
| `test/core/cloud_network_test.dart` | 79c697e | E15 |
| `test/core/compare_tables_test.dart` | ca89dd7 | E13 |
| `test/core/conversion_ui_stall_test.dart` | ca89dd7 | E13 |
| `test/core/conversion_visual_test.dart` | env-gated: its one test needs OFFICE_QA_DIR (Windows + Microsoft Office + python, Office visual QA); skipped in every suite run | - |
| `test/core/credit_repository_test.dart` | ca89dd7 | E13 |
| `test/core/design_marks_test.dart` | ca89dd7 | E13 |
| `test/core/diff_segments_test.dart` | ca89dd7 | E13 |
| `test/core/doc_index_test.dart` | ca89dd7 | E13 |
| `test/core/document_analyzer_test.dart` | ca89dd7 | E13 |
| `test/core/document_repository_test.dart` | ca89dd7 | E13 |
| `test/core/duplex_order_test.dart` | 79c697e | E15 |
| `test/core/edge_detect_robust_test.dart` | ca89dd7 | E13 |
| `test/core/edge_detect_test.dart` | ca89dd7 | E13 |
| `test/core/editable_ocr_test.dart` | ca89dd7 | E13 |
| `test/core/editor_model_test.dart` | ca89dd7 | E13 |
| `test/core/entitlement_state_test.dart` | 79c697e | E15 |
| `test/core/header_footer_test.dart` | ca89dd7 | E13 |
| `test/core/headings_test.dart` | ca89dd7 | E13 |
| `test/core/hocr_test.dart` | ca89dd7 | E13 |
| `test/core/insights_test.dart` | ca89dd7 | E13 |
| `test/core/letterhead_gen_test.dart` | ca89dd7 | E13 |
| `test/core/monetization_coordinator_test.dart` | ca89dd7 | E13 |
| `test/core/ocr_cache_test.dart` | ca89dd7 | E13 |
| `test/core/ocr_pipeline_test.dart` | ca89dd7 | E13 |
| `test/core/office_to_pdf_test.dart` | ca89dd7 | E13 |
| `test/core/ooxml_test.dart` | ca89dd7 | E13 |
| `test/core/output_folders_test.dart` | 79c697e | E15 |
| `test/core/page_ranges_test.dart` | ca89dd7 | E13 |
| `test/core/pdf_font_edit_test.dart` | ca89dd7 | E13 |
| `test/core/pdf_layout_test.dart` | ca89dd7 | E13 |
| `test/core/pdf_to_office_fidelity_test.dart` | ca89dd7 | E13 |
| `test/core/pdf_tools_sf_test.dart` | ca89dd7 | E13 |
| `test/core/performance_test.dart` | 79c697e | E15 |
| `test/core/phase2_tools_test.dart` | ca89dd7 | E13 |
| `test/core/phase3_tools_test.dart` | 79c697e | E15 |
| `test/core/pii_test.dart` | ca89dd7 | E13 |
| `test/core/receipt_parser_test.dart` | ca89dd7 | E13 |
| `test/core/release_logs_test.dart` | bb2ab12 | E18 |
| `test/core/round2_units_test.dart` | 79c697e | E15 |
| `test/core/scan_batch_test.dart` | 60bd9d1 | E16 |
| `test/core/scan_colour_test.dart` | ca89dd7 | E13 |
| `test/core/scan_edges_test.dart` | ca89dd7 | E13 |
| `test/core/scan_perf_test.dart` | 60bd9d1 | E16 |
| `test/core/scan_processing_test.dart` | 60bd9d1 | E16 |
| `test/core/scan_quality_test.dart` | 60bd9d1 | E16 |
| `test/core/scanner_benchmark_test.dart` | 60bd9d1 | E16 |
| `test/core/scanner_geometry_test.dart` | 60bd9d1 | E16 |
| `test/core/scanner_live_replay_test.dart` | 60bd9d1 | E16 |
| `test/core/scanner_scenes_export_test.dart` | 60bd9d1 | E16 |
| `test/core/search_test.dart` | 79c697e | E15 |
| `test/core/sentences_test.dart` | ca89dd7 | E13 |
| `test/core/signature_image_test.dart` | 79c697e | E15 |
| `test/core/smart_category_test.dart` | ca89dd7 | E13 |
| `test/core/straighten_stroke_test.dart` | ca89dd7 | E13 |
| `test/core/study_test.dart` | 79c697e | E15 |
| `test/core/temp_purge_audit_test.dart` | ca89dd7 | E13 |
| `test/core/templates_test.dart` | ca89dd7 | E13 |
| `test/core/temporary_file_manager_test.dart` | ca89dd7 | E13 |
| `test/core/translation_tools_test.dart` | ca89dd7 | E13 |
| `test/core/vault_account_test.dart` | ca89dd7 | E13 |
| `test/core/vault_sync_test.dart` | ca89dd7 | E13; the Vault Sync E2E test is env-gated (PDFNOVA_VAULT_E2E + PDFNOVA_AUTH_EMULATOR): skipped |
| `test/core/web_capture_test.dart` | ca89dd7 | E13 |
| `test/core/whiteout_bitmap_test.dart` | ca89dd7 | E13 |
| `test/e2e/create_convert_e2e_test.dart` | 79c697e | E15 |
| `test/e2e/design_e2e_test.dart` | 79c697e | E15 |
| `test/e2e/edit_style_e2e_test.dart` | ca89dd7 | E13 |
| `test/e2e/editor_e2e_test.dart` | ca89dd7 | E13 |
| `test/e2e/forms_links_e2e_test.dart` | 79c697e | E15 |
| `test/e2e/my_designs_e2e_test.dart` | 79c697e | E15 |
| `test/e2e/optimize_e2e_test.dart` | 79c697e | E15 |
| `test/e2e/organize_e2e_test.dart` | 79c697e | E15 |
| `test/e2e/security_e2e_test.dart` | 79c697e | E15 |
| `test/e2e/tool_scaffold_flow_test.dart` | 79c697e | E15 |
| `test/tool/qa_runner_test.dart` | 79c697e | E15 |
| `test/tool/snapshot_test.dart` | env-gated: a screenshot generator (SNAP=<screen>), skipped without it; proves nothing by itself | - |
| `test/widget/a11y_audit_test.dart` | 79c697e | E15 |
| `test/widget/account_profile_sheet_test.dart` | 79c697e | E15 |
| `test/widget/ad_slot_test.dart` | 79c697e | E15 |
| `test/widget/ai_ad_gate_test.dart` | 79c697e | E15 |
| `test/widget/ai_not_configured_test.dart` | 79c697e | E15 |
| `test/widget/app_lock_test.dart` | 79c697e | E15 |
| `test/widget/app_start_ads_test.dart` | bb2ab12 | E18 |
| `test/widget/box_editor_test.dart` | 79c697e | E15 |
| `test/widget/brand_marks_test.dart` | ca89dd7 | E13 |
| `test/widget/carousel_test.dart` | 79c697e | E15 |
| `test/widget/cloud_flow_test.dart` | 79c697e | E15 |
| `test/widget/cloud_processing_mode_test.dart` | 79c697e | E15 |
| `test/widget/cloud_states_test.dart` | 79c697e | E15 |
| `test/widget/compact_toolbars_test.dart` | 79c697e | E15 |
| `test/widget/crop_editor_test.dart` | 79c697e | E15 |
| `test/widget/edit_existing_inspector_test.dart` | 79c697e | E15 |
| `test/widget/edit_sign_layout_test.dart` | 79c697e | E15 |
| `test/widget/edit_text_preview_test.dart` | 79c697e | E15 |
| `test/widget/editor_multiselect_test.dart` | 79c697e | E15 |
| `test/widget/empty_state_test.dart` | 79c697e | E15 |
| `test/widget/files_controls_test.dart` | 79c697e | E15 |
| `test/widget/focused_edit_test.dart` | 79c697e | E15 |
| `test/widget/forms_focus_test.dart` | 79c697e | E15 |
| `test/widget/hf_preview_test.dart` | 79c697e | E15 |
| `test/widget/large_pdf_viewer_test.dart` | 79c697e | E15 |
| `test/widget/more_below_hint_test.dart` | 79c697e | E15 |
| `test/widget/my_designs_test.dart` | 79c697e | E15 |
| `test/widget/object_controls_test.dart` | 79c697e | E15 |
| `test/widget/ocr_edit_test.dart` | 79c697e | E15 |
| `test/widget/page_tools_layout_test.dart` | 79c697e | E15 |
| `test/widget/password_sheet_test.dart` | 79c697e | E15 |
| `test/widget/perf_budget_test.dart` | bb2ab12 | E18 |
| `test/widget/perf_round8_test.dart` | 79c697e | E15 |
| `test/widget/phase4_layout_test.dart` | 79c697e | E15 |
| `test/widget/phase4_test.dart` | 79c697e | E15 |
| `test/widget/premium_screen_test.dart` | 79c697e | E15 |
| `test/widget/quick_actions_notification_test.dart` | bb2ab12 | E18 |
| `test/widget/r5_snap_test.dart` | env-gated: a screenshot generator (R5SNAP=<dir>), skipped without it; proves nothing by itself | - |
| `test/widget/r5_ui_test.dart` | bb2ab12 | E18 |
| `test/widget/r6_ui_verify_test.dart` | 79c697e | E15 |
| `test/widget/read_aloud_ocr_test.dart` | 79c697e | E15 |
| `test/widget/redact_screen_test.dart` | 79c697e | E15 |
| `test/widget/round2_test.dart` | 79c697e | E15 |
| `test/widget/round3_test.dart` | 79c697e | E15 |
| `test/widget/round8_gaps_test.dart` | 79c697e | E15 |
| `test/widget/scan_adjust_test.dart` | 60bd9d1 | E16 |
| `test/widget/scan_review_ui_test.dart` | 60bd9d1 | E16 |
| `test/widget/screens_test.dart` | 79c697e | E15 |
| `test/widget/settings_order_test.dart` | 79c697e | E15 |
| `test/widget/show_in_folder_test.dart` | 79c697e | E15 |
| `test/widget/sign_screen_test.dart` | 79c697e | E15 |
| `test/widget/sign_ux_test.dart` | 79c697e | E15 |
| `test/widget/stitch_grid_test.dart` | 79c697e | E15 |
| `test/widget/text_wrap_audit_test.dart` | bb2ab12 | E18 |
| `test/widget/thumbnail_cache_test.dart` | 79c697e | E15 |
| `test/widget/tool_done_restart_test.dart` | 79c697e | E15 |
| `test/widget/tool_info_test.dart` | 79c697e | E15 |
| `test/widget/tool_monetization_test.dart` | 79c697e | E15 |
| `test/widget/tool_routes_test.dart` | bb2ab12 | E18 |
| `test/widget/top_bar_test.dart` | 79c697e | E15 |
| `test/widget/vault_account_screen_test.dart` | 79c697e | E15 |
| `test/widget/video_intro_test.dart` | 79c697e | E15 |

## Device flows

`integration_test/round8_device_test.dart` unless the name says otherwise; light = default theme, dark = `DARK=true`.

| flow | light | dark | evidence |
|---|---|---|---|
| main tabs + Settings (round 8 screens) | 0582b9c | 0582b9c | D16 + D17 |
| Edit PDF: native text in a Word-made PDF replaced once, style kept, reopened | 0582b9c | 0582b9c | D16 + D17 |
| Edit PDF: Arabic native text replaced, reopened | 0582b9c | 0582b9c | D16 + D17 |
| Sign: draw, place, Apply & save, reopened with the signature on the page | 0582b9c | 0582b9c | D16 + D17 |
| Redact: mark a line, confirm, the saved PDF has no trace of it | 0582b9c | 0582b9c | D16 + D17 |
| PDF → Word: Word-made PDF converted, .docx reopened | 0582b9c | 0582b9c | D16 + D17 |
| Word → PDF: docx_text_styles converted on the phone, PDF reopened | 0582b9c | 0582b9c | D16 + D17 |
| Excel → PDF: xlsx_invoice converted on the phone, PDF reopened | 0582b9c | 0582b9c | D16 + D17 |
| Header & Footer: header text + default footer on every page, reopened | 0582b9c | 0582b9c | D16 + D17 |
| Object controls: move / resize / delete at 1x and pinch-zoomed give the same page result, reopened | 0582b9c | 0582b9c | D16 + D17: passes again (fixed by 87144ee: the focus zoom follows the canvas when it grows; focus 2.01 centred, the X deletes "Delete me", Zoom A / B both 24.0 pt reopened). It was a regression at 90d65a1 (D10-D12: focus 2.5x off-centre, a race with the closing keyboard) |
| quick actions: Settings switch posts the notification, its Sign button opens Sign | 0582b9c | 0582b9c | D16 + D17 (notification posted, Sign tapped, X removed it) |
| camera scan: capture, compact review, OCR off by default, saved PDF reopened | 0582b9c | 0582b9c | D16 + D17 |
| ads (Free, Google test ad units): slot on Home / Files / Tools, interstitial after 15 s, AI two rewarded ads, rewarded document reset | never confirmed: fails at 90d65a1 (D13) | never confirmed: fails at 90d65a1 (D13) | D13: slot never filled (Google answers every native request "Incorrect native ad response"), so Files / Tools not reached; interstitial (check 20 s too early, the ad is counted when closed at 36 s) and AI (RewardBusy behind that interstitial) pass on their own light + dark; rewarded document reset passes. The flow now waits for the ad to close (79c697e); the slot stays unverifiable on this google_apis emulator (no Play Store). Round 3 (0582b9c): not run, owner decision (no ads on the emulator; the slot needs a real phone with Play services), so still never confirmed |
| open with: a PDF from another app is imported and opened; a URI of PDF NOVA’s own provider is refused | 0582b9c | 0582b9c | D16 + D17 |
| 150-page PDF: viewer, page jump, Page Numbers on every page, reopened | 0582b9c | 0582b9c | D16 + D17 |
| Read Aloud: OCR Text on a scanned page joins the session, nothing saved | 0582b9c | 0582b9c | D16 + D17 |
| Edit PDF: an OCR line on a scan replaced once, the rest of the scan untouched, reopened | 0582b9c | 0582b9c | D16 + D17 |
| My designs (Pro on the QA flavor): import a PDF letterhead, make a letter on it, reopened | 0582b9c | 0582b9c | D18 |
| scanner_device_test: live scan, posters whiteOnBlack / colouredDocument / penOnPage / fingerOnEdge / light_desk_preview / whiteOnWhite | never confirmed: light_desk_preview fails at 60bd9d1 (D20) | never confirmed: fails at 90d65a1 (D15) | D15: whiteOnBlack, colouredDocument, penOnPage, whiteOnWhite (fixed by ca89dd7: aspect 1.413) pass light + dark; fingerOnEdge (no finger offered on the emulator photo; its later steps pass on their own) and light_desk_preview (outline takes the desk: aspect 0.805) fail. Round 3: dark only (light not run in the time): whiteOnBlack, colouredDocument, penOnPage (second run: the first lost the app 7 s in, at the ads SDK start, like D13's emulator exits), whiteOnWhite pass; fingerOnEdge and light_desk_preview not run (another agent is fixing them) (D19). Round 3 scanner-fix check (60bd9d1, light only): fingerOnEdge passes (finger offered and removed, db4b529); light_desk_preview still fails (aspect 0.805, the outline takes in the desk); penOnPage passes (D20) |

Earlier-round device targets (`account_device_test`, `cloud_device_test`, `convert_acceptance_test`, `engine_test`,
`large_pdf_test`, `mp3_bench_test`, `ocr_accuracy_test`, `ocr_edit_device_test`, `ocr_languages_test`, `perf_test`,
`round2_device_test`, `round3_device_test`, `scanner_batch_test`, `ui_screens_test`, `web_test`): no round-8 run, so
never confirmed in round 8. The round-8 items they touch have round-8 flows above (COVERAGE.md).
