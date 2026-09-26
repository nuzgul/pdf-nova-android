# Conversion architecture

```
OfficeConversionProvider  (capability(from, to) → Fidelity | null · convert(file, from, to))
├── LocalOfficeConversionProvider: on the phone, no upload
│     Office → PDF: ooxml.dart (read DOCX/XLSX/PPTX) + office_render.dart (pdf package)
│     PDF → Office: pdf_to_office.dart (PDFium reading) → pdf_layout.dart (layout) → ooxml.dart writers
└── CloudOfficeConversionProvider: Paperly Cloud, only after upload consent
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
| DOCX → PDF | on-device | Paragraphs, headings, bold/italic, bullets, tables, PNG/JPEG pictures, page breaks, Arabic. Not exact fonts, columns, text boxes, charts |
| XLSX → PDF | on-device | Each sheet as a table (≤ 2,000 rows × 40 columns), cached values |
| PPTX → PDF | on-device | One page per slide: title, text, tables, pictures (not positions/themes) |
| **PDF → DOCX** | on-device | **Editable text in the PDF's layout**: one Word page per PDF page (page size and margins, a new section when the size changes). Text is read character by character, so text a PDF wrote as one object across columns lands where it is drawn. Paragraphs rebuilt from lines with font family (real name when common, else the closest generic), size, bold, italic, colour, alignment, indent, tab stops and line pitch, each placed at its PDF height. **Coloured areas, outlines, rules and table borders** become Word shapes anchored behind the text; **tables** use the PDF's own column positions and row heights, with right-aligned amount columns and each cell's font/size/weight/colour; **pictures** keep their transparency (signatures, stamps), overlapping or full-page pictures stay in place behind the text; **side-by-side blocks** (address beside invoice details, bank lines beside a stamp) stay side by side in borderless text boxes; repeated lines become a real Word header/footer with PAGE / NUMPAGES fields; Arabic right-to-left; scanned pages through OCR. Not redrawn: curves (charts, vector logos) |
| **PDF → PPTX** | on-device | One slide per page. The page drawn **without its text** is the slide background (pictures, shapes, colours exactly as in the PDF) and every text line is an **editable text box** in place, with font, size, weight, colour. Scanned pages: picture only |
| PDF → XLSX | on-device | The same tables as the Word conversion become cells (one sheet per page), header rows in bold; amounts such as `1,234.50`, `$ 12`, `315,00 €` or `1 200,50` are real numbers; columns sized to content. No tables → a clear message |
| DOC, XLS, PPT, RTF, ODT, ODS, ODP → PDF | Paperly Cloud | Gotenberg (LibreOffice) when `GOTENBERG_URL` is set, else Adobe PDF Services "Create PDF" |
| PDF → DOCX/XLSX/PPTX, high fidelity | Paperly Cloud | Adobe PDF Services "Export PDF" (Adobe's own converter: best for complex layouts, columns, scanned pages) |

The on-device converters are honest about their limits: the note under the target shows what is kept. The
cloud option appears only when `GET /v1/convert/capabilities` says the server can do that conversion, and it
always asks for consent before the first upload (Settings can revoke it).

## Options compared (2026-09-26)

What was evaluated for a public app with many users, preferring free / open-source / self-hosted without a
per-document quota:

| Option | Office → PDF | PDF → DOCX / XLSX / PPTX | Layout fidelity | Editable output | Runs on | Licence | Cost | Scales |
|---|---|---|---|---|---|---|---|---|
| **Paperly on-device (this code)** | DOCX/XLSX/PPTX, basic layout | all three | high for digital PDFs (colours, rules, tables, positions, fonts); no curves; scans via OCR | yes: paragraphs, real tables, shapes | the user's phone | our own code (PDFium BSD, Syncfusion community licence already in use) | free, unlimited | yes: each phone does its own work, no server |
| **LibreOffice headless** (via **Gotenberg**, an HTTP wrapper) | all Office + OpenDocument formats, **high fidelity** | poor: PDFs open as drawings, every line a separate text frame | Office → PDF: excellent | PDF → Office: technically, but frame-per-line | Docker container, ~1–2 GB RAM per worker; not on Cloudflare Workers | LibreOffice **MPL-2.0**, Gotenberg **MIT**: safe for a proprietary app | server only (a small VPS ≈ €5–15/month, or Cloud Run pay-per-use) | horizontally, add containers |
| **ONLYOFFICE Docs** (Community, conversion API) | all Office formats, high fidelity | **PDF → DOCX only** (no PDF → XLSX/PPTX) | good | yes | Docker, ≥ 4 GB RAM | **AGPL-3.0**: see warning below | server only | yes, heavier |
| **pdf2docx** (Python) | – | PDF → DOCX only | good for simple/medium layouts; unmaintained since relicensing | yes | Python server | pdf2docx **MIT**, but it depends on **PyMuPDF: AGPL-3.0** (or a paid Artifex licence) | server only | yes |
| **Adobe PDF Services** | all | all three | best available (Adobe's own engine, complex layouts, scans) | yes | Adobe's cloud | commercial terms | **500 documents/month free**, then paid | yes (quota) |
| Aspose / ConvertAPI / CloudConvert | all | all three | high | yes | vendor cloud or licensed library | commercial | paid per document or per licence | yes |

**AGPL warning.** ONLYOFFICE Docs and PyMuPDF are AGPL-3.0. Running them unmodified as a separate server
that the app calls over HTTP does not make the Play Store app a derivative work, but you then must follow the AGPL
for that server (offer its source, including any changes, to users who interact with it over the network) and
many companies' legal policies forbid AGPL components. Don't embed either in the app. The alternative is their
paid commercial licences.

**Conclusion: there is no free, unlimited, high-fidelity *PDF → Office* service.** The free engines that can be
self-hosted either can't do it well (LibreOffice) or are AGPL (ONLYOFFICE, PyMuPDF-based). Adobe is the best but is
limited to 500/month on the free tier.

**Recommended set-up**
1. **PDF → Word / Excel / PowerPoint: Paperly on-device** (default). Free, unlimited, private, nothing to host,
   and since this pass it keeps colours, rules, tables, positions and transparency (acceptance: the Kachouri invoice
   converts to an editable DOCX that matches the PDF in Word; see docs/TEST_REPORT.md).
2. **Office → PDF, including .doc/.xls/.ppt/.odt: Gotenberg (LibreOffice)** on a small server you control. Free
   software, no quota, MPL/MIT licences. Set `GOTENBERG_URL` (+ basic-auth user/password) as Worker secrets.
3. **Optional "high fidelity" PDF → Office: Adobe PDF Services**, for complex documents and scans. Free up to 500
   documents a month; beyond that it costs money, so offer it as a Pro feature if you enable it.

## Paperly Cloud conversion: what to configure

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
"Paperly Cloud · high fidelity" next to "On device".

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
