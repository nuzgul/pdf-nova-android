# Visual QA

## Automated captures
`integration_test/ui_screens_test.dart` boots the real app (in-memory DB, generated sample PDFs), navigates to each
screen through the router and writes PNGs of the rendered frame to the app cache. It is used instead of scripted
screen taps, which proved unreliable on a slow debug emulator.

```bash
flutter test integration_test/ui_screens_test.dart -d emulator-5554 --no-uninstall \
  [--dart-define=QA_LOCALE=ar] [--dart-define=QA_DARK=true] [--dart-define=QA_ONLY=home,sign,ai_ask]
adb exec-out run-as com.paperly.mobile cat cache/qa/<name>.png > <name>.png
```
`--no-uninstall` keeps the app (and its cache) installed so the PNGs can be pulled. Screens: home, files, tools,
settings, editor, annotate, sign, redact, forms, read_aloud, compare, tables, ai_ask (+ ai_ask_result after a query).

Latest captures (Pixel-class 1080×2400 emulator, API 35) are in [`docs/qa/`](qa/).

| Light | Arabic (RTL) | Dark |
|---|---|---|
| ![](qa/editor.jpg) | ![](qa/home_ar.jpg) | ![](qa/home_dark.jpg) |
| ![](qa/sign.jpg) | ![](qa/sign_ar.jpg) | ![](qa/sign_dark.jpg) |
| ![](qa/ai_ask_result.jpg) | ![](qa/tools_ar.jpg) | ![](qa/ai_ask_dark.jpg) |

## Findings fixed during QA (2026-09-24)
- Editor rendered a blank spinner forever: the text-object reader's closure captured the widget `State`, the send
  to the PDFium worker failed, and a retry loop kept reloading the document. Fixed (top-level closure, no retry,
  `PdfDocLoader` keeps one document ref).
- Tool screens that are route roots showed a black background while loading → loading/error states now have their
  own `Scaffold` (also fixed Split / Organize / Design / PDF→Image).
- Sign panel ListTiles painted under a coloured `Container` (ink invisible) → `Material` surface; 12 px overflow in
  the saved-signature "Add new" card.
- Forms: checkbox/radio ink inside `PaperlyCard` → transparent `Material`.
- Table extraction dropped centred header rows → columns now come from the body rows.
- Read Aloud merged a heading with the next line and split after "Section 14." → heading-aware splitter.
- Hard-coded "AI Copilot"/"COPILOT" badges and the typed-signature placeholder were not localized.
- AI search highlights were white-on-yellow in dark mode → dark text on highlights.

## Release-build smoke test (R8, emulator, driven through uiautomator)
Release APKs can't run integration tests, so the release app was driven through its accessibility tree
(`uiautomator dump` sees Flutter semantics). Results on 2026-09-24:
- **Startup crash fixed**: R8 full mode broke WorkManager's reflective Room database creation
  ("Failed to create an instance of androidx.work.impl.WorkDatabase", pulled in by Google Mobile Ads). Fixed with
  `android.enableR8.fullMode=false` plus Room/WorkManager keep rules.
- **Web → PDF** in release: `example.com` → "Example Domain.pdf", 1 page, selectable text. ✔
- **Arabic OCR (Tesseract JNI after R8)**: image → PDF → OCR (Arabe) recognised "فاتورة ضريبية … التاريخ … أكتوبر …
  المجموع … دينار". ✔ Arabic-Indic digits were misread by the bundled *fast* model (`tessdata_fast`); switching to
  `tessdata_best/ara` improves digits at ~+10 MB.
- **French UI** in release (switched through the language picker). ✔
- **Image → PDF empty state**: the "Add images" button was clipped by a fixed-height box, so a user who cancelled the
  first picker couldn't add images. Fixed (Files had the same pattern) + regression test `test/widget/empty_state_test.dart`.
- **Untranslated tooltips** ("More options" on document rows/cards) fixed.
- **ABIs**: prebuilt AARs still shipped an incomplete `armeabi-v7a` folder (no Flutter engine) → now excluded, so Play
  won't offer the app to 32-bit-only phones that would crash.

## Manual checklist before release (real devices)
- [ ] Phone (≈360 dp) + tablet (≥ 840 dp: navigation rail) in portrait and landscape; rotation keeps state.
- [ ] Light, dark, system theme; night reading filter.
- [ ] One RTL locale (ar): tab order, chevrons, page bars, sheets, numerals.
- [ ] Font scale 1.3 / 2.0: no clipped buttons, sheets scroll.
- [ ] TalkBack: every icon button has a label, tool tabs announce selection, signature pad has a hint.
- [ ] Scanner on a real camera: edge detection, auto-capture, ID two-sided flow, low light.
- [ ] Open-with and Share-to Paperly from Files, Gmail and Chrome.
- [ ] 10 / 100 / 500-page PDFs (`test_assets/`): viewer scroll, search, merge, compress progress + cancel.
- [ ] Rewarded ad with test units: earned, closed early, offline. Interstitial appears only after the first export's Done.
- [ ] Release APK: Arabic OCR and web → PDF work after R8.
