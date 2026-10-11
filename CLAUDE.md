# PDF NOVA mobile (Flutter, Android) — working notes for Claude Code

Read `docs/HANDOFF.md` first: current state, owner's standing rules, QA APK command, open round. Update it before ending a task.
Folder keeps the old name `paperly`; package `pdf_nova`, app id `com.pdfnova.app` (QA flavor `com.pdfnova.app.qa`).
Then `docs/HISTORY.md`: timeline of all past work + owner preferences. Every original owner request (full text): `docs/history/owner-requests.md`; every past gotcha: `docs/history/engineering-notes.md` — search these, don't read whole.
Other docs (`docs/TOOL_STATUS.md`, `design_reference/v2/PROGRESS.md`, `docs/*_ARCHITECTURE.md`): open only when the task touches them; grep, don't read whole.

## Docs (owner rule, 2026-10-11)
- `HANDOFF.md` / `TOOL_STATUS.md` record only PRINCIPAL changes: new features, major workflow / architecture changes,
  integrations, important blockers, exact external configuration still required, test/build status, major limits.
- Never log micro changes (sizes, padding, spacing, wording, icon moves, animation speed, small polish): merge related
  tweaks into one statement (e.g. "Refined the PDF-tool layout to maximise the canvas"). Details live in round logs / git.
- Keep enough context for another chat to continue safely; never drop critical technical decisions to save space.
  Superseded text goes to `docs/history/` (e.g. `handoff_until_2026-10-11.md`), not deleted.

## Commands (Git Bash)
- `export PATH="/c/dev/flutter/bin:/c/dev/android-sdk/platform-tools:$PATH"`
- Check: `flutter analyze` · `flutter test <path>` for the area you changed; full suite only before a release APK.
- Keep output short: pipe build/test output through `tail -40` or filter for errors/failures.
- QA APK: command in `docs/HANDOFF.md`; deliver with SendUserFile. Never build while `flutter test` runs.

## Gotchas
- l10n: edit `tool/l10n/<loc>_*.json` then `PYTHONUTF8=1 python tool/l10n_check.py fr ar es de it`; never edit only the .arb.
- Don't `dart format` whole existing files/folders (reflows); never format `lib/l10n/generated`.
- Write patch scripts to a file (Python `newline=''`); no Bash heredocs (drop backslashes), no PowerShell Get-Content|Set-Content (mojibake).
- PDFium calls via `PdfrxEntryFunctions.instance.compute`; closures passed to pdfium helpers built in top-level functions.
- If `GeneratedPluginRegistrant.java` mentions integration_test, delete it before `flutter build apk`.
- Emulator Paperly_API35 PIN 1234. Project + Flutter/Android SDKs live on C: (SSD) since 2026-10-08: work in C:\claude\paperly;
  the F: copy is the old HDD backup (F: has bad sectors), never edit it.
- Multi-agent workflows only for big rounds; normal fixes in the main session.
