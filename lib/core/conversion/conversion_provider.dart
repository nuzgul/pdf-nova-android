import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect, Size;

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../config/app_config.dart';
import '../errors/paperly_failure.dart';
import '../ocr/searchable_pdf.dart';
import '../pdf/pdf_ops.dart';
import '../pdf/table_extract.dart';
import 'office_render.dart';
import 'ooxml.dart';
import 'pdf_to_office.dart';

enum DocFormat { pdf, doc, docx, odt, rtf, xls, xlsx, ods, ppt, pptx, odp }

/// What a conversion keeps. Shown to the user before converting, so nobody expects more than they get.
enum Fidelity {
  /// Text, headings, lists, tables and pictures; not exact fonts/positions (on-device Office → PDF, PDF → XLSX tables).
  basic,

  /// Editable text in its fonts, sizes, weight, colours and alignment, with page size, margins, spacing, tables,
  /// pictures and headers/footers (on-device PDF → DOCX); for PPTX, the page graphics as the slide background and
  /// all text as editable boxes in place. Complex layouts (columns, text boxes, charts) are approximated.
  layout,

  /// A dedicated conversion service on Paperly Cloud (Adobe PDF Services, see docs/CONVERSION_ARCHITECTURE.md).
  high,
}

const officeInputExtensions = ['doc', 'docx', 'odt', 'rtf', 'xls', 'xlsx', 'ods', 'ppt', 'pptx', 'odp'];

DocFormat? formatOf(String fileName) => DocFormat.values.asNameMap()[p.extension(fileName).replaceFirst('.', '').toLowerCase()];

typedef ConversionProgress = void Function(int done, int total);

/// Office ↔ PDF conversion. [LocalOfficeConversionProvider] runs on the phone (nothing uploaded);
/// [CloudOfficeConversionProvider] uploads to Paperly Cloud, only after the user's consent.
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
    (DocFormat.docx, DocFormat.pdf): Fidelity.basic,
    (DocFormat.xlsx, DocFormat.pdf): Fidelity.basic,
    (DocFormat.pptx, DocFormat.pdf): Fidelity.basic,
    (DocFormat.pdf, DocFormat.docx): Fidelity.layout,
    (DocFormat.pdf, DocFormat.xlsx): Fidelity.basic,
    (DocFormat.pdf, DocFormat.pptx): Fidelity.layout,
  };

  @override
  bool get isRemote => false;

  @override
  Fidelity? capability(DocFormat from, DocFormat to) => _caps[(from, to)];

  static Future<OfficeFonts> _fonts() async {
    Future<Uint8List> f(String n) async => (await rootBundle.load('assets/fonts/$n')).buffer.asUint8List();
    return OfficeFonts(await f('Inter-Regular.ttf'), await f('Inter-Bold.ttf'), await f('NotoNaskhArabic-Regular.ttf'));
  }

  @override
  Future<Uint8List> convert(File file, DocFormat from, DocFormat to, {String? password, ConversionProgress? onProgress}) async {
    if (capability(from, to) == null) throw const PaperlyFailure(FailureKind.unsupportedFile);
    switch ((from, to)) {
      case (DocFormat.docx, _):
        return blocksToPdf(readDocx(await file.readAsBytes()), await _fonts());
      case (DocFormat.xlsx, _):
        return sheetsToPdf(readXlsx(await file.readAsBytes()), await _fonts(), truncatedNote: 'Only the first 2,000 rows and 40 columns are included.');
      case (DocFormat.pptx, _):
        return slidesToPdf(readPptx(await file.readAsBytes()), await _fonts());
      case (DocFormat.pdf, DocFormat.docx):
        return pdfToDocx(file, password: password, ocr: scanOcr, onProgress: onProgress, title: p.basenameWithoutExtension(file.path));
      case (DocFormat.pdf, DocFormat.pptx):
        return pdfToPptx(file, password: password, onProgress: onProgress);
      default: // PDF → XLSX
        final pdf = await openForProcessing(file.path, password: password);
        try {
          final n = pdf.pages.length;
          final words = <List<PositionedWord>>[];
          final scans = <int>[];
          for (final (i, page) in pdf.pages.indexed) {
            final text = await page.loadStructuredText();
            final size = Size(page.width, page.height);
            words.add(wordsFromChars(text.fullText, [for (final r in text.charRects) r.isEmpty ? Rect.zero : r.toRect(page: page, scaledPageSize: size)]));
            if (lacksText(text.fullText)) scans.add(i);
            onProgress?.call(i + 1, n);
          }
          if (scanOcr != null && scans.isNotEmpty) {
            for (final po in await scanOcr!(file.path, scans, password: password, onProgress: onProgress)) {
              if (!po.ocr.isEmpty) words[po.pageIndex] = po.words;
            }
          }
          final sheets = <Sheet>[];
          for (final (i, w) in words.indexed) {
            final tables = extractTables(w);
            if (tables.isNotEmpty) {
              sheets.add(
                Sheet('Page ${i + 1}', [
                  for (final (k, t) in tables.indexed) ...[if (k > 0) const <String>[], ...t],
                ]),
              );
            }
          }
          if (sheets.isEmpty) throw const PaperlyFailure(FailureKind.noTextFound, detail: 'no tables');
          return writeXlsx(sheets);
        } finally {
          await pdf.dispose();
        }
    }
  }
}

/// Paperly Cloud conversion (the Paperly backend, backed by Adobe PDF Services): the file is uploaded over HTTPS,
/// converted, returned and deleted server-side. Callers must hold the user's cloud-conversion consent.
/// Only offers what the server says it can do ([connectCloudConversion]); see docs/CONVERSION_ARCHITECTURE.md.
class CloudOfficeConversionProvider implements OfficeConversionProvider {
  CloudOfficeConversionProvider(this.baseUrl, {this.toPdf = const {}, this.fromPdf = const {}, http.Client? client}) : _client = client ?? http.Client();
  final String baseUrl;
  final Set<DocFormat> toPdf; // formats the server turns into PDF
  final Set<DocFormat> fromPdf; // formats the server makes from a PDF
  final http.Client _client;

  /// Formats that only a server can convert (legacy / OpenDocument), for the "needs Paperly Cloud" hint.
  static const cloudOnlyFormats = {DocFormat.doc, DocFormat.odt, DocFormat.rtf, DocFormat.xls, DocFormat.ods, DocFormat.ppt, DocFormat.odp};

  @override
  bool get isRemote => true;

  @override
  Fidelity? capability(DocFormat from, DocFormat to) => (to == DocFormat.pdf && toPdf.contains(from)) || (from == DocFormat.pdf && fromPdf.contains(to)) ? Fidelity.high : null;

  @override
  Future<Uint8List> convert(File file, DocFormat from, DocFormat to, {String? password, ConversionProgress? onProgress}) async {
    if (password != null) throw const PaperlyFailure(FailureKind.encryptedPdf, detail: 'unlock before cloud conversion');
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/v1/convert?to=${to.name}'))
      ..headers.addAll({if (AppConfig.appToken.isNotEmpty) 'x-paperly-app-token': AppConfig.appToken})
      ..files.add(await http.MultipartFile.fromPath('files', file.path, filename: p.basename(file.path)));
    try {
      final res = await http.Response.fromStream(await _client.send(req).timeout(const Duration(minutes: 4)));
      if (res.statusCode == 413) throw const PaperlyFailure(FailureKind.fileTooLarge);
      if (res.statusCode == 415) throw const PaperlyFailure(FailureKind.unsupportedFile);
      if (res.statusCode == 501) throw const PaperlyFailure(FailureKind.cloudNotConfigured);
      if (res.statusCode != 200 || res.bodyBytes.isEmpty) throw PaperlyFailure(FailureKind.conversionFailed, detail: 'HTTP ${res.statusCode}');
      return res.bodyBytes;
    } on SocketException {
      throw const PaperlyFailure(FailureKind.networkUnavailable);
    } on TimeoutException {
      throw const PaperlyFailure(FailureKind.networkUnavailable, detail: 'timeout');
    } on http.ClientException {
      throw const PaperlyFailure(FailureKind.networkUnavailable);
    }
  }
}

/// Asks the backend what it can convert (GET /v1/convert/capabilities). Null when Paperly Cloud isn't configured
/// in this build, is unreachable, or converts nothing: the app then only offers on-device conversions.
Future<CloudOfficeConversionProvider?> connectCloudConversion({http.Client? client}) async {
  if (!FeatureFlags.enableCloudConversion) return null;
  final c = client ?? http.Client();
  try {
    final res = await c
        .get(Uri.parse('${AppConfig.aiBaseUrl}/v1/convert/capabilities'), headers: {if (AppConfig.appToken.isNotEmpty) 'x-paperly-app-token': AppConfig.appToken})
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
