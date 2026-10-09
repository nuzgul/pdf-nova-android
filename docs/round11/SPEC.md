# Round 11 — plan (owner request: docs/round11/OWNER_REQUEST.md)
Root-cause round: Edit Text style preservation (P0), Add Text font library (P1), colored planar scanner (P1), Premium
animation (P2). Definition of done = verified on EXPORTED PDFs (reopened) and on REAL camera output, never UI only.

## Shared rules (all agents, same checkout C:\claude\paperly)
- ONE flutter build/test at a time: `until mkdir /c/claude/paperly/build/.r10_flutter_lock 2>/dev/null; do sleep 15; done` …
  `rmdir /c/claude/paperly/build/.r10_flutter_lock` (always, also on failure). Phone use: same with `build/.r10_phone_lock`.
- Devices: emulator-5554 (Paperly_API35) for export flows; phone R5CX92TT0VB (Samsung S24 FE, Android 16, French; users
  0/95/150 → `--user 0`; NEVER change its settings, never tap ads, the owner follows the chat on it — never touch other apps).
- Owner's real scanner photos (when provided) land in `test_assets/scanner_real/` (copied by the orchestrator).
- Don't `dart format` whole existing files; patch scripts in files (Python newline=''), keep CRLF where a file has it.
- l10n: English in lib/l10n/app_en.arb + translations in tool/l10n/{fr,ar,es,de,it}_r11<key>.json, then
  `PYTHONUTF8=1 python tool/l10n_check.py fr ar es de it`.
- Commit only your files, message "Round 11 <key>: …", last line "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>".
- Progress log `docs/round11/progress_<key>.md` (done / evidence / next), committed with the work.

## Ownership
| key | items | owns |
|---|---|---|
| text | P0 1–9 (+29 text diagnostics, 30 PDF-text tests, 31 export checks) | core/pdf/pdfium_edit.dart, features/pdf_editor/edit_items.dart, page_edit_canvas.dart, the EXISTING-text inspector in editor_workspace.dart, new core/fonts/font_resolver.dart, core/fonts/bundled_fonts.dart (name normalisation) |
| fonts | P1 10–16 (+30 font tests, 31 export checks) | new core/fonts/font_library.dart (catalog, lazy download, cache, custom import), new font picker widget, the ADD-TEXT font selection in editor_workspace.dart, assets for the bundled core set |
| scan | P1 17–27 (+29 scanner diagnostics, 30 scanner tests) | core/scanner/*, features/scanner/*, features/scan_review/*, scanner tests + fixtures |
| orchestrator | P2 Premium animation; real-photo intake; integration; full analyze/test; APK; report | upgrade_cta.dart |
Shared contract text ↔ fonts: ONE font source of truth. `fonts` publishes `FontLibrary` (family list with real faces,
`Future<Uint8List?> faceBytes(family, weight, italic)` that loads bundled / cached / downloads, custom imports) as its FIRST
commit; `text`'s FontResolver uses it for "full local font / downloadable licensed font" steps. Both edit
editor_workspace.dart in different regions: re-read before every edit, small commits.
