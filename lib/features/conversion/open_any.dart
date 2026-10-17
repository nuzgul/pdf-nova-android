import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../core/config/app_config.dart';
import '../../core/conversion/conversion_provider.dart';
import '../../core/errors/pdf_nova_failure.dart';
import '../../core/pdf/sf_ops.dart' show Fonts;
import 'simple_tools.dart' show textToPdf;

/// "Open with PDF NOVA" for a file that is not a PDF: Word / Excel / PowerPoint (on-device Office engine) and plain
/// text become a PDF on the phone, nothing uploaded. Legacy formats (.doc/.xls/.ppt) throw unsupportedFile.
Future<Uint8List> incomingAsPdf(File file) async {
  if (await file.length() > AppConfig.maxImportBytes) throw const PdfNovaFailure(FailureKind.fileTooLarge);
  if (p.extension(file.path).toLowerCase() == '.txt') {
    return textToPdf(utf8.decode(await file.readAsBytes(), allowMalformed: true), await Fonts.load());
  }
  final from = formatOf(file.path);
  if (from == null) throw const PdfNovaFailure(FailureKind.unsupportedFile);
  return const LocalOfficeConversionProvider().convert(file, from, DocFormat.pdf);
}
