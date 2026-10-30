import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../auth/app_check.dart';
import '../config/app_config.dart';
import '../errors/pdf_nova_failure.dart';
import '../ocr/searchable_pdf.dart';
import 'docx_read.dart';
import 'office_fonts.dart';
import 'office_layout.dart';
import 'office_render.dart';
import 'pdf_to_office.dart';
import 'pptx_read.dart';
import 'xlsx_read.dart';

enum DocFormat { pdf, doc, docx, odt, rtf, xls, xlsx, ods, ppt, pptx, odp }

/// What a conversion keeps. Shown to the user before converting, so nobody expects more than they get.
enum Fidelity {
  /// For PDF → XLSX: the tables as sheets (numbers, dates, per-cell fonts, fills, borders, merged headings) plus a
  /// sheet of the other text; nothing else of the page.
  basic,

  /// Editable text in its fonts, sizes, weight, colours and alignment, with page size, margins, spacing, lists,
  /// text columns, tables (cell fills, borders, merged headings), pictures, shapes and headers/footers (on-device
  /// PDF → DOCX); for PPTX, the page graphics as the slide background with its rectangles, rules and pictures as
  /// editable shapes over it and all text as editable boxes in place. Charts, curves and drawn logos stay pictures.
  /// On-device Office → PDF (docx_read / xlsx_read / pptx_read + office_render): page size, margins, headers/footers,
  /// fonts (metric-compatible bundled faces), sizes, colours, alignment, spacing, lists, tables with merged cells,
  /// fills and borders, pictures, text columns; XLSX number formats, merged cells, column widths and print setup;
  /// PPTX slide size, positions, backgrounds, shapes, tables. Charts, SmartArt and formulas without a cached value
  /// are not reproduced.
  layout,

  /// A dedicated conversion service on PDF NOVA Cloud (Adobe PDF Services, see docs/CONVERSION_ARCHITECTURE.md).
  high,
}

const officeInputExtensions = ['doc', 'docx', 'odt', 'rtf', 'xls', 'xlsx', 'ods', 'ppt', 'pptx', 'odp'];

DocFormat? formatOf(String fileName) => DocFormat.values.asNameMap()[p.extension(fileName).replaceFirst('.', '').toLowerCase()];

typedef ConversionProgress = void Function(int done, int total);

/// Office ↔ PDF conversion. [LocalOfficeConversionProvider] runs on the phone (nothing uploaded);
/// [CloudOfficeConversionProvider] uploads to PDF NOVA Cloud, only after the user's consent.
abstract interface class OfficeConversionProvider {
  bool get isRemote;

  /// null = this provider can't do [from] → [to].
  Fidelity? capability(DocFormat from, DocFormat to);

  Future<Uint8List> convert(File file, DocFormat from, DocFormat to, {String? password, ConversionProgress? onProgress});
}

/// On-device conversions (no upload): DOCX/XLSX/PPTX → PDF; PDF → DOCX and PPTX with the page layout
/// (pdf_to_office.dart), PDF → XLSX from the tables on the pages.
class LocalOfficeConversionProvider implements OfficeConversionProvider {
  const LocalOfficeConversionProvider({this.scanOcr});

  /// Reads scanned pages (no text layer) for PDF → DOCX/XLSX. Without it, scans convert to pictures only.
  final ScanOcr? scanOcr;

  static const _caps = {
    (DocFormat.docx, DocFormat.pdf): Fidelity.layout,
    (DocFormat.xlsx, DocFormat.pdf): Fidelity.layout,
    (DocFormat.pptx, DocFormat.pdf): Fidelity.layout,
    (DocFormat.pdf, DocFormat.docx): Fidelity.layout,
    (DocFormat.pdf, DocFormat.xlsx): Fidelity.basic,
    (DocFormat.pdf, DocFormat.pptx): Fidelity.layout,
  };

  @override
  bool get isRemote => false;

  @override
  Fidelity? capability(DocFormat from, DocFormat to) => _caps[(from, to)];

  @override
  Future<Uint8List> convert(File file, DocFormat from, DocFormat to, {String? password, ConversionProgress? onProgress}) async {
    if (capability(from, to) == null) throw const PdfNovaFailure(FailureKind.unsupportedFile);
    switch ((from, to)) {
      // Office → PDF: parse in an isolate, load the faces the document uses (UI isolate: asset bundle), render in an
      // isolate. See office_render.dart for what is reproduced.
      case (DocFormat.docx, _):
        final bytes = await file.readAsBytes();
        final doc = await Isolate.run(() => readDocxLayout(bytes));
        return docxToPdf(doc, await loadOfficeFontPack(officeFontsOf(doc.allBlocks)));
      case (DocFormat.xlsx, _):
        final bytes = await file.readAsBytes();
        final wb = await Isolate.run(() => readXlsxLayout(bytes));
        return xlsxToPdf(wb, await loadOfficeFontPack(xlsxFontsOf(wb)));
      case (DocFormat.pptx, _):
        final bytes = await file.readAsBytes();
        final deck = await Isolate.run(() => readPptxLayout(bytes));
        return pptxToPdf(deck, await loadOfficeFontPack(pptxFontsOf(deck)));
      case (DocFormat.pdf, DocFormat.docx):
        return pdfToDocx(file, password: password, ocr: scanOcr, onProgress: onProgress, title: p.basenameWithoutExtension(file.path));
      case (DocFormat.pdf, DocFormat.pptx):
        return pdfToPptx(file, password: password, ocr: scanOcr, onProgress: onProgress);
      default: // PDF → XLSX: the tables the Word conversion finds (same columns, cells and decoration), one sheet
        // per page, plus a sheet with the text outside the tables.
        final layout = await readPdfLayout(file, password: password, ocr: scanOcr, withImages: false, onProgress: onProgress);
        return writeLayoutXlsxOffUi(layout.pages);
    }
  }
}

/// PDF NOVA Cloud conversion (the PDF NOVA backend, backed by Adobe PDF Services): the file is uploaded over HTTPS,
/// converted, returned and deleted server-side. Callers must hold the user's cloud-conversion consent.
/// Only offers what the server says it can do ([connectCloudConversion]); see docs/CONVERSION_ARCHITECTURE.md.
class CloudOfficeConversionProvider implements OfficeConversionProvider {
  CloudOfficeConversionProvider(this.baseUrl, {this.toPdf = const {}, this.fromPdf = const {}, http.Client? client}) : _client = client ?? WorkerClient();
  final String baseUrl;
  final Set<DocFormat> toPdf; // formats the server turns into PDF
  final Set<DocFormat> fromPdf; // formats the server makes from a PDF
  final http.Client _client;

  /// Formats that only a server can convert (legacy / OpenDocument), for the "needs PDF NOVA Cloud" hint.
  static const cloudOnlyFormats = {DocFormat.doc, DocFormat.odt, DocFormat.rtf, DocFormat.xls, DocFormat.ods, DocFormat.ppt, DocFormat.odp};

  @override
  bool get isRemote => true;

  @override
  Fidelity? capability(DocFormat from, DocFormat to) => (to == DocFormat.pdf && toPdf.contains(from)) || (from == DocFormat.pdf && fromPdf.contains(to)) ? Fidelity.high : null;

  @override
  Future<Uint8List> convert(File file, DocFormat from, DocFormat to, {String? password, ConversionProgress? onProgress}) async {
    if (password != null) throw const PdfNovaFailure(FailureKind.encryptedPdf, detail: 'unlock before cloud conversion');
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/v1/convert?to=${to.name}'))
      ..headers.addAll({if (AppConfig.appToken.isNotEmpty) 'x-pdfnova-app-token': AppConfig.appToken})
      ..files.add(await http.MultipartFile.fromPath('files', file.path, filename: p.basename(file.path)));
    try {
      final res = await http.Response.fromStream(await _client.send(req).timeout(const Duration(minutes: 4)));
      if (res.statusCode == 413) throw const PdfNovaFailure(FailureKind.fileTooLarge);
      if (res.statusCode == 415) throw const PdfNovaFailure(FailureKind.unsupportedFile);
      if (res.statusCode == 501) throw const PdfNovaFailure(FailureKind.cloudNotConfigured);
      if (res.statusCode != 200 || res.bodyBytes.isEmpty) throw PdfNovaFailure(FailureKind.conversionFailed, detail: 'HTTP ${res.statusCode}');
      return res.bodyBytes;
    } on SocketException {
      throw const PdfNovaFailure(FailureKind.networkUnavailable);
    } on TimeoutException {
      throw const PdfNovaFailure(FailureKind.networkUnavailable, detail: 'timeout');
    } on http.ClientException {
      throw const PdfNovaFailure(FailureKind.networkUnavailable);
    }
  }
}

/// Asks the backend what it can convert (GET /v1/convert/capabilities). Null when PDF NOVA Cloud isn't configured
/// in this build, is unreachable, or converts nothing: the app then only offers on-device conversions.
Future<CloudOfficeConversionProvider?> connectCloudConversion({http.Client? client}) async {
  if (!FeatureFlags.enableCloudConversion) return null;
  final c = client ?? WorkerClient();
  try {
    final res = await c
        .get(Uri.parse('${AppConfig.aiBaseUrl}/v1/convert/capabilities'), headers: {if (AppConfig.appToken.isNotEmpty) 'x-pdfnova-app-token': AppConfig.appToken})
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return null;
    final m = jsonDecode(res.body) as Map<String, dynamic>;
    Set<DocFormat> formats(Object? v) => {for (final f in (v as List? ?? const [])) ?DocFormat.values.asNameMap()['$f']};
    final toPdf = formats(m['toPdf']), fromPdf = formats(m['fromPdf']);
    if (toPdf.isEmpty && fromPdf.isEmpty) return null;
    return CloudOfficeConversionProvider(AppConfig.aiBaseUrl, toPdf: toPdf, fromPdf: fromPdf, client: c);
  } catch (_) {
    return null;
  }
}
