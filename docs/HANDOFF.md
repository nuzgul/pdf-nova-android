# PDF NOVA — handoff (living document, newest state first)

Updated: 2026-10-03 (round 6 start). Keep this file current before every long pause or context compaction.

## Where things are
- Project: `F:\claude\paperly` (folder keeps its old name until the very end; moving it breaks running sessions).
  Dart package `pdf_nova`; Android app id `com.pdfnova.app` (QA flavor `com.pdfnova.app.qa`, Pro unlocked only there).
- Toolchain: Flutter `F:\dev\flutter\bin`, Android SDK `F:\dev\android-sdk`. In Git Bash:
  `export PATH="/f/dev/flutter/bin:/f/dev/android-sdk/platform-tools:$PATH"`. `dart format` page width 200.
- Backend: Cloudflare Worker `pdf-nova-api` (`backend/worker`, D1 `pdfnova-vault`):
  `https://pdf-nova-api.paperly-api-worker.workers.dev` (`paperly-api-worker` is the account's workers.dev subdomain).
  Old worker `paperly-api` still deployed ONLY because it holds `GROQ_API_KEY` (secrets can't be read back). Until the
  owner runs `npx wrangler secret put GROQ_API_KEY --name pdf-nova-api`, AI runs on Workers AI. Then delete `paperly-api`.
- Signing: upload key `C:/Users/NazGouL/.paperly/keys/paperly-upload.jks` (alias `upload`, password in
  `android/key.properties`). Release + QA SHA-1 `D7:6B:6C:7C:9A:77:33:98:48:79:F1:56:E9:5E:6F:BB:17:C2:3D:6B`;
  debug SHA-1 `46:1F:46:25:81:EA:21:91:E1:D5:4E:DB:EF:DC:6A:5B:58:C0:75:BC`.
- Safety copy of the sources before the rename: session scratchpad `r5/pre_rename_src.zip`; full mirror (pre round 5)
  `C:\Users\NazGouL\paperly-mirror`.

## QA APK
```
flutter build apk --release --flavor qa --target-platform android-arm64 --split-debug-info=build/symbols \
  --dart-define=PDFNOVA_API_BASE_URL=https://pdf-nova-api.paperly-api-worker.workers.dev --dart-define=PDFNOVA_AI_MAX_CHARS=9000 \
  --dart-define=PDFNOVA_ADMOB_REWARDED_ID=ca-app-pub-3940256099942544/5224354917 \
  --dart-define=PDFNOVA_ADMOB_INTERSTITIAL_ID=ca-app-pub-3940256099942544/1033173712 \
  --dart-define=PDFNOVA_ADMOB_NATIVE_ID=ca-app-pub-3940256099942544/2247696110
```
Copy `build/app/outputs/flutter-apk/app-qa-release.apk` → `dist/PDF-NOVA-1.0.0-qa-arm64.apk`. Delete
`android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java` first if it mentions integration_test, and
never build while `flutter test` runs. Test ad unit ids only — never production ad ids in test builds.

## Rounds
- Round 4 (scanner quality, PDF↔Office fidelity, existing-text fonts): closed. Scanner benchmark 10/10 synthetic
  scenes; light-desk screenshot 1.33 % corner error; Office→PDF NCC docx 0.77–0.91, pptx 0.96–0.97; editor shows the
  detected font + substitute notice. Docs: SCANNER_ARCHITECTURE, CONVERSION_ARCHITECTURE, VISUAL_QA, OCR.
- Round 5 (24 items: crimson theme, surfaces + ambient motion, auto-scroll, real cloud drives, optional accounts,
  Edit Text OCR fallback): closed 2026-10-03. Full suite 574 green, analyze clean. Honest limits:
  - Accounts: Firebase Auth code complete; tested end-to-end only against the Firebase Auth EMULATOR (email create /
    sign-in / sign-out / wrong password / reset). Google tested with an emulator token only; Microsoft not tested.
    Without `PDFNOVA_FIREBASE_*` defines the account screen says "Configuration required".
  - Cloud drives (Google Drive, Dropbox, OneDrive + SharePoint): real REST clients + PKCE OAuth + secure token
    storage, tested with fakes/emulator only; every drive shows "Configuration required" until client ids exist.
  - Editable OCR (Edit Text only): device tests 3/3 on the emulator (en ~50 s/page, ar ~19 s/page).
- Rename Paperly → PDF NOVA: done 2026-10-03 (see "Where things are").
- Round 6 (completion + QA + performance, 27 items): IN PROGRESS — status per tool in `docs/TOOL_STATUS.md`.

## New logo + video intro (2026-10-05) — DONE
- Logos from the owner's light/dark wordmarks (`tool/branding/pdfnova_logo_{light,dark}.webp`) via
  `PYTHONUTF8=1 python tool/branding/make_logo.py`, then `dart run flutter_launcher_icons && dart run flutter_native_splash:create`.
  `PdfNovaBrandMark` = the red-sheets mark (`assets/branding/logo.png`, top bars/cards); `PdfNovaLogo` = full wordmark,
  light/dark by theme (About, onboarding, app lock). Launcher icon = mark on white. Old tile logo, splash.png and the
  animated logo+name intro (PdfNovaIntro/PdfNovaWordmark) are deleted.
- Intro: `PdfNovaVideoIntro` (brand_mark.dart) plays `assets/intro/intro_{light,dark}.mp4` once per cold start over the first
  screen. Assets are the owner's videos cut to 3.5 s, audio track removed, H.264 Main 720x1280 CRF 20 (SSIM 0.999,
  ~275 KB each); volume 0 + mixWithOthers (never takes audio focus). Letterboxed on the videos' edge colour
  (#F0F0F0 / #151C1E) = native splash colour; Android 12+ splash icon is transparent. Ends on video completion
  (backstop 3.5 s + 0.5 s), 280 ms crossfade; if the player is not ready in 3 s or errors, it fades straight into the app.
- Android 12+ splash follows the in-app theme via `UiModeManager.setApplicationNightMode` (MainActivity "splashNightMode",
  set from app.dart whenever the theme setting changes). Below Android 12 the native splash follows the system theme.
- Tested on emulator Paperly_API35 (x86_64): light, dark, system, app-Light over system-dark, cold + hot relaunch.
  Failure fallback covered by test/widget/video_intro_test.dart only (not forced on a device). No physical phone yet.
- 2026-10-05 follow-up: top bars (main tabs, breadcrumb, every PdfNovaFlowHeader tool header) show the full supplied
  wordmark (`PdfNovaLogo`, 24/20 dp high, Flexible so it scales down instead of overflowing; tool headers hide it with 3+
  actions). Launcher: flutter_launcher_icons' default 16 % inset removed (`adaptive_icon_foreground_inset: 0`) and the
  mark sized by its farthest pixel to the 33.5 dp radius → fills the tile like the Google icons, no clipping (checked on
  the Pixel launcher, circle mask; squircle/rounded previews in make_logo). iOS icon regenerated too; old purple
  design_reference/branding/brand_mark.* deleted. The emulator still has the OLD "Paperly" app (com.paperly.mobile) installed — not ours.
- Source originals: owner's Downloads `PDF_Nova_app_opening_animation_20261005002856.mp4` (light) and
  `PDF_NOVA_animation_sequence_20261004234533.mp4` (dark).

## Standing rules (owner's)
- Never hardcode OpenAI/Anthropic/Gemini or any private key in the app; no client secrets / cloud passwords in the APK.
- Never test with production ad ids. Never auto-save contacts without permission. Keep the Free operation-limit system
  exactly as is. Pro expiry never deletes user content. UNLOCK PDF must NOT be active.
- No fake features, connected accounts, AI results or social buttons. "Configuration required" when ids are missing.
- No permanent Pro bypass in production: Pro unlock exists only in the QA flavor.
- Cloud Processing ON ⇔ Offline Mode OFF (never both); signing in or connecting a drive never turns Cloud Processing on.
- Never delete original documents, exports, signatures, templates or other user files; keep offline OCR data.
- Scanner: on-device only, CamScanner is a quality benchmark only (no code/assets/branding copied).
- Never claim something works unless it was tested end-to-end.

## What the owner must provide (nothing below can be done from code)
1. Physical Android phone over USB with USB debugging (the only QA so far is the x86_64 emulator).
2. Firebase project: Android apps `com.pdfnova.app` + `com.pdfnova.app.qa` with both SHA-1s above; enable
   Email/Password, Google, Microsoft (Azure client id + secret go ONLY into the Firebase console, redirect
   `https://<project>.firebaseapp.com/__/auth/handler`). Build defines `PDFNOVA_FIREBASE_API_KEY / _APP_ID /
   _PROJECT_ID / _SENDER_ID`, `PDFNOVA_GOOGLE_SERVER_CLIENT_ID`. Worker var `FIREBASE_PROJECT_ID` + D1
   `account_schema.sql`.
3. Google Drive: Drive API, OAuth consent screen + test users, Android OAuth clients for both package names/SHA-1s
   (`drive.readonly` is a restricted scope → Google verification/CASA for production; alternative
   `PDFNOVA_GOOGLE_DRIVE_SCOPE=file`).
4. Dropbox app key → `PDFNOVA_DROPBOX_APP_KEY`, redirect `com.pdfnova.app.oauth:/callback`.
5. Microsoft Entra app (public client, redirect `com.pdfnova.app.oauth:/callback`) → `PDFNOVA_MS_CLIENT_ID`;
   Files.ReadWrite, Sites.Read.All (+ admin consent for SharePoint in work tenants).
6. `npx wrangler secret put GROQ_API_KEY --name pdf-nova-api`, then delete the old `paperly-api` worker.
7. Optional: Adobe PDF Services / Gotenberg for server conversions; Cloudflare R2 (card on file) for large vault blobs;
   Play Console products `pdf_nova_pro_monthly / _yearly / _lifetime`, `PLAY_SERVICE_ACCOUNT_JSON` +
   `PLAY_PACKAGE_NAME` worker secrets; real AdMob ids for release only.
8. Pending question: may we download OFL Arabic fonts (Noto Sans Arabic / Vazirmatn / IBM Plex Sans Arabic) to improve
   DOCX→PDF Arabic widths (~10 %)?

## ▶ When the owner says "proceed" (in ANY chat, including a new one)
Round 6 is FINISHED as far as it can go without the owner (2026-10-07). Report: `docs/round6/REPORT.md` (17 points);
tool table: `docs/TOOL_STATUS.md`; QA APK: `dist/PDF-NOVA-1.0.0-qa-arm64.apk` (built 2026-10-07 from 139f7c7+).
What is left needs the owner — ask before doing any of it:
1. `npx wrangler deploy` of the updated Worker (refused by the classifier in round 6: the owner must approve or run it).
2. Credentials (full list in REPORT.md point 15): Firebase project (`PDFNOVA_FIREBASE_*`), Google server client id + SHA-1s,
   Microsoft Entra app, Dropbox app key, Play service account for Pro, production AdMob ids (see the "ads" trigger).
3. Physical-phone QA (spec item 26): every number this round comes from the host or the x86_64 emulator.
4. Owner decisions: subset the Lato (hf) / Inter fonts (−1 MB; Inter loses Cyrillic/Greek/Vietnamese); full rewrite instead of
   incremental update on page-design exports (150-page file grows 3.8 → 5.1 MB).
Not done in round 6 (could be done without the owner): emulator runs of the other scanner poster scenes (host benchmark
covers them, 12/12); a device "before" perf run; cold-start timing on a device build.

## Round 6 execution log
- Workflow r6-qa (run wf_8d94a8ef-68c, script in the session scratchpad r6/r6-qa.js): pool of 2 workers —
  tools → accounts → scan_ocr_ai → perf. Progress logs: scratchpad r6/<key>_progress.md; status rows
  r6/tool_status_<key>.md (merged into docs/TOOL_STATUS.md at the end); emulator lock r6/emulator.lock.
  If cut off (usage limit): resume with resumeFromRunId; workers continue from their progress logs.
- After it: merge TOOL_STATUS, apply requests_for_orchestrator, dart format, flutter analyze, full flutter test,
  QA APK (command above), 17-point report.
- 2026-10-03 23:40 PAUSED by the owner. tools + accounts workers DONE; scan_ocr_ai (3/10 steps) and perf (0/10) were cut by the
  usage limit — on "proceed": resume r6-qa with resumeFromRunId wf_8d94a8ef-68c (they continue from r6/<key>_progress.md).
  Also pending: deploy updated worker (wrangler deploy was refused by the classifier — ask the owner), merge TOOL_STATUS,
  full test, report. QA APK built untested at this state: dist/PDF-NOVA-1.0.0-qa-arm64.apk.
