# Feature gap vs. market leaders — 2026-10-17

Research only. Update 2026-10-18: round 20 built #1(a), #2 and #3 (`docs/round20/PROGRESS.md`); the rest is open. Goal: the features that bring the most installs
and keep users (owner target 30M+), compared with what PDF NOVA already ships.

## 1. What PDF NOVA already has (inventory)
59 tools in the registry (`lib/features/tools`), status in `docs/TOOL_STATUS.md`:
- Reader (search, page jump, password-protected PDFs, reading mode, night reading), Read Aloud with sentence
  highlighting + MP3 export.
- Edit PDF / Edit Text (style-preserving, also on OCR'd scans), annotate, add image, whiteout, find & replace, links,
  stamps, watermark, page numbers, header/footer, letterhead, templates / Create PDF.
- Page tools: merge, split, organize, extract, crop, insert, resize, remove blank, TOC, compress, flatten, repair,
  grayscale, PDF/A, metadata, compare.
- Sign (image signature), certificate sign, fill forms (AcroForm), create form, protect, redact.
- Scanner: 6+ modes (document, batch / high-speed, duplex, ID, receipt, book, business card, whiteboard), shadow / uneven
  light cleanup, foreign-object (paper clip) removal offer, Google ML Kit hand-over for objects; on-device OCR
  (ML Kit + Tesseract), searchable PDF, scan → Word / Excel / TXT.
- Conversion: Office ↔ PDF, image / text / web → PDF, PDF → JPG / PNG / text, extract images / tables, receipt → CSV.
- AI (Worker, capped): Ask PDF, Ask across PDFs, Summarize, Tasks & deadlines, AI Study (notes, flashcards, quizzes),
  Translate (on-device ML Kit or cloud; **text only** — the "Preserve exact layout" switch exists but is disabled).
- Accounts, Vault Sync (E2EE), Google Drive / Dropbox / OneDrive, Free (ads + operation limits) / Pro.

Not present: listing every document on the phone, opening Word / Excel / PowerPoint files directly ("Open with"
is registered for PDF only; the manifest deliberately has no storage permission), layout-preserving translation,
brush / handwriting eraser on scans, request-signature-from-others, share-by-link, automatic form-field detection on flat
forms, audio summaries, add business card to Contacts (today: copy vCard only).

## 2. What the leaders sell (Google Play, read 2026-10-17)
| App | Installs / reviews | Headline features (from the listing) |
|---|---|---|
| Adobe Acrobat Reader | 500M+ / 8.0M, #6 top-grossing productivity | "Major new update": PDF Spaces (AI across files), summaries turned into **podcast-style audio**, voice AI Assistant with cited answers incl. charts, Read Aloud on **Android Auto**, edit text, OCR, convert, free Fill & Sign |
| CamScanner | 500M+ / 5.1M, #10 top-grossing | scan, OCR, share **download links with password**, wireless print + **fax**, watermark, tags + OCR search, e-signature; top recent review: 1★ "ads have become so intrusive" |
| WPS Office | 500M+ / 6M | full Office suite **opens Word / Excel / PPT**, WPS AI: ChatPDF, rewriting, AI scanner that **"extract & erase elements"**, AI OCR |
| Adobe Scan | 100M+ / 3.0M | **Magic eraser removes fingers, shadows, stains, creases in one tap**, OCR incl. **handwriting**, export to Word/Excel/PPT, business cards → contacts, AI summary; free OCR capped at 5 pages |
| PDF Reader – PDF Editor (Simple Design) | 50M+ / 773K | **auto-finds all PDF + Office files on the phone** (uses All-files access), opens Word/Excel/PPT/TXT, password files, reflow, recycle bin |
| Document Reader – PDF Editor (Simple Design) | 50M+ / 900K, 4.8★ | same "all documents in one place" reader; basic PDF tools |
| iLovePDF | 10M+ / 350K | the classic tool grid (very close to PDF NOVA's), add / remove passwords; reviewers like the clear daily free limits |
| Xodo | 10M+ / 476K | form filler that **automatically detects form fields**, redact, PDF/A, converter |
| Smallpdf | 5M+ / 125K | **request signatures from others and track them**, convert, compress, scan |

Market moves 2025–2026:
- **Microsoft Lens retired**: scanning stopped on 2025-12-15. Microsoft points users to the Microsoft 365 Copilot app,
  which lacks scan → Word / PowerPoint / OneNote, business card → contacts, and Immersive Reader / read aloud
  (TechRadar, Android Authority, Neowin). Many people are looking for a free replacement.
- **Google Drive / Files scanner overhaul (2026)**: on-device batch scanning by hovering, auto best frame, duplicate-page
  detection (8 GB RAM devices only). Basic scanning is now free and built into Android, so a scanner alone won't win users.
- Gemini in Drive mobile (2025-09) summarizes files and folders: plain "summarize" is becoming a basic feature. Paid AI
  now competes on citations, voice and audio output, and work across several files.
- Layout-preserving PDF translation is a fast-growing niche (iLovePDF "Keep layout", DeepL, new single-purpose iOS apps
  2026); generic translators drop the formatting.
- Common complaints across leaders: too many ads (CamScanner), paywalls, forced accounts to save (PDFelement), crashes.
  PDF NOVA already stands out here: it works offline, needs no account, and has clear operation limits. Market that.

## 3. Ranked shortlist
Ranking = (install reach × retention) ÷ effort, with a bonus for features that reuse engines PDF NOVA already has.
Effort: S ≈ under 1 week, M ≈ 1–3 weeks, L ≈ over 3 weeks (one dev + Claude).

| # | Feature | Why it attracts users (evidence) | Effort | Runs on | Monetisation |
|---|---|---|---|---|---|
| 1 | **All-documents reader**: (a) "Open with" for DOCX / XLSX / PPTX / TXT / images (view = convert in memory with the existing Office engine); (b) optional "Find all my documents" list (All-files access) | Two 50M+ apps (Simple Design) and WPS 500M+ are built on "open every document on your phone"; "pdf reader" search results are led by these. Being the default "Open with" app for every file brings daily use for free. | (a) S–M · (b) M + Play permission declaration | Phone | Free with ads (traffic driver); edit / convert tools then run on Free limits |
| 2 | **Translate PDF keeping the layout** (switch already in the UI, disabled) | iLovePDF / DeepL sell it; new 2026 apps exist only for this; generic translators lose the formatting. PDF NOVA can do it **offline and privately** (ML Kit translation + the Edit Text engine that rewrites lines in their own style, also on scans). Few apps can say that. | L | Phone (ML Kit); optional cloud for quality | Pro; Free = first pages or rewarded ad |
| 3 | **Magic eraser for scans**: brush to remove fingers, stains, stamps, handwriting ("blank form again") | Adobe Scan lists it among its headline points; CamScanner Smart Erase (premium); WPS "AI scanner … erase elements". The scan inpainting from rounds 13–17 already exists (`scan_patch.dart`). | M | Phone | Pro (Free: 1 per day or rewarded ad) |
| 4 | **Audio summary ("listen to this PDF")**: AI summary read as MP3 / podcast, play in the background and on Android Auto | Adobe's "major new update" headline (podcast-style audio, Android Auto). Students and commuters. PDF NOVA already has Summarize + TTS MP3 export, so v1 = summary → existing TTS. | S (v1) · M (two-voice podcast) | AI server (Groq, capped) + phone TTS | Pro; Free via rewarded ad (existing AI gate) |
| 5 | **Microsoft Lens replacement pack**: "Add to Contacts" from business cards (system insert intent, user confirms, no permission), scan → Word / PPT in one tap, Immersive-style read aloud; Play listing text aimed at Lens users | Lens closed on 2025-12-15; the Copilot app does not cover these features (sources below). Mostly existing features + an ASO wording change. | S | Phone | Free (acquisition) |
| 6 | **Auto-detect form fields** on flat / scanned forms (lines, boxes, checkboxes → tap-to-fill), later AI autofill from a saved profile | Xodo lists it among its headline points; Adobe Fill & Sign is free and popular. Forms are a top real-life use (administration, school). OCR + line detection exist. | M (detection) · +M (AI autofill) | Phone (detection); AI server (autofill) | Free detection; Pro AI autofill |
| 7 | **Share as link / QR** (upload, password, expiry, "made with PDF NOVA" page) | CamScanner advertises password-protected download links; Adobe auto-links shared screenshots. Every shared link shows the app to a new person, which brings installs. | M | Server (Worker + R2: needs the owner's R2 card) | Free with size / expiry limits; Pro longer + bigger |
| 8 | **Request signatures from others** (send, remind, track, audit trail) | Smallpdf and Adobe sell it to small businesses; high willingness to pay, low mass-install effect. | L (+ legal / e-mail infra) | Server | Pro only |
| 9 | **Handwriting → text** (notes, whiteboards) via an AI vision model | Adobe Scan says its OCR reads handwriting; WPS "AI-powered OCR". ML Kit / Tesseract are weak on handwriting. Students. | M | AI server (vision; watch the cost) | Pro; Free via rewarded ad |
| 10 | **AI answers you can trust**: tap a citation to jump to the page / highlight, voice questions, answers read aloud | Adobe's AI pitch is "cited answers", charts Q&A, voice. PDF NOVA has Ask PDF / Ask across PDFs; this improves them instead of adding a new tool. | S–M | AI server + phone | Pro (existing gate) |

Not recommended now: Office editing (WPS-scale effort), fax (paid telecom, niche), unlocking / removing passwords
(owner rule: Unlock PDF stays off; viewing with the password already works), EPUB / e-book reader (different market).

## 4. Notes for the decision
- #1(b) "find all documents" needs `MANAGE_EXTERNAL_STORAGE`, which the app avoids on purpose today (manifest comment)
  and which Google Play reviews with a declaration form. The Simple Design readers have it approved, but rejection
  is possible. #1(a) has no such risk; ship it first.
- #2 and #3 fit what makes PDF NOVA different (offline, privacy, the editing engine) and are hard for basic
  reader apps to copy. #1 and #5 bring the most installs for the least work.
- AI items (#4, #9, #10) raise Groq cost per user: keep them behind the existing caps and the rewarded-ad gate.

## Sources
- Google Play listings read 2026-10-17: [Adobe Acrobat Reader](https://play.google.com/store/apps/details?id=com.adobe.reader),
  [CamScanner](https://play.google.com/store/apps/details?id=com.intsig.camscanner),
  [WPS Office](https://play.google.com/store/apps/details?id=cn.wps.moffice_eng),
  [Adobe Scan](https://play.google.com/store/apps/details?id=com.adobe.scan.android),
  [PDF Reader – PDF Editor](https://play.google.com/store/apps/details?id=pdf.reader.pdfviewer.pdfeditor),
  [Document Reader – PDF Editor](https://play.google.com/store/apps/details?id=alldocumentreader.office.viewer.filereader),
  [iLovePDF](https://play.google.com/store/apps/details?id=com.ilovepdf.www),
  [Xodo](https://play.google.com/store/apps/details?id=com.xodo.pdf.reader),
  [Smallpdf](https://play.google.com/store/apps/details?id=com.smallpdf.app.android),
  [Play search "pdf reader"](https://play.google.com/store/search?q=pdf%20reader&c=apps).
- Microsoft Lens retirement: [TechRadar](https://www.techradar.com/pro/microsoft-is-killing-off-its-well-loved-lens-pdf-scanner-app-in-favor-of-ai),
  [Android Authority](https://www.androidauthority.com/microsoft-lens-app-phasing-out-3585594),
  [Neowin](https://www.neowin.net/news/microsoft-killing-its-free-highly-rated-document-scanner-app-soon-this-year).
- Google Drive scanner / Gemini: [Neowin](https://www.neowin.net/news/google-drive-adds-three-new-features-to-improve-document-scanning-on-android/),
  [AlternativeTo](https://alternativeto.net/news/2025/10/google-is-bringing-gemini-ai-to-drive-on-android-and-ios-for-easier-file-summarization/).
- Adobe mobile AI: [Adobe help](https://helpx.adobe.com/in_hi/acrobat/mobile/acrobat-ai/ai-features.html).
- Layout-preserving translation: [OpenL guide 2026](https://blog.openl.io/how-to-translate-a-scanned-pdf-in-2026/),
  [iLovePDF](https://www.ilovepdf.com/sw/blog/how-to-translate-your-pdfs-online).
- CamScanner Smart Erase: [CamScanner skill listing](https://clawhub.ai/camscanner-ai/skills/camscanner-image-erase-handwriting).
- All-files access policy: [Play Console help](https://support.google.com/googleplay/android-developer/answer/10467955),
  [Android developers](https://developer.android.com/training/data-storage/manage-all-files).
- Review complaints: [unitQ scorecard](https://unitq.com/unitq-scorecards/pdfreaderallpdfviewer),
  [Kimola PDFelement](https://kimola.com/reports/unlock-insights-with-our-pdfelement-user-feedback-analysis-app-store-ca-151386).
