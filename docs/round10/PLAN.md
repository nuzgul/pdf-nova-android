# Round 10 — leftovers "do it all" (owner, 2026-10-09 ~13:15)
Owner: "do it all, and dont delete the F, plus if need to speed things up, use my phone and emulator to divide the work".
Scope = everything I can do without the owner (list A of the 2026-10-09 status answer). Decisions (Facebook, Lato, Arabic fonts,
export size, support e-mail) and the owner's consoles (AdMob, Play, providers, site, GROQ key) stay open. F: is never deleted.

Devices: phone R5CX92TT0VB (Samsung S24 FE, Android 16, French, dark; users 0 / 95 Dual App / 150 Secure Folder → `--user 0`;
never change its settings) · emulator-5554 (Paperly_API35). PC RAM is tight (~1.5 GB free with the emulator): ONE flutter
build/test at a time — take the lock first: `until mkdir /c/claude/paperly/build/.r10_flutter_lock 2>/dev/null; do sleep 15; done`,
release with `rmdir /c/claude/paperly/build/.r10_flutter_lock` (always, also after a failure).

| track | items | log |
|---|---|---|
| phone | A1 Page Numbers tap on the phone (stuck bug → root cause); A2 real-phone perf: frame timings (gfxinfo) Edit / Sign / Scanner / Read Aloud / Home dock, cold start (`am start -W`), recents snapshot behind the app lock; A4 release smoke (installed QA release): Redact, Convert, dark theme | progress_phone.md |
| emulator | A3 camera-scan flow light + dark, scanner posters dark (6) + light (whiteOnBlack, colouredDocument, whiteOnWhite), re-shoot the light-desk poster (#31) | progress_emulator.md |
| orchestrator | A5 HF top-right zone under the corner controls; A6 phone cleanup (debug app in user 95); A7 backup device_* excludes, TEST_REPORT device numbers; merge, analyze, tests, report | this file |
