# Round 8 QA, device round 1 (survey): what the selection rule picked, and what it found

2026-10-08. Fix nothing: this round only runs and records. Tested commit **4463c2c** (host: clean tree; device: the same
tree plus one temporary, untracked QA file, `integration_test/r8_isolated_ads_test.dart`, built only for the isolated
ads steps and deleted after the round; its source is in `evidence/D7_isolated_ads_source.txt`).

Selection rule (owner's orders: never skip a test, never rerun what is tested and confirmed): a host test file or a
device flow runs only if it never passed, failed last time, is new or changed, was not reached, or something it depends
on changed since its last confirmed pass. `python tool/affected_tests.py --ledger` picked **62 host files** (83
confirmed and unaffected, 3 env-gated); `--flows` picked the **7 coverage flows + scanner posters, light and dark**
(the 11 flows confirmed at 2c16280 are unaffected).

## Results at a glance

| what | light | dark | evidence |
|---|---|---|---|
| host: 62 selected files | 61 files pass in full (462 tests); `round8_gaps_test` 10 / 13 | - | E12 |
| camera scan: capture, compact review, OCR off by default, saved PDF reopened | **PASS** | **PASS** | D5, D6 |
| ads (Free, Google test ad units) | **FAIL** (3 checks + 1 step not reached) | **FAIL** (same) | D5, D6, isolated D7 |
| open with: imported and opened; own provider refused | **FAIL** (viewer shows an error page) | **FAIL** (same) | D5, D6 |
| 150-page PDF: viewer, page jump, Page Numbers, reopened | **PASS** (viewer 1854 ms, 150 pages numbered in 10.1 s) | **PASS** (1759 ms, 6.5 s) | D5, D6 |
| Read Aloud: OCR Text joins the session, nothing saved | **PASS** (100 % of the words) | **PASS** (100 %) | D5, D6 |
| Edit PDF: an OCR line on a scan replaced once, rest untouched | **PASS** (one text object, ink of the next line 7.4 % -> 7.4 %) | **PASS** | D5, D6 |
| My designs (QA flavor) | **FAIL** (its own check; the PDF itself is right, see below) | **FAIL** (same) | D8 |
| scanner posters (6) | 3 pass, 3 fail | 3 pass, 3 fail (identical) | D9 |
| screenshots, light + dark, looked at | 1 visual bug: "Preview all" clipped on Page Numbers | the same + the "B&W Doc" filter icon invisible | `screens/` |

No regression: nothing that passed before fails now (every failing flow above was "never confirmed"; the host
failures are the same 3 as at 254bd6e).

## Host (E12)

Run: `flutter test $(python tool/affected_tests.py --ledger --paths)` at 4463c2c, 08:29 of wall time.
Selected 62, passed 61 files / 462 tests, failed 1 file / 3 tests, skipped 0, confirmed earlier 83 (not rerun),
env-gated 3 (not run: `core/conversion_visual_test.dart` needs Microsoft Office + OFFICE_QA_DIR; `tool/snapshot_test.dart`
and `widget/r5_snap_test.dart` are screenshot generators that prove nothing by themselves).

Per file (passed / run): `core/conversion_ui_stall_test.dart` 2/2, `core/editor_model_test.dart` 9/9, `core/headings_test.dart` 2/2, `core/ocr_cache_test.dart` 2/2, `core/ocr_pipeline_test.dart` 10/10, `core/office_to_pdf_test.dart` 18/18, `core/pdf_to_office_fidelity_test.dart` 6/6, `core/phase2_tools_test.dart` 5/5, `core/phase3_tools_test.dart` 4/4, `core/release_logs_test.dart` 1/1, `core/scan_batch_test.dart` 1/1, `core/scan_perf_test.dart` 2/2, `core/scanner_geometry_test.dart` 19/19, `core/scanner_live_replay_test.dart` 29/29, `core/scanner_scenes_export_test.dart` 2/2, `core/straighten_stroke_test.dart` 1/1, `core/study_test.dart` 10/10, `core/whiteout_bitmap_test.dart` 2/2, `e2e/create_convert_e2e_test.dart` 26/26, `e2e/design_e2e_test.dart` 9/9, `e2e/forms_links_e2e_test.dart` 6/6, `e2e/my_designs_e2e_test.dart` 4/4, `e2e/optimize_e2e_test.dart` 10/10, `e2e/organize_e2e_test.dart` 10/10, `e2e/security_e2e_test.dart` 8/8, `e2e/tool_scaffold_flow_test.dart` 4/4, `widget/a11y_audit_test.dart` 23/23, `widget/account_profile_sheet_test.dart` 9/9, `widget/ad_slot_test.dart` 3/3, `widget/ai_ad_gate_test.dart` 8/8, `widget/ai_not_configured_test.dart` 1/1, `widget/app_lock_test.dart` 5/5, `widget/cloud_flow_test.dart` 1/1, `widget/cloud_processing_mode_test.dart` 2/2, `widget/cloud_states_test.dart` 11/11, `widget/crop_editor_test.dart` 1/1, `widget/files_controls_test.dart` 2/2, `widget/forms_focus_test.dart` 2/2, `widget/hf_preview_test.dart` 3/3, `widget/large_pdf_viewer_test.dart` 4/4, `widget/more_below_hint_test.dart` 5/5, `widget/my_designs_test.dart` 3/3, `widget/page_tools_layout_test.dart` 13/13, `widget/perf_budget_test.dart` 3/3, `widget/phase4_layout_test.dart` 48/48, `widget/phase4_test.dart` 10/10, `widget/quick_actions_notification_test.dart` 6/6, `widget/r5_ui_test.dart` 14/14, `widget/r6_ui_verify_test.dart` 3/3, `widget/read_aloud_ocr_test.dart` 1/1, `widget/redact_screen_test.dart` 2/2, `widget/round2_test.dart` 10/10, `widget/round8_gaps_test.dart` 10/13, `widget/screens_test.dart` 8/8, `widget/settings_order_test.dart` 1/1, `widget/show_in_folder_test.dart` 2/2, `widget/stitch_grid_test.dart` 1/1, `widget/text_wrap_audit_test.dart` 29/29, `widget/tool_done_restart_test.dart` 3/3, `widget/tool_monetization_test.dart` 8/8, `widget/tool_routes_test.dart` 1/1, `widget/vault_account_screen_test.dart` 4/4

Failing (all three are real gaps of the owner's spec, already known at 254bd6e; nothing in `lib/` changed since):
- `round8_gaps_test` "#20 Settings: every row is a title, its state and at most one line of description": **9**
  descriptions wrap at 412 dp (AI service 4 lines, Cloud processing 2, scanner hint 2, scanner auto-crop 3, temp
  purge 3, quick actions 2, on-device AI 4, app lock 3, Smart categories 2). The ledger said 8 at 254bd6e: a miscount.
- `round8_gaps_test` "#11 Edit PDF colour row: 28 dp dots in 48 dp targets, and a More colors entry": no
  "More colors" semantics label in the compact palette.
- `round8_gaps_test` "#11 Annotate colour row: the same small dots": dots are 36 dp, expected <= 28.

Not selected, confirmed earlier and unaffected (not rerun):
- confirmed at **254bd6e**: `widget/scan_review_ui_test.dart`
- confirmed at **3732119**: `e2e/editor_e2e_test.dart`, `widget/box_editor_test.dart`, `widget/compact_toolbars_test.dart`, `widget/edit_existing_inspector_test.dart`, `widget/edit_sign_layout_test.dart`, `widget/edit_text_preview_test.dart`, `widget/editor_multiselect_test.dart`, `widget/focused_edit_test.dart`, `widget/object_controls_test.dart`, `widget/ocr_edit_test.dart`, `widget/perf_round8_test.dart`, `widget/round3_test.dart`, `widget/sign_screen_test.dart`, `widget/sign_ux_test.dart`
- confirmed at **9886e99**: `core/account_sync_test.dart`, `core/ai_live_test.dart`, `core/ai_prompts_sync_test.dart`, `core/ai_provider_test.dart`, `core/ai_response_test.dart`, `core/android_security_test.dart`, `core/audio_export_test.dart`, `core/autofill_profile_test.dart`, `core/billing_test.dart`, `core/bundled_fonts_test.dart`, `core/business_card_test.dart`, `core/certificates_test.dart`, `core/cloud_clients_test.dart`, `core/cloud_network_test.dart`, `core/compare_tables_test.dart`, `core/credit_repository_test.dart`, `core/design_marks_test.dart`, `core/diff_segments_test.dart`, `core/doc_index_test.dart`, `core/document_analyzer_test.dart`, `core/document_repository_test.dart`, `core/duplex_order_test.dart`, `core/edge_detect_robust_test.dart`, `core/edge_detect_test.dart`, `core/entitlement_state_test.dart`, `core/header_footer_test.dart`, `core/hocr_test.dart`, `core/insights_test.dart`, `core/letterhead_gen_test.dart`, `core/monetization_coordinator_test.dart`, `core/output_folders_test.dart`, `core/page_ranges_test.dart`, `core/pdf_tools_sf_test.dart`, `core/performance_test.dart`, `core/pii_test.dart`, `core/receipt_parser_test.dart`, `core/round2_units_test.dart`, `core/scan_colour_test.dart`, `core/scan_edges_test.dart`, `core/search_test.dart`, `core/sentences_test.dart`, `core/smart_category_test.dart`, `core/temp_purge_audit_test.dart`, `core/templates_test.dart`, `core/temporary_file_manager_test.dart`, `core/translation_tools_test.dart`, `core/vault_account_test.dart`, `core/vault_sync_test.dart`, `core/web_capture_test.dart`, `widget/brand_marks_test.dart`, `widget/carousel_test.dart`, `widget/empty_state_test.dart`, `widget/password_sheet_test.dart`, `widget/premium_screen_test.dart`, `widget/tool_info_test.dart`, `widget/top_bar_test.dart`, `widget/video_intro_test.dart`
- confirmed at **9a62b0c**: `core/scan_processing_test.dart`, `core/scan_quality_test.dart`, `core/scanner_benchmark_test.dart`, `widget/scan_adjust_test.dart`
- confirmed at **b8f6fe7**: `core/editable_ocr_test.dart`, `core/pdf_font_edit_test.dart`, `e2e/edit_style_e2e_test.dart`
- confirmed at **bb7a5e5**: `core/ooxml_test.dart`, `core/pdf_layout_test.dart`, `core/signature_image_test.dart`, `widget/thumbnail_cache_test.dart`

## Device flows (Paperly_API35, x86_64, prod debug unless said)

Runner: `docs/round8/qa/run_r8_coverage.sh` (light), `DARK=true` (dark), `FLAVOR=qa` for My designs; scanner:
`docs/round6/scratch/scan/run_posters.sh`. Screens of every selected flow, light and dark, are in `screens/`
(half-size JPEG copies; the originals were looked at full size).

### Passed (light + dark)
- **camera scan**: Capture by hand on the emulator camera, crop Apply, review with `1 / 1` and `Done · 1` on one line,
  Crop / Rotate / Clean Up / Delete as icons with tooltips, one low filter row, the hint gone at the first touch, Save
  scan with "Make searchable (OCR)" off, export, reopened: `Scan 2026-10-08 03.41.pdf` 50125 B, 1 page, no text layer.
  The dark screens of the first dark run were lost when the emulator exited (below); the flow was run once more alone
  in dark only to collect them (`scan_*_dark`).
- **150 pages**: fixture 3.96 MB, viewer ready 1854 / 1759 ms, the navigator jumps to 150, Page Numbers on all 150
  pages (10.1 / 6.5 s), reopened: pages 1, 2, 75, 149, 150 each carry their number.
- **Read Aloud OCR**: no text layer -> "OCR Text" offered in place, on-device OCR, Live text view shows all 3 lines
  (100 % of the words), still in Read Aloud, nothing saved.
- **Edit OCR**: 3 lines recognised, "4821" -> "9930" in the inspector, Save as new PDF, reopened: text "Invoice number
  9930" once, "4821" gone, exactly one text object, the scan image kept, ink of the next line 7.4 % before and after.

### Failed: ads (light and dark, same result) - D5, D6
The flow overrides `isPremiumProvider` with `false` to get the Free plan. Three checks failed and one step was not reached:
1. *Free: a native test ad in the reserved slot on Home (#64)*: no `ad-slot` after 60 s; the log says
   `consent allows requests false, slot loads 1`, and the app's `[ads] initializing consent + Mobile Ads SDK` line never
   appears: with the override, `_initAds` (lib/app/app.dart) never got past `await ref.read(entitlementProvider.future)`.
   Control run (isolated D, same override): again no consent after 60 s. Without the override (isolated A, Free from
   the prod flavor's own gate) the app gathers consent at once. So this part is a **test-harness artefact** (suspected:
   nothing listens to `entitlementProvider` once `isPremiumProvider` is overridden, so its stream never emits under
   Riverpod 3). But the isolated run then shows a **real app bug**, see "Not-reached steps" below.
2. *the same ad on Files and Tools, above the tab bar; none on Settings*: **not reached** (needs the slot).
3. *after 15 s a saved export uses one free document and Done shows an interstitial (#65)*: one free document used, but
   `[ads] tool_done: no interstitial (nothing due (active 0s))`: the coordinator's session clock never started (it
   starts on a lifecycle change to `resumed`; none came while the test's app was mounted, and no ads SDK was
   initialised). Isolated B (fresh Free app, consent gathered by the app): **PASS**, `[ads] tool_done: interstitial
   shown (session rule)`, logcat `START ... AdActivity` at Done. (Its first try failed only because the test counts the
   interstitial when it is dismissed, after the runner's 36 s close, and waited 20 s; with a 50 s wait it passed.)
   Open question for the owner: on a phone cold start the clock depends on Android delivering `resumed` to the app
   widget's observer; nothing here proves it does or does not.
4. *free AI: Ad 1 / 2 and Ad 2 / 2, then exactly one request (#66)*: "Ad 1 / 2" found, but the test tapped "Watch ad"
   while the sheet was still sliding in (tap at y 1221 dp on a 914 dp screen: "would not hit test"), then waited 150 s
   for "Ad 2 / 2". **Test timing bug.** Isolated C (the same with 2.5 s for the sheet): **PASS** light: Watch ad at y 810,
   two rewarded test ads earned (`RewardEarned`, logcat AdActivity starts), "R8 recorded summary.", exactly one AI
   request (`summarize`). Dark: not reached, see "Not-reached steps".
5. *no free document left: a rewarded ad resets the allowance to 3*: passed in both themes (rewarded test ad earned,
   export went on, 2 left).

### Failed: open with (light and dark) - D5, D6
- PASS: the MediaStore URI is imported into the library (same words as the shared PDF, recall > 95 %); the URI of
  PDF NOVA's own share provider is refused (nothing in the library, nothing in cache/incoming).
- **FAIL "opened in the viewer"**: the screen on top is the router's error page, "Something went wrong / Coming soon"
  (`screens/r8_open_with_viewer*.jpg`). Suspected cause: Flutter's deep linking is on by default (Flutter 3.47.5;
  `AndroidManifest.xml` does not set `flutter_deeplinking_enabled` to false), so the VIEW intent's
  `content://media/external/file/...` is also handed to go_router as a route; no route matches, `errorBuilder`
  (lib/app/router.dart:224, title `errTitle`, message `toolDisabledNotReady` = "Coming soon") is pushed over the
  viewer that `_openIncoming` opened. A real user opening a PDF from another app sees this error page.

### Failed: My designs (QA flavor, light and dark) - D8
Import and letter export work: the design is imported (text area top 108 pt), My designs -> R8 letterhead -> Letter ->
Export PDF, the text contains "R8 ACME Studio" and "Alex Morgan". The failing check is "the letter starts under the
letterhead (null / Rect(44.3, 492.6, ...))": the test found no page-level text object with "ACME" (the design is placed
as form XObject `/FXX1`) and its first "Alex" object is the signature at 492.6 pt (the header name is drawn letter by
letter). Independent check of the pulled PDF (`Letter · Air (2).pdf`, pypdf, form XObjects included): letterhead text
at 53.5-62 pt, the letter's first line ("Alex Morgan") at 129.4 pt, under the 90 pt band. **The product is right; the
check is wrong** (it must look inside form XObjects and match the header line, not the first "Alex"). Not confirmed
until the check is fixed and the flow passes.

### Scanner posters (scanner_device_test, light and dark identical) - D9
| poster | result | detail |
|---|---|---|
| whiteOnBlack | PASS | auto-capture 6.5 s, readability 91.6 %, A4 1.413, OCR off, no text layer |
| colouredDocument | PASS | readability 27.9 % (photo 25.6 %), A4 1.415 |
| penOnPage | PASS | "Pen over the page / Remove", removed, Undo offered; A4 1.413 |
| fingerOnEdge | **FAIL** | no finger offered (`scan-objects` not found): the known emulator gap (LEDGER D4). The steps after it were run on their own (no SCAN_OBJECT): **PASS** light + dark, readability 66.4 %, A4 1.415, reopened, no text layer. The finger stays in the scan (`screens/poster_fingerOnEdge_review*.jpg`). |
| light_desk_preview | **FAIL** | the Clip offer of D4 is gone (fix 9a62b0c confirmed: `OBJECTS none reported`), but the outline takes in the desk: saved page 278x224 pt, aspect 0.805 vs A4 1.414. The app does warn: "Retake this page? the outline may include the desk". |
| whiteOnWhite | **FAIL** | aspect 1.476 vs 1.414 (off by 0.0615, tolerance 0.06), readability 3.4 % |

The posters' last check ("no OCR text layer") comes after the aspect check, so it was not asserted for
light_desk_preview / whiteOnWhite, but their SAVED lines show it: `text layer 0 chars`.

## Not-reached steps, run on their own from a fresh state (D7, D9)
- ads, *slot on Files / Tools / none on Settings* (light, dark): isolated A (fresh Free app, no override): consent
  gathered at once (`consent allows requests true`), yet **no slot after 90 s** and `slot loads 1`: `AdSlot` asks for its
  ad once, in its first build (lib/features/ads/ad_slot.dart `didChangeDependencies -> _load()`), before consent exists,
  so `loadSlotAd` returns null at once, and it retries only when the slot comes back from Settings more than a minute
  later. **Real bug: a Free user's Home / Files / Tools slot stays empty after every cold start** until they visit
  Settings and come back a minute later. Isolated A2 took exactly that path (Settings and back after 65 s, three
  times): each retry did ask Google (`slot loads 2, 3, 4`), and each answer failed: logcat `Incorrect native ad
  response. Click actions were not properly specified` / `Ad failed to load : 0` with Google's test native unit
  (`ca-app-pub-3940256099942544/2247696110`). So the step itself is still **not reached**: no native ad ever filled
  the slot on this emulator; whether that is Google's test response or the app's native request needs a phone.
- scanner fingerOnEdge, steps after the finger offer: see the table (PASS).
- ads isolated steps in **dark** (A slot, A2 retry path, B interstitial, C AI two ads): **not reached** in three attempts: the emulator process exited each time while the Mobile Ads SDK loaded its first ads (9 s, 40 s on SwiftShader, 66 s). The dark screens of the AI gate and the reward offer come from the flow itself (`screens/r8_ads_ai_gate_dark.jpg`, `r8_ads_reward_offer_dark.jpg`).

## Screens looked at (light + dark): findings
- **Dark only, scan review**: the "B&W Doc" filter icon is almost invisible (near-black icon on a dark tile):
  `scan_review_screen.dart:138` gives it the fixed colour `Color(0xFF171B26)` in both themes
  (`screens/r8_scan_review_dark.jpg`, `poster_*_review_dark.jpg`).
- **Light + dark, Page Numbers**: the secondary button "Preview all" is cut to "Preview…" at 412 dp
  (`screens/r8_large_page_numbers*.jpg`).
- Open with: the error page above.
- Noted, not counted as a failure: the viewer's floating page navigator covers the right ~40 dp of the page at 1x
  (the 150-page fixture's line ends sit under it, faint) - `screens/r8_large_viewer*.jpg`.
- Everything else (camera, crop, review, Save scan, Done, viewer, Read Aloud, Edit PDF OCR, the AI gate and reward
  sheets, My designs) has no overflow, no clipped text beyond ellipsised file names, and a real dark theme.

## QA tooling and environment problems met (none is an app result)
- `run_r8_coverage.sh`'s default `NAME` cannot work: bash quote removal in `${NAME:-^(...|ads \(Free|...)}` drops the
  backslash ("Unterminated group", exit 64), and a backslash passed in `NAME` is dropped too on its way through
  `flutter.bat`. Worked around with `NAME='^(camera scan|ads .Free|open with|150-page PDF|Read Aloud: OCR Text|Edit PDF: an OCR line)'`.
- The emulator process exited 5 times, each time in a run where the Google Mobile Ads SDK was loading ads (dark run 1
  at 33 s into the ads flow; isolated runs at 43 s, 9 s, 40 s and 66 s), on host GPU and on SwiftShader: 5 of the 10
  runs that started the SDK, none of the 17 runs without it (14 poster runs among them). The host logged
  LiveKernelEvent 141 (video engine timeout) at 06:00, 06:38 and 07:25, which do not line up one to one; no emulator
  crash dump. Cause unknown; worth watching on a phone. After each exit the emulator was restarted
  (`tool/emu_scan.sh`, which unlocks with the owner's documented test PIN) and the flows that had not finished were
  run in a new run; only the dark isolated ads steps never got through (3 attempts).
- After one restart the emulator screen fell asleep behind the lock screen during the 2-minute build, so the app never
  reached the VM service; a watcher (`keep_unlocked.sh`, D7 source) woke and unlocked it when needed for the later runs
  (it never had to act during a test). One install failed right after a boot ("Broken pipe" from the package service).

## Not selected: confirmed earlier, not rerun
Device flows, light and dark, all **confirmed at 2c16280** (D1 / D2 / D3) and unaffected: main tabs + Settings; Edit
PDF native text (Word-made PDF); Edit PDF Arabic; Sign; Redact; PDF -> Word; Word -> PDF; Excel -> PDF; Header & Footer;
Object controls; quick actions notification (with its notification + deep-link step via adb). Host: the 83 files above.

## Not run because physically impossible here
- #17 cloud drives: real OAuth needs the owner's client IDs and a real account sign-in (QA must not sign in).
- #18 accounts: real Google / Microsoft / Apple / Facebook / e-mail sign-in = the owner's accounts; QA creates none
  and types no password.
- #19 Pro: a real purchase / restore spends real money and needs the Play Console products.
- #67: the recent-apps snapshot with the app lock on needs the emulator's OS lock-screen PIN prompt, which QA must not
  type into; server rate limits / App Check are backend settings.
- #68: device frame timings need a physical phone (no phone attached; the emulator renders with a software GPU).
- #55 Office visual QA (`conversion_visual_test`) needs Microsoft Office + OFFICE_QA_DIR.
- #66 live AI answer (`ai_live_test`) needs PDFNOVA_AI_LIVE; the device ads flow uses a recording AI backend.
