# Full app retest + bug hunt (owner 2026-10-26: "retste full app while analyse it for bugs")

Status: **NOT STARTED.** Paused before starting: weekly usage was at 98 % (resets 2026-10-28 14:00 UTC). Start it in a
fresh chat after the reset; a long chat costs more per step.

Devices seen on USB at the request: `AB3S6R5527011586` (Xiaomi Redmi Note 13) and `R5CX92TT0VB` (S24 FE).
The owner uses the phone during QA (`docs/qa_device/tools/qa.py` rules: input only while PDF NOVA has focus, never
the notification shade).

## Steps (in order; log results in `docs/retest_2026-10-26/PROGRESS.md`)
1. **Host baseline.** `flutter analyze` (clean on 4e721e9) and `flutter test`. Goals are skipped. Last run: 1147
   passed / 65 skipped / 7 load flakes; every one of those files passes alone. Any new failure is a bug.
2. **Pro first (owner 2026-10-26: "make it pro to test pro options also").** The default QA build is Pro (QA Pro
   unlock); `--dart-define=PDFNOVA_QA_FREE=true` makes it Free. Test every Pro option on the Pro build:
   - no ads anywhere;
   - unlimited operations and no reward sheets;
   - Pro-only tools and settings;
   - server AI study (needs a real Pro token, so expect a 402 without one);
   - the Premium screen's "active" card;
   - Manage subscription.
   Then run one Free pass with `PDFNOVA_QA_FREE=true` + `PDFNOVA_QA_SAMPLE_ADS=true` for the gates, ads and rewards.
   **QA APK with `--obfuscate`.** This is the first obfuscated build. Use the command in HANDOFF "Builds", then archive
   `build/symbols` into `dist/symbols/qa-<date>/`. Uninstall an old-key QA app first if the signatures differ.
3. **Device integration suites, one phone at a time:** `flutter test integration_test/<file> -d <id>`. Order:
   `ui_screens_test`, `round2_device_test`, `round3_device_test`, `round8_device_test` (ads), `round9_device_test`,
   `scanner_device_test`, `ocr_edit_device_test`, `convert_acceptance_test`, `account_device_test`, `large_pdf_test`.
4. **Changes from the 2026-10-25/26 audits, checked on a phone:**
   - "Open with PDF NOVA" from Files/Drive, both while the app is running and from a cold start. A >512 MB file must be
     refused with no ANR.
   - App lock: grace period and relock.
   - A PDF link to http works; `file:` and `intent:` links do nothing.
   - The vault code copy shows no preview on Android 13+.
   - The "P. n" labels are translated (fr/ar/de).
   - An unknown route shows the not-found page, and a deleted image shows the image error.
   - Support e-mail: the "Recent app errors" block appears only after an error.
   - No Facebook button in the release QA build.
   - Licences page: PDFium, ML Kit and Facebook entries.
5. **Tool sweep.** Open every tool from Tools with a sample PDF (`docs/qa_device/tools/open_tool.py`, `routes.py`) and
   run it once. Check for crashes and ANRs (`adb logcat -b crash`), wrong output, untranslated text in fr/ar, RTL
   layout in Arabic, and dark mode.
6. **Bug analysis.** For every failure: reproduce, find the root cause, write a failing test, fix it, re-run the
   targeted suite. Then one full host regression at the end, and update `docs/APP_AUDIT_REPORT.md` §9 and HANDOFF.
