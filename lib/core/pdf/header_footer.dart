import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect, Size;

import 'package:flutter/services.dart' show rootBundle;
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

import '../errors/pdf_nova_failure.dart';
import 'sf_ops.dart' show Fonts, displayedSpace;

/// What a header/footer zone shows.
enum HfContent { blank, text, pageNumber, pageOfTotal, totalPages, date, fileName, image }

/// Header/footer fonts: the app's default (Inter), open-licence look-alikes of common office fonts, the PDF standard
/// fonts (Helvetica, Times, Courier: in every PDF reader, nothing embedded) and a few popular families.
enum HfFont { sans, arial, helvetica, serif, georgia, mono, roboto, openSans, lato, montserrat }

/// The bundled TrueType files of [f] (regular, bold); null for the PDF standard fonts. See assets/fonts/hf/LICENSES.txt.
(String, String)? hfFontFiles(HfFont f) => switch (f) {
  HfFont.sans => ('assets/fonts/Inter-Regular.ttf', 'assets/fonts/Inter-Bold.ttf'),
  HfFont.arial => _hfFiles('Arimo'),
  HfFont.georgia => _hfFiles('Gelasio'),
  HfFont.roboto => _hfFiles('Roboto'),
  HfFont.openSans => _hfFiles('OpenSans'),
  HfFont.lato => _hfFiles('Lato'),
  HfFont.montserrat => _hfFiles('Montserrat'),
  HfFont.helvetica || HfFont.serif || HfFont.mono => null,
};

(String, String) _hfFiles(String name) => ('assets/fonts/hf/$name-Regular.ttf', 'assets/fonts/hf/$name-Bold.ttf');

/// The Flutter font family that shows [f] in the live preview (a standard PDF font is shown with a look-alike).
String hfPreviewFamily(HfFont f) => switch (f) {
  HfFont.sans => 'Inter',
  HfFont.arial || HfFont.helvetica => 'HfArimo',
  HfFont.serif => 'serif',
  HfFont.georgia => 'HfGelasio',
  HfFont.mono => 'monospace',
  HfFont.roboto => 'HfRoboto',
  HfFont.openSans => 'HfOpenSans',
  HfFont.lato => 'HfLato',
  HfFont.montserrat => 'HfMontserrat',
};

/// The font files an export of [s] needs: the chosen family in the chosen weight (null for a standard PDF font) and
/// Inter in that weight for text the chosen font can't show (Greek, Cyrillic…).
Future<({Uint8List? font, Uint8List fallback})> loadHfFonts(HeaderFooterSpec s) async {
  Future<Uint8List> load(String path) async => (await rootBundle.load(path)).buffer.asUint8List();
  final files = hfFontFiles(s.font);
  return (font: files == null ? null : await load(s.bold ? files.$2 : files.$1), fallback: await load(s.bold ? 'assets/fonts/Inter-Bold.ttf' : 'assets/fonts/Inter-Regular.ttf'));
}

/// One of the three zones (left, centre, right) of the header or the footer.
class HfZone {
  const HfZone({this.content = HfContent.blank, this.text = '', this.image});
  final HfContent content;
  final String text; // HfContent.text; may hold {page} {total} {date} {filename}
  final Uint8List? image; // HfContent.image: PNG or JPEG bytes

  HfZone copyWith({HfContent? content, String? text, Uint8List? Function()? image}) => HfZone(content: content ?? this.content, text: text ?? this.text, image: image == null ? this.image : image());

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
    this.bold = false,
    this.fontSize = 10,
    this.color = 0xFF171B26,
    this.margin = 24,
    this.imageHeight = 24,
    this.pages,
    this.skipFirst = false,
    this.mirrorEven = false,
    this.divider = false,
    this.fileName = '',
    this.dateText = '',
    this.pageOfTotal = 'Page {page} of {total}',
  });
  final List<HfZone> header; // left, centre, right
  final List<HfZone> footer;
  final HfFont font;
  final bool bold;
  final double fontSize;
  final int color; // ARGB
  final double margin; // from the page edges
  final double imageHeight;
  final Set<int>? pages; // 1-based; null = all
  final bool skipFirst; // "different first page": nothing on page 1
  final bool mirrorEven; // swap left and right on even pages (booklets)
  final bool divider; // a thin rule under the header and above the footer
  final String fileName;
  final String dateText;
  final String pageOfTotal; // localized, with {page} and {total}

  HeaderFooterSpec copyWith({
    List<HfZone>? header,
    List<HfZone>? footer,
    HfFont? font,
    bool? bold,
    double? fontSize,
    int? color,
    double? margin,
    double? imageHeight,
    Set<int>? Function()? pages,
    bool? skipFirst,
    bool? mirrorEven,
    bool? divider,
    String? fileName,
    String? dateText,
    String? pageOfTotal,
  }) => HeaderFooterSpec(
    header: header ?? this.header,
    footer: footer ?? this.footer,
    font: font ?? this.font,
    bold: bold ?? this.bold,
    fontSize: fontSize ?? this.fontSize,
    color: color ?? this.color,
    margin: margin ?? this.margin,
    imageHeight: imageHeight ?? this.imageHeight,
    pages: pages == null ? this.pages : pages(),
    skipFirst: skipFirst ?? this.skipFirst,
    mirrorEven: mirrorEven ?? this.mirrorEven,
    divider: divider ?? this.divider,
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

/// The divider rule for a band: 3 pt under the header band, 3 pt over the footer band, as wide as the band.
(Offset, Offset) hfDividerLine(Rect band, {required bool header}) {
  final y = header ? band.bottom + 3 : band.top - 3;
  return (Offset(band.left, y), Offset(band.right, y));
}

final _arabic = RegExp(r'[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿]');
final _latin1 = RegExp(r'^[\x00-\xff]*$');
// What the bundled (Latin-subset) families can show.
final _latinSubset = RegExp(r'^[\x20-\x7E\xA0-\u017F\u0192\u02C6-\u02DC\u2013\u2014\u2018-\u201E\u2020-\u2022\u2026\u2030\u2039\u203A\u20AC\u2122\u2212]*$');

/// Applies the header/footer to the pages in a background isolate. [font] is the chosen family's file in the chosen
/// weight (null: a standard PDF font), [fallback] Inter for text it can't show (see [loadHfFonts]).
Future<Uint8List> applyHeaderFooter(Uint8List pdf, Fonts fonts, HeaderFooterSpec spec, {String? password, Uint8List? font, Uint8List? fallback}) => Isolate.run(() {
  final sf.PdfDocument doc;
  try {
    doc = sf.PdfDocument(inputBytes: pdf, password: password);
  } catch (e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('password')) throw PdfNovaFailure(password == null ? FailureKind.encryptedPdf : FailureKind.incorrectPassword);
    throw PdfNovaFailure(FailureKind.corruptPdf, detail: e.runtimeType.toString());
  }
  try {
    final total = doc.pages.count;
    final color = sf.PdfColor((spec.color >> 16) & 0xff, (spec.color >> 8) & 0xff, spec.color & 0xff);
    final brush = sf.PdfSolidBrush(color);
    final bitmaps = <Uint8List, sf.PdfBitmap>{};
    final standard = switch (spec.font) {
      HfFont.helvetica => sf.PdfFontFamily.helvetica,
      HfFont.serif => sf.PdfFontFamily.timesRoman,
      HfFont.mono => sf.PdfFontFamily.courier,
      _ => null,
    };
    // One font object each, so every file is embedded once.
    sf.PdfFont? arabic, chosen, other;
    sf.PdfFont fontFor(String text) {
      if (_arabic.hasMatch(text)) return arabic ??= sf.PdfTrueTypeFont(fonts.arabic, spec.fontSize);
      if (standard != null && _latin1.hasMatch(text)) {
        return chosen ??= sf.PdfStandardFont(standard, spec.fontSize, style: spec.bold ? sf.PdfFontStyle.bold : sf.PdfFontStyle.regular);
      }
      if (font != null && _latinSubset.hasMatch(text)) return chosen ??= sf.PdfTrueTypeFont(font, spec.fontSize);
      return other ??= sf.PdfTrueTypeFont(fallback ?? fonts.latin, spec.fontSize);
    }

    for (var i = 0; i < total; i++) {
      final draws = hfDrawsFor(spec, i + 1, total);
      if (draws.isEmpty) continue;
      final page = doc.pages[i];
      final g = page.graphics;
      g.save();
      final size = displayedSpace(page, g);
      if (spec.divider) {
        for (final header in {for (final d in draws) d.header}) {
          final band = hfBand(size, header: header, margin: spec.margin, band: spec.bandHeight(header ? spec.header : spec.footer));
          final (a, b) = hfDividerLine(band, header: header);
          g.drawLine(sf.PdfPen(color, width: .5), a, b);
        }
      }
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
      g.restore();
    }
    return Uint8List.fromList(doc.saveSync());
  } finally {
    doc.dispose();
  }
});
