# Conversion architecture

```
DocumentConversionProvider  (capability(from, to) → Fidelity | null · convert(file, from, to))
├── LocalDocumentConversionProvider: on the phone, no upload
│     ooxml.dart (read DOCX/XLSX/PPTX, write DOCX/XLSX/PPTX) + office_render.dart (pdf package)
└── RemoteDocumentConversionProvider: Paperly Cloud, only after upload consent
      POST /v1/convert?to=pdf → backend → Gotenberg (LibreOffice)
```

`lib/core/conversion/conversion_provider.dart` · `ooxml.dart` · `office_render.dart` ·
UI: `lib/features/conversion/web_office_screens.dart` (`OfficeConvertScreen`).

## What each direction does

| From → To | Where | Fidelity (shown before converting) | What's kept |
|---|---|---|---|
| DOCX → PDF | on-device | basic layout | Paragraphs, headings (Title/Heading 1–3), bold/italic runs, bullets, tables, embedded PNG/JPEG images, page breaks, Arabic (RTL) paragraphs. Not kept: exact fonts, columns, headers/footers, text boxes, charts, EMF/WMF images |
| XLSX → PDF | on-device | basic layout | Each sheet as a table (header row repeated, landscape past 6 columns), shared/inline strings, booleans, raw numeric values. Up to 2,000 rows × 40 columns per sheet (noted in the PDF when cut). Not kept: formatting, number/date formats (values as stored), charts, formulas (cached values are used) |
| PPTX → PDF | on-device | basic layout | One 16:9 page per slide: title, text paragraphs, slide tables (one line per row), pictures. Not kept: positions, themes, animations, charts, SmartArt |
| PDF → DOCX | on-device | editable text only | Text of every page, paragraphs rebuilt from PDF lines, page breaks, RTL paragraphs marked. Not kept: layout, pictures, tables |
| PDF → XLSX | on-device | tables | Tables detected on each page (same detector as *Extract Tables*), one sheet per page. Text outside tables isn't included; no tables → clear error |
| PDF → PPTX | on-device | pages as pictures | One slide per page (144 dpi picture). Looks identical, not editable |
| DOC, XLS, PPT, ODT, ODS, ODP, RTF → PDF | Paperly Cloud | high fidelity | LibreOffice rendering via Gotenberg |
| DOCX/XLSX/PPTX → PDF | either | user chooses when the cloud is configured | On-device by default |

When a direction needs the cloud and it isn't configured, the tool stays clickable and says *"This conversion
requires Paperly Cloud."* (debug builds also show Configure / Learn more → developer diagnostics).

## Why PDF → Office isn't a cloud feature (yet)

A PDF records where glyphs go on a page, not paragraphs, styles or table structure. LibreOffice can render
Office files faithfully, but it can't rebuild an editable Word/Excel/PowerPoint document from a PDF, so
routing PDF → Office through the reference backend would *claim* high fidelity without delivering it. To add
it, put a dedicated engine behind the backend (Adobe PDF Services "Export PDF", ConvertAPI, Aspose.Words /
Cells / Slides), expose `POST /v1/convert?to=docx|xlsx|pptx`, and widen
`RemoteDocumentConversionProvider.capability` to those targets. Nothing else in the app changes.

## Safety

- On-device conversions never upload. Cloud conversions ask for consent once (revocable in Settings), upload
  only the chosen file, and the backend keeps nothing.
- Password-protected PDFs are unlocked on-device for local conversions; the cloud path refuses them rather than
  uploading a password.
- Picked files are copied into the app's temp area and the picker's copy is discarded at once. Results are
  saved atomically to the library like every other tool.

## Validation

- `test/core/ooxml_test.dart`:
  - a hand-built DOCX (heading, bold/italic runs, bullet, table, image, page break, Arabic) is read and rendered to PDF;
  - DOCX and XLSX writers round-trip through the readers (escaping, RTL, sheet-name sanitising and uniqueness,
    shared strings, booleans, sparse cells, limits);
  - the PPTX package is checked structurally: every relationship target exists, every part has a content type,
    all XML is well-formed, and it reads back;
  - a non-Office input fails cleanly.
- Generated DOCX and XLSX files were also opened with python-docx and openpyxl (no warnings).
- The PPTX output hasn't been opened in PowerPoint yet. Checking it in PowerPoint / Google Slides is part of
  Phase 10.
