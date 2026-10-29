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
