# Round 6 — final report (2026-10-07)

Evidence for every line is in `docs/TOOL_STATUS.md` (120 data rows) and the progress logs in `docs/round6/`. "Emulator" =
x86_64 Android emulator, API 35, software GPU. **No physical phone has been tested yet**, so nothing here is measured on a phone.

1. **Previous unfinished tasks.** Round 5 and the PDF NOVA rename were finished and committed (9ed33f6). The four round-6 areas
   are done: tools, accounts, scanner/OCR/AI and performance. The last two were cut off by the usage limit and finished on 2026-10-07.
2. **Account.** Create, sign in, sign out, reset password, edit profile, change password, restore the session after a restart,
   delete the account and server-checked Pro status are all built. They passed on the emulator against the Firebase Auth
   emulator and a local Worker. ☁ Real accounts need your Firebase project.
3. **Google login.** Built. ☁ Not tried for real: it needs `PDFNOVA_GOOGLE_SERVER_CLIENT_ID` and a Firebase project with the
   app's SHA-1 fingerprints.
4. **Microsoft login.** Built. ☁ Not tested: it needs a Firebase project and a Microsoft Entra app (its secret is stored only in
   the Firebase console). Apple sign-in is not needed on Google Play.
5. **Google Drive.** Connect, browse, import, open, save back, refresh and disconnect are built, and tested only against fake
   servers. ☁ It needs Google OAuth client ids. The `drive.readonly` permission also needs Google's verification (CASA) before
   production.
6. **Dropbox.** Same flow and same kind of testing. ☁ Needs `PDFNOVA_DROPBOX_APP_KEY`.
7. **OneDrive / SharePoint.** Same flow and same kind of testing. ☁ Needs `PDFNOVA_MS_CLIENT_ID`, and admin consent in many
   work accounts.
8. **Vault Sync.** Built: tied to the account, end-to-end encrypted, with versions and conflicts, progress, an offline queue and
   retry. It now syncs only when something it stores changes, not when a document is merely opened. ☁ It needs the Firebase
   project and the updated Worker deployed (`wrangler deploy` is waiting for your OK).
9. **Broken tools found and fixed (13).** Each one has a regression test:
   - **Annotate "Flatten on save":** pen strokes stayed as annotations.
   - **Protect:** now uses AES-256 revision 6.
   - **Wrong password:** led to an endless retry.
   - **Rotated pages:** handled wrongly.
   - **Compress Light:** fixed.
   - **Text → PDF / bilingual PDF:** fixed.
   - **Extract images:** fixed.
   - **PDF → Word:** pages after a landscape page kept the wrong page size.
   - **Remove metadata:** the old author and keywords stayed in the file.
   - **XLSX → PDF:** column widths were wrong.
   - **Re-editing PDF NOVA's own output:** lost the font names.
   - **Merge/organize:** a root-cause fix in `pdf_ops`.
   - **Home/Files thumbnails:** stayed on the placeholder because of a future that waited for itself.
10. **Tools that work with limits** (each limit is shown in the app):
    - **Compress:** Balanced/Max turn pages into pictures.
    - **PDF/A:** saves page pictures plus a text layer; not checked with veraPDF.
    - **Office → PDF:** on-device "basic layout"; DOC/XLS/PPT need the cloud.
    - **PDF → Excel:** cell data only.
    - **Find & replace:** a match split across text runs is not replaced.
    - **Extract tables:** simple grid tables only.
    - **Whiteout:** visual only (Redact actually removes text).
    - **Resize pages:** links stay where they were.
    - **Web → PDF:** needs internet.
    - **Unlock:** kept off by your rule.
11. **150-page PDF test** (emulator, 2/2 passed):
    - Opens in 0.5–1.8 s; memory peaks at 412 MB while scrolling.
    - Only 12–15 of 150 thumbnails are built.
    - Jump to page 150 takes 0.35–1.5 s; search reaches the page-140 match in 9.7 s.
    - Reading Mode page turn: 148 ms. Edit, OCR and Annotate open in under 0.55 s.
    - Page numbers on all 150 pages: 7.2 s. Temp files left: 0 KB.
12. **Scanner, OCR, conversions, AI:**
    - **Scanner:** 10 synthetic scenes + 1 real photo pass on the host (12/12). On the emulator I ran only the white-on-black
      scene and a 4-page batch; that run found and fixed 3 defects.
    - **OCR in 6 languages** (emulator): word recall 94–100 %; in the Searchable PDF, search, copy and select work (copy
      recall = OCR recall; select 90–100 %).
    - **AI:** all 9 live tests passed against the deployed Worker, with page references.
    - **Conversions:** results are in `docs/TOOL_STATUS.md`.
13. **Bottlenecks fixed:**
    - Saving the reading position rebuilt the whole library: 18,430 rebuilds → 0.
    - Any settings change rebuilt the whole app: 930 → 2.
    - Viewer search and page changes rebuilt the whole viewer; it now rebuilds only what changes.
    - The background shapes were redrawn 20 times a second → 0.
    - The headings scan blocked page turns: 849 ms → 54 ms.
    - Reading Mode no longer renders hidden pages.
    - The top-bar blur is gone.
    - The scanner's per-frame work on the UI thread: 4.4 ms → 0.5 ms.
    - OCR and the AI document index are reused instead of being redone.
14. **Startup, memory, scrolling:**
    - **Startup:** start-up work now runs in parallel, but it hasn't been timed on a device.
    - **Memory:** stays bounded on 150 pages.
    - **Temp files:** three leaks fixed (share, print, thumbnails).
    - **Scrolling:** the UI build time is 1–6 ms per frame; drawing time on the emulator is its software GPU, so it says
      nothing about a phone.
    - **APK size:** unchanged at 91.06 MB. The duplicate splash images removed this session were already stored only once
      in the release build.
15. **Credentials and backend still needed:**
    - Firebase project (`PDFNOVA_FIREBASE_*`).
    - Google server client id + SHA-1s.
    - Microsoft Entra app.
    - Dropbox app key.
    - Google Drive OAuth client ids + verification.
    - Play service account + `PLAY_PACKAGE_NAME` + Play products for Pro.
    - Production AdMob ids (the QA build uses test ids).
    - `wrangler deploy` of the updated Worker.
    - Optional: R2 storage for Vault Sync at scale.
16. **Analyze / tests.**
    - `flutter analyze`: no issues.
    - Full `flutter test` before this session's patches: 700 passed, 24 skipped (the live/credential tests), 0 failed.
    - After the patches, the tests they touch pass: vault + scan batch 11 passed (1 skipped), 150-page viewer, headings, scanner benchmark.
    - Emulator: perf_test passed, large_pdf_test 2/2.
17. **Final QA status.** The QA APK (`dist/PDF-NOVA-1.0.0-qa-arm64.apk`, QA Pro flavor, test ad ids) is built but has not been
    tested on a phone. Phone QA (spec item 26) is the next step and needs your phone over USB.

**Corrections 2026-10-07:** an independent check found overstatements in this report (the viewer password sheet still looped on a wrong password; row count; APK units; "same testing" for Drive/OneDrive). They are corrected and the open items fixed or listed in `STATUS_REPORT.md`, which supersedes this file where they differ.
