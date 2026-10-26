# Dependencies

Versions are the resolved ones in `pubspec.lock`. "Why" states the job no smaller option covered.

| Package | Version | License | Why |
|---|---|---|---|
| pdfrx (+ pdfrx_engine, bundled PDFium) | 2.6.5 | MIT (PDFium BSD-3) | Rendering, text/char rects, search, page assembly (merge/split/reorder), encryption-aware open, `encodePdf` |
| pdfium_dart | 0.3.1 | MIT | Direct PDFium FFI for editing: text objects, annotations, images, flatten, crop, invisible OCR text |
| ffi | 2.2.0 | BSD-3 | Native memory for the PDFium calls |
| syncfusion_flutter_pdf | 34.2.9 | **Syncfusion Community / commercial** | AES-256 protection, metadata, watermark/page-number drawing with TrueType + RTL, AcroForm read/fill/flatten, recompression. Community License: free for individuals/companies under USD 1M revenue and ≤5 developers; otherwise a paid license is required before release. |
| pdf | 3.13.1 | Apache-2.0 | Pure-Dart PDF writer: image→PDF, raster pages (compress, redaction), text→PDF |
| printing | 5.15.1 | Apache-2.0 | System print dialog; its `android.print.PdfConvert` helper is reused for web→PDF |
| image | 4.10.1 | MIT | Scan processing, JPEG/PNG encode, signature photo cleanup |
| google_mlkit_text_recognition | 0.17.1 | MIT (ML Kit: Google APIs ToS) | On-device Latin OCR with word boxes |
| Tesseract4Android AAR (vendored) | 4.x | Apache-2.0 | On-device Arabic OCR (ML Kit has no Arabic model); tessdata_fast `ara` + `eng` (Apache-2.0) (recorded 2026-10-25: `tesseract4android-release.aar` sha256 `831c363204e3e3cd…`; `tessdata\ara.traineddata` sha256 `e3206d3dc87fd50c…`; `tessdata\eng.traineddata` sha256 `7d4322bd2a774972…`; full hashes: `sha256sum` these files) |
| camera | 0.12.1 | BSD-3 | Scanner preview/capture + image stream for edge detection |
| flutter_tts | 4.2.5 | MIT | Read Aloud / answer "Listen" via the device TTS engine |
| wakelock_plus | 1.8.0 | BSD-3 | Keep screen on while reading / listening |
| google_mobile_ads | 9.1.0 | Apache-2.0 | Rewarded, interstitial and native (compact panel) ads, UMP consent |
| local_auth | 3.0.2 | BSD-3-Clause | Biometric app lock (Android BiometricPrompt; no biometric data reaches the app) |
| androidx.appcompat (Gradle) | 1.7.1 | Apache-2.0 | AppCompat window theme the biometric prompt needs on Android 8 and older |
| in_app_purchase | 3.3.1 | BSD-3 | Google Play Billing subscriptions |
| flutter_riverpod | 3.4.3 | MIT | State management / DI |
| go_router | 18.0.1 | BSD-3 | Navigation (shell tabs + root flows) |
| drift / drift_flutter | 2.35.0 / 0.3.1 | MIT | SQLite database with reactive queries and migrations |
| path_provider, path | 2.1.6, 1.9.1 | BSD-3 | App-private directories |
| file_picker | 13.1.0 | MIT | System document/image picker (no storage permission), SAF "save a copy" |
| share_plus | 13.3.0 | BSD-3 | Share sheet |
| permission_handler | 13.0.2 | MIT | Camera permission flow with "open settings" |
| url_launcher | 6.3.2 | BSD-3 | Legal pages, support email |
| http | 1.6.0 | BSD-3 | Optional backend calls (AI, conversion) |
| crypto | 3.0.7 | BSD-3 | SHA-1 content hash for import dedupe |
| uuid | 4.6.0 | MIT | Ids, per-impression reward tokens |
| intl, flutter_localizations | 0.20.3, SDK | BSD-3 | Localization, dates, plurals |

Dev: drift_dev + build_runner (codegen), flutter_launcher_icons, flutter_native_splash, integration_test.

Fonts: Inter (SIL OFL 1.1, `assets/fonts/Inter-OFL.txt`) and Noto Naskh Arabic (SIL OFL 1.1) are bundled and
embedded into PDFs that PDF NOVA writes. Noto Sans Arabic (SIL OFL 1.1, Copyright 2022 The Noto Project Authors,
https://github.com/notofonts/arabic, no Reserved Font Name; downloaded from google/fonts `ofl/notosansarabic`) is bundled as
`assets/fonts/NotoSansArabic-ExtraCondensed.ttf`: the variable font instanced at wdth 62.5 / wght 400 with fontTools
`varLib.instancer` (not subset; upstream's own "ExtraCondensed" style name) for Office -> PDF Arabic text; its notice is listed on
the licenses page together with Noto Naskh Arabic (`lib/app/bootstrap.dart`).

Removed on purpose: `shared_preferences` / `flutter_secure_storage` (settings live in Drift; no secrets are stored),
`flutter_tesseract_ocr` (does not build on Gradle 9 — replaced by the vendored AAR).

**Before release:** confirm Syncfusion license eligibility and ship the in-app open-source license page
(`showLicensePage`, reachable from About).
