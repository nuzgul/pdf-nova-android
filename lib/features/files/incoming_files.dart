import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../core/config/app_config.dart';
import '../../core/conversion/conversion_provider.dart';
import '../../core/errors/pdf_nova_failure.dart';
import '../../core/pdf/sf_ops.dart' show Fonts;
import '../conversion/simple_tools.dart' show textToPdf;

/// Files "Open with PDF NOVA" / "Share to PDF NOVA" accept besides PDFs (round 20; MainActivity names them by their
/// type): converted on the phone to a PDF, which the library keeps and the viewer opens.
const incomingConvertible = {'.docx', '.xlsx', '.pptx', '.txt'};

/// Largest plain-text file opened from another app (~5,000 pages of text).
const maxIncomingTextBytes = 10 << 20;

/// Why the phone could not copy an opened / shared file, when MainActivity.importFrom sent a reason ("!tooLarge",
/// "!failed") in place of its path (a path starts with "/"); null for a path.
PdfNovaFailure? incomingFailure(String path) => !path.startsWith('!')
    ? null
    : PdfNovaFailure(path == '!tooLarge' ? FailureKind.fileTooLarge : FailureKind.fileNotFound);

/// [file] (one of [incomingConvertible]) as a PDF, on the phone: Word / Excel / PowerPoint through the on-device Office
/// engine (what the Office → PDF tool's layout conversion does), plain text as a text PDF.
Future<Uint8List> incomingToPdf(File file) async {
  if (await file.length() > AppConfig.maxImportBytes) throw const PdfNovaFailure(FailureKind.fileTooLarge);
  if (p.extension(file.path).toLowerCase() == '.txt') {
    // Read whole (and decoded) in memory: a huge "text" file from another app must not exhaust it (audit SEC3-2).
    if (await file.length() > maxIncomingTextBytes) throw const PdfNovaFailure(FailureKind.fileTooLarge);
    final text = utf8.decode(await file.readAsBytes(), allowMalformed: true);
    if (text.trim().isEmpty) throw const PdfNovaFailure(FailureKind.noTextFound);
    return textToPdf(text, await Fonts.load());
  }
  final from = formatOf(file.path);
  if (from == null) throw const PdfNovaFailure(FailureKind.unsupportedFile);
  try {
    return await const LocalOfficeConversionProvider().convert(file, from, DocFormat.pdf);
  } on PdfNovaFailure {
    rethrow;
  } catch (e) {
    throw PdfNovaFailure(FailureKind.conversionFailed, detail: e.runtimeType.toString());
  }
}
