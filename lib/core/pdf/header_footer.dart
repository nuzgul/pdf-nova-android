import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect, Size;

import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

import '../errors/paperly_failure.dart';
import 'sf_ops.dart' show Fonts;

/// What a header/footer zone shows.
enum HfContent { blank, text, pageNumber, pageOfTotal, totalPages, date, fileName, image }

enum HfFont { sans, serif, mono }

/// One of the three zones (left, centre, right) of the header or the footer.
class HfZone {
  const HfZone({this.content = HfContent.blank, this.text = '', this.image});
  final HfContent content;
  final String text; // HfContent.text; may hold {page} {total} {date} {filename}
  final Uint8List? image; // HfContent.image: PNG or JPEG bytes

  HfZone copyWith({HfContent? content, String? text, Uint8List? Function()? image}) =>
      HfZone(content: content ?? this.content, text: text ?? this.text, image: image == null ? this.image : image());

  bool get isEmpty => switch (content) {
    HfContent.blank => true,
    HfContent.text => text.trim().isEmpty,
    HfContent.image => image == null,
    _ => false,
  };
}

/// A 3-zone header and footer (plain data, sendable to an isolate). Sizes are PDF points.
class HeaderFooterSpec {
  const HeaderFooterSpec({
    this.header = const [HfZone(), HfZone(), HfZone()],
    this.footer = const [HfZone(), HfZone(), HfZone()],
    this.font = HfFont.sans,
    this.fontSize = 10,
    this.color = 0xFF171B26,
    this.margin = 24,
    this.imageHeight = 24,
    this.pages,
    this.skipFirst = false,
    this.mirrorEven = false,
    this.fileName = '',
    this.dateText = '',
    this.pageOfTotal = 'Page {page} of {total}',
  });
  final List<HfZone> header; // left, centre, right
  final List<HfZone> footer;
  final HfFont font;
  final double fontSize;
  final int color; // ARGB
  final double margin; // from the page edges
  final double imageHeight;
  final Set<int>? pages; // 1-based; null = all
  final bool skipFirst; // "different first page": nothing on page 1
  final bool mirrorEven; // swap left and right on even pages (booklets)
  final String fileName;
  final String dateText;
  final String pageOfTotal; // localized, with {page} and {total}

  HeaderFooterSpec copyWith({
    List<HfZone>? header,
    List<HfZone>? footer,
    HfFont? font,
    double? fontSize,
    int? color,
    double? margin,
    double? imageHeight,
    Set<int>? Function()? pages,
    bool? skipFirst,
    bool? mirrorEven,
    String? fileName,
    String? dateText,
    String? pageOfTotal,
  }) => HeaderFooterSpec(
    header: header ?? this.header,
    footer: footer ?? this.footer,
    font: font ?? this.font,
    fontSize: fontSize ?? this.fontSize,
    color: color ?? this.color,
    margin: margin ?? this.margin,
    imageHeight: imageHeight ?? this.imageHeight,
    pages: pages == null ? this.pages : pages(),
    skipFirst: skipFirst ?? this.skipFirst,
    mirrorEven: mirrorEven ?? this.mirrorEven,
    fileName: fileName ?? this.fileName,
    dateText: dateText ?? this.dateText,
    pageOfTotal: pageOfTotal ?? this.pageOfTotal,
  );

  bool get isEmpty => [...header, ...footer].every((z) => z.isEmpty);

  /// Height of the header/footer band: the text line or the tallest picture.
  double bandHeight(List<HfZone> zones) => math.max(fontSize * 1.3, zones.any((z) => z.content == HfContent.image && z.image != null) ? imageHeight : 0);
}

/// Something to draw in one zone on one page: text, or a picture.
class HfDraw {
  const HfDraw({required this.header, required this.zone, this.text, this.image});
  final bool header;
  final int zone; // 0 left, 1 centre, 2 right (after mirroring)
  final String? text;
  final Uint8List? image;
}

/// What to draw on page [page] (1-based) of [total]; pure, shared by the live preview and the PDF export.
List<HfDraw> hfDrawsFor(HeaderFooterSpec s, int page, int total) {
  if (s.skipFirst && page == 1) return const [];
  if (s.pages != null && !s.pages!.contains(page)) return const [];
  String tokens(String t) => t.replaceAll('{page}', '$page').replaceAll('{total}', '$total').replaceAll('{date}', s.dateText).replaceAll('{filename}', s.fileName);
  final mirror = s.mirrorEven && page.isEven;
  final out = <HfDraw>[];
  for (final (header, zones) in [(true, s.header), (false, s.footer)]) {
    for (var i = 0; i < 3 && i < zones.length; i++) {
      final z = zones[i];
      if (z.isEmpty) continue;
      final at = mirror ? 2 - i : i;
      if (z.content == HfContent.image) {
        out.add(HfDraw(header: header, zone: at, image: z.image));
        continue;
      }
      final text = switch (z.content) {
        HfContent.text => tokens(z.text),
        HfContent.pageNumber => '$page',
        HfContent.pageOfTotal => tokens(s.pageOfTotal),
        HfContent.totalPages => '$total',
        HfContent.date => s.dateText,
        HfContent.fileName => s.fileName,
        HfContent.blank || HfContent.image => '',
      };
      if (text.trim().isNotEmpty) out.add(HfDraw(header: header, zone: at, text: text));
    }
  }
  return out;
}

/// The band a zone's content sits in on a [page]-sized page: [margin] from the edges, [band] tall.
Rect hfBand(Size page, {required bool header, required double margin, required double band}) =>
    Rect.fromLTWH(margin, header ? margin : page.height - margin - band, math.max(0, page.width - 2 * margin), band);

/// Left/centre/right placement of a [w]×[h] item in [band]; pictures never take more than a third of the width.
Rect hfPlace(Rect band, int zone, double w, double h) {
  final x = switch (zone) {
    0 => band.left,
    2 => band.right - w,
    _ => band.center.dx - w / 2,
  };
  return Rect.fromLTWH(x, band.center.dy - h / 2, w, h);
}

final _arabic = RegExp(r'[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿]');
final _latin1 = RegExp(r'^[\x00-\xff]*$');

/// Applies the header/footer to the pages in a background isolate.
Future<Uint8List> applyHeaderFooter(Uint8List pdf, Fonts fonts, HeaderFooterSpec spec, {String? password}) => Isolate.run(() {
  final sf.PdfDocument doc;
  try {
    doc = sf.PdfDocument(inputBytes: pdf, password: password);
  } catch (e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('password')) throw PaperlyFailure(password == null ? FailureKind.encryptedPdf : FailureKind.incorrectPassword);
    throw PaperlyFailure(FailureKind.corruptPdf, detail: e.runtimeType.toString());
  }
  try {
    final total = doc.pages.count;
    final color = sf.PdfColor((spec.color >> 16) & 0xff, (spec.color >> 8) & 0xff, spec.color & 0xff);
    final brush = sf.PdfSolidBrush(color);
    final bitmaps = <Uint8List, sf.PdfBitmap>{};
    sf.PdfFont fontFor(String text) {
      if (_arabic.hasMatch(text)) return sf.PdfTrueTypeFont(fonts.arabic, spec.fontSize);
      if (spec.font != HfFont.sans && _latin1.hasMatch(text)) {
        return sf.PdfStandardFont(spec.font == HfFont.serif ? sf.PdfFontFamily.timesRoman : sf.PdfFontFamily.courier, spec.fontSize);
      }
      return sf.PdfTrueTypeFont(fonts.latin, spec.fontSize);
    }

    for (var i = 0; i < total; i++) {
      final draws = hfDrawsFor(spec, i + 1, total);
      if (draws.isEmpty) continue;
      final page = doc.pages[i];
      final size = page.getClientSize();
      final g = page.graphics;
      for (final d in draws) {
        final band = hfBand(size, header: d.header, margin: spec.margin, band: spec.bandHeight(d.header ? spec.header : spec.footer));
        if (d.image != null) {
          final bmp = bitmaps.putIfAbsent(d.image!, () => sf.PdfBitmap(d.image!));
          var h = spec.imageHeight, w = h * bmp.width / math.max(1, bmp.height);
          if (w > band.width / 3) {
            w = band.width / 3;
            h = w * bmp.height / math.max(1, bmp.width);
          }
          g.drawImage(bmp, hfPlace(band, d.zone, w, h));
        } else {
          final text = d.text!;
          final font = fontFor(text);
          final m = font.measureString(text);
          final w = math.min(m.width + 1, band.width), h = m.height;
          g.drawString(
            text,
            font,
            brush: brush,
            bounds: hfPlace(band, d.zone, w, h),
            format: sf.PdfStringFormat(lineAlignment: sf.PdfVerticalAlignment.middle, textDirection: _arabic.hasMatch(text) ? sf.PdfTextDirection.rightToLeft : sf.PdfTextDirection.none),
          );
        }
      }
    }
    return Uint8List.fromList(doc.saveSync());
  } finally {
    doc.dispose();
  }
});
