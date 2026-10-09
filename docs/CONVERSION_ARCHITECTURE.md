# Conversion architecture

```
OfficeConversionProvider  (capability(from, to) → Fidelity | null · convert(file, from, to))
├── LocalOfficeConversionProvider: on the phone, no upload
│     Office → PDF: ooxml.dart (read DOCX/XLSX/PPTX) + office_render.dart (pdf package)
│     PDF → Office: pdf_to_office.dart (PDFium reading) → pdf_layout.dart (layout) → ooxml.dart writers
└── CloudOfficeConversionProvider: PDF NOVA Cloud, only after upload consent
      GET  /v1/convert/capabilities  → what the server can do (the app offers nothing else)
      POST /v1/convert?to=…          → Cloudflare Worker → Gotenberg/LibreOffice (Office → PDF, self-hosted)
                                                          → Adobe PDF Services (PDF → Office; Office → PDF without Gotenberg)
```

`lib/core/conversion/conversion_provider.dart` · `pdf_to_office.dart` · `pdf_layout.dart` · `ooxml.dart` ·
`office_render.dart` · UI: `lib/features/conversion/web_office_screens.dart` (`OfficeConvertScreen`) ·
server: `backend/worker/src/index.ts`.

## What each direction does

| From → To | Where | What's kept (shown before converting) |
|---|---|---|
| DOCX → PDF | on-device | Page size, margins and orientation per section; headers/footers with page numbers; fonts through metric-compatible bundled faces (Arial → Liberation Sans, Calibri → Carlito, Cambria → Caladea, Georgia → Gelasio …) with the Office fonts' own line metrics; sizes, bold/italic/underline, colours, highlight, superscript/subscript; alignment, indents, spacing, multiple / exact line spacing; bullets and numbering; tables (grid widths, merged cells, shading, borders); inline and anchored PNG/JPEG pictures, text boxes; text columns (Word's flow: no balancing before a next-page break, widow/orphan control); **footnotes** (superscript marks, notes at the bottom of the page the reference lands on under Word's 2 in rule, numbering format from settings) and **endnotes** (at the document end, lower-roman by default); **charts** from the chart part's cached values (bar/column clustered and stacked, line, pie, doughnut with series colours, axis labels, legend, title; any other type becomes a labelled placeholder box); **SmartArt** from the drawing part Office saves with it (shapes, arrows, text); Arabic shaped, right-to-left, embedded LTR words keep their spaces. QA vs Word's own PDF (NCC at 50 dpi): text styles 0.81, table + picture 0.91, two columns 0.77, notes + charts + SmartArt 0.94. Not reproduced: hyphenation, kerning, custom tab stops, comments, chartex charts (2016+ waterfall/treemap: placeholder), EMF/WMF pictures; Arabic is set in Noto Sans Arabic ExtraCondensed (OFL, `assets/fonts/NotoSansArabic-ExtraCondensed.ttf`, the variable font's wdth 62.5 / wght 400 instance, `officeArabicAsset`): lines come out within ~1-2 % of Word's Arial Arabic (Noto Naskh was ~8-10 % wider, every other sans OFL face 13-25 % wider) and the Arabic line pitch is the document font's, as in Word; glyphs are taller and heavier than Arial's; Noto Naskh stays for the editor and the OCR layer; glyph shapes differ where the bundled face is only metric-compatible |
| XLSX → PDF | on-device | One or more pages per sheet: paper size, orientation, margins (Excel defaults 0.7 / 0.75 / 0.3 in), scale and fit-to-page (a whole percentage, as Excel picks it), horizontal / vertical centring from the sheet's page setup; **Excel's printed geometry**: column widths from the Normal font's max digit width at 600 dpi (28 chars → 157.95 pt, exactly Excel's PDF), row heights at the print pitch (15 pt → 14.52); merged cells, number formats as Excel shows them (dates, %, thousands, currency, [Red] sections), fonts, fills, borders, alignment, cell padding, wrap, long text spilling into empty cells, print titles, header/footer. A sheet without page setup prints A4 portrait (Excel uses the printer's default instead). QA vs Excel's PDF: A4 print sheet 0.89 (median offset 1.1 pt), invoice 0.84; 13×13 grid 0.13: its page setup asks for Letter (no paperSize), and the A4-only printer driver shrinks it to 95 % and shifts it ~40 pt, which no file field describes. Not reproduced: formulas without a cached value (shown empty), conditional formatting, charts, pictures, rich text inside a cell |
| PPTX → PDF | on-device | One page per slide at the deck's size: master/layout/slide inheritance, backgrounds, shapes (rect, rounded, ellipse, lines, arrows, chevrons) with fills and outlines, positioned text boxes with fonts, sizes, colours (shape-style text colour), bullets and anchoring, pictures (with crop), tables (spans, fills, borders, "Medium Style 2"), charts (bar/column, line, pie, doughnut from cached values; other types a labelled placeholder) and SmartArt (its drawing part), Arabic. QA vs PowerPoint's PDF: 0.96–0.97; line chart + SmartArt deck 0.72 (Aptos is set in Liberation Sans, ~4 % wider, so one SmartArt word wraps; chart labels within ~3–6 pt). |
| **PDF → DOCX** | on-device | **Editable text in the PDF's layout**: one Word page per PDF page (page size and margins, a new section when the size changes). Text is read character by character, so text a PDF wrote as one object across columns lands where it is drawn. Paragraphs rebuilt from lines with font family (real name when common, else the closest generic), size, bold, italic, colour, alignment, indent, tab stops and line pitch, each placed at its PDF height. **Coloured areas, outlines, rules and table borders** become Word shapes anchored behind the text; **tables** use the PDF's own column positions and row heights, with right-aligned amount columns and each cell's font/size/weight/colour; **pictures** keep their transparency (signatures, stamps), overlapping or full-page pictures stay in place behind the text; **side-by-side blocks** (address beside invoice details, bank lines beside a stamp) stay side by side in borderless text boxes; repeated lines become a real Word header/footer with PAGE / NUMPAGES fields; Arabic right-to-left; scanned pages through OCR. Not redrawn: curves (charts, vector logos) |
| **PDF → PPTX** | on-device | One slide per page. The page drawn **without its text** is the slide background (pictures, shapes, colours exactly as in the PDF) and every text line is an **editable text box** in place, with font, size, weight, colour. Scanned pages: picture only |
| PDF → XLSX | on-device | The same tables as the Word conversion become cells (one sheet per page), header rows in bold; amounts such as `1,234.50`, `$ 12`, `315,00 €` or `1 200,50` are real numbers; columns sized to content. No tables → a clear message |
| DOC, XLS, PPT, RTF, ODT, ODS, ODP → PDF | PDF NOVA Cloud | Gotenberg (LibreOffice) when `GOTENBERG_URL` is set, else Adobe PDF Services "Create PDF" |
| PDF → DOCX/XLSX/PPTX, high fidelity | PDF NOVA Cloud | Adobe PDF Services "Export PDF" (Adobe's own converter: best for complex layouts, columns, scanned pages) |

The on-device converters are honest about their limits: the note under the target shows what is kept. The
cloud option appears only when `GET /v1/convert/capabilities` says the server can do that conversion, and it
always asks for consent before the first upload (Settings can revoke it).

## Options compared (re-evaluated 2026-10-02)

Scope: a public, proprietary Android app with many users; prefer free / open / self-hosted; the backend is a Cloudflare
Worker plus an optional VPS/Docker host. Legend: CFW = callable from a Cloudflare Worker (plain HTTPS REST); VPS = needs a
Linux box or Docker you run. Fidelity numbers are the only independent measurements found (pdf4.dev, 2026); every other
fidelity statement is a vendor claim.

### Independent fidelity data (only one found with numbers)

pdf4.dev, "Best PDF-to-Word converters 2026: tested on real documents" (2026-05-31), 5 PDFs (invoice w/ tables, 6-page contract,
scientific paper, scanned letter, multi-column newsletter), 5 criteria x 5 docs x 5 pts = 125:

| Tool | Text | Layout | Tables | Equations | Images | Total |
|---|---|---|---|---|---|---|
| Adobe Acrobat (same engine as PDF Services Export PDF) | 24 | 22 | 22 | 18 | 21 | 107 |
| ABBYY FineReader | 24 | 21 | 20 | 21 | 20 | 106 |
| pdf2docx (PyMuPDF, AGPL) | 23 | 21 | 22 | 8 | 19 | 93 |
| LibreOffice headless (writer_pdf_import) | 22 | 18 | 16 | 4 | 17 | 77 |
| Google Docs | 21 | 14 | 12 | 6 | 13 | 66 |

Same site, "Open source PDF to Word converters: 5 tools tested" (2026-07-13): LibreOffice = best no-code result, pdf2docx = best
scripted result; LibreOffice "sometimes flattens multi-column tables into single columns". No independent numbers exist for
ONLYOFFICE, Nutrient, ConvertAPI, CloudConvert, Aspose, Apryse, Foxit; their fidelity claims below are vendor claims.

### Matrix

| Engine | Directions | Editable-text fidelity | Licence / legal for proprietary app | Runs where | Price | Quota / rate limit | Privacy / retention | Integration effort |
|---|---|---|---|---|---|---|---|---|
| **Gotenberg 8 + LibreOffice** | Office/ODF/HTML/images -> PDF only (`POST /forms/libreoffice/convert`; no DOCX/XLSX/PPTX output route) | Office->PDF: high; fonts must be installed or pagination shifts (install Carlito/Caladea/Liberation for Calibri/Cambria/Arial metrics) | Gotenberg MIT, LibreOffice MPL-2.0: safe | VPS/Docker (1 LibreOffice instance per container, serialised; restarts every 10 jobs; 2-4 GB RAM for concurrency). NOT on a Worker. Could run in **Cloudflare Containers** (standard-1 = 1/2 vCPU, 4 GiB; Workers Paid $5/mo includes 25 GiB-h + 375 vCPU-min, then $0.0000025/GiB-s, $0.00002/vCPU-s) | $0/doc; VPS EUR 5-15/mo | none; throughput ~1 job/s per container | your server, nothing leaves it | low: already wired (`GOTENBERG_URL`) |
| **LibreOffice headless direct** (`soffice --headless --infilter="writer_pdf_import" --convert-to docx`) | PDF->DOCX/ODT/RTF (Writer filter: flowing paragraphs, simple tables); PDF->PPTX via `impress_pdf_import` (text box per line); PDF->XLSX: not meaningful (opens in Draw) | 77/125 independent; single-column OK, multi-column/tables weak, equations lost. 25.8/26.2 release notes: PDF 2.0 export, encrypted hybrid-PDF import, PDF/A-4; NO improvement to text PDF import | MPL-2.0: safe | VPS/Docker (own tiny HTTP wrapper, ~30 lines, or Stirling-PDF GPL-3 which is only a wrapper you call over HTTP) | $0/doc | none | your server | small: a Flask/Go wrapper or `unoserver`; reuse the Gotenberg box |
| **Collabora Online / CODE** | `POST /cool/convert-to/<fmt>`; Writer outputs docx/odt/rtf/pdf; Calc xlsx; Impress pptx; PDF input opens in Draw (same engine/limits as LibreOffice) | = LibreOffice | MPL-2.0 (CODE free; support contracts commercial): safe | Docker, ~2 GB | $0 (CODE) | none | your server | medium (WOPI not needed for convert-to) |
| **ONLYOFFICE Docs** (Community 9.4) | DOCX/XLSX/PPTX->PDF; **PDF->DOCX/ODT/RTF/TXT/MD only; PDF->XLSX and PDF->PPTX NOT in the conversion table** (checked 2026-10) | Good for text documents (vendor); no independent score | **AGPL-3.0** Community; Developer Edition $3,500/yr (20 connections) or $8,918/yr (250) for commercial without AGPL | Docker, >= 4 GB RAM | $0 + AGPL obligations, or $3.5k+/yr | none | your server | medium |
| **Adobe PDF Services API** | all: Create PDF (Office->PDF via Adobe's engine), Export PDF (PDF->DOCX/XLSX/PPTX/RTF), OCR | **107/125 best measured**; tables 99% cell alignment (lazy-pdf test) | commercial ToS; free tier may be used commercially within quota (Developer Terms) | Adobe cloud (CFW: yes, REST + OAuth client-credentials; already wired) | **500 Document Transactions/mo free**, then **$0.05/transaction** (1 transaction = 1 call up to 50 pages; +1 per extra 50 pages); volume discounts via sales | 25 RPM free tier, 100 RPM enterprise; 100 MB/file | files kept max 24 h in AWS us-east (or EU region), deletable immediately via DELETE asset (Worker already does) | done |
| **Nutrient DWS Processor API** (ex-PSPDFKit) | PDF->DOCX/XLSX/PPTX, Office->PDF, OCR, 1 credit per document regardless of pages | vendor claims only | commercial SaaS; free tier output watermarked | cloud REST (CFW: yes) | free 50 credits/mo (watermarked); Starter $75/1,000; Growth $275/5,000; Pro $445/10,000 | per plan | not stated on pricing page | low (multipart POST) |
| **Nutrient Document Engine** (self-hosted) | PDF<->Office, OCR | same engine as DWS | commercial annual licence; third-party estimates $25k-40k/yr entry | Docker | quote | - | your server | medium |
| **Apryse (PDFTron) Server SDK + Structured Output module** | PDF->DOCX/XLSX/PPTX (Structured Output, desktop/server only, NOT Android/iOS); Office->PDF built in | vendor claims strong; no independent score | commercial, quote-only, reported $10k+/yr | VPS (native module) | quote | - | your server | medium-high |
| **Aspose.Words/Cells/Slides Cloud** | all directions | vendor claims; no independent | commercial | cloud REST (CFW: yes) | 150 calls/mo free; next 1,000 flat $30; then $0.09 -> $0.07 -> $0.05/call tiers | per plan | Aspose storage; retention not verified | low |
| **Aspose on-prem** | all | - | perpetual $1,199 (1 dev, 1 location) to $3,597 OEM per product; metered from $1,999/mo | VPS (.NET/Java) | see left | - | your server | medium |
| **ConvertAPI** | all directions (engine undisclosed; MS-Office-based for Office->PDF per vendor) | vendor claims | commercial | cloud REST (CFW: yes) | 250 free sign-up; Developer $12/mo 1,000 conv; Startup $39 5,000; Growth $129 15,000; Business $399 50,000 | concurrency 1-4 | files auto-deleted after processing; log retention 2 mo | low |
| **CloudConvert** | all (uses LibreOffice/other OSS engines internally for Office) | ~LibreOffice | commercial | cloud REST (CFW: yes) | 10 conversions/day free; subscription from ~$8/1,000 credits; PDF->Office = min 2 credits + 1/minute | 5 concurrent free | DPA offered | low |
| **iLoveAPI (iLovePDF)** | Office->PDF (`officepdf`); PDF->Word exists in the product, credit cost not published on pricing page | consumer-grade (likely LibreOffice-based for Office) | commercial | cloud REST (CFW: yes) | 2,500 free credits/mo; from EUR 20/mo | per tier (headers) | files deleted after task | low |
| **PDF.co** | PDF->DOCX etc. | unknown | commercial | cloud REST | Basic $8.99/mo 16,500 credits; 1-5 credits per call (+ per page for some) | per plan | links expire 60 min | low |
| **Foxit Cloud API** | PDF Services incl. conversion, 1 credit per call | Foxit's own engine (Conversion SDK, launched 2023) | commercial | cloud REST | free 500 credits/yr; Startup $1,750/yr 5,000; Business $4,500/yr 15,000; SDK ~$3,000/platform/yr | per plan | not verified | low |
| **pdf2docx / pdf2docx-plus 0.6.10 (2026-06)** | PDF->DOCX only | 93/125 independent (best free) | code MIT but **PyMuPDF AGPL-3.0** (commercial licence from Artifex, quote); pypdfium2 port only "planned" | Python VPS | $0 + AGPL or Artifex licence | none | your server | low-medium (REST server included) |
| **Docling** (IBM, 68k stars) | PDF/DOCX/... -> Markdown/HTML/JSON/LaTeX; **no DOCX/XLSX/PPTX output** | n/a for Office output | MIT | VPS (Python, GPU optional) | $0 | - | - | not applicable |
| **Marker** (40k stars) | -> Markdown/JSON/HTML; **no DOCX output** | n/a | code Apache-2.0, **model weights RAIL-M: free only under $5M revenue/funding** | VPS/GPU | $0 / licence | - | - | not applicable |
| **pdfplumber / pdfminer.six / pypdf / pypdfium2** | text/table extraction only; no DOCX writer | building blocks only | MIT / MIT / BSD / Apache+BSD | VPS | $0 | - | - | you write the DOCX layout yourself = what the on-device Dart code already does |
| **Microsoft Graph** | `GET /drive/items/{id}/content?format=pdf` Office->PDF only; **PDF->DOCX returns 406** | Office->PDF: real Office rendering | needs M365 tenant + OneDrive storage of user files | cloud (CFW: yes) | included in M365 | Graph throttling | user files land in OneDrive | high (auth, upload, delete) |
| GitHub "pdf2office"-style, >=500 stars, permissive | none found except pdf2docx (3.5k, MIT-but-AGPL-dep). MiniPdf (497 stars, Apache-2.0) is Office->PDF only. Stirling-PDF (GPL-3, wraps LibreOffice) | - | - | - | - | - | - | - |

### WASM / Worker-only DOCX->PDF with real fonts

| Project | Engine | Formats | Fonts | Licence | Maturity | Verdict |
|---|---|---|---|---|---|---|
| fforres/docx-to-pdf-wasm | Rust `rdocx` | DOCX only | 12 bundled Liberation faces, Latin subset, alias table Calibri->Carlito-like metrics NOT exact; no custom font API | MIT (fonts OFL) | 2 stars; 50-doc corpus "0.98 recall vs LibreOffice"; no footnotes, track-changes flaky; 1 MiB gz; 1 page 50 ms, 468 pages 3.7 s on Workers | demo-grade |
| developer0hye/office2pdf | Typst (Rust) | DOCX/XLSX/PPTX | extracts embedded fonts from the file; accepts caller-provided TTF/OTF/TTC bytes; optional CJK pack | Apache-2.0 | 132 stars, 103 open issues, active | most promising Worker fallback; Typst layout != Word pagination |
| openooxml/betteroffice | own Rust OOXML layout engine | DOCX/XLSX/PPTX render | TBD | Apache-2.0 | 208 stars, early | watch |
| Cloudflare Browser Rendering | Chromium | HTML->PDF only | web fonts | - | - | would need DOCX->HTML first (loses pagination) |

Conclusion: no WASM engine reaches LibreOffice/Word pagination fidelity with Office fonts in 2026. Cloudflare Containers can run Gotenberg
itself (standard-1, 4 GiB) so "stay on Cloudflare" is possible without WASM.

### Cost of PDF->Office per month (list prices, 1 doc <= 50 pages)

| Path | 1k | 10k | 100k | notes |
|---|---|---|---|---|
| On-device (current Dart) | $0 | $0 | $0 | fidelity limited (no curves, OCR for scans) |
| LibreOffice writer_pdf_import self-hosted | ~EUR 10 VPS | ~EUR 10-30 (2 containers) | ~EUR 60-150 (several containers) | 77/125; DOCX (+PPTX via Impress) only |
| Adobe PDF Services | $25 (500 free + 500 x $0.05) | $475 | $4,975 (discounts negotiable) | 107/125 |
| Nutrient DWS | $75 | $445 | ~$4,450 / custom | watermark on free tier |
| ConvertAPI | $12 | $99-129 | ~$600-800 (2x Business) or enterprise | engine undisclosed |
| Aspose Cloud | $30 | ~$840 | ~$5,400 | |
| CloudConvert | ~$20-25 | ~$200-250 | ~$2,000 | LibreOffice-class output |
| Foxit Cloud | ~$375/mo-equiv ($4,500/yr plan) | enterprise | enterprise | |
| pdf2docx + Artifex PyMuPDF licence | quote | quote | quote | 93/125 |
| ONLYOFFICE Developer Edition | $292/mo-equiv ($3,500/yr) | same | same (connection-limited) | DOCX only |


**AGPL warning.** ONLYOFFICE Docs (Community) and PyMuPDF (the engine under pdf2docx) are AGPL-3.0. Running them unmodified
as a separate server that the app calls over HTTP does not make the Play Store app a derivative work, but you then must
follow the AGPL for that server (offer its source, including any changes, to users who interact with it over the network)
and many companies' legal policies forbid AGPL components. Don't embed either in the app. The alternative is their paid
commercial licences (ONLYOFFICE Developer Edition from $3,500/yr; Artifex quote for PyMuPDF).

**Conclusion.** There is still no free, unlimited, high-fidelity *PDF → Office* engine: the self-hostable free ones either
can't do it well (LibreOffice 77/125, DOCX/PPTX only) or are AGPL (ONLYOFFICE, pdf2docx/PyMuPDF). Adobe PDF Services is
the best measured engine (107/125) with 500 free transactions a month, then $0.05 each. For *Office → PDF* the free,
MPL/MIT Gotenberg + LibreOffice is the right engine and can run on a small VPS or in Cloudflare Containers.

### Recommended tiered set-up

| Tier | Direction | Engine | Why |
|---|---|---|---|
| 1 (default, always) | everything | **On-device** (`LocalOfficeConversionProvider`) | free, unlimited, private, nothing to host; honest fidelity note shown before converting; measured with the visual-QA harness (docs/VISUAL_QA.md, "Conversion fidelity") |
| 2 (self-hosted, free) | Office/ODF → PDF, incl. .doc/.xls/.ppt/.odt | **Gotenberg 8 + LibreOffice** behind the Worker | MPL-2.0/MIT, no quota, real LibreOffice pagination; install Carlito/Caladea/Liberation in the container so Calibri/Cambria/Arial metrics match Word |
| 3 (paid, best fidelity) | PDF → DOCX/XLSX/PPTX, and Office → PDF when Gotenberg is down | **Adobe PDF Services** | 107/125 independent score; 500/month free then $0.05/transaction; files deleted immediately by the Worker. Offer as a Pro feature if the free quota is exceeded |

Tier 2 and 3 are only offered when `GET /v1/convert/capabilities` says the server has them; without the secrets below the
app shows "PDF NOVA Cloud is not configured in this build" and converts on-device only.

**Secrets to provide (Cloudflare Worker, `cd backend/worker`, never in the app):**

| Secret | Tier | Value |
|---|---|---|
| `GOTENBERG_URL` | 2 | the HTTPS origin of your Gotenberg container, e.g. `https://convert.example.com` |
| `GOTENBERG_USER` / `GOTENBERG_PASSWORD` | 2 | the basic-auth pair you started Gotenberg with (`--api-enable-basic-auth`) |
| `ADOBE_CLIENT_ID` / `ADOBE_CLIENT_SECRET` | 3 | OAuth server-to-server credentials from the Adobe "PDF Services API" project |
| `ADOBE_REGION` (optional var) | 3 | `eu` to process in Adobe's EU region |

Deploy: `npx wrangler secret put <NAME>` for each, then `npx wrangler deploy`; the app must be built with
`--dart-define=PDFNOVA_API_BASE_URL=https://<worker>` (otherwise `FeatureFlags.enableCloudConversion` is false and the
capabilities are never asked). Step-by-step below.

### Sources
- pdf4.dev/blog/pdf-to-word-converters-comparison-2026 ; pdf4.dev/blog/open-source-pdf-to-word-converters
- developer.adobe.com/document-services/docs/overview/limits ; .../pricing/pdf-services-api ; .../pdf-extract-api/dcserviceslicensing ; .../docs/overview/security
- api.onlyoffice.com/docs/docs-api/additional-api/conversion-api/conversion-tables ; github ONLYOFFICE/DocumentServer CHANGELOG (9.1: PDF->TXT; 9.3: embedded-font PDF edit); onlyoffice.com/developer-edition-prices
- gotenberg.dev/docs/convert-with-libreoffice/convert-to-pdf ; gotenberg.dev/docs/configuration ; github gotenberg issues #892, discussion #1241
- whatsnew.libreoffice.org/25.8 ; omgubuntu 25.8 / 26.2 articles
- collaboraonline.com/document-conversion ; forum.collaboraonline.com convert-to threads
- nutrient.io/api/pricing/processor-api ; nutrient.io/api/pdf-to-office-api ; nutrient.io/sdk/document-engine ; vendr.com/marketplace/pspdfkit
- docs.apryse.com/core/guides/features/office/convert-to-office (search snippets); docs.apryse.com/android/guides/conversion/pdf-to-word-a
- purchase.aspose.com/pricing/words/net ; docs.aspose.cloud/cells/pricing-plan
- convertapi.com/prices ; cloudconvert.com/pricing ; iloveapi.com/pricing ; pdf.co/pricing ; app.developer-api.foxit.com/pricing
- pypi.org/project/pdf2docx-plus ; github ArtifexSoftware/pdf2docx ; github datalab-to/marker ; docling docs supported_formats
- learn.microsoft.com Q&A "Graph API - Docx to Pdf Conversion" (PDF->DOCX 406)
- github fforres/cloudflare-worker-docx-to-pdf-wasm ; github developer0hye/office2pdf ; github openooxml/betteroffice ; developers.cloudflare.com/containers/pricing

## PDF NOVA Cloud conversion: what to configure

### Gotenberg (LibreOffice), for Office → PDF
1. Run it (any Docker host; HTTPS in front, e.g. Caddy or a cloud load balancer):
   ```
   docker run -d --restart unless-stopped -p 3000:3000 gotenberg/gotenberg:8 gotenberg \
     --api-enable-basic-auth --api-timeout=90s
   # with GOTENBERG_API_BASIC_AUTH_USERNAME / GOTENBERG_API_BASIC_AUTH_PASSWORD set in the environment
   ```
2. Tell the Worker (secrets, never in the app):
   ```
   cd backend/worker
   npx wrangler secret put GOTENBERG_URL        # e.g. https://convert.example.com
   npx wrangler secret put GOTENBERG_USER
   npx wrangler secret put GOTENBERG_PASSWORD
   npx wrangler deploy
   ```
3. Check `GET https://<worker>/v1/convert/capabilities`: `toPdf` lists doc, docx, xls, xlsx, ppt, pptx, rtf, odt,
   ods, odp and `engine` contains `gotenberg-libreoffice`.

### Adobe PDF Services, for PDF → Office (and Office → PDF without Gotenberg)

The Worker converts through **Adobe PDF Services API** (REST). Free tier: **500 document transactions per month**,
no credit card (developer.adobe.com/document-services/pricing/main).

1. Create credentials: <https://acrobatservices.adobe.com/dc-integration-creation-app-cdn/main.html> →
   "PDF Services API" → you get a **Client ID** and a **Client secret** (OAuth server-to-server).
2. Store them as Worker secrets (never in the app):
   ```
   cd backend/worker
   npx wrangler secret put ADOBE_CLIENT_ID
   npx wrangler secret put ADOBE_CLIENT_SECRET
   ```
   Optional: `ADOBE_REGION=eu` (wrangler.jsonc `vars`) to process files in Adobe's EU region.
3. Deploy: `npx wrangler deploy`. Check: `GET https://<worker>/v1/convert/capabilities` returns
   `{"toPdf":["doc","docx",…],"fromPdf":["docx","xlsx","pptx"],…}`.

Nothing changes in the app: the next time the conversion screen opens it sees the capabilities and offers
"PDF NOVA Cloud · high fidelity" next to "On device".

How the Worker runs a job: token (`POST /token`, cached per isolate) → `POST /assets` (mediaType) → `PUT` the
file to the returned `uploadUri` → `POST /operation/exportpdf {assetID, targetFormat}` or
`/operation/createpdf {assetID}` → poll the `Location` URL until `status: done` → download `asset.downloadUri` →
`DELETE /assets/{id}` for the input and the result. Limits on the Workers free plan: 50 outbound requests per
call (≤ 40 polls, about 100 s), 10 ms CPU (multipart parsing of very large files may need the paid plan),
request bodies up to 100 MB (the Worker caps at `MAX_CONVERT_BYTES`, 50 MB).

## Safety

- On-device conversions never upload. Cloud conversions ask for consent once (revocable in Settings), upload
  only the chosen file, and the Worker deletes Adobe's copies as soon as the result is downloaded.
- Password-protected PDFs are unlocked on-device for local conversions; the cloud path refuses them rather than
  uploading a password.

## Validation

- `test/core/pdf_layout_test.dart`: fonts, lines, paragraphs (centred, justified, hyphenation, spacing), tables,
  running headers/footers with fields; the DOCX and PPTX packages are checked part by part (well-formed XML, every
  relationship target and content type present) and read back.
- `test/core/ooxml_test.dart`: Office readers and the XLSX writer.
- `integration_test/engine_test.dart` (device): PDF → DOCX keeps the table as a table, the title size and the A4
  page; PDF → PPTX keeps editable text over the page picture.
- Word acceptance test (Windows, Word 16 via COM): a Word document exported to PDF, converted back to DOCX on the
  device, opened in Word, edited and saved, then compared page by page with the original (docs/TEST_REPORT.md).

## Round 6 measurements (2026-10-03)

On-device converter on the 10 fixtures of `test_assets/conversion`, against Office 16's own PDF of each file
(`test/e2e/create_convert_e2e_test.dart`, words of the Office PDF found in ours; `test/core/conversion_visual_test.dart`
with `OFFICE_QA_DIR`, Office COM render-back + `tool/conversion_qa/compare.py`, NCC at 50 dpi):

| Direction | Words found | NCC vs Office | Notes |
|---|---|---|---|
| DOCX → PDF | 97–100 % | 0.77–0.94 | page count and sizes equal; pictures kept |
| PPTX → PDF | 93.8–100 % | 0.72–0.97 | chart types without a renderer become labelled placeholders |
| XLSX → PDF | 100 % | 0.84–0.89 (grid 0.28, was 0.13) | default column width fixed this round (49.15 pt vs Excel's 49.06, was 51.55); xlsx_grid: Excel printed the table ~41 pt further right (centred) although the file asks for neither centring nor that margin; xlsx_invoice has no page setup, Excel printed it landscape (PC default) |
| PDF → DOCX → Word | 95.5–100 % | 0.40–0.92 | editable text, tables, pictures; charts become pictures/shapes; mixed page sizes fixed this round |
| PDF → PPTX → PowerPoint | 100 % | 0.96–0.99 | page graphics as slide picture + editable text |
| PDF → XLSX → Excel | 89.7–100 % | 0.19–0.21 | cell data with numbers as numbers ("basic", layout not reproduced) |

Report and side-by-side images: session scratchpad `r6/office_qa/report.md`.
