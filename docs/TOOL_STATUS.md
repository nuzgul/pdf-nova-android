# PDF NOVA — tool status (round 6, 2026-10-03 → 2026-10-07; round 8 updates 2026-10-07)

Legend: ✅ Production ready (only with a real end-to-end test: real input → action → options → save/export → reopen →
verify) · 🟡 Works with limitations · 🔴 Broken · ☁ Needs backend/service. "Emulator" = emulator-5554 (x86_64, API 35);
no physical phone has been tested yet (spec item 26). Sources: the four round-6 workers' status files in
`docs/round6/tool_status_*.md`, merged here unchanged; a row marked *(other worker)* is superseded by that worker's section.

## Round 8 changes (2026-10-07) — rows below this section predate them unless updated in place

Host widget / e2e tests only unless "emulator" is written; no physical phone yet. Spec: docs/round8/SPEC.md, log: docs/round8/PROGRESS.md.

| Tool / feature | Status | Evidence | Limits / reason |
|---|---|---|---|
| Edit PDF — Edit Text: duplicate text (#42) + line grouping (#41) | ✅ Production ready | edit_text_preview_test (changed text hidden where it was, twins edited together); editor_e2e "Edit Text grouping (#41)": per-word / per-glyph lines are one box, replace / delete / move reopened with PDFium (new line once, old words gone, font / size / colour / baseline kept); edit_existing_inspector_test | Lines only (no paragraphs); a letter-spaced heading loses its tracking; Fit on 90°/270° pages; no device check |
| Page tools preview-first (#48, #2, #3, #4): Watermark, Page Numbers, Stamps, Header & Footer, Letterhead, Grayscale, Resize, Crop, Whiteout, Add Image, Add Link | ✅ Production ready | page_tools_layout_test 12/12 (real PDFium, 2 pages: preview first, floating navigator, full screen, conditional Apply, Letterhead live preview); design_e2e / forms_links_e2e unchanged and green | Create form / Fill forms not focusable yet; no device check |
| Full-screen document focus (#2) | 🟡 Works with limitations | redact_screen_test, page_tools_layout_test, editor / sign suites | Edit PDF, Annotate, Sign, Redact + the 11 page tools above; not Create form / Fill forms |
| Redact compact flow (#56–60) | ✅ Production ready | redact_screen_test (count, Apply after a mark, confirmation dialog); true redaction unchanged in security_e2e | — |
| Sign: Save to Vault / Add Date chips, one-line note, Apply after placing, floating navigator (#45–47) | 🟡 Works with limitations | sign_screen_test, sign_ux_test | #44 bigger page partly (full screen); no device check |
| Scan colour fidelity + text sharpening (#26/#27) | 🟡 Works with limitations | scan_colour_test 3/3, scan_adjust_test, scanner_benchmark_test 12/12 with a colour gate | Tuned on synthetic pages only, not on a real colour photo / device; #28–31, #33 open |
| Scan export OCR off by default (#32), compact review (#22–25) | 🟡 Works with limitations | One-line default change (integration_test/scanner_batch_test now opts in); review UI has no widget test | Neither checked on a device this round |
| Read Aloud: OCR Text in place (#34) | ✅ Production ready | read_aloud_ocr_test (fake OCR, real PDFium), round3 | Real OCR speed: device |
| Excel → PDF (`excel_to_pdf`, #54) | 🟡 Works with limitations | Engine: create_convert_e2e XLSX → PDF; tool_routes_test (every implemented registry tool resolves) | Not driven end to end through the UI; same "basic layout" limits as Office → PDF |
| Create PDF templates +1 free +3 Pro per category (#62) | ✅ Production ready | templates_test 6/6, phase4_test gating | Import of external templates (#63) not built |
| Done returns to the same tool, fresh session (#5) | ✅ Production ready | tool_done_restart_test 3/3 | Each restart adds a history entry; no device check |
| Free: native ad slot above the tab bar on Home / Files / Tools (#64) | 🟡 Works with limitations | ad_slot_test 3/3 (fake provider: slot, layout, Pro none, no fill = no space) | Real AdMob native ad in the 104 dp slot not seen on a device (emulator without Play rejects native test ads); phones only (no tablet rail) |
| Free: first ad after 15 s, rewarded ad resets to 3 documents (#65) | ✅ Production ready | credit_repository_test, monetization_coordinator_test, tool_monetization_test | Client-side counters (as before) |
| Free AI: two rewarded ads per use; Ask PDF + AI Study Pro; Pro all AI, no ads (#66, #19) | 🟡 Works with limitations | ai_ad_gate_test 8/8 (requireCloud + Summarize / Ask PDF / AI Study screens) | Unlock checked on the phone only (no AdMob SSV); not run with real test ads on a device; real purchase / restore + server-verified Pro open |
| Android quick-actions notification (#21) | ✅ Production ready | quick_actions_notification_test 6/6; emulator (debug QA): permission on toggle, Scan / Sign / Edit PDF (cold start) open the right tool, X removes, re-posted after reboot | Off switch / refused permission tested by unit tests only |
| Files: Recent 5 + Show more, single add action, no SharePoint (#14–16) | ✅ Production ready | files_controls_test, Files tests | — |
| Settings section order (#20), top-bar logo (#13) | 🟡 Works with limitations | settings_order_test, top_bar_test | Options / descriptions not trimmed yet (#20 second half) |
| PDF ↔ Office compact chooser (#52/#53) | ✅ Production ready | round2 / text_wrap / screens tests | — |
| Object controls: one manipulation model (#6/#7) | ✅ Production ready | object_controls_test 7/7 (every object type's handles at 1x / 2.5x, move / resize / rotate / delete at 1x, 2.5x and after a landscape turn while zoomed land on the same page points; text, picture and redaction box reopened with PDFium), box_editor_test, round3 whiteout, editor_multiselect | Edit PDF, Annotate, Add Image, Whiteout, Sign, Redact, Links, Form builder; no device check yet |
| Security pass (#67) | 🟡 Works with limitations | android_security_test 4/4, release_logs_test, app_lock_test 5/5; emulator: own-provider VIEW intent refused, MediaStore still imported | See Security review row below |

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
| Create PDF / templates (`create_pdf`) | ✅ Production ready | test/core/templates_test.dart (round 8): all 100 templates (10 categories × 3 free + 7 Pro) render with title + body in the text layer, 10× content over several pages, new styles in Arabic; phase4_test: Pro template locked for Free | Gallery thumbnails not checked on a device; a single paragraph taller than a page cannot split; very long Meridian titles may overflow |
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

| Tool / feature | Status | Evidence (test file or device run) | Limits / reason |
|---|---|---|---|
| Account: create (e-mail + password + name, verification e-mail) | ☁ Needs backend/service | Device run 4 (emulator-5554, both phases passed) `integration_test/account_device_test.dart` vs Firebase Auth emulator + local Worker: created, VERIFY_EMAIL issued, signed-in sheet | Real accounts need the owner's Firebase project (`PDFNOVA_FIREBASE_*` defines); without them the app says "Configuration required" |
| Account: sign in / sign out / wrong password / reset password | ☁ Needs backend/service | Same device run: sign out, "Wrong e-mail or password.", PASSWORD_RESET 0→1, sign in again (same uid) | Firebase project |
| Account: manage profile (edit name, change password) | ☁ Needs backend/service | Device run: Security → Edit name ("Ada King", re-read from Firebase); Change password with re-auth → "Password changed" (final run 4) | Firebase project |
| Account: session restore after restart | ☁ Needs backend/service | Device run phase 2 (`ACCT_RESTORE_CHECK=true`, after `am force-stop`, `--no-uninstall`): signed in with the same uid, profile sheet "Restore Me", restored token accepted by the Worker | Firebase project; refresh token in app-private storage, excluded from backups |
| Account: delete account (re-auth, server rows, Firebase user, local tokens; documents kept) | ☁ Needs backend/service | Device run 4: UI dialog → re-auth with the changed password → Worker (requires sign-in ≤ 5 min) erased entitlement/prefs/vaults (local D1: 0 rows for the uid), Firebase user gone (password refused), vault keys forgotten, Local.pdf still on disk, 2nd device "removed"; `backend/worker/test/account.test.ts` + `vault.test.ts` (recent-login rule, vault rows) | Firebase project + Worker deploy |
| Account: Pro status (server-verified) | ☁ Needs backend/service | `test/core/account_sync_test.dart`; device run `/v1/account/me` → pro=false, status none | Needs `PLAY_SERVICE_ACCOUNT_JSON` + `PLAY_PACKAGE_NAME` Worker secrets and Play products |
| Sign in with Google | ☁ Needs backend/service | Device run: Firebase credential sign-in with an emulator-only Google ID token → provider google.com | Native account picker NOT exercised: needs `PDFNOVA_GOOGLE_SERVER_CLIENT_ID` + Firebase project with SHA-1s |
| Sign in with Microsoft | ☁ Needs backend/service | Code path only (`signInWithProvider`); emulator cannot run the hosted IdP flow (501) | Untested: needs Firebase project + Entra app (client id/secret in the Firebase console only) |
| Sign in with Apple | ☁ Needs backend/service | Not offered on Android (decision, docs/ACCOUNTS.md) | Not required by Google Play; would need a paid Apple Developer account, Services ID, key |
| Google Drive (connect, browse, import, open, save back, refresh, disconnect) | ☁ Needs backend/service | `test/core/cloud_clients_test.dart` (Drive v3 fakes incl. 401→re-auth, rate limits, multipart/resumable, conflicts, revoke); shared network rules `test/core/cloud_network_test.dart` | No Google OAuth client ids yet; `drive.readonly` needs Google verification/CASA for production |
| Dropbox (connect, browse, import, open, save back, refresh, disconnect) | ☁ Needs backend/service | `test/widget/cloud_flow_test.dart`: real UI + real Dropbox client over an HTTP fake: browse → import (bytes identical, Syncfusion 2 pages) → opened → document menu "Save to cloud drive" → Keep both → uploaded bytes = library file → refresh → disconnect (revoked, secure store empty, file kept); `cloud_clients_test.dart` | Needs `PDFNOVA_DROPBOX_APP_KEY`; never run against dropbox.com |
| OneDrive | ☁ Needs backend/service | `cloud_clients_test.dart` (Graph fakes); `cloud_network_test.dart` (upload session: chunk lost → resent; failing chunk → session cancelled; cancel → session cancelled) | Needs `PDFNOVA_MS_CLIENT_ID`; never run against Microsoft |
| SharePoint | — Not offered on mobile (round 8 #16; client code kept) | `cloud_clients_test.dart` (sites → libraries → items; save only inside a library) | Same Entra app + admin consent in many work tenants |
| Save to cloud drive from the document menu | ☁ Needs backend/service | `test/widget/cloud_flow_test.dart` (the `saveToCloudDrive` wiring in `document_actions.dart`) | Needs a configured drive |
| Cloud drive states (Connect / Connecting… / Connected / Syncing… / Offline / Authentication expired / Connection failed / Configuration required) | ✅ Production ready | `test/widget/cloud_states_test.dart` (11), `cloud_processing_mode_test.dart` (Offline) | — (states are local UI; connecting itself needs client ids) |
| Cloud network robustness (timeouts, 401 refresh+retry, 429 Retry-After, offline, partial upload, cancel) | 🟡 Works with limitations | `test/core/cloud_network_test.dart` (7), `cloud_clients_test.dart` | Proven against HTTP-level fakes only, not real provider servers |
| Vault Sync (account-bound, E2E encrypted, versions/conflicts, progress, offline queue, retry) | ☁ Needs backend/service | Host E2E `test/core/vault_sync_test.dart` vs local Worker + Firebase Auth emulator tokens (2 devices, conflict, delete, revoke, other account 403, account deletion); `test/core/vault_account_test.dart` (4); `backend/worker/test/vault.test.ts` (7); device run: vault via the real screen + Android Keystore, 2nd device decrypts Local.pdf (same SHA-256, PDFium text) | Needs the Firebase project AND `npx wrangler deploy` of the new Worker (deploy refused in this session); D1 storage caps (1 GiB/vault, 5 GB/account), R2 for production volume |
| Vault Sync screen states (sign-in required, configuration required, offline mode, set-up) | ✅ Production ready | `test/widget/vault_account_screen_test.dart` (4), `test/widget/round2_test.dart` (create flow) | — |
| Cloud Processing ON ⇔ Offline Mode OFF (never both; sign-in / drive / vault never turn Cloud processing on) | ✅ Production ready | `test/widget/cloud_processing_mode_test.dart` (real Settings toggles both directions; with Offline on: sign-in, drive connect, vault sync/create send nothing and leave the mode) | — |
| Security review (secrets, logs, HTTP, permissions, exported components, FileProvider, temp files, token storage, backup) | 🟡 Works with limitations | docs/SECURITY.md; AOT probe: dev AI key absent from a release snapshot | Round 8 (#67, SECURITY.md §8): dev key debug-only, release logs silenced, `device_*` backup excludes, own-provider intent guard, no recents snapshot under app lock (android_security_test, release_logs_test, app_lock_test). Open: App Check / rate limits (owner), OOXML zip-bomb cap, Android/Maven CVE scan, recents check on a phone |

## Scanner, OCR and AI (worker "scan_ocr_ai", round 6 — finished 2026-10-07 in a new chat from its progress log)

"Host" = flutter test on Windows; "emulator" = emulator-5554 (x86_64, API 35, camera fed with poster scenes); no
physical phone yet. "live" = the deployed Worker (Workers AI), 22 live calls used this round.

| Tool / feature | Status | Evidence (test file or device run) | Limits / reason |
|---|---|---|---|
| Scanner: edges, perspective, crop, flat output, background, shadows (item 10) | ✅ Production ready | host: scanner_benchmark_test 12/12 (10 synthetic scenes: dark/light desk, shadows, strong perspective, rotated, weak edges, Arabic, handwriting, coloured, manual corner adjust + real light-desk photo), new 3 % A4-proportion gate, all scenes 0.0 %; scanner_live_replay_test, 102 scanner tests green; emulator: whiteOnBlack poster — live conf 1.00, auto-capture, corner error 0.04 %, background 0.0 %, A4 error 0.1 %, 86.6 % of words readable by ML Kit | Emulator poster runs this round: whiteOnBlack + the 4-page batch only; the other scenes are covered on the host, not re-run on the emulator. No physical camera tested yet |
| Scanner: multi-page batch → Save scan → reopen | ✅ Production ready | emulator: integration_test/scanner_batch_test.dart (4 pages → Save scan → reopened); host: test/core/scan_batch_test.dart (4 scenes → processScan → Save scan PDF builder → PDFium: 4 pages, in order, each A4-shaped) | 3 defects found and fixed: one non-searchable page dropped every page's text layer; Tesseract guesses on handwriting replaced ML Kit lines; output pages 6–15 % off A4 (focal-length estimate) |
| OCR Text + Searchable PDF, six languages (item 11) | ✅ Production ready | emulator: integration_test/ocr_accuracy_test.dart run 3 — word recall en 100 / fr 100 / ar 94.4 / es 98.6 / de 98.4 / it 95.3 %, CER 0.2–5 %, 7.3–11.4 s/page; in the Searchable PDF output: search 94.9–100 %, copy (Select all) recall = OCR recall, drag-select 90.5–100 %, word-box IoU median 0.80–0.87 | Copy ran words together (it 73 %, fr 85 %) → fixed (each word written with its trailing space on the word's own box); speed is the emulator's (x86, software GPU) |
| OCR page cache shared by Searchable PDF / OCR Text / Edit Text OCR / Search / AI (item 18) | ✅ Production ready | test/core/ocr_cache_test.dart (second use recognises nothing; an edited file is recognised again); emulator: AI extraction from cache 17–30 ms per language | In memory (LRU 400 pages), not kept across app restarts |
| AI corpus reuse (item 19) | ✅ Production ready | ocr_cache_test: 120-page PDF corpus 338 ms first, 0 ms again (per document version; encrypted documents never cached) | — |
| Ask PDF, Summarize, Tasks & Deadlines, Key Risks, People & Organizations, Timeline, Key Terms, AI Study, Translate, Ask Across PDFs, long-document Summarize (item 13) | ☁ Needs backend/service | test/core/ai_live_test.dart vs the live Worker: all 9 live tests passed — run 1 covered every tool (8/9; Summarize hit one Workers AI HTTP 502 → retry added, passed in run 2), runs 3–4 re-checked Key Risks after the whole-document fix, answers grounded with page references (logs: docs/round6/scratch/ai/); 3 offline tests always run | Written answers need Cloud AI (Worker + Workers AI). Fixed from the live run: retry once on 502/503/504; Key Risks / Conflicts read the whole document (top-8 chunks missed page 2's late-payment clause); model citation marks stripped; Try again on failed turns |
| Find Dates / Find Amounts (on-device) | ✅ Production ready | ai_live_test offline "every date and amount, on its page"; ai_provider_test | Fixed: "EUR 4,850.00" (currency before the number) was missed and "2027 EUR" was taken as an amount |
| Scanner live frame cost (item 20/21) | ✅ Improved | test/core/scan_perf_test.dart: UI-isolate work per live frame 4351 µs → 477 µs (one long-lived analysis isolate, frame copied once) | Round trip unchanged (~250 ms on the host, detection-bound) |
| Timeouts / cancel / errors on scanner, OCR, AI screens (item 24) | ✅ Production ready | Scan export, OCR and the other tools run in ToolScaffold: test/e2e/tool_scaffold_flow_test.dart — Cancel during an engine call that never checks returns at once (input kept, nothing saved); a run that reports nothing for too long stops with a clear message + Try again; an engine error shows its message, not a spinner. editable_ocr_test: cancel stops OCR between pages. AI: every request has a 90 s timeout → typed network/AI error + Try again (ai_live_test offline "honest unavailable states") | On-device OCR inside AI document loading has progress but no stall watchdog of its own (not separately tested) |

# perf worker — status rows (round 6: items 6 UI in my area, 14, 15-23, temp audit 22, size audit 23)

Device = the x86_64 Android emulator (emulator-5554, API 35, software-rendered GPU); there is no physical phone yet.
"Host" = flutter test on Windows with the real PDFium library (build/native_assets/windows/pdfium.dll).

## UI verification (item 6) — request → how verified → result

| Earlier request | How verified (test file: test name) | Result |
|---|---|---|
| Edit & Markup first in Tools | test/widget/round3_test.dart: "Tools list: Edit & Markup is the first category, the others follow" | ✅ pass |
| Tools list style (one white card per tool, coloured icon, badge, description, (i)); grid option | round2_test: "Tools list: one white card per tool…"; phase4_test: "Tools: grid shows icon + name only…", "Tools grid for a Pro user: no PRO pills" | ✅ pass |
| Card shadows (one soft surface style on cards, chips, bars) | NEW r6_ui_verify_test: "one surface style: Home cards, chips and rows…", "one surface style on Files (category bar, quick folders, documents) and Tools (tool cards)" — every checked element sits on a surface with a hairline border and shadows alpha ≤ .12, blur ≤ 24 | ✅ pass |
| Background + geometric shapes + light animation | r5_ui_test: "animates a few shapes by transform only, at low frequency", "reduced motion: static, no timer", "jank … stops it for the session", "a slow device … counts as jank"; NEW perf_budget_test: "ambient background: only the moving shapes change while it animates" | ✅ pass (static layer was re-recorded 20×/s → fixed, 0) |
| Red (crimson) theme | r5_ui_test: "crimson is the default palette and theme primary", "white on every filled primary passes WCAG AA", "a saved accent is respected" | ✅ pass |
| Home CTA | NEW r6_ui_verify_test: "Home call to action: tool count, Explore Tools opens the Tools tab, Upgrade to Pro only for Free users" | ✅ pass |
| Horizontal arrows | round2_test: "Horizontal rows: a right arrow while more is to the right, a left arrow after scrolling, none at the ends"; carousel_test (6 tests incl. RTL); r5_ui_test: "the scroll arrows are primary controls: red disc, white chevron" | ✅ pass |
| Discovery auto-scroll | r5_ui_test: "steps a little after 4 s idle, pauses on a drag, resumes after 6 s, eases back at the end", "an arrow tap pauses it too", "off with reduced motion, and off unless the row opts in" | ✅ pass |
| Ask Your PDF carousel | screens_test: "Home: Ask your PDF offers nine AI actions in one horizontal row" (+ the row is an auto-scroll discovery row, above) | ✅ pass |
| "More options below" | round2_test: "shown while settings continue below the screen, gone once the user scrolls"; round3_test: "a tap scrolls to the hidden options and leaves a small arrow; learned per tool"; r5_ui_test: "is a red floating control that folds into an arrow disc (no bounce)" | ✅ pass |
| Per-tool pinch hint | round3_test: "pinch hint: taught once per tool; touching the page shrinks it to a faint icon that a tap removes" | ✅ pass |
| Settings rows + responsive titles | round2_test: "Settings rows: title and value on top, description across the card below…"; round3_test: "Settings titles: past two words a long title breaks after the second word, never word by word"; text_wrap_audit_test (6 languages, 320–412 dp, 100–160 %) | ✅ pass |
| Compact page navigator | round3_test: "page navigator: a compact "1 / 2" chip; an arrow is disabled at either end"; NEW large_pdf_viewer_test: chip → Go to page 120 of 150 | ✅ pass |
| Max PDF preview | round3_test: "editor: the page chip floats under the canvas and the page takes nearly the full width" | ✅ pass |
| Unsaved-change guard | round2_test: "Unsaved changes: Cancel stays, Discard leaves without saving, Save & Continue saves then leaves" | ✅ pass |
| Post-save Share / View popup | round2_test: "After a successful save: "Saved successfully" with Share and View file, anchored above Done" | ✅ pass |
| Search history | round2_test: "Search history: submitted searches are remembered locally, can be searched again, removed and cleared" | ✅ pass |
| Reading Mode + Original Page → Back to Reading Mode | round3_test: "Reading Mode → Original Page → back returns to the same reading view (page, scroll, preferences)" | ✅ pass |
| 100+ page PDFs | NEW large_pdf_viewer_test (host, 150 pages) + NEW integration_test/large_pdf_test.dart (emulator) | see rows below |

Run: the 8 existing files 60/60 green (a first run had 23 failures = another worker's concurrent flutter test held
the sqlite3/pdfium native assets; clean rerun green). New files green. Host regression set 147/147.

## Status rows

| Tool / feature | Status | Evidence (test file or device run) | Limits / reason |
|---|---|---|---|
| 100+ page PDF (item 14): open, scroll, thumbnails, navigator, search, Reading Mode, tool switching, export, cleanup | ✅ Production ready | emulator 2026-10-07: integration_test/large_pdf_test.dart 2/2 (150 pages, 3.8 MB: text, photos, scans) — viewer ready 0.5–1.8 s, RSS 276 → max 412 MB while scrolling, thumbnails lazy (12–15 built of 150), thumbnail tap → p75 0.4 s, Go to page 150 0.35–1.5 s, search finds the p140 needle in 9.7 s (all 150 pages 12.7 s), Reading Mode page turn 148 ms, Edit PDF / OCR / Annotate open in 0.4–0.55 s, page numbers on all 150 pages 7.2 s (5.1 MB), temp files 0 KB at the end; host: large_pdf_viewer_test | Emulator figures (x86_64, software GPU): a phone will differ. Search is sequential page text (no index). Export grows 3.8 → 5.1 MB (incremental update, see requests.md #5) |
| Rebuild storms / sync loops (items 15–19) | ✅ Improved | host tests (perf_budget_test, large_pdf_viewer_test, round3): page-position save 18,430 → 0 rebuilds; settings change 930 → 2; open document 1,758 → 1,158; viewer search 71,898 → 49,436 (rest is pdfrx per page); page change 3,570 → 2,070 (viewer + dock 0); ambient decor static layer 20/s → 0 re-records; Vault Sync no longer scheduled when a document is merely opened; headings scan in 16-page batches: page turn during the scan 849 → 54 ms | — |
| Thumbnails on Home / Files | ✅ Fixed (was broken) | thumbnail_cache_test: a row now shows its rendered thumbnail (before: whenComplete waited for itself and never completed; rows stayed on the placeholder) | — |
| Startup (item 15) | 🟡 Improved, not measured on a device | bootstrap: pdfrx init, settings, credits and Firebase init run side by side (was sequential) | No device cold-start number: the profile build used by flutter drive runs the test as main; cold-start needs a phone build (next round) |
| Scroll / animation frames (items 15–21) | 🟡 Measured on the emulator only | integration_test/perf_test.dart passed (2026-10-07): build p50 1–6 ms on Home / Files / Tools scroll, editor and scanner open; raster p50 65–180 ms and "jank 100 %" are the emulator's software GPU, not the app (same with animations off) | Needs a physical phone for real frame timing; top-bar blur removed (one sigma-20 blur per frame saved) |
| Temp files (item 22) | ✅ Production ready | temp_purge_audit_test + temporary_file_manager_test + document_repository_test 13/13; device: 0 KB temp after the 150-page run | share_plus, printing and thumbnail leaks fixed |
| App size (item 23) | 🟡 Audited, no real gain yet | 5 byte-identical night splash PNGs removed, but the release QA APK went only 91,063,705 → 91,056,525 bytes (−7 KB): the release build already stored identical resources once (res/ is 335 KB compressed, obfuscated names). No unused dependency, no x86 libs, no debug files in the APK; the big parts are native libs (libapp 18.6, translate 15.6, flutter 11.2, ML Kit OCR 10.6, Tesseract 7.5, PDFium 6.1 MB) | Font subsetting (−1 MB: Lato hf −500 KB, Inter −550 KB) needs the owner's OK (Inter would lose Cyrillic/Greek/Vietnamese) |

