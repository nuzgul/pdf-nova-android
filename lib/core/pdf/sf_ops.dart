import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect, Size;

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:pdfrx/pdfrx.dart' show PdfDocument, PdfOutlineNode;
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;
// The document-information dictionary: Syncfusion has no public setter for a custom entry (owner, round 9 #7).
// ignore: implementation_imports
import 'package:syncfusion_flutter_pdf/src/pdf/implementation/pdf_document/pdf_document_information.dart' show PdfDocumentInformationHelper;
// ignore: implementation_imports
import 'package:syncfusion_flutter_pdf/src/pdf/implementation/primitives/pdf_dictionary.dart' show PdfDictionary;
// The catalog's XMP metadata stream, rewritten by Remove metadata.
// ignore: implementation_imports
import 'package:syncfusion_flutter_pdf/src/pdf/implementation/pdf_document/pdf_document.dart' show PdfDocumentHelper;
// ignore: implementation_imports
import 'package:syncfusion_flutter_pdf/src/pdf/implementation/io/pdf_cross_table.dart' show PdfCrossTable;
// ignore: implementation_imports
import 'package:syncfusion_flutter_pdf/src/pdf/implementation/primitives/pdf_stream.dart' show PdfStream;
// ignore: implementation_imports
import 'package:syncfusion_flutter_pdf/src/pdf/implementation/xmp/xmp_metadata.dart' show XmpMetadata;

import '../errors/pdf_nova_failure.dart';
import 'image_pdf.dart' show decodeImageChecked;
import 'pdf_ops.dart' show passwordOnce;

/// Pure-Dart PDF operations (Syncfusion) — always executed in a background isolate on bytes.

enum MarkPosition { topLeft, topCenter, topRight, center, bottomLeft, bottomCenter, bottomRight, middleLeft, middleRight }

class TextDraw {
  const TextDraw({
    required this.text,
    required this.position,
    this.fontSize = 12,
    this.color = 0xFF171B26,
    this.opacity = 1,
    this.angle = 0,
    this.border = false,
    this.margin = 28,
    this.bold = false,
    this.at,
  });
  final String text;
  final (double, double)? at; // centre as fractions of the page (tiled watermarks); overrides [position]
  final MarkPosition position;
  final double fontSize;
  final int color; // ARGB
  final double opacity;
  final double angle; // degrees, counter-clockwise
  final bool border; // stamp frame
  final double margin;
  final bool bold;
}

class Fonts {
  const Fonts(this.latin, this.arabic, [this.mixed]);
  final Uint8List latin;
  final Uint8List arabic;

  /// A face with Arabic AND Latin letters (Noto Sans Arabic, condensed), for text mixing both: Noto Naskh has no
  /// Latin, so "example.com • ١٨ نوفمبر" lost its Latin letters (audit 2026-11-21). Null: [arabic].
  final Uint8List? mixed;

  /// The face for [text] that holds Arabic: [mixed] when it also has Latin letters.
  Uint8List arabicFor(String text) => mixed != null && _latinLetter.hasMatch(text) ? mixed! : arabic;

  static Future<Fonts> load() async => Fonts(
    (await rootBundle.load('assets/fonts/Inter-Regular.ttf')).buffer.asUint8List(),
    (await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf')).buffer.asUint8List(),
    (await rootBundle.load('assets/fonts/NotoSansArabic-ExtraCondensed.ttf')).buffer.asUint8List(),
  );
}

final _latinLetter = RegExp('[A-Za-z]');

final _arabic = RegExp(r'[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿]');

sf.PdfDocument _open(Uint8List bytes, String? password) => openSf(bytes, password);

/// Opens [bytes] with Syncfusion, page tree included (a damaged file fails here as [FailureKind.corruptPdf], a stack
/// overflow on a self-referencing object too), and tells the running [sfJob]'s watchdog the open is done.
sf.PdfDocument openSf(Uint8List bytes, String? password) {
  final sf.PdfDocument doc;
  try {
    doc = sf.PdfDocument(inputBytes: bytes, password: password);
    // Every page looked up once, inside the open watchdog: a page tree that loops back on itself spun forever at the
    // first lookup of a page in the loop (round 23 fuzz corpus). ~1 ms a page.
    for (var i = 0, n = doc.pages.count; i < n; i++) {
      doc.pages[i];
    }
  } catch (e) {
    final s = e.toString().toLowerCase();
    if (s.contains('password')) throw PdfNovaFailure(password == null ? FailureKind.encryptedPdf : FailureKind.incorrectPassword);
    throw PdfNovaFailure(FailureKind.corruptPdf, detail: e.runtimeType.toString());
  }
  _openedPort?.send(_opened);
  return doc;
}

const _opened = '__sf_opened';

/// Where the [sfJob] running in this isolate reports "document opened" (null outside one).
SendPort? _openedPort;

/// [Isolate.run] for Syncfusion work on an existing PDF, with a watchdog on the open: Syncfusion never finishes reading
/// some damaged files (a page tree looping back on itself spun forever: round 23 fuzz corpus), so [openSf] gets
/// [openLimit], then the isolate is killed and the job fails as a damaged file. The whole job gets [jobLimit] (a loop in
/// a damaged file after the open must not drain the battery; 150 pages of page numbers take ~8 s on a mid-range phone).
/// Errors thrown by [job] reach the caller as themselves (a [PdfNovaFailure] keeps its kind).
Future<T> sfJob<T>(FutureOr<T> Function() job, {Duration openLimit = const Duration(seconds: 15), Duration jobLimit = const Duration(minutes: 10)}) async {
  final port = RawReceivePort();
  final done = Completer<T>();
  void finish(void Function() f) {
    if (!done.isCompleted) f();
  }

  Timer? watchdog;
  port.handler = (Object? m) {
    switch (m) {
      case _opened:
        watchdog?.cancel();
      case (true, final r):
        finish(() => done.complete(r as T));
      case (false, final Object e, final String trace):
        finish(() => done.completeError(e, StackTrace.fromString(trace)));
      default: // null: the isolate ended without a result (killed, out of memory)
        finish(() => done.completeError(const PdfNovaFailure(FailureKind.processingFailed, detail: 'worker ended')));
    }
  };
  final isolate = await Isolate.spawn(_sfJobEntry, (job, port.sendPort), onExit: port.sendPort);
  watchdog = Timer(openLimit, () {
    isolate.kill(priority: Isolate.immediate);
    finish(() => done.completeError(const PdfNovaFailure(FailureKind.corruptPdf, detail: 'open did not finish')));
  });
  final cap = Timer(jobLimit, () {
    isolate.kill(priority: Isolate.immediate);
    finish(() => done.completeError(const PdfNovaFailure(FailureKind.processingFailed, detail: 'job did not finish')));
  });
  try {
    return await done.future;
  } finally {
    watchdog.cancel();
    cap.cancel();
    port.close();
  }
}

Future<void> _sfJobEntry((FutureOr<Object?> Function(), SendPort) m) async {
  final (job, port) = m;
  _openedPort = port;
  Object? result;
  try {
    result = await job();
  } on StackOverflowError catch (_, s) {
    // Syncfusion recursing on a self-referencing object (a stream /Length pointing at itself): a damaged file.
    port.send((false, const PdfNovaFailure(FailureKind.corruptPdf, detail: 'StackOverflowError'), s.toString()));
    return;
  } catch (e, s) {
    try {
      port.send((false, e, s.toString()));
    } catch (_) {
      port.send((false, PdfNovaFailure(FailureKind.processingFailed, detail: e.runtimeType.toString()), s.toString()));
    }
    return;
  }
  Isolate.exit(port, (true, result));
}

/// Turns [g] so it draws on the page as displayed (its /Rotate applied) and returns that displayed size. Syncfusion
/// draws on loaded pages in their unrotated space, so marks on a turned page came out sideways along an edge.
/// Call between `g.save()` and `g.restore()`.
Size displayedSpace(sf.PdfPage page, sf.PdfGraphics g) {
  final s = page.getClientSize(); // unrotated (CropBox, else MediaBox)
  switch (page.rotation) {
    case sf.PdfPageRotateAngle.rotateAngle90:
      g.translateTransform(0, s.height);
      g.rotateTransform(-90);
    case sf.PdfPageRotateAngle.rotateAngle180:
      g.translateTransform(s.width, s.height);
      g.rotateTransform(180);
    case sf.PdfPageRotateAngle.rotateAngle270:
      g.translateTransform(s.width, 0);
      g.rotateTransform(90);
    case sf.PdfPageRotateAngle.rotateAngle0:
      break;
  }
  return displayedSize(page);
}

/// The page's size as displayed (its /Rotate applied), points. Graphics of a layer ([sf.PdfLayer.createGraphics]) come
/// already turned that way from Syncfusion.
Size displayedSize(sf.PdfPage page) {
  final s = page.getClientSize();
  return page.rotation == sf.PdfPageRotateAngle.rotateAngle90 || page.rotation == sf.PdfPageRotateAngle.rotateAngle270 ? Size(s.height, s.width) : s;
}

Uint8List _save(sf.PdfDocument d) {
  try {
    return Uint8List.fromList(d.saveSync());
  } finally {
    d.dispose();
  }
}

enum DesignKind { watermark, pageNumbers, stamp }

/// PDF NOVA's own page numbers (owner, round 9 #7): [applyDesign] draws them inside an optional-content layer of this
/// name — a marked-content sequence PDFium can find and remove again (page_numbering.dart) — and keeps the Page
/// Numbers tool's settings (JSON) in the document information under [numbersInfoKey], so the tool reopens them for
/// editing and Apply replaces them instead of drawing a second set on top.
const numbersLayerName = 'PDF NOVA page numbers';
const numbersInfoKey = 'PdfNovaPageNumbers';

enum NumberFormatKind { n, pageN, nOfTotal, pageNOfTotal, dashed, roman, custom }

/// Page-number typefaces: the app's Inter, or the PDF standard Times and Courier (nothing embedded).
enum NumberFont { inter, times, courier }

/// [n] in Roman numerals (1–3999; other values stay Arabic).
String toRoman(int n) {
  if (n < 1 || n > 3999) return '$n';
  const values = [1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1];
  const symbols = ['M', 'CM', 'D', 'CD', 'C', 'XC', 'L', 'XL', 'X', 'IX', 'V', 'IV', 'I'];
  final b = StringBuffer();
  var r = n;
  for (var i = 0; i < values.length; i++) {
    while (r >= values[i]) {
      b.write(symbols[i]);
      r -= values[i];
    }
  }
  return b.toString();
}

/// Plain data describing a page decoration (sendable to an isolate). Headers and footers: header_footer.dart.
class DesignSpec {
  const DesignSpec({
    required this.kind,
    this.text = '',
    this.position = MarkPosition.center,
    this.fontSize = 48,
    this.color = 0xFFDC2626,
    this.opacity = .25,
    this.angle = 45,
    this.pages,
    this.numberFormat = NumberFormatKind.n,
    this.startPage = 1,
    this.startNumber = 1,
    this.pageWord = 'Page',
    this.pageOfTotal = 'Page {page} of {total}',
    this.numberFont = NumberFont.inter,
    this.numberMargin = 22,
    this.tiled = false,
    this.image,
    this.imageScale = .4,
    this.underlay = false,
    this.at,
    this.customPattern = '{n}',
    this.numberingSettings,
  });

  /// Page numbers: the tool's settings (JSON), stored in the PDF with the numbers so the tool can find and edit them
  /// later (owner, round 9 #7).
  final String? numberingSettings;

  /// Watermark multiplied into the page (PDF blend mode Multiply): dark text under it stays fully dark.
  final bool underlay;

  /// Stamp / watermark centre as fractions of the page (dragged on the preview); overrides [position].
  final (double, double)? at;

  /// [NumberFormatKind.custom]: "{n}" = the number, "{total}" = the last number ("DOC-REF {n}").
  final String customPattern;
  final DesignKind kind;
  final bool tiled; // watermark repeated over the page (2 × 3 grid)
  final Uint8List? image; // logo watermark (PNG/JPEG) instead of text
  final double imageScale; // logo width as a fraction of the page width
  final String text;
  final MarkPosition position;
  final double fontSize;
  final int color;
  final double opacity;
  final double angle;
  final Set<int>? pages; // null = all pages
  final NumberFormatKind numberFormat;
  final int startPage;
  final int startNumber;
  final String pageWord;
  final String pageOfTotal; // localized, with {page} and {total}
  final NumberFont numberFont;
  final double numberMargin; // page numbers: distance from the page edges, points
}

/// Marks for one page (pure; unit tested).
List<TextDraw> marksFor(DesignSpec s, int page, int total) {
  if (s.pages != null && !s.pages!.contains(page)) return const [];
  // Nothing placed yet (the tools open without a watermark or stamp, owner round 9 #6 / #10): nothing drawn.
  if (s.kind != DesignKind.pageNumbers && s.image == null && s.text.trim().isEmpty) return const [];
  switch (s.kind) {
    case DesignKind.watermark:
      if (s.tiled) {
        return [
          for (final y in const [1 / 6, .5, 5 / 6])
            for (final x in const [.28, .72]) TextDraw(text: s.text, position: MarkPosition.center, fontSize: s.fontSize, color: s.color, opacity: s.opacity, angle: s.angle, bold: true, at: (x, y)),
        ];
      }
      return [TextDraw(text: s.text, position: s.position, fontSize: s.fontSize, color: s.color, opacity: s.opacity, angle: s.angle, bold: true, at: s.at)];
    case DesignKind.stamp:
      return [TextDraw(text: s.text, position: s.position, fontSize: s.fontSize, color: s.color, opacity: s.opacity, angle: s.angle, border: true, bold: true, margin: 36, at: s.at)];
    case DesignKind.pageNumbers:
      if (page < s.startPage) return const [];
      final n = s.startNumber + (page - s.startPage);
      final last = s.startNumber + (total - s.startPage);
      final label = switch (s.numberFormat) {
        NumberFormatKind.n => '$n',
        NumberFormatKind.pageN => '${s.pageWord} $n',
        NumberFormatKind.nOfTotal => '$n / $last',
        NumberFormatKind.pageNOfTotal => s.pageOfTotal.replaceAll('{page}', '$n').replaceAll('{total}', '$last'),
        NumberFormatKind.dashed => '— $n —',
        NumberFormatKind.roman => toRoman(n),
        NumberFormatKind.custom => s.customPattern.replaceAll('{n}', '$n').replaceAll('{total}', '$last'),
      };
      return [TextDraw(text: label, position: s.position, fontSize: s.fontSize, color: s.color, opacity: s.opacity, margin: s.numberMargin)];
  }
}

/// [bytes] as PDF pictures can hold them: PNG and JPEG as they are, any other image (WEBP, GIF, BMP: the picker
/// offers them) as PNG. Syncfusion threw on them at Apply after the preview had shown them (audit 2026-11-21).
Uint8List _pngOrJpeg(Uint8List bytes) {
  final png = bytes.length > 8 && bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47;
  final jpeg = bytes.length > 3 && bytes[0] == 0xFF && bytes[1] == 0xD8;
  if (png || jpeg) return bytes;
  final im = decodeImageChecked(bytes);
  if (im == null) throw const PdfNovaFailure(FailureKind.unsupportedFile, detail: 'logo image');
  return img.encodePng(im);
}

/// Applies [spec] to every page in a background isolate.
Future<Uint8List> applyDesign(Uint8List pdf, Fonts fonts, DesignSpec spec, {String? password}) {
  return sfJob(() {
    final doc = _open(pdf, password);
    final total = doc.pages.count;
    final logo = spec.image == null ? null : sf.PdfBitmap(_pngOrJpeg(spec.image!));
    // Page numbers go in PDF NOVA's numbers layer (marked content) with the settings in the document information, so
    // the tool can find them, take them out (stripNumbering, done by the caller before this) and number anew instead
    // of drawing over the old numbers. The stale layer entry of the old ones is dropped here (owner, round 9 #7).
    sf.PdfLayer? layer;
    if (spec.kind == DesignKind.pageNumbers) {
      for (var i = doc.layers.count - 1; i >= 0; i--) {
        if (doc.layers[i].name == numbersLayerName) doc.layers.removeAt(i);
      }
      layer = doc.layers.add(name: numbersLayerName);
      final info = PdfDocumentInformationHelper.getHelper(doc.documentInformation).element;
      if (spec.numberingSettings != null && info is PdfDictionary) info.setString(numbersInfoKey, spec.numberingSettings);
    }
    for (var i = 0; i < total; i++) {
      final marks = marksFor(spec, i + 1, total);
      if (marks.isEmpty) continue;
      final page = doc.pages[i];
      final g = layer?.createGraphics(page) ?? page.graphics;
      g.save();
      final size = layer != null ? displayedSize(page) : displayedSpace(page, g);
      for (final m in marks) {
        final isAr = _arabic.hasMatch(m.text);
        final standard = spec.kind != DesignKind.pageNumbers || isAr || !RegExp(r'^[\x00-\xff—]*$').hasMatch(m.text)
            ? null
            : switch (spec.numberFont) {
                NumberFont.times => sf.PdfFontFamily.timesRoman,
                NumberFont.courier => sf.PdfFontFamily.courier,
                NumberFont.inter => null,
              };
        final sf.PdfFont font = standard != null
            ? sf.PdfStandardFont(standard, m.fontSize)
            : sf.PdfTrueTypeFont(isAr ? fonts.arabicFor(m.text) : fonts.latin, m.fontSize, style: m.bold && !isAr ? sf.PdfFontStyle.bold : sf.PdfFontStyle.regular);
        final format = sf.PdfStringFormat(
          alignment: sf.PdfTextAlignment.center,
          lineAlignment: sf.PdfVerticalAlignment.middle,
          textDirection: isAr ? sf.PdfTextDirection.rightToLeft : sf.PdfTextDirection.none,
        );
        final double w, h;
        if (logo != null) {
          w = size.width * spec.imageScale;
          h = w * logo.height / logo.width;
        } else {
          final measured = font.measureString(m.text, format: format);
          final pad = m.border ? m.fontSize * .5 : 0.0;
          w = measured.width + pad * 2 + 2;
          h = measured.height + pad * 2;
        }
        final cx = m.at != null
            ? size.width * m.at!.$1
            : switch (m.position) {
                MarkPosition.topLeft || MarkPosition.bottomLeft || MarkPosition.middleLeft => m.margin + w / 2,
                MarkPosition.topRight || MarkPosition.bottomRight || MarkPosition.middleRight => size.width - m.margin - w / 2,
                _ => size.width / 2,
              };
        final cy = m.at != null
            ? size.height * m.at!.$2
            : switch (m.position) {
                MarkPosition.topLeft || MarkPosition.topCenter || MarkPosition.topRight => m.margin + h / 2,
                MarkPosition.bottomLeft || MarkPosition.bottomCenter || MarkPosition.bottomRight => size.height - m.margin - h / 2,
                MarkPosition.center || MarkPosition.middleLeft || MarkPosition.middleRight => size.height / 2,
              };
        final color = sf.PdfColor((m.color >> 16) & 0xff, (m.color >> 8) & 0xff, m.color & 0xff);
        g.save();
        g.setTransparency(m.opacity.clamp(0.05, 1.0), mode: spec.underlay ? sf.PdfBlendMode.multiply : sf.PdfBlendMode.normal);
        g.translateTransform(cx, cy);
        if (m.angle != 0) g.rotateTransform(-m.angle);
        final box = Rect.fromCenter(center: Offset.zero, width: w, height: h);
        if (logo != null) {
          g.drawImage(logo, box);
        } else {
          if (m.border) g.drawRectangle(pen: sf.PdfPen(color, width: 2.4), bounds: box);
          g.drawString(m.text, font, brush: sf.PdfSolidBrush(color), bounds: box, format: format);
        }
        g.restore();
      }
      g.restore();
    }
    return _save(doc);
  });
}

/// Encrypts [pdf] (AES-256, or AES-128 for old readers). Permissions only bind people who open the file with
/// [userPassword] while a different [ownerPassword] exists; without one the open password unlocks everything.
/// Screen readers keep access even when copying is off.
Future<Uint8List> protectPdf(
  Uint8List pdf, {
  required String userPassword,
  String? ownerPassword,
  String? currentPassword,
  bool aes128 = false,
  bool allowPrint = true,
  bool highResPrint = true,
  bool allowCopy = true,
  bool allowForms = true,
  bool allowAnnotations = false,
  bool allowAssembly = false,
  bool allowEdit = false,
}) {
  return sfJob(() {
    final doc = _open(pdf, currentPassword);
    final s = doc.security;
    // AES-256 as ISO 32000-2 writes it (revision 6). Revision 5 (Syncfusion's plain aesx256Bit) is the deprecated
    // Adobe extension whose password check is a single SHA-256, quick to brute-force.
    s.algorithm = aes128 ? sf.PdfEncryptionAlgorithm.aesx128Bit : sf.PdfEncryptionAlgorithm.aesx256BitRevision6;
    s.userPassword = userPassword;
    s.ownerPassword = (ownerPassword == null || ownerPassword.isEmpty) ? userPassword : ownerPassword;
    s.permissions.clear();
    s.permissions.addAll([
      if (allowPrint) sf.PdfPermissionsFlags.print,
      if (allowPrint && highResPrint) sf.PdfPermissionsFlags.fullQualityPrint,
      if (allowCopy) sf.PdfPermissionsFlags.copyContent,
      sf.PdfPermissionsFlags.accessibilityCopyContent,
      if (allowForms) sf.PdfPermissionsFlags.fillFields,
      if (allowAnnotations) sf.PdfPermissionsFlags.editAnnotations,
      if (allowAssembly) sf.PdfPermissionsFlags.assembleDocument,
      if (allowEdit) sf.PdfPermissionsFlags.editContent,
    ]);
    return _save(doc);
  });
}

class PdfMetadata {
  const PdfMetadata(this.fields);
  final Map<String, String> fields; // only non-empty entries
}

Future<PdfMetadata> readMetadata(Uint8List pdf, {String? password}) {
  return sfJob(() {
    final doc = _open(pdf, password);
    try {
      final i = doc.documentInformation;
      String safe(String Function() f) {
        try {
          return f();
        } catch (_) {
          return '';
        }
      }

      String date(DateTime Function() f) {
        try {
          final d = f();
          return d.year < 1900 ? '' : d.toIso8601String().substring(0, 16).replaceFirst('T', ' ');
        } catch (_) {
          return '';
        }
      }

      final m = {
        'title': safe(() => i.title),
        'author': safe(() => i.author),
        'subject': safe(() => i.subject),
        'keywords': safe(() => i.keywords),
        'creator': safe(() => i.creator),
        'producer': safe(() => i.producer),
        'created': date(() => i.creationDate),
        'modified': date(() => i.modificationDate),
      }..removeWhere((_, v) => v.trim().isEmpty);
      return PdfMetadata(m);
    } finally {
      doc.dispose();
    }
  });
}

/// Clears the document properties named in [fields] (keys of [PdfMetadata.fields]; null = every text field and the
/// modification date). 'created' can't be deleted from the file, so it is reset to 1 January 1970.
/// [replace]: text properties given a neutral value instead (Remove metadata → Spoof).
Future<Uint8List> removeMetadata(Uint8List pdf, {Set<String>? fields, Map<String, String> replace = const {}, String? password}) {
  final all = fields == null;
  final f = fields ?? const <String>{};
  return sfJob(() {
    final doc = _open(pdf, password);
    // A full rewrite: an incremental save appends the new properties and keeps the old ones in the file (the removed
    // author was still readable in the earlier revision).
    doc.fileStructure.incrementalUpdate = false;
    final i = doc.documentInformation;
    for (final MapEntry(:key, :value) in replace.entries) {
      switch (key) {
        case 'title':
          i.title = value;
        case 'author':
          i.author = value;
        case 'subject':
          i.subject = value;
        case 'keywords':
          i.keywords = value;
        case 'creator':
          i.creator = value;
        case 'producer':
          i.producer = value;
      }
    }
    if (all || f.contains('title')) i.title = '';
    if (all || f.contains('author')) i.author = '';
    if (all || f.contains('subject')) i.subject = '';
    if (all || f.contains('keywords')) i.keywords = '';
    if (all || f.contains('creator')) i.creator = '';
    if (all || f.contains('producer')) i.producer = '';
    if (all || f.contains('modified')) i.removeModificationDate();
    if (f.contains('created')) i.creationDate = DateTime.utc(1970);
    // The XMP copy of the properties (dc:creator, dc:title, xmp:CreatorTool…) still said what /Info no longer does,
    // and readers such as Acrobat show it (audit 2026-11-21): its stream is rewritten from the cleaned properties.
    // (Dropping the reference is not enough: Syncfusion still writes the stream.)
    if (all || f.isNotEmpty || replace.isNotEmpty) {
      final xmp = PdfCrossTable.dereference(PdfDocumentHelper.getHelper(doc).catalog['Metadata']);
      if (xmp is PdfStream) {
        xmp
          ..clearStream()
          ..compress = false; // left readable, as PDF/A asks of its metadata stream
        xmp.dataStream!.addAll(utf8.encode(XmpMetadata(doc.documentInformation).xmlData!.toXmlString(pretty: true)));
      }
    }
    return _save(doc);
  });
}

/// Flattens form fields and annotations into page content (non-editable appearance).
Future<Uint8List> flattenPdf(Uint8List pdf, {String? password}) {
  return sfJob(() {
    final doc = _open(pdf, password);
    try {
      doc.form.flattenAllFields();
    } catch (_) {
      // no AcroForm
    }
    for (var i = 0; i < doc.pages.count; i++) {
      doc.pages[i].annotations.flattenAllAnnotations();
    }
    return _save(doc);
  });
}

/// Lossless re-save with maximum stream compression (Compress → Light).
Future<Uint8List> recompressPdf(Uint8List pdf, {String? password, bool stripMetadata = false}) {
  return sfJob(() {
    final doc = _open(pdf, password);
    doc.fileStructure.incrementalUpdate = false;
    doc.compressionLevel = sf.PdfCompressionLevel.best;
    if (stripMetadata) {
      final i = doc.documentInformation;
      i.author = '';
      i.creator = '';
      i.producer = '';
      i.keywords = '';
      i.subject = '';
    }
    return _save(doc);
  });
}

enum FormFieldKind { text, checkbox, radio, combo, list }

/// Sendable description of one AcroForm field.
class FormFieldInfo {
  const FormFieldInfo({
    required this.index,
    required this.name,
    required this.kind,
    required this.page,
    this.text = '',
    this.checked = false,
    this.options = const [],
    this.selected = const [],
    this.readOnly = false,
    this.multiline = false,
  });
  final int index;
  final String name;
  final FormFieldKind kind;
  final int page; // 0-based, -1 unknown
  final String text;
  final bool checked;
  final List<String> options;
  final List<int> selected;
  final bool readOnly;
  final bool multiline;
}

/// Lists fillable fields (signature and push-button fields are skipped).
Future<List<FormFieldInfo>> readFormFields(Uint8List pdf, {String? password}) {
  return sfJob(() {
    final doc = _open(pdf, password);
    try {
      final out = <FormFieldInfo>[];
      final fields = doc.form.fields;
      for (var i = 0; i < fields.count; i++) {
        final f = fields[i];
        final page = f.page == null ? -1 : doc.pages.indexOf(f.page!);
        final name = f.name ?? 'Field ${i + 1}';
        switch (f) {
          case sf.PdfTextBoxField():
            out.add(FormFieldInfo(index: i, name: name, kind: FormFieldKind.text, page: page, text: f.text, readOnly: f.readOnly, multiline: f.multiline));
          case sf.PdfCheckBoxField():
            out.add(FormFieldInfo(index: i, name: name, kind: FormFieldKind.checkbox, page: page, checked: f.isChecked, readOnly: f.readOnly));
          case sf.PdfRadioButtonListField():
            out.add(
              FormFieldInfo(
                index: i,
                name: name,
                kind: FormFieldKind.radio,
                page: page,
                options: [for (var k = 0; k < f.items.count; k++) f.items[k].value],
                selected: [f.selectedIndex],
                readOnly: f.readOnly,
              ),
            );
          case sf.PdfComboBoxField():
            out.add(
              FormFieldInfo(
                index: i,
                name: name,
                kind: FormFieldKind.combo,
                page: page,
                options: [for (var k = 0; k < f.items.count; k++) f.items[k].text],
                selected: [f.selectedIndex],
                readOnly: f.readOnly,
              ),
            );
          case sf.PdfListBoxField():
            out.add(
              FormFieldInfo(
                index: i,
                name: name,
                kind: FormFieldKind.list,
                page: page,
                options: [for (var k = 0; k < f.items.count; k++) f.items[k].text],
                selected: f.selectedIndexes,
                readOnly: f.readOnly,
              ),
            );
          default:
            break;
        }
      }
      return out;
    } catch (e) {
      if (e is PdfNovaFailure) rethrow;
      return const <FormFieldInfo>[]; // no AcroForm
    } finally {
      doc.dispose();
    }
  });
}

/// Writes values keyed by field index: String (text), bool (checkbox), int (radio/combo), `List<int>` (list).
Future<Uint8List> fillFormFields(Uint8List pdf, Map<int, Object> values, {String? password, bool flatten = false}) {
  return sfJob(() {
    final doc = _open(pdf, password);
    doc.form.setDefaultAppearance(false); // generate appearance streams so every viewer shows the values
    final fields = doc.form.fields;
    for (final e in values.entries) {
      final f = fields[e.key];
      final v = e.value;
      switch (f) {
        case sf.PdfTextBoxField() when v is String:
          f.text = v;
        case sf.PdfCheckBoxField() when v is bool:
          f.isChecked = v;
        case sf.PdfRadioButtonListField() when v is int:
          f.selectedIndex = v;
        case sf.PdfComboBoxField() when v is int:
          f.selectedIndex = v;
        case sf.PdfListBoxField() when v is List<int>:
          f.selectedIndexes = v;
        default:
          break;
      }
    }
    if (flatten) doc.form.flattenAllFields();
    return _save(doc);
  });
}

// ---------------------------------------------------------------------------------------------------------------
// Table of contents (bookmarks / outline)

/// One outline entry: [page] 0-based, [level] 0 = top level (children follow their parent in the list).
class TocEntry {
  const TocEntry(this.title, this.page, this.level);
  final String title;
  final int page;
  final int level;
  TocEntry copyWith({String? title, int? page, int? level}) => TocEntry(title ?? this.title, page ?? this.page, level ?? this.level);
}

/// The document's outline, flattened in reading order. Read with PDFium: Syncfusion throws on common outlines whose
/// targets are named destinations in a flat /Dests name tree (ReportLab and others; device QA-003), which emptied
/// the TOC tool and broke Compress / Split by chapters on those files.
Future<({List<TocEntry> entries, int pageCount})> readToc(Uint8List pdf, {String? password}) async {
  final doc = await PdfDocument.openData(pdf, passwordProvider: passwordOnce(password), firstAttemptByEmptyPassword: password == null);
  try {
    final out = <TocEntry>[];
    final last = doc.pages.length - 1;
    void walk(List<PdfOutlineNode> nodes, int level) {
      for (final n in nodes) {
        out.add(TocEntry(n.title, ((n.dest?.pageNumber ?? 1) - 1).clamp(0, last), level));
        if (level < 6) walk(n.children, level + 1);
      }
    }

    walk(await doc.loadOutline(), 0);
    return (entries: out, pageCount: doc.pages.length);
  } finally {
    await doc.dispose();
  }
}

/// Whether an outline entry of [pdf] has no page destination (it opens a web page or runs another action): the TOC
/// round trip (readToc / writeToc) would turn it into "page 1" (audit 2026-11-21).
Future<bool> outlineHasActions(Uint8List pdf, {String? password}) async {
  final doc = await PdfDocument.openData(pdf, passwordProvider: passwordOnce(password), firstAttemptByEmptyPassword: password == null);
  try {
    bool any(List<PdfOutlineNode> nodes, int depth) => nodes.any((n) => n.dest == null || (depth < 6 && any(n.children, depth + 1)));
    return any(await doc.loadOutline(), 0);
  } finally {
    await doc.dispose();
  }
}

/// Replaces the outline with [entries] (levels nest under the nearest previous entry one level up).
Future<Uint8List> writeToc(Uint8List pdf, List<TocEntry> entries, {String? password}) => sfJob(() {
  final doc = _open(pdf, password);
  doc.bookmarks.clear();
  final parents = <sf.PdfBookmarkBase>[doc.bookmarks];
  for (final e in entries) {
    final level = e.level.clamp(0, parents.length - 1);
    parents.removeRange(level + 1, parents.length);
    final b = parents[level].add(e.title.trim().isEmpty ? '—' : e.title.trim());
    b.destination = sf.PdfDestination(doc.pages[e.page.clamp(0, doc.pages.count - 1)]);
    parents.add(b);
  }
  return _save(doc);
});

// ---------------------------------------------------------------------------------------------------------------
// Create fillable forms, add links

enum NewFieldKind { text, multiline, checkbox, dropdown, signature }

/// A form field to add: [rect] in page points as displayed (top-left origin).
class NewField {
  const NewField(this.page, this.rect, this.kind, this.name, {this.options = const []});
  final int page;
  final Rect rect;
  final NewFieldKind kind;
  final String name;
  final List<String> options; // dropdown choices
}

/// Adds fillable fields (AcroForm) to the pages; the result can be filled in PDF NOVA or any PDF reader.
Future<Uint8List> addFormFields(Uint8List pdf, List<NewField> fields, {String? password}) => sfJob(() {
  final doc = _open(pdf, password);
  for (final f in fields) {
    final page = doc.pages[f.page];
    final sf.PdfField field = switch (f.kind) {
      NewFieldKind.text => sf.PdfTextBoxField(page, f.name, f.rect, font: sf.PdfStandardFont(sf.PdfFontFamily.helvetica, (f.rect.height * .6).clamp(8, 14).toDouble())),
      NewFieldKind.multiline => sf.PdfTextBoxField(page, f.name, f.rect, multiline: true, font: sf.PdfStandardFont(sf.PdfFontFamily.helvetica, 11)),
      NewFieldKind.checkbox => sf.PdfCheckBoxField(page, f.name, f.rect),
      NewFieldKind.dropdown => sf.PdfComboBoxField(
        page,
        f.name,
        f.rect,
        items: [for (final o in f.options) sf.PdfListFieldItem(o, o)],
        font: sf.PdfStandardFont(sf.PdfFontFamily.helvetica, (f.rect.height * .6).clamp(8, 12).toDouble()),
      ),
      NewFieldKind.signature => sf.PdfSignatureField(page, f.name, bounds: f.rect),
    };
    doc.form.fields.add(field);
  }
  return _save(doc);
});

/// A link to add: [rect] in page points as displayed; opens [uri] (web, mailto:, tel:) or jumps to [toPage] (0-based).
class NewLink {
  const NewLink(this.page, this.rect, {this.uri, this.toPage});
  final int page;
  final Rect rect;
  final String? uri;
  final int? toPage;
}

/// Link and highlight changes in one pass: [remove] deletes the existing link annotations at those places (the
/// closest link within 4 pt of each rectangle), [add] adds links, [highlights] adds yellow highlight annotations.
/// Rectangles are page points as displayed (top-left origin). An existing link that was moved or edited is a
/// remove plus an add.
/// Comments (annotation texts: notes, pop-ups, free text) matching [pattern]: counted, or replaced when [replace] is
/// given (Find & Replace → Include comments). [pages] limits the pages (0-based).
Future<({Uint8List? bytes, int count})> commentMatches(Uint8List pdf, String pattern, {bool caseSensitive = true, String Function(String match)? replace, Set<int>? pages, String? password}) =>
    sfJob(() {
      final doc = _open(pdf, password);
      final re = RegExp(pattern, caseSensitive: caseSensitive);
      var count = 0;
      for (var i = 0; i < doc.pages.count; i++) {
        if (pages != null && !pages.contains(i)) continue;
        final annots = doc.pages[i].annotations;
        for (var j = 0; j < annots.count; j++) {
          final a = annots[j];
          String text;
          try {
            text = a.text;
          } catch (_) {
            continue; // annotation types without text (links, stamps)
          }
          final n = re.allMatches(text).length;
          if (n == 0) continue;
          count += n;
          if (replace != null) a.text = text.replaceAllMapped(re, (m) => replace(m[0]!));
        }
      }
      final out = replace == null ? null : Uint8List.fromList(doc.saveSync());
      doc.dispose();
      return (bytes: out, count: count);
    });

/// [r] of the displayed page (top-left origin, /Rotate applied: what pdfrx and the screens use) in Syncfusion's
/// annotation space (top-left origin of the unrotated page). Links, highlights and the 4 pt match of an edited link
/// were in the wrong place on a rotated page (audit 2026-11-21).
Rect _sfRect(sf.PdfPage page, Rect r) {
  final w = page.size.width, h = page.size.height;
  Offset f(Offset p) => switch (page.rotation) {
    sf.PdfPageRotateAngle.rotateAngle90 => Offset(p.dy, h - p.dx),
    sf.PdfPageRotateAngle.rotateAngle180 => Offset(w - p.dx, h - p.dy),
    sf.PdfPageRotateAngle.rotateAngle270 => Offset(w - p.dy, p.dx),
    _ => p,
  };
  return Rect.fromPoints(f(r.topLeft), f(r.bottomRight));
}

/// How added links look in the saved PDF: invisible (like most documents), a thin underline, or a thin frame.
enum LinkLook { invisible, underline, box }

Future<Uint8List> editLinks(
  Uint8List pdf, {
  List<NewLink> add = const [],
  List<(int, Rect)> remove = const [],
  List<(int, Rect)> highlights = const [],
  LinkLook look = LinkLook.invisible,
  bool pushOnTouch = false,
  String? password,
}) => sfJob(() {
  final doc = _open(pdf, password);
  for (final (pageIndex, viewRect) in remove) {
    final rect = _sfRect(doc.pages[pageIndex], viewRect);
    final annots = doc.pages[pageIndex].annotations;
    sf.PdfAnnotation? best;
    var bestD = 4.0;
    for (var i = 0; i < annots.count; i++) {
      final a = annots[i];
      if (a is! sf.PdfLinkAnnotation && a is! sf.PdfTextWebLink) continue;
      final b = a.bounds;
      final d = [b.left - rect.left, b.top - rect.top, b.right - rect.right, b.bottom - rect.bottom].map((v) => v.abs()).reduce((x, y) => x > y ? x : y);
      if (d < bestD) {
        best = a;
        bestD = d;
      }
    }
    if (best != null) annots.remove(best);
  }
  for (final l in add) {
    final page = doc.pages[l.page];
    final visible = look != LinkLook.invisible;
    final border = visible ? sf.PdfAnnotationBorder(1, 0, 0, look == LinkLook.underline ? sf.PdfBorderStyle.underline : sf.PdfBorderStyle.solid) : sf.PdfAnnotationBorder(0);
    final blue = sf.PdfColor(37, 99, 235);
    final mode = pushOnTouch ? sf.PdfHighlightMode.push : sf.PdfHighlightMode.invert;
    if (l.uri != null) {
      final a = sf.PdfUriAnnotation(bounds: _sfRect(page, l.rect), uri: l.uri!)
        ..border = border
        ..highlightMode = mode;
      if (visible) a.color = blue;
      page.annotations.add(a);
    } else {
      final a = sf.PdfDocumentLinkAnnotation(_sfRect(page, l.rect), sf.PdfDestination(doc.pages[l.toPage!.clamp(0, doc.pages.count - 1)]))
        ..border = border
        ..highlightMode = mode;
      if (visible) a.color = blue;
      page.annotations.add(a);
    }
  }
  for (final (pageIndex, rect) in highlights) {
    doc.pages[pageIndex].annotations.add(sf.PdfTextMarkupAnnotation(_sfRect(doc.pages[pageIndex], rect), '', sf.PdfColor(255, 214, 0), textMarkupAnnotationType: sf.PdfTextMarkupAnnotationType.highlight));
  }
  return _save(doc);
});

// ---------------------------------------------------------------------------------------------------------------
// PDF/A archive copy

/// One page for [buildPdfA]: its picture (JPEG, fills the page) and its words in page points (top-left origin).
class ArchivePage {
  const ArchivePage(this.width, this.height, this.jpeg, this.words);
  final double width, height;
  final Uint8List jpeg;
  final List<({String text, Rect box})> words;
}

/// A new PDF/A-2b document (Syncfusion's PDF/A writer: XMP identification, output intent, embedded fonts): every
/// page is its picture with the words laid invisibly on top, so it looks identical and stays searchable. PDF/A
/// can't be produced by editing an arbitrary PDF in place, so this is an archive *copy*.
Future<Uint8List> buildPdfA(List<ArchivePage> pages, Fonts fonts, {String title = ''}) => Isolate.run(() {
  final doc = sf.PdfDocument(conformanceLevel: sf.PdfConformanceLevel.a2b);
  if (title.isNotEmpty) doc.documentInformation.title = title;
  for (final p in pages) {
    final section = doc.sections!.add();
    section.pageSettings.size = Size(p.width, p.height);
    section.pageSettings.margins.all = 0;
    final page = section.pages.add();
    final g = page.graphics;
    g.drawImage(sf.PdfBitmap(p.jpeg), Rect.fromLTWH(0, 0, p.width, p.height));
    if (p.words.isEmpty) continue;
    g.save();
    g.setTransparency(0); // invisible, still selectable and searchable
    for (final w in p.words) {
      if (w.box.height <= 0 || w.box.width <= 0) continue;
      final font = sf.PdfTrueTypeFont(_arabic.hasMatch(w.text) ? fonts.arabic : fonts.latin, (w.box.height * .8).clamp(2, 72).toDouble());
      g.drawString(w.text, font, bounds: w.box);
    }
    g.restore();
  }
  return _save(doc);
});
