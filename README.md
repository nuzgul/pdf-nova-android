# PDF NOVA

Local-first PDF reader, scanner, editor, converter, OCR toolkit, e-signature app and document assistant for
Android, built with Flutter from the Stitch design project *PDF NOVA Mobile PDF Toolkit*.

- **Package**: `com.pdfnova.app` · minSdk 24 · compileSdk 37 · Flutter 3.47.5 (Dart 3.x)
- **Languages**: English, Français, العربية (RTL), Español, Deutsch, Italiano
- **Privacy**: documents stay on the device. Only the optional cloud features (generative AI answers, Office
  conversion) upload anything, only after explicit consent, and only when a backend is configured.

## What works (all on-device unless marked)

| Area | Tools |
|---|---|
| Read | Viewer (continuous / horizontal / single, outline, thumbnails, bookmarks, search, reading mode, night filter, print), Read Aloud with sentence highlighting |
| Capture | Camera scanner with live edge detection & auto-capture, batch / ID / receipt / book modes, crop, perspective fix, filters, clean-up |
| OCR | Google ML Kit (Latin) + Tesseract (Arabic); searchable PDF with an invisible text layer that is verified before saving; receipt field extraction to CSV |
| Edit | Edit existing text objects, add text / images / shapes, whiteout, annotations (highlight, underline, strike, pen, marker, notes, stamps, arrows) with undo/redo |
| Sign & fill | Drawn / typed / photo signatures (image signatures, clearly labelled as not certificate-based), date / text / check fields, AcroForm filling with optional flatten |
| Organize | Merge, split, extract, reorder / rotate / duplicate / delete pages |
| Optimize | Honest compression with real before/after sizes, flatten, repair |
| Convert | Images → PDF, PDF → JPG/PNG/TXT, text → PDF, web page → PDF (phone-side WebView print), Office ↔ PDF *(cloud, consent-gated)* |
| Security | AES-256 protect, unlock with the valid password, metadata removal, **true redaction** (rasterized + verified) |
| Design | Watermarks, page numbers, header/footer, stamps with live preview |
| Smart | Ask your PDF: on-device passage search with page citations, key-sentence summary, dates/amounts finder; generative answers *(cloud, consent-gated)*; compare PDFs (word diff); table extraction to CSV |
| Business | 3 free operations, +2 per completed rewarded ad (SDK callback only, idempotent), one natural-break interstitial, PDF NOVA Pro via Google Play Billing, UMP consent |

## Quick start

```bash
flutter pub get
flutter gen-l10n
flutter run
```

Build details, dart-defines and signing: [docs/BUILDING.md](docs/BUILDING.md) and [docs/RELEASING.md](docs/RELEASING.md).

## Tests

```bash
flutter test
flutter test integration_test/engine_test.dart -d <device>
```

- `test/` — unit + widget tests (credits ledger, interstitial policy, ranges, OCR/hOCR parsing, edge detection,
  scan processing, receipt parsing, sentence splitting, BM25 index, AI response validation, word diff, table
  detection, monetization gate/reward flows, tool→route coverage).
- `integration_test/engine_test.dart` — real PDFium / Syncfusion / ML Kit / Tesseract on a device: merge/split,
  compression, protection, metadata, flatten, OCR + verified text layer, Arabic OCR, editing (incl. existing text
  with new glyphs), true redaction, AcroForm fill/flatten.
- `integration_test/web_test.dart` — web page → PDF (needs network).
- `integration_test/ui_screens_test.dart` — renders screens and writes PNGs for visual QA ([docs/VISUAL_QA.md](docs/VISUAL_QA.md)).

## Documentation

[ARCHITECTURE](docs/ARCHITECTURE.md) · [BUILDING](docs/BUILDING.md) · [RELEASING](docs/RELEASING.md) ·
[DEPENDENCIES](docs/DEPENDENCIES.md) · [PRIVACY](docs/PRIVACY.md) · [ADS](docs/ADS.md) · [BILLING](docs/BILLING.md) ·
[AI_ARCHITECTURE](docs/AI_ARCHITECTURE.md) · [PDF_ENGINE](docs/PDF_ENGINE.md) ·
[STITCH_IMPLEMENTATION](docs/STITCH_IMPLEMENTATION.md) · [VISUAL_QA](docs/VISUAL_QA.md) · [TASKS (old)](docs/history/TASKS_until_2026-10-05.md)
