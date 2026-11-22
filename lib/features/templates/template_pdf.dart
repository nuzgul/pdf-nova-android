import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'template_catalog.dart';

/// The fonts templates use: Inter (sans), Gelasio (serif + italic), Montserrat (display), Noto Naskh (Arabic fallback).
typedef TemplateFonts = ({Uint8List sans, Uint8List sansBold, Uint8List serif, Uint8List serifBold, Uint8List serifItalic, Uint8List display, Uint8List displayBold, Uint8List arabic});

Future<TemplateFonts>? _fonts;

Future<TemplateFonts> loadTemplateFonts() => _fonts ??= () async {
  Future<Uint8List> f(String name) async => (await rootBundle.load('assets/fonts/$name')).buffer.asUint8List();
  return (
    sans: await f('Inter-Regular.ttf'),
    sansBold: await f('Inter-Bold.ttf'),
    serif: await f('hf/Gelasio-Regular.ttf'),
    serifBold: await f('hf/Gelasio-Bold.ttf'),
    serifItalic: await f('nova/Gelasio-Italic.ttf'),
    display: await f('hf/Montserrat-Regular.ttf'),
    displayBold: await f('hf/Montserrat-Bold.ttf'),
    arabic: await f('NotoNaskhArabic-Regular.ttf'),
  );
}();

/// [t] filled with [values] as an A4 PDF; [labels] are the printed headings (templateLabels), [rtl] for Arabic.
/// [top] / [bottom]: page margins (points); a design from My designs moves the text into its blank band.
Future<Uint8List> renderTemplatePdf(DocTemplate t, Map<String, String> values, Map<String, String> labels, {bool rtl = false, double top = 40, double bottom = 44}) async {
  final fonts = await loadTemplateFonts();
  final (category, style, accent) = (t.category, t.style, t.accent);
  return Isolate.run(() => _TemplateDoc(category, style, accent, values, labels, rtl, fonts, top: top, bottom: bottom).build());
}

class _Fonts {
  _Fonts(TemplateFonts f)
    : sans = pw.Font.ttf(f.sans.buffer.asByteData()),
      sansBold = pw.Font.ttf(f.sansBold.buffer.asByteData()),
      serif = pw.Font.ttf(f.serif.buffer.asByteData()),
      serifBold = pw.Font.ttf(f.serifBold.buffer.asByteData()),
      serifItalic = pw.Font.ttf(f.serifItalic.buffer.asByteData()),
      display = pw.Font.ttf(f.display.buffer.asByteData()),
      displayBold = pw.Font.ttf(f.displayBold.buffer.asByteData()),
      arabic = pw.Font.ttf(f.arabic.buffer.asByteData());
  final pw.Font sans, sansBold, serif, serifBold, serifItalic, display, displayBold, arabic;
}

/// A titled section. Inside a side-by-side column it is laid out flat (see [_TemplateDoc._columns]): those columns
/// break only between their own children, so a long section still flows over pages.
class _Section extends pw.Column {
  _Section(List<pw.Widget> children) : super(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: children);
}

class _TemplateDoc {
  _TemplateDoc(this.category, this.style, int accent, this.v, this.labels, this.rtl, TemplateFonts fonts, {this.top = 40, this.bottom = 44}) : accent = PdfColor.fromInt(accent), f = _Fonts(fonts);
  final double top, bottom;

  final TemplateCategory category;
  final TemplateStyle style;
  final PdfColor accent;
  final Map<String, String> v, labels;
  final bool rtl;
  final _Fonts f;

  static const ink = PdfColor.fromInt(0xFF1F2937);
  static const muted = PdfColor.fromInt(0xFF6B7280);
  static const rule = PdfColor.fromInt(0xFFD1D5DB);
  static const gold = PdfColor.fromInt(0xFFB08D57);

  String val(String k) => (v[k] ?? '').trim();
  String label(String k) => labels[k] ?? k;
  List<String> lines(String k) => [
    for (final l in val(k).split('\n'))
      if (l.trim().isNotEmpty) l.trim(),
  ];
  List<List<String>> rows(String k) => [for (final l in lines(k)) l.split('|').map((c) => c.trim()).toList()];

  bool get serifBody => style == TemplateStyle.classic || style == TemplateStyle.elegant || style == TemplateStyle.atelier;
  pw.Font get bodyFont => serifBody ? f.serif : f.sans;
  pw.Font get bodyBold => serifBody ? f.serifBold : f.sansBold;
  pw.Font get headFont => switch (style) {
    TemplateStyle.classic => f.serifBold,
    TemplateStyle.elegant || TemplateStyle.atelier => f.serif,
    TemplateStyle.executive || TemplateStyle.bold || TemplateStyle.meridian || TemplateStyle.folio => f.displayBold,
    _ => f.sansBold,
  };
  bool get sidebar => (category == TemplateCategory.cv && (style == TemplateStyle.modern || style == TemplateStyle.executive)) || style == TemplateStyle.folio;
  bool get band => style == TemplateStyle.modern || style == TemplateStyle.executive;
  static const _sidebarWidth = 190.0;

  /// The premium layouts: meta as label / value pairs, running footer with page numbers, richer totals and sign-off.
  bool get premium => style == TemplateStyle.atelier || style == TemplateStyle.meridian || style == TemplateStyle.folio;

  /// Meridian: a lighter companion of each dark panel colour (kicker, rule under the panel, section tabs).
  PdfColor get highlight => PdfColor.fromInt(const {0xFF0B2545: 0xFF5FA8D3, 0xFF0B3B2E: 0xFF6CC4A1, 0xFF2B1D3A: 0xFFB794D6}[accent.toInt()] ?? 0xFF5FA8D3);
  static const panel = PdfColor.fromInt(0xFFF3F5F8);

  /// Atelier: body content starts here; section headings hang in the margin to its left.
  static const _hang = 112.0, _hangGap = 18.0;

  /// Folio: fields that move from the main column to the rail.
  static const _railKeys = {
    TemplateCategory.cv: ['skills', 'languages'],
    TemplateCategory.business: ['contact'],
    TemplateCategory.invoice: ['from', 'billTo'],
    TemplateCategory.letter: ['to'],
    TemplateCategory.planner: ['goals'],
    TemplateCategory.report: ['figures'],
    TemplateCategory.forms: ['intro'],
    TemplateCategory.education: ['objectives'],
    TemplateCategory.personal: ['highlights'],
    TemplateCategory.checklist: ['notes'],
  };
  bool _off(String k) => style == TemplateStyle.folio && _railKeys[category]!.contains(k);

  var _sectionNo = 0;

  pw.TextStyle body([double size = 10]) => pw.TextStyle(font: bodyFont, fontBold: bodyBold, fontSize: size, color: ink, lineSpacing: size * .35);

  Future<Uint8List> build() async {
    final doc = pw.Document(compress: true, title: val('title').isNotEmpty ? val('title') : val('name'), creator: 'PDF NOVA');
    final pageTheme = pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.fromLTRB(44, top, 44, bottom),
      textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
      theme: pw.ThemeData.withFont(base: bodyFont, bold: bodyBold, italic: style == TemplateStyle.atelier ? f.serifItalic : null, fontFallback: [f.arabic]),
      buildBackground: (ctx) => _background(ctx.pageNumber),
    );
    final hangIndent = pw.EdgeInsets.only(left: rtl ? 0 : _hang + _hangGap, right: rtl ? _hang + _hangGap : 0);
    doc.addPage(
      pw.MultiPage(
        pageTheme: pageTheme,
        footer: premium ? _footer : null,
        build: (_) => switch (style) {
          TemplateStyle.folio => [
            _columns(_rail(), [
              _header(),
              pw.SizedBox(height: 22),
              ..._body(),
            ]),
          ],
          // Atelier: everything that is not a hanging section sits in the content column.
          TemplateStyle.atelier => [_header(), pw.SizedBox(height: 24), for (final w in _body()) w is pw.Partitions ? w : pw.Padding(padding: hangIndent, child: w)],
          _ when sidebar => [_header(), pw.SizedBox(height: 18), _cvColumns()],
          _ => [_header(), pw.SizedBox(height: 20), ..._body()],
        },
      ),
    );
    return doc.save();
  }

  String get _docTitle => [_headerText.$1, _headerText.$2].where((s) => s.isNotEmpty).join('  ·  ');

  /// Premium running footer: document title and "page / pages" on every page (Folio: under the main column only).
  pw.Widget _footer(pw.Context ctx) {
    final s = pw.TextStyle(font: f.sans, fontSize: 7.5, color: muted, letterSpacing: .3);
    final inset = style == TemplateStyle.folio ? _sidebarWidth - 44 - 16 + 30 : 0.0;
    return pw.Container(
      margin: pw.EdgeInsets.only(top: 14, left: rtl ? 0 : inset, right: rtl ? inset : 0),
      padding: const pw.EdgeInsets.only(top: 6),
      decoration: pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: style == TemplateStyle.atelier ? ink : rule, width: style == TemplateStyle.atelier ? .8 : .5)),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(child: pw.Text(_docTitle, style: s, maxLines: 1)),
          pw.Text('${ctx.pageNumber} / ${ctx.pagesCount}', style: s),
        ],
      ),
    );
  }

  pw.Widget _background(int page) {
    if (style == TemplateStyle.folio) {
      return pw.FullPage(
        ignoreMargins: true,
        child: pw.Stack(
          children: [
            pw.Positioned(left: rtl ? null : 0, right: rtl ? 0 : null, top: 0, bottom: 0, child: pw.Container(width: _sidebarWidth, color: _tint(.07))),
            pw.Positioned(left: rtl ? null : 0, right: rtl ? 0 : null, top: 0, bottom: 0, child: pw.Container(width: 6, color: accent)),
          ],
        ),
      );
    }
    if (style == TemplateStyle.meridian) {
      return pw.FullPage(
        ignoreMargins: true,
        child: pw.Column(
          children: page == 1
              ? [
                  pw.Container(height: 128, color: accent),
                  pw.Container(height: 3, color: highlight),
                  if (_pairs.isNotEmpty) pw.Container(height: 46, color: panel),
                ]
              : [pw.Container(height: 8, color: accent)],
        ),
      );
    }
    if (style == TemplateStyle.slate) {
      return pw.FullPage(
        ignoreMargins: true,
        child: pw.Column(children: [pw.Container(height: 5, color: accent)]),
      );
    }
    if (sidebar) {
      return pw.FullPage(
        ignoreMargins: true,
        child: pw.Stack(
          children: [
            pw.Positioned(
              left: rtl ? null : 0,
              right: rtl ? 0 : null,
              top: 0,
              bottom: 0,
              child: pw.Container(width: _sidebarWidth, color: style == TemplateStyle.executive ? const PdfColor.fromInt(0xFFF3F1EC) : _tint(.08)),
            ),
            if (page == 1) pw.Positioned(left: 0, right: 0, top: 0, child: pw.Container(height: 122, color: accent)),
          ],
        ),
      );
    }
    if (band && page == 1) {
      return pw.FullPage(
        ignoreMargins: true,
        child: pw.Column(
          children: [
            pw.Container(height: 122, color: accent),
            if (style == TemplateStyle.executive) pw.Container(height: 3, color: gold),
          ],
        ),
      );
    }
    if (style == TemplateStyle.bold) {
      return pw.FullPage(
        ignoreMargins: true,
        child: pw.Align(
          alignment: rtl ? pw.Alignment.topLeft : pw.Alignment.topRight,
          child: pw.Container(width: 150, height: 10, color: accent),
        ),
      );
    }
    return pw.SizedBox();
  }

  PdfColor _tint(double a) => PdfColor(accent.red * a + (1 - a), accent.green * a + (1 - a), accent.blue * a + (1 - a));

  // ------------------------------------------------------------------------------------------------ header

  (String, String, List<String>) get _headerText => switch (category) {
    TemplateCategory.cv => (val('name'), val('jobTitle'), sidebar ? const <String>[] : [val('email'), val('phone'), val('location')]),
    TemplateCategory.business => (val('title'), val('company'), ['${label('preparedFor')}: ${val('client')}', val('date')]),
    TemplateCategory.invoice => (label('invoiceWord'), val('company'), ['# ${val('invoiceNo')}', '${label('date')}: ${val('date')}', '${label('dueDate')}: ${val('dueDate')}']),
    TemplateCategory.letter => (lines('from').firstOrNull ?? '', lines('from').skip(1).join(' · '), const <String>[]),
    TemplateCategory.planner => (val('title'), val('period'), const <String>[]),
    TemplateCategory.report => (val('title'), val('subtitle'), [val('author'), val('date')]),
    TemplateCategory.forms => (val('title'), val('organization'), const <String>[]),
    TemplateCategory.education => (val('title'), [val('course'), val('grade')].where((s) => s.isNotEmpty).join(' · '), [val('teacher'), val('date')]),
    TemplateCategory.personal => (val('title'), val('name'), [val('date')]),
    TemplateCategory.checklist => (val('title'), val('owner'), [val('date')]),
  };

  /// Premium header facts as (label, value): never what the title / subtitle already say; an invoice adds its total.
  List<(String, String)> get _pairs => [
    for (final k in switch (category) {
      TemplateCategory.cv => const ['email', 'phone', 'location'],
      TemplateCategory.business => const ['client', 'date'],
      TemplateCategory.invoice => const ['invoiceNo', 'date', 'dueDate'],
      TemplateCategory.letter || TemplateCategory.personal || TemplateCategory.checklist => const ['date'],
      TemplateCategory.report => const ['author', 'date'],
      TemplateCategory.education => const ['teacher', 'date'],
      TemplateCategory.planner || TemplateCategory.forms => const <String>[],
    })
      if (val(k).isNotEmpty) (label(k == 'client' ? 'preparedFor' : k), val(k)),
    if (category == TemplateCategory.invoice && lines('items').isNotEmpty) (label('total'), _money(_subtotal('items') * (1 + (_num(val('taxRate')) ?? 0) / 100))),
  ];

  pw.Widget _header() {
    final (title, subtitle, rawMeta) = _headerText;
    if (style == TemplateStyle.atelier) return _atelierHeader(title, subtitle);
    if (style == TemplateStyle.meridian) return _meridianHeader(title, subtitle);
    if (style == TemplateStyle.folio) return _folioHeader(title, subtitle);
    final meta = rawMeta.where((m) => m.trim().isNotEmpty && !m.trim().endsWith(':')).toList();
    final onBand = band;
    final titleColor = onBand ? PdfColors.white : (style == TemplateStyle.minimal || style == TemplateStyle.slate ? ink : accent);
    final subColor = onBand ? const PdfColor(1, 1, 1, .85) : muted;
    final upper = style == TemplateStyle.executive;
    final titleSize = switch (style) {
      TemplateStyle.bold => 30.0,
      TemplateStyle.elegant => 28.0,
      TemplateStyle.minimal => 22.0,
      _ => 25.0,
    };
    final titleW = pw.Text(
      upper ? title.toUpperCase() : title,
      style: pw.TextStyle(font: headFont, fontSize: titleSize, color: titleColor, letterSpacing: upper || style == TemplateStyle.minimal ? 1.2 : 0),
    );
    final subW = subtitle.isEmpty
        ? null
        : pw.Text(
            style == TemplateStyle.minimal ? subtitle.toUpperCase() : subtitle,
            style: pw.TextStyle(
              font: f.sans,
              fontSize: style == TemplateStyle.minimal ? 9 : 11.5,
              color: style == TemplateStyle.bold || style == TemplateStyle.slate ? accent : subColor,
              letterSpacing: style == TemplateStyle.minimal ? 1.6 : 0,
            ),
          );
    final metaW = meta.isEmpty
        ? null
        : pw.Column(
            crossAxisAlignment: style == TemplateStyle.elegant ? pw.CrossAxisAlignment.center : pw.CrossAxisAlignment.end,
            children: [
              for (final m in meta)
                pw.Text(
                  m,
                  style: pw.TextStyle(font: f.sans, fontSize: 9, color: onBand ? const PdfColor(1, 1, 1, .9) : muted),
                ),
            ],
          );
    if (style == TemplateStyle.elegant) {
      return pw.Column(
        children: [
          pw.Divider(color: accent, thickness: .6, height: 6),
          pw.Divider(color: accent, thickness: .6, height: 4),
          pw.SizedBox(height: 10),
          titleW,
          if (subW != null) ...[pw.SizedBox(height: 4), subW],
          if (metaW != null) ...[
            pw.SizedBox(height: 6),
            pw.Text(
              meta.join('  ·  '),
              style: pw.TextStyle(font: f.sans, fontSize: 9, color: muted),
            ),
          ],
          pw.SizedBox(height: 10),
          pw.Divider(color: accent, thickness: .6, height: 4),
          pw.Divider(color: accent, thickness: .6, height: 6),
        ],
      );
    }
    final block = pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        if (style == TemplateStyle.bold) ...[pw.Container(width: 8, height: 44, color: accent), pw.SizedBox(width: 12)],
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              titleW,
              if (subW != null) ...[pw.SizedBox(height: 4), subW],
            ],
          ),
        ),
        if (metaW != null) ...[pw.SizedBox(width: 16), metaW],
      ],
    );
    return switch (style) {
      TemplateStyle.modern || TemplateStyle.executive => pw.SizedBox(
        height: 82,
        child: pw.Align(alignment: pw.Alignment.bottomLeft, child: block),
      ),
      TemplateStyle.classic => pw.Column(
        children: [
          block,
          pw.SizedBox(height: 10),
          pw.Container(height: 2, color: accent),
        ],
      ),
      TemplateStyle.minimal => pw.Column(
        children: [
          block,
          pw.SizedBox(height: 12),
          pw.Divider(color: rule, thickness: .5, height: 1),
        ],
      ),
      TemplateStyle.slate => pw.Column(
        children: [
          pw.SizedBox(height: 4),
          block,
          pw.SizedBox(height: 12),
          pw.Container(height: .8, color: rule),
        ],
      ),
      _ => block,
    };
  }

  /// Letter-spaced small caps; no tracking in Arabic, where spacing would break the joined letters apart.
  pw.TextStyle _caps(double size, PdfColor color, {double spacing = 1.6}) => pw.TextStyle(font: f.displayBold, fontSize: size, color: color, letterSpacing: rtl ? 0 : spacing);

  /// One (label, value) fact: small caps label over the value.
  pw.Widget _pair((String, String) p, {PdfColor? valueColor, bool strong = false}) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    mainAxisSize: pw.MainAxisSize.min,
    children: [
      pw.Text(p.$1.toUpperCase(), style: _caps(6.5, muted, spacing: 1.2)),
      pw.SizedBox(height: 2.5),
      pw.Text(
        p.$2,
        style: pw.TextStyle(font: strong ? f.sansBold : f.sans, fontSize: 9.5, color: valueColor ?? ink),
      ),
    ],
  );

  /// Atelier: small-caps kicker over a large serif title, a heavy rule, then the facts in a row.
  pw.Widget _atelierHeader(String title, String subtitle) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      if (subtitle.isNotEmpty) ...[pw.Text(subtitle.toUpperCase(), style: _caps(8, accent, spacing: 2.2)), pw.SizedBox(height: 7)],
      pw.Text(
        title,
        style: pw.TextStyle(font: f.serif, fontSize: 34, color: ink, letterSpacing: -.4),
      ),
      pw.SizedBox(height: 12),
      pw.Container(height: 1.6, color: ink),
      if (_pairs.isNotEmpty) ...[
        pw.SizedBox(height: 9),
        pw.Wrap(
          spacing: 28,
          runSpacing: 8,
          children: [for (final (i, p) in _pairs.indexed) _pair(p, strong: category == TemplateCategory.invoice && i == _pairs.length - 1)],
        ),
        pw.SizedBox(height: 9),
        pw.Container(height: .5, color: rule),
      ],
    ],
  );

  /// Meridian: kicker and title on the dark panel, then the facts in the full-width info strip under it.
  pw.Widget _meridianHeader(String title, String subtitle) {
    final pairs = _pairs;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.SizedBox(
          height: 70,
          child: pw.Align(
            alignment: rtl ? pw.Alignment.bottomRight : pw.Alignment.bottomLeft,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                if (subtitle.isNotEmpty) ...[pw.Text(subtitle.toUpperCase(), style: _caps(8, highlight, spacing: 1.8), maxLines: 1), pw.SizedBox(height: 5)],
                // ponytail: two sizes keep a long title inside the panel; measure the text if titles get longer still.
                pw.Text(
                  title,
                  style: pw.TextStyle(font: f.displayBold, fontSize: title.length > 26 ? 19 : 26, color: PdfColors.white),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
        pw.SizedBox(height: 21),
        if (pairs.isNotEmpty)
          pw.SizedBox(
            height: 46,
            child: pw.Row(
              children: [
                for (final (i, p) in pairs.indexed)
                  pw.Expanded(
                    child: pw.Align(
                      alignment: rtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
                      child: _pair(p, strong: category == TemplateCategory.invoice && i == pairs.length - 1),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  /// Folio: title block at the top of the main column; the facts live in the rail.
  pw.Widget _folioHeader(String title, String subtitle) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        title,
        style: pw.TextStyle(font: f.displayBold, fontSize: 27, color: ink, letterSpacing: -.3),
      ),
      if (subtitle.isNotEmpty) ...[
        pw.SizedBox(height: 4),
        pw.Text(
          subtitle,
          style: pw.TextStyle(font: f.sans, fontSize: 11, color: accent),
        ),
      ],
      pw.SizedBox(height: 12),
      pw.Container(width: 44, height: 3, color: accent),
    ],
  );

  /// Folio rail: the facts, then the category's side fields (skills, addresses, goals, key figures…).
  List<pw.Widget> _rail() => [
    for (final p in _pairs) ...[
      _sideTitle(p.$1),
      pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 12),
        child: pw.Text(p.$2, style: body(9.5)),
      ),
    ],
    for (final k in _railKeys[category]!)
      if (val(k).isNotEmpty) ...[
        pw.SizedBox(height: 4),
        _sideTitle(label(k)),
        ...switch (templateFields[category]!.firstWhere((x) => x.key == k).kind) {
          FieldKind.list => [for (final s in lines(k)) _bullet(s)],
          FieldKind.rows => [
            for (final r in rows(k))
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 10),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      r.length > 1 ? r[1] : '',
                      style: pw.TextStyle(font: f.displayBold, fontSize: 18, color: accent),
                    ),
                    pw.Text(
                      r.first,
                      style: pw.TextStyle(font: f.sans, fontSize: 8, color: muted),
                    ),
                  ],
                ),
              ),
          ],
          _ => _paragraphs(val(k), size: 9.5),
        },
        pw.SizedBox(height: 12),
      ],
  ];

  // ------------------------------------------------------------------------------------------------ building blocks

  pw.Widget _section(String heading, List<pw.Widget> children) => switch (style) {
    TemplateStyle.atelier => _hanging(heading, children),
    TemplateStyle.folio => _Section([_sectionTitle(heading), pw.SizedBox(height: 8), ...children, pw.SizedBox(height: 18)]),
    _ => _Section([_sectionTitle(heading), pw.SizedBox(height: 7), ...children, pw.SizedBox(height: 16)]),
  };

  /// Atelier: the heading hangs in the left margin under an accent rule, the content runs beside it; both columns
  /// break across pages independently.
  pw.Widget _hanging(String heading, List<pw.Widget> children) {
    final head = pw.Partition(
      width: _hang,
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [pw.Container(height: 1.2, color: accent), pw.SizedBox(height: 7), _sectionTitle(heading)]),
    );
    final content = pw.Partition(
      child: pw.Padding(
        padding: pw.EdgeInsets.only(left: rtl ? 0 : _hangGap, right: rtl ? _hangGap : 0),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [pw.Container(height: .5, color: rule), pw.SizedBox(height: 8), ...children, pw.SizedBox(height: 14)],
        ),
      ),
    );
    return pw.Partitions(children: rtl ? [content, head] : [head, content]);
  }

  pw.Widget _sectionTitle(String t) => switch (style) {
    TemplateStyle.slate => pw.Row(
      children: [
        pw.Text(
          t.toUpperCase(),
          style: pw.TextStyle(font: f.sansBold, fontSize: 9.5, color: accent, letterSpacing: rtl ? 0 : 1.1),
        ),
        pw.SizedBox(width: 8),
        pw.Expanded(child: pw.Container(height: .7, color: rule)),
      ],
    ),
    TemplateStyle.atelier => pw.Text(t.toUpperCase(), style: _caps(7.5, accent, spacing: 1.5)),
    TemplateStyle.meridian => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(t.toUpperCase(), style: _caps(9.5, ink, spacing: 1.3)),
        pw.SizedBox(height: 5),
        pw.Row(
          children: [
            pw.Container(width: 30, height: 2.5, color: accent),
            pw.Expanded(child: pw.Container(height: .6, color: rule)),
          ],
        ),
      ],
    ),
    TemplateStyle.folio => pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Text(
          '${++_sectionNo}'.padLeft(2, '0'),
          style: pw.TextStyle(font: f.displayBold, fontSize: 20, color: _tint(.45)),
        ),
        pw.SizedBox(width: 9),
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 3),
          child: pw.Text(
            t,
            style: pw.TextStyle(font: f.displayBold, fontSize: 12.5, color: ink),
          ),
        ),
        pw.SizedBox(width: 10),
        pw.Expanded(
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 7),
            child: pw.Container(height: .6, color: rule),
          ),
        ),
      ],
    ),
    TemplateStyle.minimal => pw.Text(
      t.toUpperCase(),
      style: pw.TextStyle(font: f.sansBold, fontSize: 8.5, color: muted, letterSpacing: 1.6),
    ),
    TemplateStyle.modern => pw.Row(
      children: [
        pw.Container(width: 4, height: 14, color: accent),
        pw.SizedBox(width: 8),
        pw.Text(
          t,
          style: pw.TextStyle(font: f.sansBold, fontSize: 12, color: accent),
        ),
      ],
    ),
    TemplateStyle.executive => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          t.toUpperCase(),
          style: pw.TextStyle(font: f.displayBold, fontSize: 10, color: accent, letterSpacing: 1.4),
        ),
        pw.SizedBox(height: 3),
        pw.Container(width: 36, height: 2, color: gold),
      ],
    ),
    TemplateStyle.elegant => pw.Row(
      children: [
        pw.Expanded(child: pw.Divider(color: rule, thickness: .5)),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 10),
          child: pw.Text(
            t,
            style: pw.TextStyle(font: f.serif, fontSize: 13, color: accent, fontStyle: pw.FontStyle.italic),
          ),
        ),
        pw.Expanded(child: pw.Divider(color: rule, thickness: .5)),
      ],
    ),
    TemplateStyle.bold => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          t,
          style: pw.TextStyle(font: f.displayBold, fontSize: 14, color: ink),
        ),
        pw.SizedBox(height: 3),
        pw.Container(width: 28, height: 4, color: accent),
      ],
    ),
    TemplateStyle.classic => pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 3),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: rule, width: .6)),
      ),
      child: pw.Text(
        t,
        style: pw.TextStyle(font: f.serifBold, fontSize: 12.5, color: accent),
      ),
    ),
  };

  List<pw.Widget> _paragraphs(String text, {double size = 10}) => [
    for (final p in text.split(RegExp(r'\n\s*\n')))
      if (p.trim().isNotEmpty) ...[..._flow(p.trim(), body(size)), pw.SizedBox(height: 7)],
  ];

  /// Blocks separated by blank lines: the first line bold (role, heading), the rest as text.
  List<pw.Widget> _entries(String text) => [
    for (final block in text.split(RegExp(r'\n\s*\n')))
      if (block.trim().isNotEmpty) ...[
        ..._flow(block.trim().split('\n').first, body(10.5).copyWith(font: bodyBold)),
        if (block.trim().contains('\n')) ...[pw.SizedBox(height: 2), ..._flow(block.trim().split('\n').skip(1).join('\n'), body())],
        pw.SizedBox(height: 9),
      ],
  ];

  /// [text] in pieces that each fit on a page (at most [maxLines] lines / [maxChars] characters; a longer line is cut
  /// at a space). A Column moves to the next page only between its children: one block taller than a page made
  /// MultiPage add empty pages until memory ran out in release builds (its 20-page guard is an assert), or throw
  /// for the letter's body (audit 2026-11-21: a report body with single line breaks, a long CV entry).
  static List<pw.Widget> _flow(String text, pw.TextStyle style, {int maxLines = 12, int maxChars = 800}) {
    final out = <pw.Widget>[];
    var cur = <String>[];
    var chars = 0;
    void flush() {
      if (cur.isNotEmpty) out.add(pw.Text(cur.join('\n'), style: style));
      cur = [];
      chars = 0;
    }

    for (var line in text.split('\n')) {
      do {
        var piece = line;
        if (line.length > maxChars) {
          final space = line.lastIndexOf(' ', maxChars);
          final at = space > maxChars ~/ 2 ? space : maxChars;
          piece = line.substring(0, at);
          line = line.substring(at).trimLeft();
        } else {
          line = '';
        }
        if (cur.length >= maxLines || chars + piece.length > maxChars) flush();
        cur.add(piece);
        chars += piece.length;
      } while (line.isNotEmpty);
    }
    flush();
    return out;
  }

  pw.Widget _bullet(String t, {PdfColor? color}) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 4),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: 4.5,
          height: 4.5,
          margin: const pw.EdgeInsets.only(top: 4, right: 7, left: 1),
          decoration: pw.BoxDecoration(color: color ?? accent, shape: pw.BoxShape.circle),
        ),
        pw.Expanded(child: pw.Text(t, style: body())),
      ],
    ),
  );

  pw.Widget _checkbox(String t) => pw.Container(
    padding: const pw.EdgeInsets.symmetric(vertical: 6),
    decoration: const pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: rule, width: .4)),
    ),
    child: pw.Row(
      children: [
        pw.Container(
          width: 11,
          height: 11,
          margin: const pw.EdgeInsets.symmetric(horizontal: 4),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: accent, width: 1),
            borderRadius: pw.BorderRadius.circular(2),
          ),
        ),
        pw.SizedBox(width: 6),
        pw.Expanded(child: pw.Text(t, style: body(10.5))),
      ],
    ),
  );

  pw.Widget _fillLine(String caption) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 12),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          caption,
          style: pw.TextStyle(font: f.sans, fontSize: 8.5, color: muted),
        ),
        pw.Container(
          height: 18,
          decoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: rule, width: .8)),
          ),
        ),
      ],
    ),
  );

  pw.Widget _box(List<pw.Widget> children) => pw.Container(
    padding: const pw.EdgeInsets.all(12),
    decoration: switch (style) {
      TemplateStyle.atelier => pw.BoxDecoration(
        border: rtl ? pw.Border(right: pw.BorderSide(color: accent, width: 1.2)) : pw.Border(left: pw.BorderSide(color: accent, width: 1.2)),
      ),
      TemplateStyle.meridian => pw.BoxDecoration(
        color: panel,
        border: pw.Border(left: pw.BorderSide(color: accent, width: 3)),
      ),
      _ => pw.BoxDecoration(
        color: style == TemplateStyle.minimal ? const PdfColor.fromInt(0xFFF7F7F8) : _tint(.07),
        borderRadius: pw.BorderRadius.circular(style == TemplateStyle.classic || style == TemplateStyle.elegant ? 0 : 6),
        border: style == TemplateStyle.classic ? pw.Border.all(color: rule, width: .6) : null,
      ),
    },
    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: children),
  );

  static double? _num(String s) => parseAmount(s);

  String _money(double n) {
    final cur = val('currency');
    final whole = n.abs().toStringAsFixed(2).split('.');
    final grouped = whole[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return '${n < 0 ? '-' : ''}$cur$grouped.${whole[1]}';
  }

  static double _qty(List<String> r) => r.length > 2 ? (_num(r[1]) ?? 1) : 1.0;
  static double _price(List<String> r) => _num(r.length > 2 ? r[2] : (r.length > 1 ? r[1] : '')) ?? 0;
  double _subtotal(String key) => rows(key).fold(0.0, (s, r) => s + _qty(r) * _price(r));

  /// "Description | Qty | Price" rows → table with amounts, then subtotal / tax / total.
  List<pw.Widget> _itemsTable(String key, {bool tax = false}) {
    final items = rows(key);
    var subtotal = 0.0;
    final head = pw.TextStyle(
      font: style == TemplateStyle.atelier ? f.displayBold : f.sansBold,
      fontSize: style == TemplateStyle.atelier ? 7.5 : 8.5,
      color: switch (style) {
        TemplateStyle.minimal => muted,
        TemplateStyle.slate => accent,
        TemplateStyle.atelier => ink,
        _ => PdfColors.white,
      },
      letterSpacing: style == TemplateStyle.atelier ? 1.2 : .6,
    );
    // Numbers in the sans face: lining figures line up in columns (the serif has old-style ones).
    pw.Widget cell(String t, {bool right = false, pw.TextStyle? s}) => pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: pw.Text(
        t,
        textAlign: right ? pw.TextAlign.right : pw.TextAlign.left,
        style: s ?? (right ? body(9.5).copyWith(font: f.sans) : body(9.5)),
      ),
    );
    const widths = {0: pw.FlexColumnWidth(5), 1: pw.FlexColumnWidth(1.2), 2: pw.FlexColumnWidth(2), 3: pw.FlexColumnWidth(2)};
    pw.TableBorder border({bool first = true, bool last = true}) => pw.TableBorder(
      top: first && style == TemplateStyle.atelier ? const pw.BorderSide(color: ink, width: 1.2) : pw.BorderSide.none,
      horizontalInside: const pw.BorderSide(color: rule, width: .4),
      bottom: last ? pw.BorderSide(color: style == TemplateStyle.atelier ? ink : rule, width: .6) : const pw.BorderSide(color: rule, width: .4),
    );
    final tableRows = [
      pw.TableRow(
        decoration: pw.BoxDecoration(
          color: switch (style) {
            TemplateStyle.minimal || TemplateStyle.atelier => null,
            TemplateStyle.slate => _tint(.12),
            _ => accent,
          },
        ),
        children: [
          cell(label('description').toUpperCase(), s: head),
          cell(label('qty').toUpperCase(), right: true, s: head),
          cell(label('price').toUpperCase(), right: true, s: head),
          cell(label('amount').toUpperCase(), right: true, s: head),
        ],
      ),
      for (final (i, r) in items.indexed)
        () {
          final qty = _qty(r);
          final price = _price(r);
          subtotal += qty * price;
          return pw.TableRow(
            // Meridian: zebra rows for long statements.
            decoration: style == TemplateStyle.meridian && i.isOdd ? const pw.BoxDecoration(color: panel) : null,
            children: [cell(r.first), cell(qty == qty.roundToDouble() ? '${qty.round()}' : '$qty', right: true), cell(_money(price), right: true), cell(_money(qty * price), right: true)],
          );
        }(),
    ];
    // One table per row, same look: a table inside a section or a side-by-side column cannot break across pages, rows
    // can, so a long statement flows over pages wherever it sits.
    final tables = [for (final (i, r) in tableRows.indexed) pw.Table(columnWidths: widths, border: border(first: i == 0, last: i == tableRows.length - 1), children: [r])];
    final rate = tax ? (_num(val('taxRate')) ?? 0) : 0.0;
    final taxAmount = subtotal * rate / 100;
    pw.Widget total(String k, String amount, {bool strong = false}) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.end,
        children: [
          pw.Text(
            k,
            style: pw.TextStyle(font: strong ? f.sansBold : f.sans, fontSize: strong ? 12 : 10, color: strong ? accent : muted),
          ),
          pw.SizedBox(width: 18),
          pw.SizedBox(
            width: 90,
            child: pw.Text(
              amount,
              textAlign: pw.TextAlign.right,
              style: pw.TextStyle(font: strong ? f.sansBold : f.sans, fontSize: strong ? 12 : 10, color: strong ? accent : ink),
            ),
          ),
        ],
      ),
    );
    return [
      ...tables,
      pw.SizedBox(height: 8),
      if (tax) ...[total(label('subtotal'), _money(subtotal)), total('${label('tax')} (${val('taxRate')}%)', _money(taxAmount))],
      if (premium) _totalPanel(label('total'), _money(subtotal + taxAmount)) else total(label('total'), _money(subtotal + taxAmount), strong: true),
    ];
  }

  /// Premium grand total: a solid panel (Atelier: between heavy rules) so the amount due reads at a glance.
  pw.Widget _totalPanel(String k, String amount) {
    final open = style == TemplateStyle.atelier;
    final s = pw.TextStyle(font: f.displayBold, fontSize: 12.5, color: open ? ink : PdfColors.white);
    return pw.Align(
      alignment: rtl ? pw.Alignment.centerLeft : pw.Alignment.centerRight,
      child: pw.Container(
        width: 250,
        margin: const pw.EdgeInsets.only(top: 8),
        padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: open
            ? const pw.BoxDecoration(
                border: pw.Border(
                  top: pw.BorderSide(color: ink, width: 1.2),
                  bottom: pw.BorderSide(color: ink, width: 1.2),
                ),
              )
            : pw.BoxDecoration(color: accent),
        child: pw.Row(
          children: [
            pw.Expanded(child: pw.Text(k, style: s.copyWith(fontSize: 10.5))),
            pw.Text(amount, style: s),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------------------------------------ bodies

  List<pw.Widget> _body() => switch (category) {
    TemplateCategory.cv => [
      if (val('profile').isNotEmpty) _section(label('profile'), _paragraphs(val('profile'))),
      if (val('experience').isNotEmpty) _section(label('experience'), _entries(val('experience'))),
      if (val('education').isNotEmpty) _section(label('education'), _entries(val('education'))),
      if (lines('skills').isNotEmpty && style == TemplateStyle.atelier) _section(label('skills'), [pw.Text(lines('skills').join('  ·  '), style: body())]),
      if (lines('skills').isNotEmpty && style != TemplateStyle.atelier && !_off('skills'))
        _section(label('skills'), [
          pw.Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in lines('skills'))
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: pw.BoxDecoration(color: _tint(.1), borderRadius: pw.BorderRadius.circular(style == TemplateStyle.classic ? 0 : 8)),
                  child: pw.Text(s, style: body(9.5)),
                ),
            ],
          ),
        ]),
      if (lines('languages').isNotEmpty && !_off('languages')) _section(label('languages'), [for (final s in lines('languages')) _bullet(s)]),
    ],
    TemplateCategory.business => [
      if (val('overview').isNotEmpty) _section(label('overview'), _paragraphs(val('overview'), size: 10.5)),
      if (lines('scope').isNotEmpty) _section(label('scope'), [for (final s in lines('scope')) _bullet(s)]),
      if (lines('pricing').isNotEmpty) _section(label('pricing'), _itemsTable('pricing')),
      if (val('terms').isNotEmpty) _section(label('terms'), _paragraphs(val('terms'))),
      if (premium) _section(label('signature'), [_signOff()]),
      if (val('contact').isNotEmpty && !_off('contact'))
        pw.Text(
          '${label('contact')}: ${val('contact')}',
          style: pw.TextStyle(font: f.sans, fontSize: 9.5, color: muted),
        ),
    ],
    TemplateCategory.invoice => [
      if (!_off('from')) ...[
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(child: _addressBlock(label('from'), val('from'))),
            pw.SizedBox(width: 20),
            pw.Expanded(child: _addressBlock(label('billTo'), val('billTo'))),
          ],
        ),
        pw.SizedBox(height: 22),
      ],
      ..._itemsTable('items', tax: true),
      if (val('notes').isNotEmpty) ...[
        pw.SizedBox(height: 24),
        _box([
          pw.Text(
            label('notes'),
            style: pw.TextStyle(font: f.sansBold, fontSize: 9, color: accent),
          ),
          pw.SizedBox(height: 4),
          pw.Text(val('notes'), style: body(9.5)),
        ]),
      ],
    ],
    TemplateCategory.letter => [
      // Premium layouts already print the date with the header facts (Folio: the recipient sits in the rail).
      if (!premium) ...[
        pw.Align(
          alignment: rtl ? pw.Alignment.centerLeft : pw.Alignment.centerRight,
          child: pw.Text(val('date'), style: body()),
        ),
        pw.SizedBox(height: 14),
      ],
      if (!_off('to')) ...[pw.Text(val('to'), style: body()), pw.SizedBox(height: 18)],
      if (val('subject').isNotEmpty) ...[pw.Text('${label('subject')}: ${val('subject')}', style: body(10.5).copyWith(font: bodyBold)), pw.SizedBox(height: 14)],
      ..._paragraphs(val('body'), size: 10.5),
      pw.SizedBox(height: 14),
      pw.Text(val('closing'), style: body(10.5)),
      pw.SizedBox(height: 34),
      pw.Container(width: 160, height: .8, color: rule),
      pw.SizedBox(height: 4),
      pw.Text(val('signature'), style: body(10.5).copyWith(font: bodyBold)),
    ],
    TemplateCategory.planner => [
      if (lines('goals').isNotEmpty && !_off('goals'))
        _section(label('goals'), [
          _box([for (final g in lines('goals')) _bullet(g)]),
        ]),
      _weekGrid(),
      pw.SizedBox(height: 16),
      if (lines('tasks').isNotEmpty) _section(label('tasks'), [for (final t in lines('tasks')) _checkbox(t)]),
      _section(label('notes'), [
        if (val('notes').isNotEmpty) pw.Text(val('notes'), style: body()),
        for (var i = 0; i < 3; i++)
          pw.Container(
            height: 20,
            decoration: const pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(color: rule, width: .5)),
            ),
          ),
      ]),
    ],
    TemplateCategory.report => [
      if (val('summary').isNotEmpty) _section(label('summary'), [_box(_paragraphs(val('summary'), size: 10.5))]),
      if (rows('figures').isNotEmpty && !_off('figures')) ...[
        pw.Row(
          children: [
            for (final (i, r) in rows('figures').indexed) ...[
              if (i > 0) pw.SizedBox(width: 10),
              pw.Expanded(
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: switch (style) {
                    TemplateStyle.atelier => const pw.BoxDecoration(
                      border: pw.Border(top: pw.BorderSide(color: ink, width: 1.2)),
                    ),
                    TemplateStyle.meridian => pw.BoxDecoration(
                      color: panel,
                      border: pw.Border(top: pw.BorderSide(color: accent, width: 3)),
                    ),
                    _ => pw.BoxDecoration(
                      border: pw.Border.all(color: rule, width: .6),
                      borderRadius: pw.BorderRadius.circular(style == TemplateStyle.classic ? 0 : 6),
                    ),
                  },
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        r.first,
                        style: pw.TextStyle(font: f.sans, fontSize: 8.5, color: muted),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        r.length > 1 ? r[1] : '',
                        style: pw.TextStyle(font: headFont, fontSize: 17, color: accent),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        pw.SizedBox(height: 18),
      ],
      ..._entries(val('body')),
      if (val('conclusion').isNotEmpty) _section(label('conclusion'), _paragraphs(val('conclusion'))),
    ],
    TemplateCategory.forms => [
      if (val('intro').isNotEmpty && !_off('intro')) ...[_box(_paragraphs(val('intro'))), pw.SizedBox(height: 18)],
      for (final field in lines('formFields')) _fillLine(field),
      if (val('consent').isNotEmpty) ...[pw.SizedBox(height: 8), _checkbox(val('consent'))],
      pw.SizedBox(height: 26),
      pw.Row(
        children: [
          pw.Expanded(child: _fillLine(label('signature'))),
          pw.SizedBox(width: 24),
          pw.Expanded(child: _fillLine(label('date'))),
        ],
      ),
    ],
    TemplateCategory.education => [
      if (lines('objectives').isNotEmpty && !_off('objectives'))
        _section(label('objectives'), [
          _box([for (final o in lines('objectives')) _bullet(o)]),
        ]),
      if (lines('questions').isNotEmpty)
        _section(label('questions'), [
          for (final (i, q) in lines('questions').indexed)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 10),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('${i + 1}. $q', style: body(10.5)),
                  for (var k = 0; k < 2; k++)
                    pw.Container(
                      height: 20,
                      decoration: const pw.BoxDecoration(
                        border: pw.Border(bottom: pw.BorderSide(color: rule, width: .5)),
                      ),
                    ),
                ],
              ),
            ),
        ]),
      if (val('notes').isNotEmpty) _section(label('notes'), _paragraphs(val('notes'))),
    ],
    TemplateCategory.personal => [
      ..._paragraphs(val('body'), size: 11),
      pw.SizedBox(height: 8),
      if (lines('highlights').isNotEmpty && !_off('highlights')) _section(label('highlights'), [for (final h in lines('highlights')) _bullet(h)]),
      if (val('notes').isNotEmpty) _box([pw.Text(val('notes'), style: body().copyWith(fontStyle: pw.FontStyle.italic))]),
    ],
    TemplateCategory.checklist => [for (final c in lines('checklist')) _checkbox(c), pw.SizedBox(height: 18), if (val('notes').isNotEmpty && !_off('notes')) _section(label('notes'), _paragraphs(val('notes')))],
  };

  /// Premium proposals: acceptance block, one signature line for each party.
  pw.Widget _signOff() => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (final (i, who) in [val('company'), val('client')].indexed) ...[
        if (i > 0) pw.SizedBox(width: 28),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(who, style: body(10).copyWith(font: bodyBold)),
              pw.SizedBox(height: 26),
              pw.Container(height: .8, color: rule),
              pw.SizedBox(height: 3),
              pw.Text(
                '${label('signature')}  /  ${label('date')}',
                style: pw.TextStyle(font: f.sans, fontSize: 8, color: muted),
              ),
            ],
          ),
        ),
      ],
    ],
  );

  pw.Widget _addressBlock(String heading, String text) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        heading.toUpperCase(),
        style: pw.TextStyle(font: f.sansBold, fontSize: 8, color: muted, letterSpacing: 1.2),
      ),
      pw.SizedBox(height: 4),
      pw.Text(text, style: body()),
    ],
  );

  pw.Widget _weekGrid() {
    final days = (labels['days'] ?? 'Mon,Tue,Wed,Thu,Fri,Sat,Sun').split(',');
    return pw.Table(
      border: pw.TableBorder.all(color: rule, width: .5),
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: style == TemplateStyle.minimal ? const PdfColor.fromInt(0xFFF3F4F6) : _tint(.12)),
          children: [
            for (final d in days)
              pw.Padding(
                padding: const pw.EdgeInsets.all(5),
                child: pw.Text(
                  d,
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(font: f.sansBold, fontSize: 8.5, color: accent),
                ),
              ),
          ],
        ),
        pw.TableRow(children: [for (final _ in days) pw.SizedBox(height: 120)]),
      ],
    );
  }

  /// Modern / Executive CV: contact, skills and languages in a tinted column beside the main story.
  pw.Widget _cvColumns() {
    final side = <pw.Widget>[
      _sideTitle(label('contact')),
      for (final c in [val('email'), val('phone'), val('location')])
        if (c.isNotEmpty)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 3),
            child: pw.Text(c, style: body(9)),
          ),
      if (lines('skills').isNotEmpty) ...[pw.SizedBox(height: 14), _sideTitle(label('skills')), for (final s in lines('skills')) _bullet(s)],
      if (lines('languages').isNotEmpty) ...[
        pw.SizedBox(height: 14),
        _sideTitle(label('languages')),
        for (final s in lines('languages'))
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 3),
            child: pw.Text(s, style: body(9)),
          ),
      ],
    ];
    final main = <pw.Widget>[
      if (val('profile').isNotEmpty) _section(label('profile'), _paragraphs(val('profile'))),
      if (val('experience').isNotEmpty) _section(label('experience'), _entries(val('experience'))),
      if (val('education').isNotEmpty) _section(label('education'), _entries(val('education'))),
    ];
    return _columns(side, main);
  }

  static List<pw.Widget> _flat(List<pw.Widget> ws) => [for (final w in ws) ...(w is _Section ? w.children : [w])];

  /// Side column (sidebar width) beside the main column; each column breaks across pages on its own.
  pw.Widget _columns(List<pw.Widget> side, List<pw.Widget> main) {
    final sidePart = pw.Partition(
      width: _sidebarWidth - 44 - 16,
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: _flat(side)),
    );
    final mainPart = pw.Partition(
      child: pw.Padding(
        padding: pw.EdgeInsets.only(left: rtl ? 0 : 30, right: rtl ? 30 : 0),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: _flat(main)),
      ),
    );
    return pw.Partitions(children: rtl ? [mainPart, sidePart] : [sidePart, mainPart]);
  }

  pw.Widget _sideTitle(String t) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 6),
    child: pw.Text(
      t.toUpperCase(),
      style: pw.TextStyle(font: f.displayBold, fontSize: 9, color: accent, letterSpacing: rtl ? 0 : 1.2),
    ),
  );
}
