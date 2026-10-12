# PDF NOVA — handoff (current state; principal changes only)

Updated: 2026-10-12. Rule (CLAUDE.md "Docs"): this file keeps architecture, features, status, blockers, exact external
configuration and test/build status — no micro UI changes. History: `docs/HISTORY.md` (timeline), round folders
`docs/roundN/` (requests, specs, logs, reports), every owner request `docs/history/owner-requests.md`, engineering
gotchas `docs/history/engineering-notes.md`, the full previous handoff `docs/history/handoff_until_2026-10-11.md`.

## ▶ When the owner says "proceed" (any chat)
00. **In progress (2026-10-12, separate chat): Firebase move to hanoonlabs@gmail.com + Microsoft sign-in + OneDrive.**
   Owner can't pass Google's mandatory 2-step verification on mobilenweb.innova, so a NEW Firebase project was made:
   `pdf-nova-24819` (number 736557463417) in hanoonlabs@gmail.com = Chrome **u/3**. Done there: Android apps prod
   `1:736557463417:android:be121887b302b7523361a8`, QA `1:736557463417:android:746b8ed6b26f05b93361a8`, 4 SHA
   fingerprints each, Email/Password + Google providers on (Web client `736557463417-iu8a…` auto-created; Analytics,
   Gemini off). Microsoft Entra app "PDF NOVA" (outlook.fr account, Default Directory, no Azure subscription = no
   billing) client id `37cd7f62-5ff9-476b-8ced-de745f326af1`: any org + personal accounts, redirects Web
   `https://pdf-nova-24819.firebaseapp.com/__/auth/handler` + `com.pdfnova.app[.qa].oauth://callback`, Graph delegated
   User.Read / offline_access / Files.ReadWrite, "Allow public client flows" deliberately OFF (on → AADSTS700025 for
   Firebase's secret flow), client secret "Firebase sign-in" created by the owner (expires 2027-10-12; renew then).
   `PDFNOVA_MS_CLIENT_ID` (OneDrive) + `PDFNOVA_DROPBOX_APP_KEY` are in both `config/firebase_*.json`, which still
   point at the OLD project on purpose (other chats build from them) until the switch is complete.
   **Blocker:** Google sign-in / Drive in the new project fail — the old project's Android OAuth clients already own
   (com.pdfnova.app[.qa] + upload SHA-1 D7:6B… and debug SHA-1 46:1F…). Options given to the owner: A new signing keys
   (app not on Play yet; QA app must be reinstalled), B free the old clients (needs the old account), C skip Google.
   **Remaining:** owner adds Microsoft in Firebase > Authentication (app id + secret); owner OK to accept Google Cloud
   ToS for hanoonlabs (needed for the Android API key, Web client id, Drive API); owner's A/B/C; then replace the 5
   Firebase values + `PDFNOVA_GOOGLE_SERVER_CLIENT_ID` in both configs, add `PDFNOVA_MICROSOFT_SIGNIN=true`, Worker
   `wrangler.jsonc` FIREBASE_PROJECT_ID → `pdf-nova-24819` + `npx wrangler deploy` (wrangler is logged in), update
   ACCOUNTS.md / CLOUD_STORAGE.md / this file. Old-project test accounts don't carry over.
0. **Open round: full device QA on the real phone** (owner request 2026-10-12, full text `docs/qa_device/OWNER_REQUEST.md`;
   working log `docs/qa_device/QA_LOG.md`; final report due `docs/FULL_DEVICE_QA_REPORT.md`). Paused at the owner's
   request ("finish build then stop, I have to charge the phone") right after step 0: phone detected, fixtures
   generated and pushed to `/sdcard/Download/NovaQA/` (helpers `docs/qa_device/tools/qa.py` = taps / uiautomator dump /
   scaled screenshots, `make_fixtures.py`), QA APK of 6deb911 built 09:27 → `dist/PDF-NOVA-1.0.0-qa-arm64.apk`, signed
   with the OLD key (SHA-1 D7:6B…), so it still installs over the phone's QA app with `-r` (not installed yet).
   **Signing key changed since (8b17efd, item 00):** every later build is signed with `pdfnova-upload-2026.jks`, so the
   first fix → rebuild needs `adb uninstall --user 0 com.pdfnova.app.qa` first, which wipes the QA app's local data —
   ask the owner once before that. **On "proceed":** check usage; `adb devices`; wake + swipe up (no PIN);
   `adb install --user 0 -r dist/PDF-NOVA-1.0.0-qa-arm64.apk`; `adb logcat -c`; then section 4 onward (startup →
   Home → Tools → Files → …), fixing each bug before the next test (test → fix → rebuild → reinstall → retest).
   Free-plan sections need a `PDFNOVA_QA_FREE=true` build (HANDOFF "Ads QA"). Real-camera paper tests need the owner
   to hold paper (ask once, batched). Sign-in tests wait for item 00's Firebase switch (old-project accounts don't carry over).
1. Check weekly usage (`get_usage`, "Weekly · all models"); stop and save at the owner's cap (90 % for rounds 12–14).
   APKs (owner, 2026-10-12): don't build one for the owner unless asked; emulator builds for your own checks are fine.
1a. Round 16 is **done** (`docs/round16/PROGRESS.md`): OCR edits on scans keep the scan's look in the editor too
   (no paper box / app font: the canvas draws the same pieces Save writes, letters moving live with a drag), the
   file keeps it on rotated pages (flat patch deleted), overlapping OCR boxes never damage a neighbour's letters,
   the patch is pixel-exact, no ghost where words were. Host-tested on a fixture like the owner's form. Open: the
   owner's own scanned form on the phone with the next QA APK (not built: owner).
1b. Round 15 is **done** (`docs/round15/PROGRESS.md`): faster scanning — camera photo capped at ~12 MP (the S24 FE
   could deliver 50 MP), photos decoded / turned / resized / saved natively by Android (`ScanImages.kt`, channel
   `scanDecode`; the Dart decoder stays as fallback), camera frames the scanner drops no longer copied to Dart.
   Emulator A/B, same 9 MP photo: shutter-to-corner-screen 9.0 s → 4.2 s; Java GC with the camera open 23 → 4 per
   10 s. Clean-up audit: no unused dependency or dead file; APK size = features (ship an AAB). Open: check the
   speed on the phone (QA builds log `[scan] takePicture / prepared / export page` timings to logcat).
2. Round 14 is **done** (`docs/round14/PROGRESS.md`): the scanner hands over to Google's ML Kit scanner for objects —
   automatically (aimed coloured / dark object held ~0.75 s, Google's module ready) or with the "Google" button right
   of the shutter. Emulator: button shown, trigger fired on the owner's red-card photo; Google's own screens never
   opened there (its module can't download on this emulator). Open: try it on the phone (objects AND documents), then
   decide whether the thresholds need tuning (numbers in PROGRESS.md).
2b. Round 13 is **done** (`docs/round13/PROGRESS.md`): OCR edits on scans keep the scan's look (host-tested on the
   exported file); scanner audit found no proven-dead code (nothing removed). No APK was built (owner: "don't build
   the apk"). Open: try an OCR edit on a real scanned form on the phone / emulator with the next QA APK.
3. Round 12 (`docs/round12/PROGRESS.md`): code done + host-tested; open: emulator / phone UI check of the scanner row,
   colour rows and sign-in buttons; real Facebook / Microsoft sign-in once the owner has created the apps (below).
3. Scanner decision: made (round 14, "mix"): ours stays, Google takes over for objects. Still open: Play Console Data
   safety entry for ML Kit (below, owner item 9).
4. With the phone on USB: phone QA of rounds 11–12 (scanner UI, Edit Text preview + export, colours, sign-in).
5. Without the owner: launch-readiness TODO list (roadmap step 2).

## Where things are
- Project `C:\claude\paperly` (SSD). `F:\claude\paperly` and `F:\dev\*` are old backups on a failing disk — never work
  there; deleting them (~59 GB) still needs the owner's OK. Package `pdf_nova`; app id `com.pdfnova.app`, QA flavor
  `com.pdfnova.app.qa` (Pro unlocked only there).
- Toolchain: `export PATH="/c/dev/flutter/bin:/c/dev/android-sdk/platform-tools:$PATH"` (Git Bash); `dart format` width 200.
- Backend: Cloudflare Worker `pdf-nova-api` (`backend/worker`, D1 `pdfnova-vault`) at
  `https://pdf-nova-api.paperly-api-worker.workers.dev`. Deploy `cd backend/worker && npm test && npx wrangler deploy` —
  the owner approves every deploy. AI = Groq (`GROQ_API_KEY` set), Workers AI fallback; hourly AI caps in D1 (30 per
  user, 3000 global; deployed version e3477ce8). In PowerShell use `npx.cmd`; paste secrets with right-click or
  Ctrl+Shift+V (Ctrl+V stores an invisible character).
- Firebase project `pdf-nova-2e8ae` (number 129242290074) in mobilenweb.innova@gmail.com = Chrome profile **u/1**
  (u/0 is another person's account: never use it). Build values in git-ignored `config/firebase_{qa,prod}.json`
  (re-read from Firebase console > Project settings and Google Cloud > Credentials "Web client" if lost).
- Signing (new key 2026-10-12, owner's choice "A"): upload key `C:/Users/NazGouL/.paperly/keys/pdfnova-upload-2026.jks`
  (alias `upload`, password in `android/key.properties`), SHA-1 `56:50:E2:D2:1B:18:00:7D:34:82:B9:02:EC:1F:73:33:4D:B0:55:BF`.
  The old `paperly-upload.jks` (SHA-1 D7:6B…, properties in `.paperly/keys/paperly-upload.key.properties`) and the
  machine debug key (46:1F…) are owned by the old Firebase project's OAuth clients → no Google sign-in with them. An
  app signed with the old key must be UNINSTALLED before installing a new-key build (`install -r` fails: signature).
- Devices: phone Samsung S24 FE SM-S721B, Android 16, adb serial `R5CX92TT0VB`; extra users 95 (Dual App) and 150 (Secure
  Folder) → `adb install --user 0 -r …`, `pm … --user 0`; never change the phone's settings without asking. Emulator
  `Paperly_API35` (x86_64, google_apis, PIN 1234; `adb shell svc power stayon true`).

## Builds and test status
QA APK (deliver with SendUserFile):
```
flutter build apk --release --flavor qa --target-platform android-arm64 --split-debug-info=build/symbols \
  --dart-define=PDFNOVA_API_BASE_URL=https://pdf-nova-api.paperly-api-worker.workers.dev --dart-define=PDFNOVA_AI_MAX_CHARS=9000 \
  --dart-define=PDFNOVA_ADMOB_REWARDED_ID=ca-app-pub-3940256099942544/5224354917 \
  --dart-define=PDFNOVA_ADMOB_INTERSTITIAL_ID=ca-app-pub-3940256099942544/1033173712 \
  --dart-define=PDFNOVA_ADMOB_NATIVE_ID=ca-app-pub-3940256099942544/2247696110 \
  --dart-define-from-file=config/firebase_qa.json
```
Copy `build/app/outputs/flutter-apk/app-qa-release.apk` → `dist/PDF-NOVA-1.0.0-qa-arm64.apk`. First delete
`android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java` if it mentions integration_test; never build
while `flutter test` runs; `--split-per-abi` fails (build each `--target-platform` separately); test ad ids only in test builds.
- Ads QA: drop the three `PDFNOVA_ADMOB_*_ID` defines, add `--dart-define=PDFNOVA_QA_FREE=true` (real units in test mode;
  QA phones are registered test devices in `AdConfig.requestTestDeviceIds`). While real units have no fill:
  `--dart-define=PDFNOVA_QA_SAMPLE_ADS=true` (qa only: Google sample units).
- Production: `flutter build apk|appbundle --release --flavor prod --target-platform android-arm64 --split-debug-info=build/symbols
  --dart-define=PDFNOVA_API_BASE_URL=https://pdf-nova-api.paperly-api-worker.workers.dev --dart-define=PDFNOVA_AI_MAX_CHARS=9000
  --dart-define-from-file=config/firebase_prod.json`.
- Status (2026-10-12, round 16): `flutter analyze` clean on the changed areas; OCR-edit, editor-preview and inspector
  suites pass (`docs/round16/PROGRESS.md`). Full host suite last run 2026-10-11 (round 13): 1068 passed / 46 skipped / 18 failed — all 18
  are the strict scanner real-photo / synthetic-object goals in `scanner_planar_test` (progress_scan.md, not regressions).
  `edge_detect_robust` "fps budget" is flaky at its 100 ms limit on this PC. Last QA APK: 2026-10-12 rounds 14–15 (Google button +
  automatic switch, faster scanning), `dist/PDF-NOVA-1.0.0-qa-arm64.apk`, 89.2 MB; emulator-checked (x86_64 builds), not
  yet tried on the phone.
- Device tests: select what to rerun with `python tool/affected_tests.py --ledger` / `--flows` (`docs/round8/qa/LEDGER.md`);
  runners `docs/round9/qa/run_r9_device.sh` (`OUT=<dir> [DARK=true] [NAME=<flow>]`, `DEVICE=R5CX92TT0VB` for the phone).

## Standing rules (owner's)
- Never hardcode OpenAI/Anthropic/Gemini or any private key; no client secrets or cloud passwords in the APK.
- Never test with production ad ids. Never auto-save contacts without permission. Keep the Free operation-limit system
  exactly as is. Pro expiry never deletes user content. UNLOCK PDF must NOT be active. No permanent Pro bypass in
  production (Pro unlock only in the QA flavor).
- No fake features, connected accounts, AI results or social buttons: "Configuration required" when ids are missing.
- Cloud Processing ON ⇔ Offline Mode OFF; signing in or connecting a drive never turns Cloud Processing on.
- Never delete original documents, exports, signatures, templates or other user files; keep offline OCR data.
- Scanner on-device only; CamScanner is a quality benchmark only (no code, assets or branding copied).
- Intro: muted, at most 2.75 s. Never claim something works unless it was tested end to end.

## Current state (principal)
- Product: PDF suite — reader, 17 page tools on one shared canvas with side page navigation (Save/Apply only after a
  real change; new tools reuse `DocumentCanvas`, `ToolScaffold(dirty:)`, `PreviewFirstLayout`, `ObjectControls`), Edit
  PDF / Edit Text, scanner (6 modes), on-device OCR, Office↔PDF conversion, AI tools via the Worker, Vault Sync (E2EE,
  account-bound), cloud drives, optional accounts, Free/Pro with operation limits, ads. Per-tool status: `docs/TOOL_STATUS.md`.
- Scan speed (round 15): photo ≤ 4096 × 3072 (vendored CameraX patch 2); native decode for capture, review previews,
  the quality check and export (`decodeScanNative` / `prepareDecoded` / `processScanFile` / `assessScanFile`);
  frame gate `AndroidCameraCameraX.wantsFrame` (patch 3). QA-only A/B switch: an empty file `qa_dart_decode` in
  /sdcard/Android/data/com.pdfnova.app.qa/files forces the old Dart decoder. Remaining cost after the shutter:
  detection + refinement (~2.5 s on the emulator); export stages unchanged.
- Scanner (`docs/SCANNER_ARCHITECTURE.md`): multi-cue planar detector (lines, colour, segmentations, scored candidates)
  + full-resolution refinement; AUTO colour profile (paper / colour document / object) with Object override; live dashed
  outline until ready; QA diagnostics. Documents are good (light-desk page, owner notebook 3.3 %). Objects held over a
  busy desk remain weak: 10 owner photos (`test_assets/scanner_real/`, git-ignored; labels copied in progress_scan.md)
  → 3/10 right on capture, 4/10 live; the hand-tuned scorer cannot tell a rectangle printed on an object from the object,
  or a plain desk patch from paper (9 attempts measured and reverted). Also open: a false paper-clip removal offer
  ("Trombone") on a real desk scan (round 10, `scan_objects`). Tool: `PDFNOVA_REAL_DIAG=1 flutter test
  test/core/scanner_real_diag_test.dart`. **Google hand-over (round 14, all builds):** Google's ML Kit scanner
  (`google_mlkit_document_scanner`, base mode) → our review + AUTO processing. (a) "Google" button right of the shutter
  (document, batch, receipt, business card, whiteboard; not ID / double-sided / book / retake); (b) automatic in the
  single-page modes when the live leading outline is an aimed object (`lib/core/scanner/scene_check.dart`: AUTO's
  object rule + centre within 20 %) held still for 5 frames, only if Play services reports the module ready
  (MainActivity `googleScannerReady`, which also requests a background download), once per scanner visit. Measured
  (`test/core/scanner_switch_test.dart`): 0 / 16 documents, 0 / 10 bare desks, 8 / 9 synthetic objects, 5 / 10 owner
  object photos (white boxes / white tables stay ours → the button).
- Edit Text: style-preserving edits (export keeps family / size / weight / colour / baseline; font resolver EXACT →
  MATCHED twin → FALLBACK) and, since round 12, a preview that IS the export: PDFium renders the edited line with the
  same code as Save (`renderTextEditPreview`). Font library 40 families / 309 faces (41 fonts from raw.githubusercontent.com).
  OCR lines on scans (round 13, `scan_patch.dart`): the edit is written INTO the scan on its own pixel grid — a move
  pastes the scanned letters themselves, an edit draws the new words in the inferred style + sampled ink + scan
  softness; only the letters are inpainted (borders / rules kept, paper grain restored); invisible search layer
  follows. Round 16: rotated pages too (no flat patch any more); the editor draws the same pieces
  (`PdfiumPage.patchRecognized` → paper with the letters taken out + letters layer, `TextEditPreview.letters`) —
  never a paper box or an app font — and moves the scanned letters live while dragging; neighbouring OCR boxes
  that overlap (`RecognizedLine.neighbours`) are protected by ink connectivity, in the patch and in the style read.
- Appearance: background and tint as compact scrolling swatch rows + "More colours" picker (custom colours persisted);
  default background "Rose poudré" (blush); generated tints keep white text ≥ 4.5:1.
- Accounts / cloud: Firebase Auth — email, Google, Microsoft (Firebase hosted flow, flag `PDFNOVA_MICROSOFT_SIGNIN`),
  Facebook (Facebook Android SDK → Firebase credential, vendored `third_party/flutter_facebook_auth`, defines
  `PDFNOVA_FACEBOOK_APP_ID` / `_CLIENT_TOKEN` decoded by Gradle into the manifest). Each provider says "Configuration
  required" until configured; linking never merges on an e-mail alone. Tested with fakes / the Auth emulator only; no
  real provider sign-in yet. Drives (Google Drive, Dropbox, OneDrive): real REST + PKCE + secure storage, "Configuration
  required" until the owner's client ids exist. Dropbox configured 2026-10-12: Dropbox app "PDF NOVA" (Scoped, Full
  Dropbox, Development status = owner only; 4 scopes + both redirects), key `PDFNOVA_DROPBOX_APP_KEY` in the gitignored
  `config/firebase_qa.json` + `firebase_prod.json`; first real connect not yet confirmed by the owner.
- Ads: AdMob app + 4 real units (`AdConfig`, gradle `realAdmobAppId`), SSV live on the Worker (`docs/ads/`). Real units
  serve nothing until AdMob approves the account and the app is linked to its Play listing; the end-to-end rewarded
  flow (D1 `ad_reward_transactions` row `verified`, claim granted) is still unproven. Set `REQUIRE_AI_UNLOCK="true"`
  only after `PLAY_SERVICE_ACCOUNT_JSON` / `PLAY_PACKAGE_NAME` exist.
- Branding: logos via `tool/branding/make_logo.py` → `dart run flutter_launcher_icons && dart run flutter_native_splash:create`.
  Intro = the owner's light/dark videos (2026-10-11), 1.00–3.75 s, muted, letterboxed on #DEE0E6 / #01040D (= native splash
  colours); Android 12+ splash follows the in-app theme.
- Conversion: Office→PDF fidelity docx 0.77–0.91 / pptx 0.96–0.97 NCC; Arabic via Noto Sans Arabic ExtraCondensed (OFL).
  Known limit: an xlsx formula saved without a cached value prints empty.
- Security: `docs/SECURITY.md` (rounds 9–11 reviewed; Office zip-bomb guard; AI caps).

## What the owner must provide (cannot be done from code)
1. Microsoft: (a) sign-in — Entra app "Accounts in any organizational directory and personal Microsoft accounts", Web
   redirect `https://pdf-nova-2e8ae.firebaseapp.com/__/auth/handler`, a client secret, then Firebase > Authentication >
   Microsoft enabled with that client id + secret; build with `--dart-define=PDFNOVA_MICROSOFT_SIGNIN=true`. (b) OneDrive —
   public client, redirects `com.pdfnova.app.oauth://callback` and `com.pdfnova.app.qa.oauth://callback` →
   `PDFNOVA_MS_CLIENT_ID`, Graph delegated `offline_access User.Read Files.ReadWrite` (no `Sites.Read.All` on mobile).
   Blocker (2026-10-12): the owner's Microsoft account has no Entra directory ("No directories found"; apps outside a
   directory are deprecated) → needs a free Azure account first (card verification, no charge); the owner chose
   Dropbox instead for now. Once a directory exists, the registration can be done in the browser.
1b. Facebook: Meta app (Consumer, Facebook Login), Android platform with packages `com.pdfnova.app` +
   `com.pdfnova.app.qa`, class `com.pdfnova.app.MainActivity`, key hash `VlDi0hsYAH00grkC7B9zM02wVb8=` (upload / QA
   key since 2026-10-12) + Play App Signing's hash; permissions public_profile + email; Firebase >
   Authentication > Facebook with App ID + App secret; build with `PDFNOVA_FACEBOOK_APP_ID` + `PDFNOVA_FACEBOOK_CLIENT_TOKEN`.
2. ~~Dropbox app key~~ done 2026-10-12 (see Accounts / cloud). Before public release: Dropbox **Apply for production**
   (Development status lets only the owner connect).
3. Google Drive: Drive API, OAuth consent screen + test users, Android OAuth clients for both package names / SHA-1s
   (`drive.readonly` is restricted → Google verification/CASA for production; alternative `PDFNOVA_GOOGLE_DRIVE_SCOPE=file`).
4. AdMob: account approval, link to the Play listing, GDPR message (Privacy & messaging); site pdf-nova.com with
   /privacy, /terms (linked by the app) and /app-ads.txt (line in `docs/ads/ADMOB.md`).
   Checked 2026-10-12 (console, mobilenweb.innova@gmail.com): account still "en cours de validation" (not approved);
   payment profile complete; app PDF NOVA = "Examen requis · diffusion d'annonces limitée" until it is linked to its
   Play listing (needs the app on Google Play); 4 ad units active; app-ads.txt not set up.
5. Play Console products `pdf_nova_pro_monthly / _yearly / _lifetime`; Worker secrets `PLAY_SERVICE_ACCOUNT_JSON` + `PLAY_PACKAGE_NAME`.
6. Rotate `GROQ_API_KEY` once (it was pasted in a chat); confirm 2-step verification on the Google account (Firebase).
7. Cloudflare card (R2) + budget alerts (Cloudflare, Groq, Firebase) + a rate-limiting rule; enable App Check in Firebase.
8. 2–3 cheap low-memory Android phones (or Firebase Test Lab). Optional: Adobe PDF Services / Gotenberg; Kaspersky
   exclusions for the build folders.
9. Play Console Data safety: declare Google's ML Kit document scanner (runs in Google Play services; may send usage
   / diagnostics data to Google). Open question: delete the F: backups?

## ★ LAUNCH ROADMAP (owner's goal: 30 million+ users; agreed 2026-10-10) — include whenever the owner asks "what's left"
1. Scanner: Google vs ours decided (round 14: ours + Google hand-over for objects); phone QA of both.
2. Launch readiness (code): DONE — AI caps in the Worker, Office zip-bomb guard. TODO: Firebase Crashlytics; App Check /
   Play Integrity (app + Worker); Worker rate limits for account / vault routes; move the 41 library fonts to Cloudflare
   R2; Vault Sync blobs D1 → R2; ship an AAB; a MEASURED performance pass on a cheap low-memory phone (cold start, memory
   peaks when scanning / opening big PDFs; capture ≈ 2.2 s and export ≈ 3.3 s on the PC; 88 MB APK) — fix only what
   the measurements show.
3. Owner steps: list above (R2, budgets, App Check, rate limiting, AdMob approval + Play link, test phones).
4. Gradual launch: closed test → open test → one country → staged rollout 1 % → 10 % → 100 %; continue only with
   crash-free sessions ≥ 99.5 % and AI cost per user within budget.
5. Only when growth needs it: split the accounts / rewards database, monitoring dashboards.
Why: editing, scanning, OCR and fonts run on the phone (scale freely); the known server upgrades (vault documents in D1,
one D1 for everything, AI cost, no App Check / rate limits, GitHub-hosted fonts, no crash reporting, APK size, little
device coverage) need no rewrite.
