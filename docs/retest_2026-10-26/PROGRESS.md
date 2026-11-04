# Full retest + bug hunt — progress (plan: `PLAN.md`)

## 2026-10-28 — resumed from another Claude account (weekly usage 0 % after the reset)
Worktree `.claude/worktrees/recover-project-handoff-ac9119` (branch `claude/recover-project-handoff-ac9119`, from master
136dce5). Git-ignored inputs copied from the main checkout: `config/`, `android/key.properties`, `test_assets/`,
`test/fixtures/*.p12`, gradle wrapper.

### Step 1 — host baseline
- `flutter analyze`: **clean** (No issues found).
- Worker `npm test` (backend/worker): **70/70 pass**.
- `flutter test` (full host suite, 27 min): **1159 passed / 65 skipped (goals) / 3 failed** — `my_designs_test` and
  `round9_editor_tools_test` are known load flakes (pass alone); `cloud_flow_test` (Dropbox browse → import → save to
  drive → disconnect) is a NEW flaky one: failed once alone right after the suite, then passed 7/7 alone. No regression.

### Step 6 — fix from the phone QA observation (build 4, 2026-10-27)
- Compress "Recommended" / "Maximum" rasterised all 101 pages (~80 s) before saying "not smaller". `compressPdf` now
  stops as soon as the page JPEGs already outweigh the original (the output holds every JPEG, so it can't end smaller).
  Test `optimize_e2e_test` "long text document": fails on the old code (30 / 30 pages rendered), passes with the fix
  (< 15); the file's 11 tests pass; `flutter analyze` clean on the changed files. Not yet tried on a phone.

### Step 2 — Pro / Free passes on the phone
- Pro pass: done 2026-10-27 on the Honor BRP-NX1 with build 4 (HANDOFF "1.0.0 (4) UPLOADED").
- Free pass **2026-10-28 16:39–17:00, S24 FE (`R5CX92TT0VB`, Android 17, French)**, Free QA APK
  `dist/PDF-NOVA-1.0.0-qa-free-arm64.apk` (built 2026-10-27 20:10 from build-4 code, `PDFNOVA_QA_FREE=true
  PDFNOVA_QA_SAMPLE_ADS=true`; md5 of the installed APK matches; installed 2026-10-28 15:57). Owner unlocked the phone.
  | Check | Result |
  |---|---|
  | Cold start (`am start -W`) | PASS 734 ms |
  | Native ad on Home and Tools (sample unit; SDK validator "no implementation issues") | PASS |
  | Interstitial on a tab switch after 15 s of use (session rule) | PASS |
  | Interstitial after the 3rd saved document (Done → next screen) | PASS (AdActivity in front after "Terminé") |
  | Premium: Yearly / Monthly / Lifetime cards, fallback USD prices; QA package isn't on Play → "Google Play ne répond pas", buy disabled, Retry | PASS (expected for `com.pdfnova.app.qa`; real billing needs the Play build) |
  | Free operations: Merge shows "1 opération gratuite • N restantes", 2 → 1 → 0, files saved | PASS |
  | 4th operation → sheet "Vous avez utilisé vos opérations gratuites" (Watch ad • unlock 3 / See Premium / Cancel) | PASS |
  | Rewarded sample ad (2-ad pod) → "3 opérations sur documents débloquées" → Continue → 33-page merge saved | PASS (client grant: sample units have no SSV) |
  | Interstitial before a user-started OCR (Texte OCR, 10 pages) → OCR done, 385 words, .txt saved | PASS (first phone check of this rule) |
  | Ask PDF / Summarize in Free: on-device mode, no gate ("rien n'est envoyé") | PASS |
  | Play in-app review after the 3rd save | NOT VERIFIABLE on the QA package (not installed from Play; no PlayCore log). Needs the Play-installed build |
  | Settings native ad panel | NOT CHECKED — phone left USB at 17:01 |
  | Crashes | none from PDF NOVA (`logcat -b crash` held only a `uiautomator dump` crash from two overlapping QA dumps) |
  Driver note: the phone is in French; `open_tool.py` / `routes.py` look for English labels (Tools / Settings), and
  `qa.py tapt` matches substrings ("Fichiers" hit the Ask PDF card text) — tap by coordinates from `qa.py dump`.

### Steps 3–6
Not started (need the phone).

## Findings while recovering
- **Round 20 never reached master.** Two branches from 2026-10-17/18 (based on 2af577c, 2026-10-15), host-tested only:
  `claude/bold-mirzakhani-86f077` (+9: open docx/xlsx/pptx/txt with PDF NOVA, layout-preserving Translate, magic eraser
  in scan review, feature-gap research) and `claude/sleepy-nash-f06973` (+4, same tip as
  `claude/admob-account-verification-3ecb7e`: open Office/text files, business card → Add to contacts, summary as MP3,
  highlighted AI citations). Both implement "open Office files" differently (`incoming_files.dart` vs `open_any.dart`).
  Dry-run merge into master: conflicts in `MainActivity.kt`, `platform_bridge.dart`, all `.arb` + generated l10n,
  `tool/l10n/*_r20.json` (master reuses that name for the growth-round strings), HANDOFF, owner-requests. Owner decision.
- Main checkout `C:\claude\app-pdf-nova` (master) has one unstaged deletion: `docs/round10/phone/a1_pn_run.log` (left as is).
- CI first run (`.github/workflows/ci.yml`) still unchecked: `gh` is not logged in and Claude in Chrome is not
  connected on this account.

## 2026-10-28 evening — Round 20 merged (owner "do all … then merge and push")
- Both Round 20 branches merged; full host suite on the merged code: 1182 passed / 65 skipped / 1 failed
  (`android_security_test`: Office types had leaked into the PDF "Open with" filter in the merge; fixed, 5/5).
- QA APK with Round 20 built 20:34 (`dist/PDF-NOVA-1.0.0-qa-arm64-r20.apk`, Pro QA flavor); merged manifest checked
  with aapt: Office / text types only on MainActivity's VIEW / SEND filters, `*/*` only in `<queries>`.
- Not done: Yearly intro offer (auto-mode guard refused the Play API call as a production change) and analytics
  (privacy page on pdf-nova.com + Play Data safety first); both wait for the owner's go (HANDOFF).

## 2026-10-29 — build 5 from Play on the Honor (Free account)
Helper: `SER=AB3S6R5527011586 PKG=com.pdfnova.android python docs/qa_device/tools/qa.py …` (Git Bash: no
`MSYS_NO_PATHCONV=1` on the qa.py call, but needed for `adb shell` paths). Test files: `Download/pdfnova_b5/`.
| Check | Result |
|---|---|
| Install from Play internal ("accès anticipé") | PASS versionCode 5, installer com.android.vending; `market://` opens Honor App Market: use `-p com.android.vending` |
| Cold start | 1051 ms |
| Premium plan cards | PASS Yearly "Essai gratuit de 7 jours / puis 19,99 $US / an"; Monthly 2,99; Lifetime 39,99 |
| Close the Play purchase sheet | **BUG, fixed** (8ceb792): button stuck on "Traitement…" (cancel arrives with productID '') |
| Usage counts | PASS `POST /v1/events` 204 on backgrounding (`npx wrangler tail pdf-nova-api --format json`) |
| Review prompt after 3rd save | **BUG, fixed** (8ceb792): never for Free users (interstitial always due at save #3) |
| Open with .docx / .xlsx / .pptx / .txt | PASS (pptx off-slide content clipped as in the source) |
| Translate "Preserve exact layout" EN→FR on-device | PASS with a **BUG, fixed** (58c79d2): white table header merged with the cell below; short text needs the source language picked by hand (by design) |
| Summary → MP3 | PASS 497 KB MPEG audio in Documents/PDF NOVA/Audio |
| Citation highlight | On-device passage chips open the page without highlight (by design: only cloud answers carry a quote); cloud Ask PDF is Pro → not tested |
| Magic eraser, Add to contacts, steps 3–6 | NOT RUN: another session's adb taps hit the phone (opened a real business card photo; discarded, nothing saved) |

### 2026-10-29 late morning — remaining work (owner: "go all remaining work", "for test use honor")
Honor only (`AB3S6R5527011586`). Before driving it: 45 s with no foreign `InputManager: inject` lines (the earlier
foreign taps came from another process; qa.py keeps its focus guard).
| Check (build 5 from Play unless noted) | Result |
|---|---|
| Leftover scanner page from the foreign taps (real business card) | removed from the scan session ("Supprimer cette page"); nothing was ever saved |
| Magic eraser (sample card, "www.example.com" painted) | PASS: line removed, filled with the card's white |
| Business card → OCR export → contact fields | PASS: name, title, company, phone, e-mail read |
| "Ajouter aux contacts" | PASS up to the system: the Honor first asks for the default contacts storage (system setting, cancelled, not chosen); the filled form itself not seen |
| Licences page | PASS PDFium, Google ML Kit, Facebook Android SDK listed |
| Sign-in providers in release | PASS Google, Microsoft, e-mail; no Facebook |
| PDF links (hand-made PDF) | PASS https asks "Ouvrir le lien externe ?"; `file:` and `intent:` do nothing |
| Cold-start "Open with" PDF | PASS 603 ms |
| "p. n" labels (fr, Organize pages) | PASS "p. 1", "p. 2" |
| "Open with" a 520 MB PDF | **BUG, fixed**: refused silently (no message); now "!tooLarge" / "!failed" reach Flutter → errFileTooLarge / errFileNotFound |
| Settings | "Traitement cloud" ON by default = not offline (each cloud feature still asks first); usage stats ON by default (documented); About = Build 5 |
| App lock, vault code copy, support e-mail error block | NOT RUN: need the owner's device credential / an account / would leave a Gmail draft |
| Host suite on this branch | 1183 passed / 65 skipped / 1 timing flake (edge_detect budget 118 ms > 100 under load; passes alone) |

### 2026-10-29 midday — build 6 + device suites (Honor, QA flavor `com.pdfnova.app.qa`, `--no-uninstall`)
Build 1.0.0 (6) uploaded to internal + alpha (versionCode 6). Runner: scratchpad script = `flutter test
integration_test/<suite>.dart -d AB3S6R5527011586 --flavor qa --no-uninstall` after `pm grant` CAMERA +
POST_NOTIFICATIONS. Never `--flavor prod` on a phone with the Play build: a debug-signed install would replace it.
The PC had ~1 GB free RAM (several Gradle daemons): the first build took 33 min, later ones 3–10 min.
| Suite | Result | Cause / action |
|---|---|---|
| ui_screens_test | PASS 1/1 | |
| round2_device_test (Vault upload test skipped: live server) | 0/3 | translation test hit its 15-min timeout downloading 6 ML Kit models on this network (en/fr/ar/es translated fine); the other two then failed on "Reentrant runAsync" (cascade). Rerun with models cached |
| round3_device_test | FAIL 0/1 | test looked for English "Explore Tools" on a French phone → test now forces `localeCode: 'en'` like rounds 8/9 |
| round9_device_test | PASS 5/5 | |
| scanner_device_test | FAIL 0/1 | English "Capture page" on a French phone → `localeCode: 'en'` added; the live camera saw no document (needs a page in front of it) |
| ocr_edit_device_test | 1/3 | stale assertion: since round 18 (59a6807) an edited OCR line is written one object per word; test now checks the words read the new text where the line was |
| round8_device_test (plain, no runner) | 5/18 | needs `docs/round8/qa/run_r8_coverage.sh` (fixtures in files/qa_in, sample ads closed, open-with intents, notification tap); its flutter line is hard-wired to `-d emulator-5554` |
Phone left USB at ~12:05 (both phones gone from `adb devices`) while Play was updating it to build 6: build-6 checks
not done.

### 2026-10-29 afternoon — build 6 installed from Play on the Honor (owner: "Honor plugged in")
| Check | Result |
|---|---|
| Play update | versionCode 6, installer com.android.vending |
| Premium → buy Yearly → Play sheet | sheet shows the trial (license tester cadence "3 minutes d'essai gratuit", "Carte test, toujours approuvée") |
| Close the Play sheet (X) | **FIXED**: "Achat annulé.", buy button usable again |
| "Open with" a 520 MB PDF | **FIXED**: "Ce fichier est trop volumineux pour être traité sur cet appareil." (test file deleted) |
| Translate "Preserve exact layout" EN→FR, table | **FIXED**: "Année fiscale 2025" readable, "Q2" intact; **new bug** (fixed in daccec8, needs build 7): the "North / South / East" column became one "Nord-Sud-Est" on the first row |
| Play review sheet after the 3rd save (Free, Organize pages) | **FIXED**: Play's in-app review sheet over "Terminé !"; dismissed ("Pas maintenant") |
| Crashes (`logcat -b crash`) | none |
Device suites, second pass (QA flavor, after the test fixes):
| Suite | Result | Notes |
|---|---|---|
| round2_device_test (no Vault upload) | **PASS 3/3** | translation in the 6 languages (models cached), Read Aloud → MP3, AES .p12 signature |
| ocr_edit_device_test | English **PASS**; Arabic: see note | stale assertions fixed (one object per word since round 18; 2 images: scan + the edited region's patch since round 17, `ScanPatch.composed`). **Lead to investigate:** the edited Arabic line reads back "فاترة رق 7777" instead of "فاتورة رقم 7777" (و and م missing from the written search layer, Noto Naskh Arabic substitute) → search / copy of an edited Arabic OCR line may miss words. Second run cut off: the Honor left USB at ~13:45 |
| round3_device_test | FAIL (stale test) | its editor part taps "Next page", but the editor has no page arrows any more (`EditorPageBar` is only used by Study) |
| scanner_device_test | FAIL (setup) | gets past capture now; crop check 0.081 > 0.06 because no paper was in front of the camera |
| round8 coverage runner | NOT RUN | Honor copy of `run_r8_coverage.sh` ready (scratchpad: `cd` to this worktree, `-d AB3S6R5527011586`, `/sdcard/r8_ui.xml` removed after); phone left |

### 2026-10-29 late afternoon — "do everything in Not done" (owner: full permission; gh via Chrome)
| Item | Result |
|---|---|
| CI (GitHub Actions, via Chrome) | **PASS** all 18 `ci` runs green, #1 f9a483e … #18 f7db9fc |
| Build 1.0.0 (7) | full host suite 1183 passed / 65 skipped / 2 flakes (edge_detect timing, font_picker weight tap; both pass alone); AAB built (602 s), same upload cert, `dist/PDF-NOVA-1.0.0-7-prod.aab`, symbols `dist/symbols/7/`; **internal + alpha = versionCode 7** |
| License-tester purchase (owner OK) | Pro Yearly bought with "Carte test, toujours approuvée" (trial: license-tester cadence) → "Bienvenue dans PDF NOVA Pro", Premium button gone |
| Cloud Ask PDF (Pro) | answer in 988 ms with "Références directes : p. 2"; tapping it opens page 2 **without** a highlight: the answer carried no quote (prompt said "when useful"; non-verbatim quotes are dropped by `refFor`), so no quoted-source card. **Fix 4a6a562**: ask / ask_across prompts require a word-for-word quote in the chunk's language; `backend/prompts.json` regenerated, Worker tests 70/70. **Worker deploy blocked by this session's permission check (production deploy): owner runs it** |
| Compress "Recommended", 101-page text PDF (Pro) | **PASS** "Ce PDF est déjà bien optimisé…" in 8 s (was ~80 s on build 4) |
| Tool sweep (step 5), Play build 6 Pro, all 63 tools from Tools → Tous on a sample PDF, nothing applied | 55 open cleanly; 8 hand off to Android as expected (2 image pickers, 6 camera-permission prompts); **0 crashes, 0 error screens** |
| Contacts default storage | not set: a system setting (owner) |
Device suites, third pass (Honor, QA flavor; Firebase Auth emulator on this PC for the account suite):
| Suite | Result |
|---|---|
| round8 coverage runner (Honor copy) | camera scan PASS; open with PASS; ads 4 checks failed (stale vs today's ad/AI rules: AI is on-device or Pro, panel ad every 3 min; the same behaviours passed by hand on 2026-10-28); 150 pages fails on the removed floating navigator (stale); edit OCR "12 objects" (stale, one object per word since round 18); Read Aloud OCR "0 % of the words": the test waits for `read-view`, which exists before OCR ends — not confirmed as an app bug |
| large_pdf_test (profile, after `localeCode: 'en'`) | **PASS 2/2**: open 106 ms, scroll jank 0.2 %, jump to p. 150 220 ms, thumbnails jank 0 %, search first hit 1.8 s / all 3.3 s, reading-mode page text 234 ms, Edit PDF 68 ms, Page Numbers on 150 pages 2.5 s, peak RSS 443 MB |
| convert_acceptance_test | **PASS**: .docx 3.3 KB in 441 ms (17 blocks), .pptx 9.8 KB in 1.5 s |
| ocr_edit_device_test (after merging the Arabic search-layer fix 9ce1a8a) | **PASS 3/3** (English, Arabic, FR/ES/DE/IT) |
| account_device_test (after `localeCode: 'en'` + opening the e-mail form) | FAIL: sign-up returns `AuthErrorKind.network` — the app's Firebase SDK did not reach the emulator through `adb reverse tcp:9099` (Dart `http` from the test did). Open |
**Owner bug 2026-10-29 (Honor): Files "Ajouter un document" hidden behind the dock — FIXED (32f7b22).** The dock is
68 dp + the navigation area (~48 dp with 3 buttons); the button was lifted a fixed 76 dp and the tab lists ended a fixed
120–160 dp from the bottom. Both now follow the page's bottom padding. New `test/widget/dock_clearance_test.dart`
(3-button / gesture / none) failed on the old code (button 25 dp under the dock's top) and passes now.

### 2026-10-30 morning — build 8 from Play on the Honor (owner: "Honor plugged in")
| Check | Result |
|---|---|
| Play auto-update | versionCode 8 (installer com.android.vending) |
| Files "Ajouter un document" (Free, 3-button navigation) | **PASS** button bottom 2294 px, dock top 2348 px (~20 dp of air); screenshot sent to the owner |
| End of the Home / Tools / Settings lists | **PASS** last items end at 2174–2190 px, above the dock |
| License-tester Pro again (yesterday's test subscription had lapsed) | bought with the test card; the Yearly card showed no trial (already used: correct eligibility) |
| Cloud Ask PDF with Worker e042134c | answer now has a quoted-source card ("Payment terms Pay within 30 days. Late fee 1.5%", p. 2) |
| Tap the quoted source | opened p. 2 but the viewer search said "Aucun résultat": the quote spans two lines. **Fixed f4f55db** (search the quote's words with any spacing / line break; `test/core/quote_pattern_test.dart`); in the next build |
| Settings ad panel (QA Free sample-ads build b7) | **PASS** after ~3 min on Settings the compact panel ("Annonce test : Flood-It!") sits above the dock; AdMob validator "No implementation issues found"; "Fermer" closes it; a test interstitial on the first tab switch after 15 s (session rule) |
Device suites, 2026-10-30 (Honor, QA flavor):
| Suite | Result |
|---|---|
| account_device_test (local Firebase Auth emulator, `adb reverse tcp:9099` kept alive) | **PASS 1/1** after 2 fixes: the app's emulator hook no longer maps 127.0.0.1 to 10.0.2.2 (`automaticHostMapping: false`, 9e77d5c — the phone's sign-up timed out), and the test waits for the "reset sent" note before submitting. Create → verification e-mail → reset e-mail → sign in again → Google credential → local tool signed out; steps 9–13 need a local Worker (skipped) |
| round8 coverage runner | camera scan, open with, 150 pages, Read Aloud OCR: PASS. Still stale: ads flow (watermark "DRAFT" chip lost after scrolling; ad counter label now "Ad 1 of 2", fixed in the test, not re-run), edit OCR inspector step (finding the line's text field). Behaviours checked by hand: interstitial after the 3rd save + rewarded reset (2026-10-28), AI gate "Pub 1 sur 2" (screenshot today), watermark tool opens (sweep) |
| round3_device_test | editor part and Read Aloud view toggle now pass; stops at the voice "Change" button (renamed); remaining parts not reached |

### 2026-10-30 late morning — build 9
1.0.0 (9) uploaded to internal + alpha (versionCode 9): citation quote found across lines (f4f55db), OCR search-layer
spaces (b3d19b3). Host suite before it: 1189 passed / 65 skipped / 1 flake (font_picker, 1/1 alone); same upload cert.
Device runs on the Honor stalled: round3 failed to start ("Failed to start Dart Development Service"), round8 hung
because the Honor dropped off USB (adb froze; the phone left the device list at ~11:15). Not yet checked on build 9: the
citation highlight. Test updates waiting for a stable USB link: round8 design changes tapped once really touchable
(`hitTestable`), the inspector's text field awaited, Read Aloud lists scrolled where they build lazily (round 3 "Change",
"exportMp3").
Midday 2026-10-30 (owner: "honor is connected, check it now"): Play still served versionCode 8 to the Honor at 11:32,
11:50 and 12:01 (build 9 uploaded 10:47; earlier builds took ~1.5 h to reach the phone). Device re-runs failed for
reasons outside the tests: round3 "Gradle build daemon disappeared unexpectedly" (PC memory), round8 "Unable to start the
app on the device". The Honor left USB again at 12:13. Build 9's citation highlight is still to be seen on the phone.

### 2026-10-30 12:53 — build 9 from Play on the Honor (owner: "Reconnected, check")
| Check | Result |
|---|---|
| Play update | "Mettre à jour" offered at 12:53 (~2 h after upload); versionCode 9 installed 12:54 |
| License-tester Pro | bought again with the test card (the morning's test subscription had lapsed) |
| Cloud Ask PDF → tap the quoted source | **PASS** page 2 opens with "Payment terms / Pay within 30 days." highlighted across both lines, search "1 / 1" (build 8: "Aucun résultat"); screenshot sent to the owner |
| Layout Translate EN→FR of `docx_table_image.pdf` (build 7 fix) | **PASS** "Région / Nord / Sud / Est" each on its row, "Année fiscale 2025" header readable, Q1 / Q2 / Total and the numbers unchanged; the app notes 3 passages kept in the original |

### 2026-10-30 afternoon — Free AI unlock by hand (owner: "do whatever u think is best")
Round 8's ads step had failed: both rewarded ads earned, then no summary and no AI request. Checked by hand on the
Honor with the QA Free sample-ads build (b7), closing each ad with its own X (no runner BACK presses):
| Check | Result |
|---|---|
| Summarize → "Activer PDF NOVA AI" → Autoriser → Régénérer | gate "Débloquer cette action IA · Pub 1 sur 2" |
| Ad 1 → Ad 2 | **PASS** after ad 2 the cloud summary appears ("RÉSUMÉ IA · 2558 ms · PDF NOVA AI", French, page refs) |
| Gate after ad 1 (3 tries) | **intermittent bug** once of three, the gate sheet was gone after ad 1 (the ad still counted: reopening showed "Pub 2 sur 2"). Same symptom as the Round 8 failure after ad 2, where it wastes both ads |

Cause (hard-debugger, from the code and the runner's evidence `docs/round8/qa/evidence/D13_ads_90d65a1.txt`): the
sheet stays dismissible while the ad runs (Back, barrier tap, drag); stray input as the ad closes, or the runner's
repeated BACK, pops it; `_watch` then stops at `!mounted` and an unlock earned meanwhile was thrown away. Fixed:
no Back / barrier tap while an ad runs or is verified (`PopScope`); an earned unlock waits in `RewardedFlow`
(`takeAiUnlock`, 55 min, under the server's 60 min / 1 use) and the next AI action uses it without new ads; the
runner's ad closer sends BACK only while the ad is still in front. Host tests: `test/widget/ai_ad_gate_test.dart`
+2 (Back during the second ad; an unlock earned after the sheet was dragged away serves the next action).
