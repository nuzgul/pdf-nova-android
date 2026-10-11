# PDF NOVA — handoff (living document, newest state first)

Updated: 2026-10-11 (scanner tuning sessions 1+2: real photos still 3/10, live 4/10, light-desk page fixed, notebook 3.3 %; 10 real scanner photos labelled + measured, see ROUND 11 OPEN; 2026-10-10 round 11 resumed: scanner merge + follow-ups, see ROUND 11 block; earlier: round 9 done: global page canvas / side navigation / dirty-state rule, page-number editing, auth + cloud app side,
quick actions default on, settings order, intro 2.75 s, background — see the ROUND 9 block below).

## Where things are
- Project: `C:\claude\paperly` (SSD, since 2026-10-08). The old `F:\claude\paperly` + `F:\dev\*` copies are backups only —
  NEVER work there: the F:/G: hard disk has bad sectors (CRC errors). Owner has not yet OK'd deleting them (~59 GB).
  Folder keeps its old name until the very end.
  Dart package `pdf_nova`; Android app id `com.pdfnova.app` (QA flavor `com.pdfnova.app.qa`, Pro unlocked only there).
- Toolchain: Flutter `C:\dev\flutter\bin`, Android SDK `C:\dev\android-sdk`. In Git Bash:
  `export PATH="/c/dev/flutter/bin:/c/dev/android-sdk/platform-tools:$PATH"`. `dart format` page width 200.
- Backend: Cloudflare Worker `pdf-nova-api` (`backend/worker`, D1 `pdfnova-vault`):
  `https://pdf-nova-api.paperly-api-worker.workers.dev` (`paperly-api-worker` is the account's workers.dev subdomain).
  `GROQ_API_KEY` set on `pdf-nova-api` 2026-10-10 (AI = Groq, Workers AI as fallback). The old worker `paperly-api` was
  deleted 2026-10-10 (owner's request). In PowerShell use `npx.cmd` (script execution is disabled there) and
  paste secrets with right-click / Ctrl+Shift+V (Ctrl+V stores one invisible character).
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
  --dart-define=PDFNOVA_ADMOB_NATIVE_ID=ca-app-pub-3940256099942544/2247696110 \
  --dart-define-from-file=config/firebase_qa.json
```
Copy `build/app/outputs/flutter-apk/app-qa-release.apk` → `dist/PDF-NOVA-1.0.0-qa-arm64.apk`. Delete
`android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java` first if it mentions integration_test, and
never build while `flutter test` runs. Test ad unit ids only — never production ad ids in test builds.

Ads with server-side verification (2026-10-08, docs/ADS.md "Ad ids, environments, consent"): every ad id now lives
in `AdConfig` (app_config.dart, `ADMOB_REAL_IDS`; app id in build.gradle.kts `realAdmobAppId`). The command above
still passes Google's sample ids (they override the real ones) and the qa flavor is Pro, so it shows no ads. To QA
ads + rewards: drop the three `PDFNOVA_ADMOB_*_ID` defines and add `--dart-define=PDFNOVA_QA_FREE=true` →
`dist/PDF-NOVA-1.0.0-qa-free-ads-arm64.apk` (2026-10-09). Since 2026-10-09 every QA phone registers its own AdMob test id
in code (AdConfig.requestTestDeviceIds), so it gets the REAL units in test mode ("Test Ad" label, server-verified rewards,
no invalid traffic) — no PDFNOVA_ADMOB_TEST_DEVICES needed. Rewards need the Worker's
`/v1/rewards/*` + `/v1/admob/ssv` (docs/ads/SSV_PROTOCOL.md) deployed.
**Real units serve NOTHING yet (no fill, code 3)** — AdMob home 2026-10-09: "Votre compte n'est pas encore approuvé" (account
review, ~24 h or longer) and "Associer à un magasin d'applications" (the app must be linked to its Play listing and reviewed).
Until then, to try the whole ad flow: add `--dart-define=PDFNOVA_QA_SAMPLE_ADS=true` (qa only: Google's sample units + reward
granted on the SDK callback) → `dist/PDF-NOVA-1.0.0-qa-free-testads-arm64.apk`. Production never uses sample units.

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
- Round 6 (completion + QA + performance, 27 items): FINISHED 2026-10-07 except owner-blocked items — `docs/round6/REPORT.md`,
  `docs/round6/STATUS_REPORT.md` (done / failed / skipped), status per tool in `docs/TOOL_STATUS.md`.

## New logo + video intro (2026-10-05) — DONE
- Logos from the owner's light/dark wordmarks (`tool/branding/pdfnova_logo_{light,dark}.webp`) via
  `PYTHONUTF8=1 python tool/branding/make_logo.py`, then `dart run flutter_launcher_icons && dart run flutter_native_splash:create`.
  `PdfNovaBrandMark` = the red-sheets mark (`assets/branding/logo.png`, top bars/cards); `PdfNovaLogo` = full wordmark,
  light/dark by theme (About, onboarding, app lock). Launcher icon = mark on white. Old tile logo, splash.png and the
  animated logo+name intro (PdfNovaIntro/PdfNovaWordmark) are deleted.
- Intro: `PdfNovaVideoIntro` (brand_mark.dart) plays `assets/intro/intro_{light,dark}.mp4` once per cold start over the first
  screen. Assets (2026-10-11, the owner's NEW 4 s videos: light = "intro_1080p", dark = "intro_reveal") are cut to
  00:01.00–00:03.75 (2.75 s, round 9 limit; ends on the finished logo, the dark reveal completes at ~3.25 s), audio
  track removed, H.264 Main 720x1280 CRF 22 (SSIM 0.995, ~0.55 MB each); volume 0 + mixWithOthers (never takes audio
  focus). Letterboxed on the videos' edge colour (#DEE0E6 / #01040D, midpoint of first/last frame edges) = native
  splash colour; Android 12+ splash icon is transparent. Ends on video completion (backstop 2.75 s), 280 ms
  crossfade; if the player is not ready in 2.75 s or errors, it fades straight into the app.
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
2. ~~Firebase project~~ DONE 2026-10-07: project **`pdf-nova-2e8ae`** (number 129242290074) in mobilenweb.innova@gmail.com,
   Android apps `com.pdfnova.app` + `com.pdfnova.app.qa` with SHA-1 + SHA-256 of the upload AND debug keys, Email/Password
   + Google sign-in enabled (Google Analytics was enabled by the owner at creation). Build values (public identifiers) in
   git-ignored `config/firebase_qa.json` / `config/firebase_prod.json` (re-read them from Firebase console > Project settings
   and Google Cloud > Credentials "Web client" if lost). Worker var `FIREBASE_PROJECT_ID` is in `backend/worker/wrangler.jsonc`
   deployed 2026-10-07. D1 account schema already applied remotely.
   Still open: Microsoft provider (needs an Entra app); the owner's Google account needs 2-step verification by
   2026-10-08 or Firebase/Cloud console access stops.
3. Google Drive: Drive API, OAuth consent screen + test users, Android OAuth clients for both package names/SHA-1s
   (`drive.readonly` is a restricted scope → Google verification/CASA for production; alternative
   `PDFNOVA_GOOGLE_DRIVE_SCOPE=file`).
4. Dropbox app key → `PDFNOVA_DROPBOX_APP_KEY`, redirects `com.pdfnova.app.oauth://callback` + `com.pdfnova.app.qa.oauth://callback`
   (round 9; exact console steps in `docs/round9/OWNER_CLOUD_AUTH.md`).
5. Microsoft Entra app for OneDrive (public client, same two redirects) → `PDFNOVA_MS_CLIENT_ID`; Graph delegated
   `offline_access User.Read Files.ReadWrite` (SharePoint removed from mobile: no Sites.Read.All).
6. ~~`npx wrangler secret put GROQ_API_KEY --name pdf-nova-api`~~ DONE 2026-10-10 (Groq answers, `x-pdfnova-ai: groq`);
   old `paperly-api` worker deleted 2026-10-10; still to do: rotate the key (it was pasted in a chat).
7. Optional: Adobe PDF Services / Gotenberg for server conversions; Cloudflare R2 (card on file) for large vault blobs;
   Play Console products `pdf_nova_pro_monthly / _yearly / _lifetime`, `PLAY_SERVICE_ACCOUNT_JSON` +
   `PLAY_PACKAGE_NAME` worker secrets; real AdMob ids for release only.
8. Pending question: may we download OFL Arabic fonts (Noto Sans Arabic / Vazirmatn / IBM Plex Sans Arabic) to improve
   DOCX→PDF Arabic widths (~10 %)?

## ★ LAUNCH ROADMAP (owner's goal: 30 million+ users; agreed 2026-10-10) — include this whenever the owner asks "what's left"
1. Finish the scanner: owner's 10 real photos labelled in test_assets/scanner_real/ (2026-10-11; 3/10 right) + phone on USB → tune
   detection (elongated boxes, quads taking in plain desk, low-contrast foil), phone QA (round 11 open items).
2. Launch-readiness round (code, ~1 session) — DONE 2026-10-10: hourly AI caps in the Worker (ef3363c, DEPLOYED
   2026-10-10 as version e3477ce8, 53/53 Worker tests), Office zip-bomb guard (0cfd0d5).
   TODO: Firebase Crashlytics; App Check / Play Integrity (app + Worker check);
   Worker rate limits for the account / vault routes; move the 41 fonts served from raw.githubusercontent.com
   (assets/fonts/library_manifest.json) to Cloudflare R2; Vault Sync blobs D1 → R2; upload an AAB to Play instead of the APK; a MEASURED performance pass on a cheap low-memory
   phone (cold start never timed on a device, memory peaks when scanning / opening big PDFs, capture ≈ 2.2 s and
   export ≈ 3.3 s on the PC, 88 MB APK) — fix only what the measurements show.
3. Owner's own steps: card on Cloudflare (R2) + budget alerts (Cloudflare, Groq, Firebase); enable App Check
   (Firebase console) and a Cloudflare rate-limiting rule; ~~GROQ secret~~ (done 2026-10-10; rotate it once, it was pasted in a chat);
   AdMob approval + link to the Play listing; 2–3 cheap low-memory Android phones (or Firebase Test Lab).
4. Gradual launch: closed test → open test → one country → staged rollout 1 % → 10 % → 100 %; go on only with
   crash-free sessions ≥ 99.5 % and AI cost per user within budget.
5. Only when growth needs it: split the accounts / rewards database, monitoring dashboards.
Why (scaling review 2026-10-10): editing / scanning / OCR / fonts run on the phone (scale freely); the server parts
(D1 holding vault documents, one D1 for everything, AI cost, no App Check / rate limits, GitHub-hosted fonts, no crash
reporting, 88 MB APK, tested on 1 emulator + 1 phone) are the known upgrades — no rewrite needed.

## ▶ ROUND 11 (resumed 2026-10-10, weekly 65 %, owner cap 75 %) — "proceed" continues here
Request `docs/round11/OWNER_REQUEST.md`, plan `docs/round11/SPEC.md`, logs `docs/round11/progress_{text,fonts,scan}.md`.
DONE on master: P2 Premium pill restrained; P1 font library (40 families / 309 faces); P0 Edit Text style (text log §7,
host tests green; device test written, last run status in progress_text.md); wip/round11-paused merged (96317b6, scratch
tests dropped) + scanner follow-ups (50ec7cb): AUTO default + Object override, colour-preserving profiles (clipping 0 %
on coloured objects, ΔE00 ≈ 2), live U/V planes, dashed not-ready live outline, QA scan diagnostics dialog.
OPEN (see progress_scan.md "2026-10-10" + "Next"):
- test/core/scanner_benchmark_test.dart `real: light_desk_preview` FAILS (2.3 % desk sliver top right; was 0.48 %).
- scanner_planar_test: 9/13 scenes over the strict limits (smallRedCarton never found; owner notebook JPEG 20.7 %).
- Real-photo benchmark (item 26) DONE 2026-10-11: 10 owner photos labelled in test_assets/scanner_real/ (git-ignored;
  labels copied in progress_scan.md). Still detection right on 3/10 (+2 within 2.6 %), live 1/10. Failure classes
  (desk quads win, printed inner outline wins, still≠live, foil → colorDocument) + next steps: progress_scan.md
  "2026-10-10 night".
- Tuning session 1 DONE 2026-10-11 (ebe4a28 + next commit): inkOut fixes (ink band 0.85–1.25 × paper; no penalty when the
  outside is a brighter surface). Real photos right: still 2 → 3/10, live 1 → 4/10; no regression (11 scanner suites).
  NEXT tuning session: the 6 ranked OPEN items in progress_scan.md "hard-debugger result" (card front still,
  blister `through`, nokia back dedup, aciclovir aspect, white-table generation, foil AUTO). Tool:
  PDFNOVA_REAL_DIAG=1 flutter test test/core/scanner_real_diag_test.dart.
- Tuning session 2 DONE 2026-10-11 (befe572, ddc850d): light_desk_preview benchmark PASSES again (refinement curve
  pass undo); owner notebook capture 20.7 → 3.3 %. Failing scanner tests 20 → 18. The rest (object cases, notebook
  live) needs nested-outline reasoning or better generation — 5 more attempts measured and reverted (progress_scan.md
  "tuning session 2"). fps-budget test (edge_detect_robust) is flaky at its 100 ms edge on this host (session-start
  code also 109–117 ms on 2026-10-11).
- GOOGLE vs OURS side-by-side (owner chose to test ML Kit, 2026-10-11; 6530f6a): QA/debug builds show a
  document-scanner icon in the scanner's top bar ("QA: scan with Google") → Google's ML Kit Document Scanner (base mode:
  its capture + edge detection + corner screens, no Google filters, ≤ 20 pages) → pages join our session WITHOUT our
  detection → our review / AUTO-Object processing. Owner scans the same items with both (the 10 real-photo objects
  + real paper pages) and decides: switch / mix (Google capture, ours as fallback for phones without Play services) /
  keep ours. Not tested on a device yet (no phone on USB 2026-10-11; needs Google Play services). If not adopted:
  remove google_mlkit_document_scanner + the button (prod builds carry the ~300 KB module unused meanwhile).
  If adopted for production: Data safety review (ML Kit may send usage metrics to Google), fallback when the module is
  missing ("Failed to start document scanner").
- No device connected 2026-10-10: phone QA + emulator export checks of the new scanner UI not done; QA APK pending.
On "proceed": check usage (stop at 75 % weekly); with the phone on USB: build the QA APK (command above), phone QA of
scanner (dashed candidate, AUTO/Object, diagnostics) and Edit Text; then the 13-point report (OWNER_REQUEST "FINAL REPORT").

## ▶ ROUND 10 (2026-10-09, "do it all" leftovers) — "proceed" continues here
Plan + per-track logs: `docs/round10/PLAN.md`, `docs/round10/progress_{phone,emulator,arabic,pdf2word,perf}.md`. Owner: never
delete F:; "do whatever you recommend" (decisions below). Done + tested:
- Page Numbers on the phone: TEST bug (tap under the "More options below" pill) — fixed in round9_device_test; passes on the phone.
- Real phone (release QA): cold start 0.3–0.6 s; Home / viewer / Sign 120 fps; Redact / Convert / dark smoke pass.
- Upgrade pill: twinkle only with each burst (Home no longer redraws at 120 fps idle). Native ad card light in both themes.
- Edit PDF shape drawing: no per-move rebuild / page repaint (610641c, host-proven; phone after-numbers in progress_perf.md).
- PDF→Word: a short line above a longer one ends its paragraph (8b3f888; round 8 fixtures unchanged).
- Arabic Office→PDF: Noto Sans Arabic ExtraCondensed (OFL) — lines within 1–2 % of Word (were 8–10 % wider) (6dd1970).
- Lato licence: italics ship unmodified in assets/fonts/hf (713af5b, +1.2 MB). HF top-right zone tappable (8234947).
- Emulator: camera-scan flow light + dark pass; 8/8 scanner posters pass (same numbers as round 8); light-desk poster passes
  only as a clean crop at ZOOM 1 (the source is a screenshot with a baked overlay — a real photo is needed).
- Decisions taken (owner: "do whatever you recommend"): Lato unmodified; Arabic OFL font yes; no export rewrite (keep smaller
  files); support e-mail unchanged (no mailbox exists — owner); Facebook parked.
OPEN: real-world scan on the phone (paper on a desk next to a keyboard) → wrong crop (desk + keyboard + hand) and a false
"Trombone" (clip) offer. Needs the owner's photo of that scene (Camera app → newest file in /sdcard/DCIM/Camera, copy only that
one) to reproduce on the host and fix edge_detect / scan_objects. Phone state: debug app also in Dual App user 95.

## ▶ PHONE QA 2026-10-09 (S24 FE)
First physical phone: Samsung Galaxy S24 FE SM-S721B, Android 16 (API 36), adb serial R5CX92TT0VB; extra users 95 (Dual App)
and 150 (Secure Folder) → use `pm ... --user 0`, `adb install --user 0 -r`. NEVER change the phone's settings without asking.
Done on the phone (evidence `docs/round9/qa/phone/`): `dist/PDF-NOVA-1.0.0-qa-free-ads-arm64.apk` installed for user 0 and runs
(Free, French, dark); AdMob: "This request is sent from a test device" ✅ but every real unit answers "no fill" (code 3) —
AdMob side (app "review required", not linked to a Play listing); quick-actions notification posted by default ✅, real Samsung
shade shows the colour mark + Scanner / Modifier / Signer / Demander + ✕, status-bar icon crisp ✅; notification "Signer" →
Sign's document picker ✅.
2026-10-09 12:30–13:00 (owner's 30-min cap), phone charged + awake: `round9_device_test.dart` RAN on the phone —
layout of all 17 page tools **0 failures** (canvas: Edit 694 dp, preview-first tools 531 dp = 60 % of the screen, Annotate 507);
flows (the test now forces English, the phone is French): Header & Footer ✅, Redact ✅, Watermark + Annotate + Whiteout ✅ (all
reopened). **Page Numbers flow FAILS on the phone (twice)**: tapping the Bottom-left position tile does not show Apply ("placing
the numbers shows Apply"), while it passes on the emulator and on the host. Not investigated further (stuck rule + deadline);
suspect the tile under the floating "More options below" pill on the shorter screen, or the tap landing during a scroll —
next: screenshot right before the tap (`docs/round9/qa/phone/flows_pn.log`), check it by hand on the phone, hand to hard-debugger.
The earlier VM-service "WebSocketChannelException" did not come back once the phone stayed awake (cause not proven; if it
returns: add `--device-user 0` to the runner, capture `-v` + logcat at once). Runner: `DEVICE=R5CX92TT0VB` (never changes phone
settings). Flutter's android-sdk config pointed at F:\dev\android-sdk — set to C:\dev\android-sdk 2026-10-09.
Phone state: Power saving still ON, debug app com.pdfnova.app installed for users 0 and 95 (may `pm uninstall --user 95`);
com.pdfnova.app.qa no longer installed (not removed by us — reinstall with `adb install --user 0 -r dist/PDF-NOVA-1.0.0-qa-free-ads-arm64.apk`).
Real ads: nothing to fix in the app; re-check fill later (AdMob review / Play listing link).

## ▶ ROUND 9 DONE (2026-10-08 22:00 → 2026-10-09)
Owner request `docs/round9/OWNER_REQUEST.md` (38 items) · plan / shared API `docs/round9/SPEC.md` · per-area logs
`docs/round9/progress_*.md` · **report `docs/round9/REPORT.md` (20 points, limits, blockers)** · device evidence `docs/round9/qa/`.
State: flutter analyze clean; full host suite 995 passed / 44 env-gated / 0 failed (+103 layout/tool tests rerun after the last
68 % preview change); emulator: 17 page tools light + dark 0 failures, HF / Page Numbers / Redact / Watermark / Annotate /
Whiteout to reopened files, default quick-actions notification + new icon seen. QA APK `dist/PDF-NOVA-1.0.0-qa-arm64.apk`.
Shared pieces to reuse in any new page tool: `DocumentCanvas` + `DocumentFullscreenControl` (lib/features/tools/document_canvas.dart),
`ToolScaffold(dirty:)`, `PreviewFirstLayout`, `colorSwatches`, `ObjectControls`, `ClampedDescription`. Device rerun:
`OUT=<dir> [DARK=true] [NAME=<flow>] docs/round9/qa/run_r9_device.sh`; notification check: integration_test/r9_quick_actions_test.dart.
Owner decisions: Facebook SDK approved, then PARKED ("forget the facebook for now") — the started SDK work sits UNMERGED on branch
`worktree-agent-a00959a53ef1f5561` (worktree removed 2026-10-10, its uncommitted edits committed there as a95b333); the app shows "Configuration required" for
Facebook. Meta developer registration (account creation + SMS) is the owner's own step.
NEXT (owner input needed): provider apps per `docs/round9/OWNER_CLOUD_AUTH.md` (Dropbox app key, OneDrive client id, Microsoft
sign-in in Firebase, Facebook later); a physical phone (stylus palm rejection, real shade, frame timings); pdf-nova.com privacy /
data-deletion pages. Without the owner: round 8 leftovers below (scanner device reruns, light-desk poster re-shoot).

## ▶ NEW SESSION — start here (2026-10-08 21:45)
The owner is starting a new chat with a NEW batch of points: read them, plan, work in `C:\claude\paperly`.
State at hand-over (HEAD `d203bfc`, tree clean, nothing pushed):
- Verified on C:: `flutter analyze` clean; full host suite 931 passed / 24 env-gated skipped / 0 failed (22 min);
  QA x86_64 release built and launched on Paperly_API35 (Home, open PDF, Annotate, Free counter) with 0 crashes.
- AdMob: real app + 4 units, AdConfig, SSV backend live — details in the ADMOB block below and `docs/ads/ADMOB.md`.
- Builds: owner said NOT to build an APK until the new points are done. Production command when asked:
  `flutter build apk --release --flavor prod --target-platform android-arm64 --split-debug-info=build/symbols`
  `--dart-define=PDFNOVA_API_BASE_URL=https://pdf-nova-api.paperly-api-worker.workers.dev --dart-define=PDFNOVA_AI_MAX_CHARS=9000`
  `--dart-define-from-file=config/firebase_prod.json` (same defines for `flutter build appbundle --flavor prod`).
  QA with ads: the QA APK block above but WITHOUT the three sample-id defines and WITH `--dart-define=PDFNOVA_QA_FREE=true`.
  First build on C: took 13 min (cold cache); delete `GeneratedPluginRegistrant.java` first if it mentions integration_test.
- Emulator: Paperly_API35 from `C:\dev\android-sdk\emulator`; screen may doze — `adb shell svc power stayon true`,
  KEYCODE_WAKEUP, swipe up, PIN 1234.
- Open questions to the owner: delete the old F: copies? support e-mail default is still `support@pdfnova.app`
  (privacy/terms now point at the planned site `https://pdf-nova.com/privacy` and `/terms`).
- Open work (not started): end-to-end rewarded ad + D1 `verified` row once the new ad units serve (no fill so far);
  round 8 leftovers in the ROUND 8 block below.

## ▶ When the owner says "proceed" (in ANY chat, including a new one)
**ADMOB PRODUCTION — 2026-10-08 (17:46–19:10).** AdMob app + 4 units created in the owner's account (`docs/ads/ADMOB.md`),
real ids in `AdConfig` (lib/core/config/app_config.dart) + gradle `realAdmobAppId`; SSV backend live on the Worker
(version 89ce33fc, D1 tables from backend/worker/rewards_schema.sql, contract docs/ads/SSV_PROTOCOL.md), SSV URL saved and
validated by Google on both rewarded units; Google's signed test callback verified and stored once. Prod APK
`dist/PDF-NOVA-1.0.0-arm64.apk` built 18:55 (real app id in the manifest); AAB not built (owner stopped builds, more fixes
coming). Open: (1) end-to-end rewarded ad on the emulator answered no fill (code 3) at 18:51 / 19:05 — retry with the QA
build (`--flavor qa` + `PDFNOVA_QA_FREE=true`, no sample-id defines) once the units serve, then check D1
`ad_reward_transactions` has a `verified` row and the claim granted; (2) owner: Play listing → link in AdMob (app is
"review required"), GDPR message in AdMob Privacy & messaging (page blank in automation), create pdf-nova.com (owner's plan)
with /privacy, /terms (the app links them) and /app-ads.txt (line in docs/ads/ADMOB.md);
(3) set REQUIRE_AI_UNLOCK="true" only after PLAY_SERVICE_ACCOUNT_JSON / PLAY_PACKAGE_NAME exist.

**ROUND 8 — final QA done 2026-10-08 (HEAD 200baf6, code 60bd9d1).** Spec `docs/round8/SPEC.md`, log `docs/round8/PROGRESS.md`,
QA ledger `docs/round8/qa/LEDGER.md` (selection rule: run only what never passed / changed: `python tool/affected_tests.py --ledger` and `--flows`),
per-item tests `docs/round8/qa/COVERAGE.md`, tool audit `docs/TOOL_STATUS.md` (top table). State: flutter analyze clean; all 147 host test files
confirmed (3 env-gated); every device flow except ads confirmed light + dark at 0582b9c; QA APK `dist/PDF-NOVA-1.0.0-qa-arm64.apk` (91.3 MB)
built at 200baf6; the x86_64 release build smoke-tested on the emulator (Edit PDF, Sign, Scan, light). Build note: `--split-per-abi` fails
against the app's ndk abiFilters, build each `--target-platform` separately.
NEXT, in order (no owner input needed for 1-3):
1. Device rerun at 60bd9d1 (selected by `--flows`): camera-scan flow light + dark (run_r8_coverage.sh NAME='^camera scan'), scanner posters
   dark (all six) and light whiteOnBlack / colouredDocument / whiteOnWhite (docs/round6/scratch/scan/run_posters.sh); release smoke of Redact,
   Convert and dark theme (not run: owner deadline).
2. light_desk_preview poster: re-shoot it without the emulator inset border and the old green overlay (the detector cannot be tuned to that
   artefact honestly; the repo fixture passes on host). Then rerun the posters.
3. Compare's "replaced" pill: FIXED at bb2ab12 (dark / light emerald use brandStrong; light unchanged; not in the QA APK yet). Known limit
   (not a bug): an xlsx formula saved without a cached value prints empty (test invoice total, script-made; real Excel saves values). Owner report: docs/round8/FINAL_REPORT.md.
4. Owner-blocked: physical phone QA (ads #64-66 incl. the native slot, which the google_apis emulator rejects; phone frame timings #68; finger
   photo); Microsoft / Facebook / Dropbox developer apps and Google Drive OAuth (#17/#18, docs/round7/OWNER_SETUP.md); Google 2-step verification
   on the Firebase account; AdMob server-side verification for the AI unlock; Play Console products + PLAY_SERVICE_ACCOUNT_JSON +
   PLAY_PACKAGE_NAME (#19); production AdMob ids (release only); GROQ_API_KEY; Kaspersky exclusions for the build folders.

**ROUND 7 — app side DONE 2026-10-07, waiting on the owner's provider apps (`docs/round7/OWNER_SETUP.md`).** Auth + cloud providers — spec `docs/round7/SPEC.md`, steps and log
`docs/round7/PROGRESS.md`. "proceed" = continue from the first unchecked step there (owner: full speed, stop at 99 % weekly
usage, continue after the reset). Round 6 notes below stay valid.

Round 6 is FINISHED (2026-10-07): `docs/round6/REPORT.md` (17 points) and `docs/round6/STATUS_REPORT.md` (done / failed /
skipped, checked by an independent reviewer). QA APK `dist/PDF-NOVA-1.0.0-qa-arm64.apk` now includes the Firebase defines.
Waiting on the owner — ask before doing any of it:
1. ~~wrangler deploy~~ DONE 2026-10-07 with the owner's OK (version 9a3e1a0c, 34/34 Worker tests first): round-6 Worker
   live with FIREBASE_PROJECT_ID=pdf-nova-2e8ae; /v1/account/me and /v1/vault answer 401 without a token (configured).
2. 2-step verification on mobilenweb.innova@gmail.com before 2026-10-08 (Firebase / Google Cloud requirement).
3. Google Drive (Drive API + OAuth consent screen: the owner did not want the API data policy accepted for him yet),
   Microsoft Entra app (sign-in + OneDrive/SharePoint), Dropbox app key, Play service account, GROQ key, real AdMob ids.
4. Physical-phone QA, including the first real sign-in (create an account, Google sign-in) on the new Firebase project.
5. Decisions: Lato licence (the trimmed nova Lato italics still carry the reserved name "Lato": rename or ship unmodified
   files before Play); Arabic OFL fonts download; full rewrite for page-design exports (150 pages: 3.8 → 5.1 MB).
Could be done without the owner: emulator runs of the other scanner scenes, a device "before" perf run and cold start on
a device build, profile the bottom dock blur, Android backup device_* excludes, TEST_REPORT device numbers.
**If the owner just says "proceed" with no new request:** first ask whether the phone test of sign-in (item 4) worked and
whether he wants Google Drive / Microsoft / Dropbox set up next (each needs his OK or accounts); while waiting, do the
"could be done without the owner" list in that order (small, one commit each), then update this section.
Useful facts for a new chat: Firebase console is Chrome profile account u/1 (mobilenweb.innova@gmail.com; u/0 is another
person's account, never use it). Worker deploy: `cd backend/worker && npm test && npx wrangler deploy` (owner approves each deploy).

## Round 6 execution log
(History only — round 6 is finished; the resume / scratchpad instructions below no longer apply.)
- Workflow r6-qa (run wf_8d94a8ef-68c, script in the session scratchpad r6/r6-qa.js): pool of 2 workers —
  tools → accounts → scan_ocr_ai → perf. Progress logs: scratchpad r6/<key>_progress.md; status rows
  r6/tool_status_<key>.md (merged into docs/TOOL_STATUS.md at the end); emulator lock r6/emulator.lock.
  If cut off (usage limit): resume with resumeFromRunId; workers continue from their progress logs.
- After it: merge TOOL_STATUS, apply requests_for_orchestrator, dart format, flutter analyze, full flutter test,
  QA APK (command above), 17-point report.
- (history) 2026-10-03 23:40 PAUSED by the owner, resumed and finished 2026-10-07 — tools + accounts workers DONE; scan_ocr_ai (3/10 steps) and perf (0/10) were cut by the
  usage limit — on "proceed": resume r6-qa with resumeFromRunId wf_8d94a8ef-68c (they continue from r6/<key>_progress.md).
  Also pending: deploy updated worker (wrangler deploy was refused by the classifier — ask the owner), merge TOOL_STATUS,
  full test, report. QA APK built untested at this state: dist/PDF-NOVA-1.0.0-qa-arm64.apk.
