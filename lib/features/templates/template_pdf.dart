import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'template_catalog.dart';

/// The fonts templates use: Inter (sans), Gelasio (serif), Montserrat (display), Noto Naskh (Arabic fallback).
typedef TemplateFonts = ({Uint8List sans, Uint8List sansBold, Uint8List serif, Uint8List serifBold, Uint8List display, Uint8List displayBold, Uint8List arabic});

Future<TemplateFonts>? _fonts;

Future<TemplateFonts> loadTemplateFonts() => _fonts ??= () async {
  Future<Uint8List> f(String name) async => (await rootBundle.load('assets/fonts/$name')).buffer.asUint8List();
  return (
    sans: await f('Inter-Regular.ttf'),
    sansBold: await f('Inter-Bold.ttf'),
    serif: await f('hf/Gelasio-Regular.ttf'),
    serifBold: await f('hf/Gelasio-Bold.ttf'),
    display: await f('hf/Montserrat-Regular.ttf'),
    displayBold: await f('hf/Montserrat-Bold.ttf'),
    arabic: await f('NotoNaskhArabic-Regular.ttf'),
  );
}();

/// [t] filled with [values] as an A4 PDF; [labels] are the printed headings (templateLabels), [rtl] for Arabic.
Future<Uint8List> renderTemplatePdf(DocTemplate t, Map<String, String> values, Map<String, String> labels, {bool rtl = false}) async {
  final fonts = await loadTemplateFonts();
  final (category, style, accent) = (t.category, t.style, t.accent);
  return Isolate.run(() => _TemplateDoc(category, style, accent, values, labels, rtl, fonts).build());
}

class _Fonts {
  _Fonts(TemplateFonts f)
    : sans = pw.Font.ttf(f.sans.buffer.asByteData()),
      sansBold = pw.Font.ttf(f.sansBold.buffer.asByteData()),
      serif = pw.Font.ttf(f.serif.buffer.asByteData()),
      serifBold = pw.Font.ttf(f.serifBold.buffer.asByteData()),
      display = pw.Font.ttf(f.display.buffer.asByteData()),
      displayBold = pw.Font.ttf(f.displayBold.buffer.asByteData()),
      arabic = pw.Font.ttf(f.arabic.buffer.asByteData());
  final pw.Font sans, sansBold, serif, serifBold, display, displayBold, arabic;
}

class _TemplateDoc {
  _TemplateDoc(this.category, this.style, int accent, this.v, this.labels, this.rtl, TemplateFonts fonts) : accent = PdfColor.fromInt(accent), f = _Fonts(fonts);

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

  bool get serifBody => style == TemplateStyle.classic || style == TemplateStyle.elegant;
  pw.Font get bodyFont => serifBody ? f.serif : f.sans;
  pw.Font get bodyBold => serifBody ? f.serifBold : f.sansBold;
  pw.Font get headFont => switch (style) {
    TemplateStyle.classic => f.serifBold,
    TemplateStyle.elegant => f.serif,
    TemplateStyle.executive || TemplateStyle.bold => f.displayBold,
    _ => f.sansBold,
  };
  bool get sidebar => category == TemplateCategory.cv && (style == TemplateStyle.modern || style == TemplateStyle.executive);
  bool get band => style == TemplateStyle.modern || style == TemplateStyle.executive;
  static const _sidebarWidth = 190.0;

  pw.TextStyle body([double size = 10]) => pw.TextStyle(font: bodyFont, fontBold: bodyBold, fontSize: size, color: ink, lineSpacing: size * .35);

  Future<Uint8List> build() async {
    final doc = pw.Document(compress: true, title: val('title').isNotEmpty ? val('title') : val('name'), creator: 'PDF NOVA');
    final pageTheme = pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(44, 40, 44, 44),
      textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
      theme: pw.ThemeData.withFont(base: bodyFont, bold: bodyBold, fontFallback: [f.arabic]),
      buildBackground: (ctx) => _background(ctx.pageNumber),
    );
    doc.addPage(pw.MultiPage(pageTheme: pageTheme, build: (_) => sidebar ? [_header(), pw.SizedBox(height: 18), _cvColumns()] : [_header(), pw.SizedBox(height: 20), ..._body()]));
    return doc.save();
  }

  pw.Widget _background(int page) {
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

  pw.Widget _header() {
    final (title, subtitle, rawMeta) = _headerText;
    final meta = rawMeta.where((m) => m.trim().isNotEmpty && !m.trim().endsWith(':')).toList();
    final onBand = band;
    final titleColor = onBand ? PdfColors.white : (style == TemplateStyle.minimal ? ink : accent);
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
              color: style == TemplateStyle.bold ? accent : subColor,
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
      _ => block,
    };
  }

  // ------------------------------------------------------------------------------------------------ building blocks

  pw.Widget _section(String heading, List<pw.Widget> children) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 16),
    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [_sectionTitle(heading), pw.SizedBox(height: 7), ...children]),
  );

  pw.Widget _sectionTitle(String t) => switch (style) {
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
      if (p.trim().isNotEmpty)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 7),
          child: pw.Text(p.trim(), style: body(size)),
        ),
  ];

  /// Blocks separated by blank lines: the first line bold (role, heading), the rest as text.
  List<pw.Widget> _entries(String text) => [
    for (final block in text.split(RegExp(r'\n\s*\n')))
      if (block.trim().isNotEmpty)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 9),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(block.trim().split('\n').first, style: body(10.5).copyWith(font: bodyBold)),
              if (block.trim().contains('\n')) ...[pw.SizedBox(height: 2), pw.Text(block.trim().split('\n').skip(1).join('\n'), style: body())],
            ],
          ),
        ),
  ];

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
    decoration: pw.BoxDecoration(
      color: style == TemplateStyle.minimal ? const PdfColor.fromInt(0xFFF7F7F8) : _tint(.07),
      borderRadius: pw.BorderRadius.circular(style == TemplateStyle.classic || style == TemplateStyle.elegant ? 0 : 6),
      border: style == TemplateStyle.classic ? pw.Border.all(color: rule, width: .6) : null,
    ),
    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: children),
  );

  static double? _num(String s) => double.tryParse(s.replaceAll(RegExp(r'[^0-9.,-]'), '').replaceAll(',', ''));

  String _money(double n) {
    final cur = val('currency');
    final whole = n.abs().toStringAsFixed(2).split('.');
    final grouped = whole[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return '${n < 0 ? '-' : ''}$cur$grouped.${whole[1]}';
  }

  /// "Description | Qty | Price" rows → table with amounts, then subtotal / tax / total.
  List<pw.Widget> _itemsTable(String key, {bool tax = false}) {
    final items = rows(key);
    var subtotal = 0.0;
    final head = pw.TextStyle(font: f.sansBold, fontSize: 8.5, color: style == TemplateStyle.minimal ? muted : PdfColors.white, letterSpacing: .6);
    // Numbers in the sans face: lining figures line up in columns (the serif has old-style ones).
    pw.Widget cell(String t, {bool right = false, pw.TextStyle? s}) => pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: pw.Text(
        t,
        textAlign: right ? pw.TextAlign.right : pw.TextAlign.left,
        style: s ?? (right ? body(9.5).copyWith(font: f.sans) : body(9.5)),
      ),
    );
    final table = pw.Table(
      columnWidths: const {0: pw.FlexColumnWidth(5), 1: pw.FlexColumnWidth(1.2), 2: pw.FlexColumnWidth(2), 3: pw.FlexColumnWidth(2)},
      border: pw.TableBorder(
        horizontalInside: const pw.BorderSide(color: rule, width: .4),
        bottom: const pw.BorderSide(color: rule, width: .6),
      ),
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: style == TemplateStyle.minimal ? null : accent),
          children: [
            cell(label('description').toUpperCase(), s: head),
            cell(label('qty').toUpperCase(), right: true, s: head),
            cell(label('price').toUpperCase(), right: true, s: head),
            cell(label('amount').toUpperCase(), right: true, s: head),
          ],
        ),
        for (final r in items)
          () {
            final qty = r.length > 2 ? (_num(r[1]) ?? 1) : 1.0;
            final price = _num(r.length > 2 ? r[2] : (r.length > 1 ? r[1] : '')) ?? 0;
            subtotal += qty * price;
            return pw.TableRow(
              children: [cell(r.first), cell(qty == qty.roundToDouble() ? '${qty.round()}' : '$qty', right: true), cell(_money(price), right: true), cell(_money(qty * price), right: true)],
            );
          }(),
      ],
    );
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
      table,
      pw.SizedBox(height: 8),
      if (tax) ...[total(label('subtotal'), _money(subtotal)), total('${label('tax')} (${val('taxRate')}%)', _money(taxAmount))],
      total(label('total'), _money(subtotal + taxAmount), strong: true),
    ];
  }

  // ------------------------------------------------------------------------------------------------ bodies

  List<pw.Widget> _body() => switch (category) {
    TemplateCategory.cv => [
      if (val('profile').isNotEmpty) _section(label('profile'), _paragraphs(val('profile'))),
      if (val('experience').isNotEmpty) _section(label('experience'), _entries(val('experience'))),
      if (val('education').isNotEmpty) _section(label('education'), _entries(val('education'))),
      if (lines('skills').isNotEmpty)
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
      if (lines('languages').isNotEmpty) _section(label('languages'), [for (final s in lines('languages')) _bullet(s)]),
    ],
    TemplateCategory.business => [
      if (val('overview').isNotEmpty) _section(label('overview'), _paragraphs(val('overview'), size: 10.5)),
      if (lines('scope').isNotEmpty) _section(label('scope'), [for (final s in lines('scope')) _bullet(s)]),
      if (lines('pricing').isNotEmpty) _section(label('pricing'), _itemsTable('pricing')),
      if (val('terms').isNotEmpty) _section(label('terms'), _paragraphs(val('terms'))),
      if (val('contact').isNotEmpty)
        pw.Text(
          '${label('contact')}: ${val('contact')}',
          style: pw.TextStyle(font: f.sans, fontSize: 9.5, color: muted),
        ),
    ],
    TemplateCategory.invoice => [
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(child: _addressBlock(label('from'), val('from'))),
          pw.SizedBox(width: 20),
          pw.Expanded(child: _addressBlock(label('billTo'), val('billTo'))),
        ],
      ),
      pw.SizedBox(height: 22),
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
      pw.Align(
        alignment: rtl ? pw.Alignment.centerLeft : pw.Alignment.centerRight,
        child: pw.Text(val('date'), style: body()),
      ),
      pw.SizedBox(height: 14),
      pw.Text(val('to'), style: body()),
      pw.SizedBox(height: 18),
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
      if (lines('goals').isNotEmpty)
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
      if (rows('figures').isNotEmpty) ...[
        pw.Row(
          children: [
            for (final (i, r) in rows('figures').indexed) ...[
              if (i > 0) pw.SizedBox(width: 10),
              pw.Expanded(
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: rule, width: .6),
                    borderRadius: pw.BorderRadius.circular(style == TemplateStyle.classic ? 0 : 6),
                  ),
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
      if (val('intro').isNotEmpty) ...[_box(_paragraphs(val('intro'))), pw.SizedBox(height: 18)],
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
      if (lines('objectives').isNotEmpty)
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
      if (lines('highlights').isNotEmpty) _section(label('highlights'), [for (final h in lines('highlights')) _bullet(h)]),
      if (val('notes').isNotEmpty) _box([pw.Text(val('notes'), style: body().copyWith(fontStyle: pw.FontStyle.italic))]),
    ],
    TemplateCategory.checklist => [for (final c in lines('checklist')) _checkbox(c), pw.SizedBox(height: 18), if (val('notes').isNotEmpty) _section(label('notes'), _paragraphs(val('notes')))],
  };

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
    final sidePart = pw.Partition(
      width: _sidebarWidth - 44 - 16,
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: side),
    );
    final mainPart = pw.Partition(
      child: pw.Padding(
        padding: pw.EdgeInsets.only(left: rtl ? 0 : 30, right: rtl ? 30 : 0),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: main),
      ),
    );
    return pw.Partitions(children: rtl ? [mainPart, sidePart] : [sidePart, mainPart]);
  }

  pw.Widget _sideTitle(String t) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 6),
    child: pw.Text(
      t.toUpperCase(),
      style: pw.TextStyle(font: f.displayBold, fontSize: 9, color: accent, letterSpacing: 1.2),
    ),
  );
}
