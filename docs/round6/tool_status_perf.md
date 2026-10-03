# perf worker — status rows (round 6: items 6 UI in my area, 14, 15-23, temp audit 22, size audit 23)

Device = the x86_64 Android emulator (emulator-5554, API 35, software-rendered GPU); there is no physical phone yet.
"Host" = flutter test on Windows with the real PDFium library (build/native_assets/windows/pdfium.dll).

## UI verification (item 6) — request → how verified → result

| Earlier request | How verified (test file: test name) | Result |
|---|---|---|
| Edit & Markup first in Tools | test/widget/round3_test.dart: "Tools list: Edit & Markup is the first category, the others follow" | ✅ pass |
| Tools list style (one white card per tool, coloured icon, badge, description, (i)); grid option | round2_test: "Tools list: one white card per tool…"; phase4_test: "Tools: grid shows icon + name only…", "Tools grid for a Pro user: no PRO pills" | ✅ pass |
| Card shadows (one soft surface style on cards, chips, bars) | NEW r6_ui_verify_test: "one surface style: Home cards, chips and rows…", "one surface style on Files (category bar, quick folders, documents) and Tools (tool cards)" — every checked element sits on a surface with a hairline border and shadows alpha ≤ .12, blur ≤ 24 | ✅ pass |
| Background + geometric shapes + light animation | r5_ui_test: "animates a few shapes by transform only, at low frequency", "reduced motion: static, no timer", "jank … stops it for the session", "a slow device … counts as jank"; NEW perf_budget_test: "ambient background: only the moving shapes change while it animates" | ✅ pass (static layer was re-recorded 20×/s → fixed, 0) |
| Red (crimson) theme | r5_ui_test: "crimson is the default palette and theme primary", "white on every filled primary passes WCAG AA", "a saved accent is respected" | ✅ pass |
| Home CTA | NEW r6_ui_verify_test: "Home call to action: tool count, Explore Tools opens the Tools tab, Upgrade to Pro only for Free users" | ✅ pass |
| Horizontal arrows | round2_test: "Horizontal rows: a right arrow while more is to the right, a left arrow after scrolling, none at the ends"; carousel_test (6 tests incl. RTL); r5_ui_test: "the scroll arrows are primary controls: red disc, white chevron" | ✅ pass |
| Discovery auto-scroll | r5_ui_test: "steps a little after 4 s idle, pauses on a drag, resumes after 6 s, eases back at the end", "an arrow tap pauses it too", "off with reduced motion, and off unless the row opts in" | ✅ pass |
| Ask Your PDF carousel | screens_test: "Home: Ask your PDF offers nine AI actions in one horizontal row" (+ the row is an auto-scroll discovery row, above) | ✅ pass |
| "More options below" | round2_test: "shown while settings continue below the screen, gone once the user scrolls"; round3_test: "a tap scrolls to the hidden options and leaves a small arrow; learned per tool"; r5_ui_test: "is a red floating control that folds into an arrow disc (no bounce)" | ✅ pass |
| Per-tool pinch hint | round3_test: "pinch hint: taught once per tool; touching the page shrinks it to a faint icon that a tap removes" | ✅ pass |
| Settings rows + responsive titles | round2_test: "Settings rows: title and value on top, description across the card below…"; round3_test: "Settings titles: past two words a long title breaks after the second word, never word by word"; text_wrap_audit_test (6 languages, 320–412 dp, 100–160 %) | ✅ pass |
| Compact page navigator | round3_test: "page navigator: a compact "1 / 2" chip; an arrow is disabled at either end"; NEW large_pdf_viewer_test: chip → Go to page 120 of 150 | ✅ pass |
| Max PDF preview | round3_test: "editor: the page chip floats under the canvas and the page takes nearly the full width" | ✅ pass |
| Unsaved-change guard | round2_test: "Unsaved changes: Cancel stays, Discard leaves without saving, Save & Continue saves then leaves" | ✅ pass |
| Post-save Share / View popup | round2_test: "After a successful save: "Saved successfully" with Share and View file, anchored above Done" | ✅ pass |
| Search history | round2_test: "Search history: submitted searches are remembered locally, can be searched again, removed and cleared" | ✅ pass |
| Reading Mode + Original Page → Back to Reading Mode | round3_test: "Reading Mode → Original Page → back returns to the same reading view (page, scroll, preferences)" | ✅ pass |
| 100+ page PDFs | NEW large_pdf_viewer_test (host, 150 pages) + NEW integration_test/large_pdf_test.dart (emulator) | see rows below |

Run: the 8 existing files 60/60 green (a first run had 23 failures = another worker's concurrent flutter test held
the sqlite3/pdfium native assets; clean rerun green). New files green. Host regression set 147/147.

## Status rows

| Tool / feature | Status | Evidence (test file or device run) | Limits / reason |
|---|---|---|---|
| (filled after the device runs) | | | |
