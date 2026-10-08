# Round 8 QA, device round 2 (verification after batch-fix round 1)

2026-10-08. Fix nothing: this round only runs and records. Tested commit **90d65a1** (its code is 683875f's: 90d65a1
adds only docs). Device runs used that tree plus two temporary, untracked QA files built only for the steps run on
their own (`integration_test/r8_isolated_objects_test.dart`, new, source in `evidence/D12_isolated_objects_source.txt`;
`integration_test/r8_isolated_ads_test.dart`, round 1's D7 file unchanged); both were deleted after the round.

Owner's orders: never skip a test, and never rerun what is tested and confirmed. Selection rule: a host test file or a
device flow runs only if it never passed, failed last time, is new or changed, was not reached, or something it depends
on changed since its last confirmed pass.

## What the rule selected

- **Host**: `python tool/affected_tests.py --ledger` -> **0 to run**, 147 confirmed and unaffected (95 at ca89dd7 = E13,
  52 at 683875f = E14), 3 env-gated. Only `docs/` changed since 683875f, so the fix step's run (E14) stands. Nothing
  rerun.
- **Device**: `python tool/affected_tests.py --flows` -> **all 19 flows, light and dark**:
  - ads, open with, My designs, scanner posters: never confirmed (they failed in round 1);
  - the 11 flows confirmed at 2c16280 and the 5 coverage flows confirmed at 4463c2c: their global dependencies
    changed: `android/app/src/main/AndroidManifest.xml` (8665711), `lib/app/app.dart` + `lib/core/ads/` (cb12fae),
    `lib/l10n/` (d251fdd, 53d8ffb), `lib/features/tools/` (54f0f61), plus `lib/features/pdf_editor/` for the editor
    flows (d251fdd, 7b19fa9) and `lib/features/settings/` for main tabs / quick actions (d251fdd).

## How it ran

One build per theme ran the 16 prod flows: all of round8_device_test except ads (own invocation, see below) and My
designs (QA flavor). The runner was a scratch wrapper, `r8_run.sh`. It ran `docs/round8/qa/run_r8_coverage.sh`
unchanged (camera grant, ad closer, the open-with intents) with NAME =
`^(main tabs|Edit PDF|Sign: draw|Redact: mark|PDF . Word|Word . PDF|Excel . PDF|Header . Footer|Object controls|quick actions|camera scan|open with|150-page PDF|Read Aloud: OCR Text)`.
Beside it ran:
- the quick-actions notification driver of `run_r8_device.sh`, copied word for word (`notif_only.sh`): fixture push,
  POST_NOTIFICATIONS grant, the shade tap on Sign, then on the X;
- `keep_unlocked.sh` (it never had to act);
- logcat.

The ads flow ran alone on the same build, so an emulator exit would not cost the others. My designs ran with
`FLAVOR=qa`. Scanner: `docs/round6/scratch/scan/run_posters.sh` with round 1's posters, `OBJECT_penOnPage=pen`
`OBJECT_fingerOnEdge=finger`, DEFINES=`--dart-define=QA_DARK=true` for dark.

## Results at a glance

| flow | light | dark | evidence |
|---|---|---|---|
| main tabs + Settings (round 8 screens) | **PASS** | **PASS** | D10, D11 |
| Edit PDF: native text in a Word-made PDF replaced once, style kept, reopened | **PASS** | **PASS** | D10, D11 |
| Edit PDF: Arabic native text replaced, reopened | **PASS** | **PASS** | D10, D11 |
| Sign: draw, place, Apply & save, reopened | **PASS** | **PASS** | D10, D11 |
| Redact: mark a line, confirm, no trace in the saved PDF | **PASS** | **PASS** | D10, D11 |
| PDF -> Word | **PASS** (words kept 100 %) | **PASS** | D10, D11 |
| Word -> PDF | **PASS** (97.0 % of Word's own PDF) | **PASS** | D10, D11 |
| Excel -> PDF | **PASS** (96.4 %) | **PASS** | D10, D11 |
| Header & Footer | **PASS** | **PASS** | D10, D11 |
| Object controls: move / resize / delete at 1x and pinch-zoomed | **FAIL - REGRESSION** | **FAIL - REGRESSION** | D10, D11, D12 |
| quick actions: Settings switch posts the notification, Sign button opens Sign | **PASS** (posted, Sign tapped, X removed it) | **PASS** (same) | D10, D11 |
| camera scan | **PASS** | **PASS** | D10, D11 |
| ads (Free, Google test ad units) | **FAIL** (3 checks, 1 step not reached) | **FAIL** (same) | D13 |
| open with | **PASS** (fixed by 8665711) | **PASS** | D10, D11 |
| 150-page PDF | **PASS** (viewer 1237 ms, numbered in 6.7 s) | **PASS** (1313 ms, 7.7 s) | D10, D11 |
| Read Aloud: OCR Text joins the session | **PASS** (100 % of the words) | **PASS** | D10, D11 |
| Edit PDF: an OCR line on a scan replaced once | **PASS** (ink of the next line 7.4 % -> 7.4 %) | **PASS** | D10, D11 |
| My designs (QA flavor) | **PASS** (fixed check, 4e15588) | **PASS** | D14 |
| scanner posters (6) | **FAIL** (4 pass; fingerOnEdge, light_desk_preview fail) | **FAIL** (the same) | D15 |

Batch fixes confirmed on the device:
- open with (8665711): the viewer is on top; the router error page is gone (`screens/round2/r8_open_with_viewer*.jpg`).
- My designs check (4e15588) passes.
- Settings rows (#20, d251fdd): every description is on one line (`r8_settings*`, `r8_quick_actions_on*`).
- Page Numbers "Preview all" (54f0f61) is no longer cut (`r8_large_page_numbers*`).
- B&W Doc icon in dark (2569101) is visible (`r8_scan_review_dark`).
- Colour rows (#11, d251fdd, 7b19fa9): "More colours" ends the Edit Text colour row in both themes (`r8_edit_*_inspector*`).
- whiteOnWhite proportions (ca89dd7): aspect 1.413 in light and dark (round 1: 1.476).
- Consent under the flow's Pro-gate override, and the slot asking again once consent arrives (cb12fae):
  `consent allows requests true, slot loads 2` (round 1: false, 1). The slot is still never filled (see ads).

## Failures

### 1. REGRESSION: Object controls (light + dark) - D10, D11, D12
Passed light + dark at 2c16280 (D2, D3). Now it fails in both themes, at the same step.
- **What fails**: a third object, "Delete me", is added at (300, 700) pt and selected, then pinched about 2x. Its X
  is then not where a finger can reach it: light (945 dp) is off the 914 dp screen; dark (864 dp) is under the bottom
  toolbar, below the canvas, which ends at 828 dp. The tap misses, and "the X deleted it" fails.
- **What the device shows**: selecting an object zooms to it ("focus") at **2.50x, the cap, and not centred**. A
  correct run is 2.01x, centred. `r8_objects_focus*` shows "Zoom A" in the lower left. For "Delete me" the selected
  object ends **outside the visible canvas** (`r8_iso_objects_delete_pinched*`: a blank zoomed page, object out of
  view). The pinch then starts on the object, below the canvas, and does nothing (scale stays 2.50).
- **Steps not reached**: Done, then Save as new PDF, then the reopen checks (the same font size from the same resize at
  both zoom levels; "Delete me" not in the saved PDF). All were run on their own from fresh apps (isolated test, light
  and dark):
  - reopened, Zoom A and Zoom B are both 24.0 pt: **PASS**;
  - the X deletes the zoomed object once the page is dragged so the X is on screen, and the saved PDF has
    "Keep me" and no "Delete me": **PASS**.

  The isolated runs reproduce the off-canvas focus every time (`iso delete: focus scale 2.50, X at (310.8, 864.5)`,
  canvas bottom 828.3).
- **It changes from run to run.** The delete step failed in all 7 runs of the flow this round. In 5 of them the focus
  zoom was 2.50 for both Zoom A and Zoom B. In the 2c16280-tree run, Zoom B was at 2.01. On a freshly restarted
  emulator, Zoom A was at 2.01. The isolated runs gave 2.50 (light) and 2.01 (dark) for Zoom A, and 2.50 for
  "Delete me" in both.
- **Not caused by the batch fixes (bisected on the device)**:
  - the editor files of 2c16280 (d251fdd + 7b19fa9 undone): fails the same way;
  - the app / ads files of 2c16280 (cb12fae undone): fails the same way;
  - the whole `lib/` + `android/` + device test of 2c16280, the exact tree that passed D2 / D3: **fails the same
    way**.

  So no commit since 2c16280 caused it. The same code passes or fails with the emulator's timing.
- **Suspected cause**: the focus view (`_focusView`, lib/features/pdf_editor/page_edit_canvas.dart:295) is read on
  every frame of the 280 ms focus animation (`_onAnim`). Nothing reads it again afterwards, and the canvas still
  changes after that: the editor chrome / sheet goes away. The zoom then stays at the stale value: 2.5x, centred for a
  smaller canvas. A related symptom: in light, `r8_edit_native_preview` shows the page drawn at about 60 % of the
  width with empty space under it. Dark and 2c16280 show it full width.
- This race would also hit a real phone, where the user sees the object they just added or selected zoomed out of
  view.

### 2. ads (light + dark) - D13
The flow ran alone: light attempt 1 ended when the emulator exited 28 s in; attempt 2 completed. Dark completed. Both
give the same result. Its failed or not-reached steps were then run from fresh apps (isolated A / B / C; Free from the
prod flavor's own gate):

| step | flow (light, dark) | on its own (light, dark) |
|---|---|---|
| native test ad in the 104 dp slot on Home (#64) | FAIL | FAIL (A) |
| the same ad on Files and Tools, none on Settings | NOT REACHED | NOT REACHED (A) |
| interstitial at Done after 15 s (#65) | CHECK FAILED (0) | **PASS** (B) |
| free AI: Ad 1/2, Ad 2/2, one request (#66) | FAIL (RewardBusy) | **PASS** (C) |
| no free document left: a rewarded ad resets to 3 | PASS | - |

Dark B / C, attempt 1, ended when the emulator exited during B. Attempt 2 passed.

- **Slot (Home)**: the app now gathers consent with the override, and asks again once consent arrives
  (`slot loads 2`). Every native request that reaches Google gets the same answer in logcat:
  `Incorrect native ad response. Click actions were not properly specified` / `Ad failed to load : 0`. That is 10
  times across 6 runs, test unit `ca-app-pub-3940256099942544/2247696110`. No native ad was ever shown, so the
  Files / Tools / Settings step is still **not reached: no native test ad fills on this emulator**. Telling Google's
  test response apart from the app's NativeAd request needs a physical phone. Not run, not physically possible here.
- **Interstitial**: the app shows it at Done: `[ads] tool_done: interstitial shown (session rule)`, and logcat
  `START ... AdActivity` at 08:18:09. The flow's check reads `ads.interstitials` 20 s after Done. CountingAds counts
  an interstitial when it is dismissed, and the runner's closer closes it after 36 s (closed at 08:18:54). So the
  check runs too early. **Test timing bug in the flow** (round 1 found the same; not fixed in batch-fix round 1). On
  its own, with a 50 s wait, it passes in both themes (B).
- **AI**: because of that, the interstitial is still on screen when the flow opens Summarize. The first rewarded
  request gets `RewardBusy` (`tool_back: no interstitial (another ad is showing)`), and "Ad 2 / 2" never comes.
  On its own it passes in both themes (C): two rewarded test ads earned (RewardEarned), "R8 recorded summary.", and
  exactly one `summarize` request.
- `r8_iso_ai_done*` shows the "Ad 2 / 2" sheet still over the summary at the moment the summary text appeared
  (round 1 showed the same). The shot does not show whether the sheet then closes. Noted, not counted.

### 3. scanner posters - D15
| poster | light | dark | detail |
|---|---|---|---|
| whiteOnBlack | PASS | PASS | auto-capture 7.7 / 8.9 s, readability 91.6 %, A4 1.413, OCR off, no text layer |
| colouredDocument | PASS | PASS | readability 27.9 % (photo 25.6 %), A4 1.415 |
| penOnPage | PASS | PASS | "Pen over the page / Remove", removed, Undo offered; A4 1.413 |
| fingerOnEdge | **FAIL** | **FAIL** | no finger offered (`scan-objects` not found). This is the known emulator gap (LEDGER D4: the finger on the emulator photo is flat). |
| light_desk_preview | **FAIL** | **FAIL** | the outline takes in the desk: saved page 278x224 pt, aspect 0.805 vs A4 1.414 (off by 0.61, tolerance 0.06). The app warns "Retake this page? the outline may include the desk". |
| whiteOnWhite | **PASS** (fixed by ca89dd7) | **PASS** | aspect **1.413** (round 1: 1.476), 230x325 pt |

Notes:
- **fingerOnEdge**: the steps after the finger offer were run on their own (no SCAN_OBJECT) and **PASS** in light and
  dark: readability 66.4 %, A4 1.415, reopened, no text layer. The finger stays in the scan
  (`screens/round2/poster_fingerOnEdge_review*.jpg`).
- **light_desk_preview**: its last check ("no OCR text layer") comes after the aspect check, so it was not asserted.
  Its SAVED line shows `text layer 0 chars`.
- **whiteOnWhite readability** is 1.7 % (2 of 119 words; round 1: 3.4 %). The unprocessed emulator photo reads
  2.5 % both times, so the page is unreadable on the emulator either way, and readability is not gated for this
  poster. Noted, not counted.
- Looked at (`poster_*`): penOnPage after Remove leaves gaps in the form's rule lines that lay under the pen
  (`poster_penOnPage_removed*`); what was under the pen is not in the photo. Noted, not counted. The dark B&W Doc
  icon is visible in every dark review (2569101).

These two failures are the ones the fix step reported as not fixed (fix agent's failures 2 and 3). They are not
regressions: they failed in round 1 too, with identical numbers.

### 4. Screens looked at (light + dark, `screens/round2/`): findings
Every selected flow's screens were looked at in light/dark pairs at half size, and full size where something looked
off. New findings:
- **Dark only, Sign -> Draw pad: the ink is invisible.** The default black ink is drawn on the dark pad: the stroke is
  RGB 23,27,38 on 19,26,41, about 1.05:1 (`r8_sign_drawn_dark`; light shows the zigzag). It only becomes visible once
  placed on the white page. The 2c16280 dark run (D3) shows the same, so it is not a regression. Earlier rounds did
  not look at it.
- **Dark only, Redact confirm: "Permanently redact" is white on #FF8A80**, contrast 2.28:1, below 4.5:1
  (`r8_redact_confirm_dark`; same at 2c16280). Light is white on dark red.
- **Light + dark, open with viewer: the landscape page 2 is cut on its left** at the initial zoom: "andscape
  appendix", "ingle wide paragraph" (`r8_open_with_viewer*`). The continuous layout fits page 1's (portrait) width,
  so the wider landscape page runs past both edges. It shows only now because round 1 had the error page there.
- Light only, `r8_edit_native_preview`: the page is drawn small (see failure 1, same suspected cause; that flow's own
  checks pass).
- Noted, not counted:
  - `r8_word_to_pdf` / `r8_excel_to_pdf` in light show the app's 3.5 s cold-start video intro still on top. The screen
    under it is right (dark and D1 show it).
  - Header & Footer's "Live render" chip covers the start of the page's first line ("...ter 1") in the preview.
  - The viewer's page navigator covers the right ~40 dp of the page at 1x (as in round 1).
- Everything else has no overflow and no clipped text beyond ellipsised file names, and has a real dark theme: home,
  files, tools, settings, quick actions, Edit PDF native / Arabic / OCR, Sign, Redact, conversions, Header & Footer,
  camera, crop, review, Save scan, 150 pages, Read Aloud, ads sheets, My designs.

## Environment (not app results)
- The emulator process exited twice, both times while the Mobile Ads SDK was loading (light ads flow attempt 1 at
  28 s; dark isolated B). Nothing else crashed. Each time: `tool/emu_scan.sh` restart (unlocks with the owner's
  documented test PIN), then the unfinished steps were run again in a new run.

## Not selected (confirmed earlier, not rerun)
- Host: all 147 files. **Confirmed at ca89dd7** (E13): `core/account_sync_test.dart`, `core/ai_live_test.dart`, `core/ai_prompts_sync_test.dart`, `core/ai_provider_test.dart`, `core/ai_response_test.dart`, `core/android_security_test.dart`, `core/audio_export_test.dart`, `core/autofill_profile_test.dart`, `core/billing_test.dart`, `core/bundled_fonts_test.dart`, `core/business_card_test.dart`, `core/certificates_test.dart`, `core/cloud_clients_test.dart`, `core/cloud_network_test.dart`, `core/compare_tables_test.dart`, `core/conversion_ui_stall_test.dart`, `core/credit_repository_test.dart`, `core/design_marks_test.dart`, `core/diff_segments_test.dart`, `core/doc_index_test.dart`, `core/document_analyzer_test.dart`, `core/document_repository_test.dart`, `core/duplex_order_test.dart`, `core/edge_detect_robust_test.dart`, `core/edge_detect_test.dart`, `core/editable_ocr_test.dart`, `core/editor_model_test.dart`, `core/entitlement_state_test.dart`, `core/header_footer_test.dart`, `core/headings_test.dart`, `core/hocr_test.dart`, `core/insights_test.dart`, `core/letterhead_gen_test.dart`, `core/monetization_coordinator_test.dart`, `core/ocr_cache_test.dart`, `core/ocr_pipeline_test.dart`, `core/office_to_pdf_test.dart`, `core/ooxml_test.dart`, `core/output_folders_test.dart`, `core/page_ranges_test.dart`, `core/pdf_font_edit_test.dart`, `core/pdf_layout_test.dart`, `core/pdf_to_office_fidelity_test.dart`, `core/pdf_tools_sf_test.dart`, `core/performance_test.dart`, `core/phase2_tools_test.dart`, `core/pii_test.dart`, `core/receipt_parser_test.dart`, `core/round2_units_test.dart`, `core/scan_colour_test.dart`, `core/scan_edges_test.dart`, `core/scan_processing_test.dart`, `core/scan_quality_test.dart`, `core/scanner_benchmark_test.dart`, `core/scanner_geometry_test.dart`, `core/scanner_live_replay_test.dart`, `core/scanner_scenes_export_test.dart`, `core/search_test.dart`, `core/sentences_test.dart`, `core/signature_image_test.dart`, `core/smart_category_test.dart`, `core/straighten_stroke_test.dart`, `core/temp_purge_audit_test.dart`, `core/templates_test.dart`, `core/temporary_file_manager_test.dart`, `core/translation_tools_test.dart`, `core/vault_account_test.dart`, `core/vault_sync_test.dart`, `core/web_capture_test.dart`, `core/whiteout_bitmap_test.dart`, `e2e/edit_style_e2e_test.dart`, `e2e/editor_e2e_test.dart`, `e2e/my_designs_e2e_test.dart`, `e2e/security_e2e_test.dart`, `tool/qa_runner_test.dart`, `widget/account_profile_sheet_test.dart`, `widget/ad_slot_test.dart`, `widget/app_lock_test.dart`, `widget/brand_marks_test.dart`, `widget/carousel_test.dart`, `widget/cloud_flow_test.dart`, `widget/cloud_states_test.dart`, `widget/crop_editor_test.dart`, `widget/empty_state_test.dart`, `widget/files_controls_test.dart`, `widget/large_pdf_viewer_test.dart`, `widget/password_sheet_test.dart`, `widget/premium_screen_test.dart`, `widget/r6_ui_verify_test.dart`, `widget/scan_adjust_test.dart`, `widget/thumbnail_cache_test.dart`, `widget/tool_info_test.dart`, `widget/top_bar_test.dart`, `widget/vault_account_screen_test.dart`, `widget/video_intro_test.dart`. **Confirmed at 683875f** (E14): `core/phase3_tools_test.dart`, `core/release_logs_test.dart`, `core/scan_batch_test.dart`, `core/scan_perf_test.dart`, `core/study_test.dart`, `e2e/create_convert_e2e_test.dart`, `e2e/design_e2e_test.dart`, `e2e/forms_links_e2e_test.dart`, `e2e/optimize_e2e_test.dart`, `e2e/organize_e2e_test.dart`, `e2e/tool_scaffold_flow_test.dart`, `widget/a11y_audit_test.dart`, `widget/ai_ad_gate_test.dart`, `widget/ai_not_configured_test.dart`, `widget/app_start_ads_test.dart`, `widget/box_editor_test.dart`, `widget/cloud_processing_mode_test.dart`, `widget/compact_toolbars_test.dart`, `widget/edit_existing_inspector_test.dart`, `widget/edit_sign_layout_test.dart`, `widget/edit_text_preview_test.dart`, `widget/editor_multiselect_test.dart`, `widget/focused_edit_test.dart`, `widget/forms_focus_test.dart`, `widget/hf_preview_test.dart`, `widget/more_below_hint_test.dart`, `widget/my_designs_test.dart`, `widget/object_controls_test.dart`, `widget/ocr_edit_test.dart`, `widget/page_tools_layout_test.dart`, `widget/perf_budget_test.dart`, `widget/perf_round8_test.dart`, `widget/phase4_layout_test.dart`, `widget/phase4_test.dart`, `widget/quick_actions_notification_test.dart`, `widget/r5_ui_test.dart`, `widget/read_aloud_ocr_test.dart`, `widget/redact_screen_test.dart`, `widget/round2_test.dart`, `widget/round3_test.dart`, `widget/round8_gaps_test.dart`, `widget/scan_review_ui_test.dart`, `widget/screens_test.dart`, `widget/settings_order_test.dart`, `widget/show_in_folder_test.dart`, `widget/sign_screen_test.dart`, `widget/sign_ux_test.dart`, `widget/stitch_grid_test.dart`, `widget/text_wrap_audit_test.dart`, `widget/tool_done_restart_test.dart`, `widget/tool_monetization_test.dart`, `widget/tool_routes_test.dart`.
- Env-gated, not run (not physically possible here):
  - `core/conversion_visual_test.dart` needs Microsoft Office + OFFICE_QA_DIR;
  - `tool/snapshot_test.dart` and `widget/r5_snap_test.dart` are screenshot generators that prove nothing by
    themselves.
- Device: none. Every flow was selected.

## Not run because physically impossible here
- **#17 cloud drives / #18 accounts**: real OAuth and sign-in need the owner's client IDs and accounts. QA creates
  none and types no password.
- **#19 Pro**: a real purchase or restore costs money.
- **#67**: the recent-apps snapshot with the app lock needs the OS lock-screen PIN prompt, which QA must not type into.
- **#68**: device frame timings need a physical phone.
- **#55** Office visual QA needs Microsoft Office.
- **#66** live AI answer needs PDFNOVA_AI_LIVE.
- **Native slot ad on a phone**: there is no phone attached.
