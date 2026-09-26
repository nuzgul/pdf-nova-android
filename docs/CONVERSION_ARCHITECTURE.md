# Conversion architecture

```
OfficeConversionProvider  (capability(from, to) → Fidelity | null · convert(file, from, to))
├── LocalOfficeConversionProvider: on the phone, no upload
│     Office → PDF: ooxml.dart (read DOCX/XLSX/PPTX) + office_render.dart (pdf package)
│     PDF → Office: pdf_to_office.dart (PDFium reading) → pdf_layout.dart (layout) → ooxml.dart writers
└── CloudOfficeConversionProvider: Paperly Cloud, only after upload consent
      GET  /v1/convert/capabilities  → what the server can do (the app offers nothing else)
      POST /v1/convert?to=…          → Cloudflare Worker → Adobe PDF Services (createpdf / exportpdf)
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
| **PDF → DOCX** | on-device | **Editable text with its layout**: one Word page per PDF page (page size and margins, a new section when the size changes); paragraphs rebuilt from lines with font family (real name when common, else the closest generic), size, bold, italic, colour, alignment (left/centre/right/justified), indent, spacing before and line pitch; tables where words line up in columns; pictures in place (inline, their size); lines repeated on every page as a real Word header/footer with PAGE / NUMPAGES fields; Arabic paragraphs right-to-left; scanned pages through OCR. Approximated: multi-column text (tab-separated), text boxes, charts, vector drawings |
| **PDF → PPTX** | on-device | One slide per page. The page drawn **without its text** is the slide background (pictures, shapes, colours exactly as in the PDF) and every text line is an **editable text box** in place, with font, size, weight, colour. Scanned pages: picture only |
| PDF → XLSX | on-device | Tables found on the pages become cells (one sheet per page); amounts such as `1,234.50` or `$ 12` are real numbers; columns sized to content. No tables → a clear message |
| DOC, XLS, PPT, RTF → PDF | Paperly Cloud | Adobe PDF Services "Create PDF" |
| PDF → DOCX/XLSX/PPTX, high fidelity | Paperly Cloud | Adobe PDF Services "Export PDF" (Adobe's own converter: best for complex layouts, columns, scanned pages) |

The on-device converters are honest about their limits: the note under the target shows what is kept. The
cloud option appears only when `GET /v1/convert/capabilities` says the server can do that conversion, and it
always asks for consent before the first upload (Settings can revoke it).

## Paperly Cloud conversion: what to configure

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
