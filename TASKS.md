# PDF NOVA — task tracker

Legend: `[ ]` Pending · `[~]` Partial · `[x]` Complete (verified) · `[!]` Blocked on an external service/credential

## Stitch screens (15 assets)
- [x] Design System — tokens, light/dark themes, component library
- [x] Brand Mark — vector mark, launcher + adaptive icons, native splash
- [x] Home · [x] Files · [x] Tools · [x] Settings · [x] PDF Viewer
- [x] Scanner · [x] Scan Review · [x] Compress
- [x] Sign PDF (image signatures, honest labelling) · [x] Edit PDF (+ Typography Studio)
- [x] Ask PDF / AI Copilot (on-device tier; generative tier behind backend + consent)
- [x] Premium (real Play products only) · [x] Monetization (reward unlock UX around the real ad)

## Features
- [x] Viewer, reading mode, night filter, bookmarks, outline, search, print
- [x] Read Aloud (device TTS, sentence + word highlight, 0.75–2×, auto page advance)
- [x] Scanner (live edge detection, auto-capture, batch / ID / receipt / book), crop, filters, clean-up
- [x] OCR: ML Kit (Latin) + Tesseract (Arabic); searchable PDF with verified text layer; receipt → CSV
- [x] Editor: edit existing text (font-safe replacement), add text/images/shapes, whiteout, undo/redo
- [x] Annotate: highlight / underline / strike on text, pen, marker, notes, shapes, arrows, stamps
- [x] Sign: draw / type / photo, saved signatures (opt-in), initials, date, text, checkmark
- [x] Forms: AcroForm text / checkbox / radio / dropdown / list, optional flatten
- [x] Merge · Split · Extract · Organize (reorder, rotate, duplicate, delete)
- [x] Compress (honest sizes), Flatten, Repair
- [x] Image → PDF, PDF → JPG/PNG/TXT, Text → PDF, Web page → PDF
- [!] Office ↔ PDF — client + consent done; needs the conversion backend (`PDFNOVA_API_BASE_URL`)
- [x] Protect (AES-256), Unlock (valid password), Remove metadata
- [x] True redaction (rasterized, verified) with find-and-mark
- [x] Watermark, page numbers, header/footer, stamps (live preview)
- [x] Compare PDFs (word diff) · Extract tables (CSV)
- [x] AI on-device: passage search with page citations, key sentences, dates/amounts, multi-PDF (≤5)
- [!] AI generative (answers, summaries, study cards, translate) — client, validation and consent done; needs backend
- [x] Credits ledger, rewarded ads (callback-only, idempotent), one natural-break interstitial, UMP consent
- [~] Premium — EntitlementService + screen done; [!] needs Play Console products to test real purchases
- [x] Crop pages (this page / all pages; CropBox, content kept) — device-tested incl. edits on offset page boxes
- [x] Smart categories: on-device keyword suggestion (EN/FR/AR) in the Category & tags sheet
- [ ] Cloud storage providers (interfaces only, flag off)

## Quality
- [x] Localization: en, fr, ar (RTL), es, de, it — 934 strings each, keys/placeholders checked
- [x] Dark mode and RTL captured on device (docs/VISUAL_QA.md)
- [x] Unit + widget tests (61) · device integration tests (engine 9, web 1, UI captures) · release smoke via uiautomator
- [~] Accessibility — semantics labels on custom controls; TalkBack pass on a real phone pending
- [~] Tablet layout — navigation rail ≥ 840 dp; full tablet QA pending
- [ ] Performance run on 100/500-page PDFs on a mid-range real phone

## Build & release
- [x] Docs set (README, ARCHITECTURE, BUILDING, RELEASING, DEPENDENCIES, PRIVACY, ADS, BILLING, AI_ARCHITECTURE, PDF_ENGINE, STITCH_IMPLEMENTATION, VISUAL_QA)
- [x] Debug APK, release APK (arm64 + x86_64) and AAB built; release launches, web → PDF and Arabic OCR verified after R8
  (signed with the debug key until the owner's upload key exists — not uploadable yet)
- [!] Upload keystore (`android/key.properties`) — owner must create it; never reuse another app's key
- [!] Production AdMob app/unit ids, Play subscription ids, backend URL, legal URLs
- [ ] armeabi-v7a — reinstall NDK on the build machine, then drop the 64-bit ABI filters
- [ ] Syncfusion license eligibility confirmed by the owner
