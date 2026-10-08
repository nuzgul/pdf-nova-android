# Round 8 coverage: every item of SPEC.md and the tests that prove it

Host = `flutter test <file>` on the PC (test/…); device = a flow of `integration_test/round8_device_test.dart` on the
emulator (runner `run_r8_device.sh` for the 11 flows confirmed before this pass, `run_r8_coverage.sh` for the
coverage flows) unless another target is named. Whether a test is confirmed or due: `docs/round8/qa/LEDGER.md`
(`python tool/affected_tests.py --ledger` / `--flows`). **GAP** = a test exists and fails: the item is not done yet.
"Untestable here" only where it is physically impossible on this PC + emulator, with the reason.

Device flow short names: *main tabs*, *edit native*, *edit Arabic*, *Sign*, *Redact*, *PDF→Word*, *Word→PDF*,
*Excel→PDF*, *HF*, *objects*, *quick actions* (confirmed light + dark at 2c16280); new, not run yet: *camera scan*,
*ads*, *open with*, *150 pages*, *Read Aloud OCR*, *edit OCR*, *My designs* (QA flavor). *posters* =
`scanner_device_test` with the emulator posters (never confirmed at a commit, see LEDGER D4).

| # | item | host tests | device | notes |
|---|---|---|---|---|
| 1 | Maximise the page area in every page tool | page_tools_layout_test (11 tools: preview first, page > 35 % of the body, > 85 % in full screen); edit_sign_layout_test (Edit Text / Sign page heights grow, helper folds); round3_test "page takes nearly the full width"; hf_preview_test "big page" | screenshots of every flow, light + dark | |
| 2 | One reusable full-screen / document-focus mode | redact_screen_test "full screen: header and action bar go away, one exit button"; page_tools_layout_test (doc-focus keeps page + zoom); forms_focus_test (2); focused_edit_test "Add Text → focused mode hides the chrome" | *objects* (focus zoom) | |
| 3 | Compact floating page navigator ‹ 1 / 2 › | round3_test "page navigator: a compact 1 / 2 chip; an arrow is disabled at either end", "editor: the page chip floats"; page_tools_layout_test (navigator inside the preview); edit_sign_layout_test (Sign navigator floats) | *150 pages* (1 / 150 → 150 / 150, navigator in the Page Numbers preview) | |
| 4 | Save / Apply / Export only after a real change; failures don't activate it | focused_edit_test (no Save before a change); redact_screen_test (no Apply at 0 areas); sign_screen_test (no Apply before a signature); page_tools_layout_test (Letterhead, Whiteout, Add Image, Add Link wait for a change); tool_monetization_test "a failed run is not a modification" | *Sign* ("Apply appears once a signature is placed"), *Redact* | partial: no test makes a change fail inside a wait-for-change tool and checks the action stays hidden |
| 5 | Done on the result returns to the same tool, fresh | tool_done_restart_test (3) | — | UI routing, fully host-checked |
| 6 | One object manipulation model (X delete, opposite resize, rotate, move, handles at any zoom) | object_controls_test (every object type at 1x / 2.5x, 48 dp handles, small objects, redaction / link / form boxes, stamp); box_editor_test; edit_sign_layout_test (Add Text); round3_test (Whiteout X) | *objects* (resize, move, two-finger pinch, X at focus zoom and pinched) | |
| 7 | One document coordinate system after zoom / fit / orientation / resize | object_controls_test "move / resize / rotate / delete at 1x / 2.5x, turned to landscape: same page coordinates, reopened" | *objects* (same size at both zooms, reopened positions) | |
| 8 | Centred pinch hint, then a faded hand at the page's top-right; follows page bounds | round3_test "pinch hint: taught once per tool; touching the page shrinks it to a faint icon that a tap removes"; hf_preview_test (hint on the HF page) | screenshots (*edit native*, *HF*) | |
| 9 | Tutorial texts centred, smaller, compact, subtle animation, non-blocking | edit_sign_layout_test (helper hand animation, reduced motion, folds at first touch; Add Text line); more_below_hint_test (centred pill); scan_review_ui_test (scan hint floats, fades); redact_screen_test (one-line how-to) | screenshots | |
| 10 | "More options below": centred hint → arrow on the side, scrolls section by section | more_below_hint_test (5); round3_test "More options below … learned per tool" | — | |
| 11 | Smaller colour circles everywhere (tap targets kept) + compact palette + "More colors" | round8_gaps_test "#11 Edit PDF colour row" and "#11 Annotate colour row" (28 dp dots in 48 dp targets, More colours entry: pass since d251fdd / 7b19fa9, confirmed at 79c697e); a11y_audit_test (named dots, 48 dp) | *edit native* (inspector colour row ends with More colours) | fixed in batch-fix round 1 (was a GAP) |
| 12 | Compact icon toolbars (no permanent labels) | compact_toolbars_test (Edit PDF tabs, Organize bar, Annotate strip, Add Image); scan_review_ui_test (scan tools) | *camera scan* (scan tools) | |
| 13 | Bigger top-bar logo; no redundant subtitle | top_bar_test (no subtitle, screen-reader heading kept); round8_gaps_test "#13" (wordmark 30 dp) | *main tabs* screenshots | |
| 14 | One add action, never under the bottom nav | round8_gaps_test "#14" (one Add Document, above the tab bar); files_controls_test (its sources) | — | |
| 15 | Recent: 5 first, Show more +10, no eager render | files_controls_test "Files recent: 5 documents first, Show more adds 10 at a time" | *main tabs* (18 documents → Show more) | |
| 16 | No description under cloud drives, no SharePoint on mobile, one-line copy | cloud_states_test (no SharePoint); phase4_test "Files: cloud drives are free … one-line Configuration required" | *main tabs* (no SharePoint) | |
| 17 | Cloud providers really work (official OAuth, browse / import / export / refresh / disconnect, secure tokens) | cloud_clients_test (25, REST clients against fakes); cloud_network_test; cloud_states_test (9 states); cloud_flow_test (Dropbox browse → import → save → refresh → disconnect) | untestable here | the real OAuth needs the owner's client IDs (Google Drive API + consent screen, Dropbox app key, Microsoft Entra app: docs/round7/OWNER_SETUP.md) and a real account sign-in, which QA must not do; earlier-round cloud_device_test only shows "Configuration required" |
| 18 | Account optional; e-mail, Google, Microsoft, Apple, Facebook; no fake OAuth | account_profile_sheet_test (9: configuration required, signed out / in, errors, Pro from the account, unverified e-mail, provider rows); vault_account_test; account_sync_test | untestable here (real providers) | real sign-in = the owner's accounts and provider apps (Microsoft / Facebook apps missing); QA creates no accounts and types no passwords. account_device_test (Firebase Auth emulator, earlier round) has no round-8 run |
| 19 | Pro: no ads, all AI, all premium tools / templates, real purchase / restore, never trust client-only isPro | entitlement_state_test (8: buy / pending / cancel / restore, refund, grace, forged rows); premium_screen_test (7); billing_test; ai_ad_gate_test (Pro: no ads); ad_slot_test (Pro: no slot); tool_monetization_test (premium: no gate); phase4_test (Pro templates); backend `npm test` 37/37 | flows run as Pro: no ad, no credit gate | untestable here: a real purchase / restore spends real money and needs the Play Console products + PLAY_SERVICE_ACCOUNT_JSON (owner) |
| 20 | Settings order; title + state + ≤ 1 line | settings_order_test (order); round8_gaps_test "#20" (every description one line at 412 dp in all six languages: pass since d251fdd) | *main tabs* (Settings screenshot, D16/D17) | fixed in batch-fix round 1 (was a GAP) |
| 21 | Quick-actions notification (Scan, Edit PDF, Sign, Ask AI, X; channel, Android 13+ permission, silent, deep links, Settings switch) | quick_actions_notification_test (6: off by default, permission asked / refused, labels, each id → its tool, unknown id ignored, root navigator) | *quick actions* (posted, Sign button → picker → Sign, X removes it) | reboot re-post: checked by hand only (PROGRESS #21) |
| 22 | Compact scan review header [‹ Retake] [1 / 1] [Done · 1] | scan_review_ui_test | *camera scan*; *posters* | |
| 23 | Icon-only Crop / Rotate / Clean / Delete | scan_review_ui_test (tooltips, no labels, 48 dp) | *camera scan* | |
| 24 | Smaller horizontal Smart Filters | scan_review_ui_test (one row ≤ 80 dp, tiles ≤ 72 dp) | *camera scan* | |
| 25 | Floating pinch / hold hint that collapses | scan_review_ui_test (Positioned over the page, fades at the first touch) | *camera scan* | |
| 26 | Automatic text sharpening, no halos | scan_colour_test (3); scan_adjust_test "Sharpen text on by default …"; scanner_benchmark_test (rim / fringe gates) | *posters* (readability) | |
| 27 | Colour scans keep depth and saturation; distinct filters | scan_colour_test; scanner_benchmark_test (colouredDocument gate) | *posters* colouredDocument | |
| 28 | Fast downscaled preview for sliders | scan_adjust_test "tone drawn live, never reprocessed per tick"; scan_processing_test (export through the same matrix) | — | |
| 29 | Finger / pen / clip over the paper: offer removal, never silent | scan_quality_test (objects: pen + clip found, signature / marker / printed band never; no clip under a desk outline); scan_processing_test "object removal"; scan_adjust_test "offered, never removed by itself; Remove / Undo" | *posters* penOnPage, fingerOnEdge | fingerOnEdge passes on the emulator since db4b529 (light, D20 at 60bd9d1; dark still owed); scan_quality_test "a finger the camera shows softly shaded" |
| 30 | On-device ML only if it really helps | scanner_benchmark_test (the gates the "no model" decision rests on: corner error, objects with 0 false reports) | — | decision, no ML added (PROGRESS #30); nothing else to test |
| 31 | Background removed, flat page, clean bounds | scan_processing_test "clean bounds"; scanner_benchmark_test (edgeSeams gate) | *posters* | |
| 32 | "Make searchable with OCR" off by default | scan_review_ui_test "Save scan: Make searchable (OCR) is off by default" | *camera scan*; *posters* | |
| 33 | Scanner profile + speed-up | scan_perf_test (stage profile); scanner_benchmark_test (outputs byte-identical); scan_processing_test (shrinkAverage = copyResize) | *posters* (timings logged) | |
| 34 | Read Aloud OCR in place, joins the session, saving optional | read_aloud_ocr_test; perf_round8_test (Read Aloud per word) | *Read Aloud OCR* (real on-device OCR on a scan) | |
| 35 | Edit helper smaller, centred, own hand animation, collapses | edit_sign_layout_test (hand taps by itself, folds at the first touch, reduced motion) | screenshots | |
| 36 | Bigger Edit page | edit_sign_layout_test (page heights before → after) | screenshots | |
| 37 | Floating page counter in Edit PDF | round3_test "editor: the page chip floats under the canvas" | screenshots | |
| 38 | Keep the original font, size, weight, slant, colour, spacing, alignment, baseline, rotation | edit_style_e2e_test; edit_existing_inspector_test; edit_text_preview_test (alignment, line pitch); pdf_font_edit_test | *edit native* (size, bold, italic, colour, family, centre, baseline reopened), *edit Arabic* | |
| 39 | Better style detection; subset names; embedded font reuse; metric-compatible fallback | edit_style_e2e_test (ABCDEF+Arial-BoldMT → Arial bold; Noto Naskh digits); pdf_font_edit_test (10); bundled_fonts_test | *edit native* (Georgia or its metric twin Gelasio), *edit Arabic* (Noto Naskh kept) | |
| 40 | No huge edit popup header; compact inspector | edit_sign_layout_test "inspector: no icon tile, title or paragraph"; edit_existing_inspector_test (360 dp, no overflow) | *edit native* / *edit Arabic* (inspector shots) | |
| 41 | Grouping: lines / phrases, not one box per word | editor_e2e_test (grouping, reopened); edit_existing_inspector_test "a line drawn word by word is one box"; edit_text_preview_test (#41 drag as one); editable_ocr_test (OCR lines) | *edit native* (42 boxes, the heading one box) | paragraphs are not grouped (lines only: PROGRESS #41 limit) |
| 42 | No duplicate text after an edit (native and OCR) | edit_text_preview_test (7); editor_e2e_test; ocr_edit_test (patch + text, file untouched until Save) | *edit native*, *edit Arabic* (new text once, old gone, reopened); *edit OCR* (OCR line once, rest of the scan untouched) | |
| 43 | Add Text: compact helper; move / resize / delete / rotate | edit_sign_layout_test "Add Text … moves, resizes, turns and deletes"; focused_edit_test; object_controls_test | *objects* | |
| 44 | Sign: bigger page | edit_sign_layout_test "Sign 360 / 412 dp: a slimmer panel makes the page bigger" + real-font rows | *Sign* screenshots | |
| 45 | Sign: floating 1 / 1 | edit_sign_layout_test ("the navigator still floats over it") | — | |
| 46 | Sign note: one small centred line + info tooltip | round8_gaps_test "#46"; sign_screen_test | *Sign* (sign_placed shot) | |
| 47 | Contextual Save to Vault / Add Date | sign_screen_test | *Sign* | |
| 48 | Preview first: Page Numbers, Letterhead, HF, Watermark, Stamps | page_tools_layout_test | *HF*, *150 pages* (Page Numbers) | |
| 49 | No Watermark / Page Numbers / HF switch bar inside a tool | round8_gaps_test "#49" (Watermark, Page Numbers, Header & Footer) | — | |
| 50 | HF: compact Left / Center / Right tabs | hf_preview_test (hf-zone-tabs segmented control follows the tapped slot) | *HF* | |
| 51 | HF: big interactive preview, pinch hint, floating nav | hf_preview_test (3) | *HF* (zone tap → header text, reopened) | |
| 52 | PDF ↔ Office: compact centred [+ Choose / Upload PDF] | round8_gaps_test "#52 #53 #54 … Choose / Upload PDF" | *PDF→Word* | |
| 53 | Word tool label "Choose Word document" | round8_gaps_test "… Choose Word document" | *Word→PDF* | |
| 54 | New Excel → PDF tool on the shared engine | round8_gaps_test "#54 Excel → PDF is its own tool", "… Choose Excel spreadsheet"; create_convert_e2e_test (XLSX → PDF engine); tool_routes_test | *Excel→PDF* (96.4 % of Excel's own PDF words) | |
| 55 | Editable, high-fidelity conversions | pdf_to_office_fidelity_test; office_to_pdf_test; ooxml_test; create_convert_e2e_test; conversion_visual_test (env-gated: needs Microsoft Office + OFFICE_QA_DIR) | *PDF→Word* (100 % words), *Word→PDF* (97 %), *Excel→PDF* (96.4 %) | Office visual QA needs Office on the PC (env-gated) |
| 56 | Redact: "1 area" / "0 areas" | redact_screen_test | *Redact* | |
| 57 | Redact: ≤ 2 short lines of how-to | redact_screen_test ("Drag to mark content…") | *Redact* (shots) | |
| 58 | Redact whole page in the top mode bar | redact_screen_test | — | |
| 59 | Apply only after ≥ 1 mark | redact_screen_test | *Redact* | |
| 60 | No standing warning; confirmation dialog on Apply | redact_screen_test (title, "This cannot be undone after the new PDF is saved.", Cancel keeps the marks) | *Redact* (Permanently redact) | |
| 61 | True redaction (not recoverable) | security_e2e_test (8) | *Redact* (no text, no text object, not in the file bytes, black box; unmarked page stays text) | |
| 62 | Every template category +1 free +3 Pro | templates_test (6: counts per category, text layers, premium facts / footer, 10x content, Arabic); phase4_test "Round 8 templates: new Pro layout locked …" | — | |
| 63 | Pro: import own design / template files | my_designs_e2e_test (4: PDF / PNG / DOCX → letter / invoice, reopened); my_designs_test (3); page_tools_layout_test (Letterhead: My designs is Pro) | *My designs* (QA flavor: import → Letter → Export PDF → reopened) | |
| 64 | Free: reserved ad area above the nav on Home / Tools / Files; Pro never | ad_slot_test (3) | *ads* (a real Google test native ad, 104 dp, above the tab bar; none on Settings) | |
| 65 | First ad after ~15 s; 3 free saves; rewarded ad resets to 3; only successes count | monetization_coordinator_test (14); credit_repository_test (4); tool_monetization_test (8) | *ads* (interstitial at Done after 15 s; reward offer at 0 → test rewarded ad → 3 → export goes on) | |
| 66 | Free AI: two rewarded ads per use; Ask PDF + AI Study Pro; Pro all AI | ai_ad_gate_test (8); ai_provider_test (402 for AI Study) | *ads* (Ad 1 / 2, Ad 2 / 2 with real test ads, then exactly one request to a recording backend) | the AI answer in the device flow is a recorder (no live AI call); live AI = ai_live_test (env-gated: PDFNOVA_AI_LIVE) |
| 67 | Security audit (Keystore, tokens, exported components, deep links, FileProvider, temp files, backups, logs, secrets, biometric lock…) | android_security_test (4); release_logs_test; app_lock_test (5); security_e2e_test; temp_purge_audit_test; temporary_file_manager_test; screens_test (biometric lock) | *open with* (MediaStore URI imported; own-provider URI refused) | untestable here: the recent-apps snapshot with the app lock on needs the emulator's own lock screen (an OS PIN prompt QA must not type into); server rate limits / App Check are backend settings (owner) |
| 68 | Profile + optimise startup … Read Aloud without losing quality | perf_round8_test (4); perf_budget_test (3); conversion_ui_stall_test (2); performance_test; scan_perf_test; large_pdf_viewer_test (4); thumbnail_cache_test | *150 pages* (viewer ready < 5 s, page jump, Page Numbers on 150 pages, reopened) | untestable here: device frame timings need a physical phone (the emulator draws with a software GPU; HANDOFF: no phone yet) |
| 69 | Smaller visuals, safe touch targets + semantics | a11y_audit_test (18 tools + 4 tabs: 48 dp, labelled, no dead button); more_below_hint_test; scan_review_ui_test; round8_gaps_test (#11 targets) | — | |
| 70 | Responsive text: no awkward breaks, not too small | text_wrap_audit_test (20 round-8 tools × 6 languages × 4 sizes); phase4_layout_test | — | |

Spec W extras map to the rows above: page navigator 3, conditional save 4, fullscreen 2, object controls 6-7,
style preservation 38-39, no duplicate text 42, OCR grouping 41, Read Aloud OCR 34, true redaction 61, scanner filters +
OCR default 26-27 / 32, cloud auth states 17, ad counters 65, AI 2-ad gate 66, Pro no-ads / all-AI 19, settings order 20,
recent 5 + 10 15; device: light / dark desk scans + colour page + finger / pen (*posters*), Edit native text, OCR edit,
Arabic, Sign, Redact, PDF→Word, Word→PDF, Excel→PDF, HF, 100+ pages, light / dark theme (every flow, DARK=true).
