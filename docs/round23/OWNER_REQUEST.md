# Round 23 — owner request (2026-11-18, full text)

Read docs/HANDOFF.md first. Goal: make PDF NOVA ready for production launch on Play and keep it healthy after every
release. This is a quality pass, not a feature pass: no new features unless one removes a class of bugs.

Measure first, before you change any code:
1. Baseline numbers on the Redmi Note 13 (profile build): cold start, peak memory, dropped frames scrolling a 500-page
   PDF, time to open/save/OCR a 150-page file, APK size. Save them in docs/round23/BASELINE.md.
2. Raw evidence, not guesses: Android vitals crashes/ANRs if I can open them for you in Chrome, the GitHub CI history,
   the 3 known flaky tests (conversion_ui_stall, round2 Vault Sync, round8_gaps #46), and `flutter analyze`.

Then hunt bugs like experts:
- Security researcher: fuzz every file input (PDF, images, docx/xlsx/pptx, txt) with truncated, mutated and malicious
  files. No input may crash the app, hang it, or corrupt the user's original.
- QA engineer: kill the app mid-save, fill the disk, revoke permissions, rotate during OCR, go offline during Drive
  sync, switch language to Arabic mid-flow. No data loss, ever.
- Accessibility auditor: TalkBack through the main flows, check contrast and tap targets.
Every bug fixed = a test that fails before and passes after. Fix the root cause in the shared code, not each symptom.
Fix the 3 flaky tests for real.

Optimize against hard targets (treat them as reachable; report the real numbers if you miss one):
- cold start < 700 ms, peak memory < 250 MB, 0 dropped frames scrolling 500 pages, no regression in the exact text
  edit fidelity test.

Make it last: add a release gate (one script) that runs analyze, the full suite, the fuzz corpus and the performance
budgets, and fails the build if any budget is broken.

Judge (not you, not me): the before/after numbers measured on the phone, the fuzz corpus passing, the full test suite
green 3 runs in a row with 0 flakes, and Android vitals crash-free rate ≥ 99.9% after the next release. Pass = every
target met or an honest number with the reason. Ask me before any Play upload, dependency upgrade or change to
ads/billing.

Later in the round: "redmi is connected"; "use redmi not emulator"; HyperOS install taps: "Yes, tap it" and, when the
phone ignored injected taps, "U have full permission do it urself".
