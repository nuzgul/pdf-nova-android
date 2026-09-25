import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect, Size;

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../ai/task_extractor.dart' show paragraphs;
import '../config/app_config.dart';
import '../errors/paperly_failure.dart';
import '../ocr/searchable_pdf.dart';
import '../pdf/pdf_ops.dart';
import '../pdf/table_extract.dart';
import 'office_render.dart';
import 'ooxml.dart';

enum DocFormat { pdf, doc, docx, odt, rtf, xls, xlsx, ods, ppt, pptx, odp }

/// What a conversion keeps. Shown to the user before converting, so nobody expects more than they get.
enum Fidelity {
  /// Text, headings, lists, tables and pictures; not exact fonts/positions (on-device Office → PDF, PDF → XLSX tables).
  basic,

  /// Editable text only; layout and pictures are not kept (on-device PDF → DOCX).
  textOnly,

  /// One picture per page; looks identical but isn't editable (on-device PDF → PPTX).
  pagesAsImages,

  /// LibreOffice-class conversion on Paperly Cloud.
  high,
}

const officeInputExtensions = ['doc', 'docx', 'odt', 'rtf', 'xls', 'xlsx', 'ods', 'ppt', 'pptx', 'odp'];

DocFormat? formatOf(String fileName) => DocFormat.values.asNameMap()[p.extension(fileName).replaceFirst('.', '').toLowerCase()];

typedef ConversionProgress = void Function(int done, int total);

abstract interface class DocumentConversionProvider {
  bool get isRemote;

  /// null = this provider can't do [from] → [to].
  Fidelity? capability(DocFormat from, DocFormat to);

  Future<Uint8List> convert(File file, DocFormat from, DocFormat to, {String? password, ConversionProgress? onProgress});
}

/// On-device conversions (no upload): DOCX/XLSX/PPTX → PDF, PDF → DOCX (text), XLSX (tables), PPTX (page images).
class LocalDocumentConversionProvider implements DocumentConversionProvider {
  const LocalDocumentConversionProvider({this.scanOcr});

  /// Reads scanned pages (no text layer) for PDF → DOCX/XLSX. Without it, scans convert to nothing.
  final ScanOcr? scanOcr;

  static const _caps = {
    (DocFormat.docx, DocFormat.pdf): Fidelity.basic,
    (DocFormat.xlsx, DocFormat.pdf): Fidelity.basic,
    (DocFormat.pptx, DocFormat.pdf): Fidelity.basic,
    (DocFormat.pdf, DocFormat.docx): Fidelity.textOnly,
    (DocFormat.pdf, DocFormat.xlsx): Fidelity.basic,
    (DocFormat.pdf, DocFormat.pptx): Fidelity.pagesAsImages,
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
        final texts = await pageTextsWithOcr(file.path, password: password, ocr: scanOcr, onText: onProgress, onOcr: onProgress);
        final pages = [for (final t in texts) paragraphs(t)];
        if (pages.every((pg) => pg.isEmpty)) throw const PaperlyFailure(FailureKind.noTextFound);
        return writeDocx(pages, title: p.basenameWithoutExtension(file.path));
      default:
        final pdf = await openForProcessing(file.path, password: password);
        try {
          final n = pdf.pages.length;
          switch (to) {
            case DocFormat.xlsx:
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
            default: // pptx
              final images = <({Uint8List png, int width, int height})>[];
              for (final (i, page) in pdf.pages.indexed) {
                final r = await renderPageBgra(page, 144);
                images.add((png: await encodeBgra(r.bgra, r.width, r.height, png: true), width: r.width, height: r.height));
                onProgress?.call(i + 1, n);
              }
              return writePptx(images);
          }
        } finally {
          await pdf.dispose();
        }
    }
  }
}

/// Paperly Cloud converter (LibreOffice-class): the file is uploaded over HTTPS, converted, returned and
/// deleted server-side. Callers must hold the user's cloud-conversion consent. See docs/CLOUD_SETUP.md.
class RemoteDocumentConversionProvider implements DocumentConversionProvider {
  RemoteDocumentConversionProvider(this.baseUrl, {http.Client? client}) : _client = client ?? http.Client();
  final String baseUrl;
  final http.Client _client;

  static const _office = {DocFormat.doc, DocFormat.docx, DocFormat.odt, DocFormat.rtf, DocFormat.xls, DocFormat.xlsx, DocFormat.ods, DocFormat.ppt, DocFormat.pptx, DocFormat.odp};

  @override
  bool get isRemote => true;

  /// Office → PDF only. LibreOffice-class engines render Office files faithfully, but they can't rebuild an
  /// editable Word/Excel/PowerPoint document from a PDF, so PDF → Office stays on-device (and says what it keeps)
  /// until a dedicated engine is added to the backend (docs/CONVERSION_ARCHITECTURE.md).
  @override
  Fidelity? capability(DocFormat from, DocFormat to) => _office.contains(from) && to == DocFormat.pdf ? Fidelity.high : null;

  @override
  Future<Uint8List> convert(File file, DocFormat from, DocFormat to, {String? password, ConversionProgress? onProgress}) async {
    if (password != null) throw const PaperlyFailure(FailureKind.encryptedPdf, detail: 'unlock before cloud conversion');
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/v1/convert?to=${to.name}'))
      ..headers.addAll({if (AppConfig.appToken.isNotEmpty) 'x-paperly-app-token': AppConfig.appToken})
      ..files.add(await http.MultipartFile.fromPath('files', file.path, filename: p.basename(file.path)));
    try {
      final res = await http.Response.fromStream(await _client.send(req).timeout(const Duration(minutes: 3)));
      if (res.statusCode == 413) throw const PaperlyFailure(FailureKind.fileTooLarge);
      if (res.statusCode == 415) throw const PaperlyFailure(FailureKind.unsupportedFile);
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

/// null when Paperly Cloud isn't configured in this build.
DocumentConversionProvider? createRemoteConversionProvider() => FeatureFlags.enableCloudConversion ? RemoteDocumentConversionProvider(AppConfig.aiBaseUrl) : null;
