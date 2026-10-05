// Layout-aware XLSX reader for Office → PDF: styles.xml (number formats, fonts, fills, borders, alignment), shared
// strings, column widths / row heights, merged cells, page setup (paper, orientation, scale / fit-to-page, margins,
// gridlines, header/footer, print titles). Values are formatted the way Excel displays them (dates from serials,
// percentages, thousands, currency codes). Not reproduced: formulas without a cached value (shown empty), conditional
// formatting, charts, pictures, rich text inside one cell (its runs are merged into the cell's style).
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:xml/xml.dart';

import '../errors/pdf_nova_failure.dart';
import 'office_layout.dart';

class XlsxCell {
  const XlsxCell(this.text, this.run, {this.fill, this.borders = OfficeBorders.none, this.hAlign, this.vAlign = OfficeVAlign.bottom, this.wrap = false, this.numeric = false, this.indent = 0});
  final String text; // formatted display text
  final OfficeRun run; // font, size, bold, italic, underline, strike, colour (run.text is empty)
  final int? fill; // ARGB
  final OfficeBorders borders;
  final OfficeAlign? hAlign; // null = General (numbers right, text left)
  final OfficeVAlign vAlign;
  final bool wrap, numeric;
  final int indent; // alignment indent level (~3 chars each)
  OfficeAlign get align => hAlign ?? (numeric ? OfficeAlign.right : OfficeAlign.left);
}

class XlsxMerge {
  const XlsxMerge(this.r0, this.c0, this.r1, this.c1); // inclusive, 0-based
  final int r0, c0, r1, c1;
}

class XlsxSheet {
  XlsxSheet({
    required this.name,
    required this.colWidths,
    required this.rowHeights,
    required this.defaultRowHeight,
    required this.cells,
    required this.merges,
    required this.pageWidth,
    required this.pageHeight,
    required this.margins,
    this.headerMargin = 21.6,
    this.footerMargin = 21.6,
    this.scale = 1,
    this.fitToWidth,
    this.fitToHeight,
    this.gridLines = false,
    this.hCenter = false,
    this.vCenter = false,
    this.titleRows,
    this.header,
    this.footer,
  });
  final String name;
  final List<double> colWidths; // pt, one per used column
  final List<double?> rowHeights; // pt per used row; null = automatic (from the fonts / wrapped text)
  final double defaultRowHeight;
  final Map<int, Map<int, XlsxCell>> cells; // row → col → cell
  final List<XlsxMerge> merges;
  final double pageWidth, pageHeight; // pt, orientation applied
  final List<double> margins; // left, top, right, bottom (pt)
  final double headerMargin, footerMargin;
  final double scale; // pageSetup scale / 100
  final int? fitToWidth, fitToHeight; // pages (0 = automatic) when fit-to-page is on
  final bool gridLines, hCenter, vCenter;
  final (int, int)? titleRows; // print titles (inclusive, 0-based), repeated on every page
  final String? header, footer; // Excel header/footer codes (&L &C &R &P &N &A &D &F)
  int get rowCount => rowHeights.length;
  int get colCount => colWidths.length;
  bool get isEmpty => cells.isEmpty;
}

class XlsxWorkbook {
  const XlsxWorkbook(this.sheets);
  final List<XlsxSheet> sheets;
}

/// Faces the workbook's cells use (plus Calibri for headers/footers).
Set<OfficeFontKey> xlsxFontsOf(XlsxWorkbook wb) => {
  (family: 'Calibri', bold: false, italic: false),
  for (final s in wb.sheets)
    for (final row in s.cells.values)
      for (final c in row.values) (family: c.run.font, bold: c.run.bold, italic: c.run.italic),
};

// ------------------------------------------------------------------------------------------------ styles

class _Xf {
  _Xf(this.numFmt, this.font, this.fill, this.borders, this.hAlign, this.vAlign, this.wrap, this.indent);
  final String numFmt; // format code ('General' …)
  final OfficeRun font;
  final int? fill;
  final OfficeBorders borders;
  final OfficeAlign? hAlign;
  final OfficeVAlign vAlign;
  final bool wrap;
  final int indent;
}

const _builtinFormats = {
  0: 'General',
  1: '0',
  2: '0.00',
  3: '#,##0',
  4: '#,##0.00',
  9: '0%',
  10: '0.00%',
  11: '0.00E+00',
  12: '# ?/?',
  13: '# ??/??',
  14: 'dd/mm/yyyy',
  15: 'd-mmm-yy',
  16: 'd-mmm',
  17: 'mmm-yy',
  18: 'h:mm AM/PM',
  19: 'h:mm:ss AM/PM',
  20: 'h:mm',
  21: 'h:mm:ss',
  22: 'dd/mm/yyyy h:mm',
  37: '#,##0 ;(#,##0)',
  38: '#,##0 ;[Red](#,##0)',
  39: '#,##0.00;(#,##0.00)',
  40: '#,##0.00;[Red](#,##0.00)',
  45: 'mm:ss',
  46: '[h]:mm:ss',
  47: 'mmss.0',
  48: '##0.0E+0',
  49: '@',
};

// Excel's legacy indexed palette (0–63); 64/65 are the system text / background colours.
const _indexed = [
  0x000000, 0xFFFFFF, 0xFF0000, 0x00FF00, 0x0000FF, 0xFFFF00, 0xFF00FF, 0x00FFFF, 0x000000, 0xFFFFFF, 0xFF0000, 0x00FF00, 0x0000FF, 0xFFFF00, 0xFF00FF, 0x00FFFF, //
  0x800000, 0x008000, 0x000080, 0x808000, 0x800080, 0x008080, 0xC0C0C0, 0x808080, 0x9999FF, 0x993366, 0xFFFFCC, 0xCCFFFF, 0x660066, 0xFF8080, 0x0066CC, 0xCCCCFF, //
  0x000080, 0xFF00FF, 0xFFFF00, 0x00FFFF, 0x800080, 0x800000, 0x008080, 0x0000FF, 0x00CCFF, 0xCCFFFF, 0xCCFFCC, 0xFFFF99, 0x99CCFF, 0xFF99CC, 0xCC99FF, 0xFFCC99, //
  0x3366FF, 0x33CCCC, 0x99CC00, 0xFFCC00, 0xFF9900, 0xFF6600, 0x666699, 0x969696, 0x003366, 0x339966, 0x003300, 0x333300, 0x993300, 0x993366, 0x333399, 0x333333,
];

const _paperSizes = {1: (612.0, 792.0), 5: (612.0, 1008.0), 8: (841.9, 1190.6), 9: (595.3, 841.9), 11: (419.5, 595.3), 70: (297.6, 419.5)};

class _Styles {
  _Styles(XmlDocument? doc, this.themeColors) {
    if (doc == null) return;
    for (final f in descendants(doc, 'numFmt')) {
      final id = attrInt(f, 'numFmtId');
      if (id != null) numFmts[id] = attr(f, 'formatCode') ?? 'General';
    }
    for (final f in kids(descendants(doc, 'fonts').firstOrNull, 'font')) {
      fonts.add(
        OfficeRun(
          '',
          font: attr(kid(f, 'name'), 'val') ?? 'Calibri',
          size: attrNum(kid(f, 'sz'), 'val') ?? 11,
          bold: kid(f, 'b')?.let(toggleOn) ?? false,
          italic: kid(f, 'i')?.let(toggleOn) ?? false,
          underline: kid(f, 'u')?.let(toggleOn) ?? false,
          strike: kid(f, 'strike')?.let(toggleOn) ?? false,
          color: color(kid(f, 'color')) ?? 0xFF000000,
        ),
      );
    }
    for (final f in kids(descendants(doc, 'fills').firstOrNull, 'fill')) {
      final pf = kid(f, 'patternFill');
      final grad = kid(f, 'gradientFill');
      if (grad != null) {
        fills.add(color(kid(kid(grad, 'stop'), 'color')));
      } else if (pf == null || attr(pf, 'patternType') == null || attr(pf, 'patternType') == 'none') {
        fills.add(null);
      } else {
        final fg = color(kid(pf, 'fgColor')), bg = color(kid(pf, 'bgColor'));
        // Non-solid patterns are approximated by the mix of their two colours.
        fills.add(attr(pf, 'patternType') == 'solid' ? (fg ?? bg) : (fg == null ? bg : (bg == null ? _mix(fg, 0xFFFFFFFF, .5) : _mix(fg, bg, .5))));
      }
    }
    for (final b in kids(descendants(doc, 'borders').firstOrNull, 'border')) {
      OfficeSide? side(String k) {
        final e = kid(b, k);
        final st = attr(e, 'style');
        if (e == null || st == null || st == 'none') return null;
        final w = switch (st) {
          'hair' => .25,
          'medium' || 'mediumDashed' || 'mediumDashDot' || 'mediumDashDotDot' || 'slantDashDot' => 1.5,
          'thick' || 'double' => 2.25,
          _ => .75,
        };
        return OfficeSide(w, color(kid(e, 'color')) ?? 0xFF000000, dashed: st.toLowerCase().contains('dash') || st == 'dotted');
      }

      borders.add(OfficeBorders(left: side('left'), top: side('top'), right: side('right'), bottom: side('bottom')));
    }
    for (final xf in kids(descendants(doc, 'cellXfs').firstOrNull, 'xf')) {
      final al = kid(xf, 'alignment');
      final h = switch (attr(al, 'horizontal')) {
        'left' => OfficeAlign.left,
        'center' || 'centerContinuous' => OfficeAlign.center,
        'right' => OfficeAlign.right,
        'justify' || 'distributed' => OfficeAlign.justify,
        _ => null,
      };
      final v = switch (attr(al, 'vertical')) {
        'top' => OfficeVAlign.top,
        'center' || 'justify' || 'distributed' => OfficeVAlign.center,
        _ => OfficeVAlign.bottom,
      };
      final id = attrInt(xf, 'numFmtId') ?? 0;
      xfs.add(
        _Xf(
          numFmts[id] ?? _builtinFormats[id] ?? 'General',
          fonts.elementAtOrNull(attrInt(xf, 'fontId') ?? 0) ?? const OfficeRun('', font: 'Calibri'),
          fills.elementAtOrNull(attrInt(xf, 'fillId') ?? 0),
          borders.elementAtOrNull(attrInt(xf, 'borderId') ?? 0) ?? OfficeBorders.none,
          h,
          v,
          attr(al, 'wrapText') == '1' || attr(al, 'wrapText') == 'true',
          attrInt(al, 'indent') ?? 0,
        ),
      );
    }
  }

  final Map<String, int> themeColors;
  final numFmts = <int, String>{};
  final fonts = <OfficeRun>[];
  final fills = <int?>[];
  final borders = <OfficeBorders>[];
  final xfs = <_Xf>[];

  OfficeRun get defaultFont => fonts.firstOrNull ?? const OfficeRun('', font: 'Calibri');
  _Xf get defaultXf => xfs.firstOrNull ?? _Xf('General', defaultFont, null, OfficeBorders.none, null, OfficeVAlign.bottom, false, 0);

  /// SpreadsheetML colour: rgb (ARGB hex), theme index (+ tint), indexed palette, auto.
  int? color(XmlElement? e) {
    if (e == null) return null;
    final rgb = attr(e, 'rgb');
    if (rgb != null) return hexArgb(rgb.length == 8 ? rgb.substring(2) : rgb);
    final theme = attrInt(e, 'theme');
    if (theme != null) {
      const keys = ['lt1', 'dk1', 'lt2', 'dk2', 'accent1', 'accent2', 'accent3', 'accent4', 'accent5', 'accent6', 'hlink', 'folHlink'];
      final base = themeColors[keys.elementAtOrNull(theme) ?? ''] ?? (theme.isOdd ? 0xFF000000 : 0xFFFFFFFF);
      return applyExcelTint(base, attrNum(e, 'tint') ?? 0);
    }
    final idx = attrInt(e, 'indexed');
    if (idx != null) return idx == 64 ? 0xFF000000 : (idx == 65 ? 0xFFFFFFFF : (0xFF000000 | (_indexed.elementAtOrNull(idx) ?? 0)));
    return null;
  }
}

int _mix(int a, int b, double t) {
  int ch(int s) => (((a >> s) & 255) * (1 - t) + ((b >> s) & 255) * t).round();
  return 0xFF000000 | ch(16) << 16 | ch(8) << 8 | ch(0);
}

/// Excel theme tint: > 0 lightens towards white, < 0 darkens towards black (applied to HSL luminance).
int applyExcelTint(int argb, double tint) {
  if (tint == 0) return argb;
  int ch(int s) {
    final c = (argb >> s) & 255;
    return (tint > 0 ? c + (255 - c) * tint : c * (1 + tint)).round().clamp(0, 255);
  }

  return 0xFF000000 | ch(16) << 16 | ch(8) << 8 | ch(0);
}

// ------------------------------------------------------------------------------------------------ number formats

const _months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

DateTime excelDate(double serial, {bool date1904 = false}) {
  final epoch = date1904 ? DateTime.utc(1904, 1, 1) : DateTime.utc(1899, 12, 30);
  // The 1900 system counts the non-existent 29 Feb 1900: serials below 61 are one day early.
  final days = !date1904 && serial < 61 ? serial - 1 : serial;
  return epoch.add(Duration(milliseconds: (days * 86400000).round()));
}

/// Splits a format code into sections, honouring quotes and brackets.
List<String> _sections(String code) {
  final out = <String>[];
  final b = StringBuffer();
  var q = false, br = false;
  for (var i = 0; i < code.length; i++) {
    final c = code[i];
    if (c == '"' && !br) q = !q;
    if (c == '[' && !q) br = true;
    if (c == ']' && !q) br = false;
    if (c == '\\' && !q && i + 1 < code.length) {
      b.write(c + code[++i]);
      continue;
    }
    if (c == ';' && !q && !br) {
      out.add(b.toString());
      b.clear();
    } else {
      b.write(c);
    }
  }
  out.add(b.toString());
  return out;
}

bool _isDateSection(String s) {
  var q = false;
  final sb = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final c = s[i];
    if (c == '"') {
      q = !q;
      continue;
    }
    if (c == '\\') {
      i++;
      continue;
    }
    if (!q) sb.write(c);
  }
  final t = sb.toString().replaceAll(RegExp(r'\[[^\]]*\]'), '').toLowerCase();
  if (t.contains('general') || t.contains('@')) return false;
  return RegExp(r'[ymdhs]').hasMatch(t) || t.contains('am/pm');
}

/// Formats [v] like Excel does for [code]; returns (text, colour from a [Red]-style tag).
(String, int?) formatExcelNumber(double v, String code, {bool date1904 = false}) {
  final secs = _sections(code);
  var s = secs[0];
  var neg = v < 0;
  if (secs.length >= 2 && v < 0 && secs[1].isNotEmpty) {
    s = secs[1];
    neg = false; // the negative section carries its own sign / parentheses
    v = -v;
  } else if (secs.length >= 3 && v == 0 && secs[2].isNotEmpty) {
    s = secs[2];
  }
  int? color;
  s = s.replaceAllMapped(RegExp(r'\[([^\]]*)\]'), (m) {
    final t = m.group(1)!;
    final lower = t.toLowerCase();
    const named = {'red': 0xFFFF0000, 'blue': 0xFF0000FF, 'green': 0xFF00FF00, 'black': 0xFF000000, 'white': 0xFFFFFFFF, 'magenta': 0xFFFF00FF, 'cyan': 0xFF00FFFF, 'yellow': 0xFFFFFF00};
    if (named.containsKey(lower)) {
      color = named[lower];
      return '';
    }
    if (t.startsWith(r'$')) {
      final sym = t.substring(1).split('-').first; // [$€-x-fr-FR] → €
      return sym.isEmpty ? '' : '"$sym"';
    }
    if (RegExp(r'^[hms]+$', caseSensitive: false).hasMatch(t)) return t; // elapsed [h] [mm] [ss]
    return ''; // conditions, colour indexes, locale ids
  });
  if (s.trim().isEmpty || s.toLowerCase().contains('general')) return ((neg ? '-' : '') + _general(v.abs()), color);
  if (_isDateSection(s)) return (_formatDate(excelDate(v, date1904: date1904), s, v), color);
  return ((neg ? '-' : '') + _formatNumberSection(v.abs(), s), color);
}

String _general(double v) {
  if (v == v.roundToDouble() && v.abs() < 1e15) return v.toInt().toString();
  if (v.abs() >= 1e11 || (v.abs() < 1e-4 && v != 0)) return v.toStringAsExponential(5).replaceAll(RegExp(r'\.?0+e'), 'e').replaceAll('e', 'E');
  var t = v.toStringAsPrecision(10);
  if (t.contains('e')) t = v.toStringAsFixed(10);
  if (t.contains('.')) t = t.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  return t;
}

String _formatNumberSection(double v, String s) {
  // Tokenise: literals ("…", \x, and characters that are not placeholders) vs the number mask.
  final lits = <(int, String)>[]; // (position in mask, literal)
  final mask = StringBuffer();
  var q = false;
  for (var i = 0; i < s.length; i++) {
    final c = s[i];
    if (c == '"') {
      q = !q;
      continue;
    }
    if (q) {
      lits.add((mask.length, c));
      continue;
    }
    if (c == '\\' && i + 1 < s.length) {
      lits.add((mask.length, s[++i]));
      continue;
    }
    if (c == '_' && i + 1 < s.length) {
      lits.add((mask.length, ' '));
      i++;
      continue;
    }
    if (c == '*' && i + 1 < s.length) {
      i++;
      continue;
    }
    if ('0#?.,%Ee+-'.contains(c)) {
      mask.write(c);
    } else {
      lits.add((mask.length, c));
    }
  }
  var m = mask.toString();
  var x = v;
  if (m.contains('%')) x *= 100;
  final sci = RegExp(r'[Ee][+-]').hasMatch(m);
  final parts = m.replaceAll('%', '').replaceAll(RegExp(r'[Ee][+-].*$'), '').split('.');
  final intMask = parts[0], fracMask = parts.length > 1 ? parts[1] : '';
  final grouping = intMask.contains(',') && RegExp(r'[0#?],[0#?]').hasMatch(intMask);
  // Trailing commas scale by thousands.
  for (final _ in RegExp(r',+$').allMatches(intMask)) {
    x /= 1000;
  }
  final decimals = fracMask.replaceAll(RegExp(r'[^0#?]'), '').length;
  final minInt = intMask.replaceAll(RegExp(r'[^0]'), '').length;
  String body;
  if (sci) {
    body = x.toStringAsExponential(decimals).replaceAll('e', 'E').replaceAllMapped(RegExp(r'E([+-])(\d)$'), (mm) => 'E${mm.group(1)}0${mm.group(2)}');
  } else {
    final fixed = x.toStringAsFixed(decimals);
    final dot = fixed.indexOf('.');
    var ip = dot < 0 ? fixed : fixed.substring(0, dot);
    final fp = dot < 0 ? '' : fixed.substring(dot + 1);
    if (ip == '0' && minInt == 0 && decimals > 0) ip = '';
    while (ip.length < minInt) {
      ip = '0$ip';
    }
    if (grouping) {
      final b = StringBuffer();
      for (var i = 0; i < ip.length; i++) {
        if (i > 0 && (ip.length - i) % 3 == 0) b.write(',');
        b.write(ip[i]);
      }
      ip = b.toString();
    }
    body = decimals == 0 ? ip : '$ip.$fp';
  }
  // Re-insert literals: those before the mask go in front, those after it behind (the common cases: "€ ", " €", "(…)").
  final before = lits.where((l) => l.$1 == 0).map((l) => l.$2).join();
  final after = lits.where((l) => l.$1 >= m.length && m.isNotEmpty).map((l) => l.$2).join();
  final inside = lits.where((l) => l.$1 > 0 && l.$1 < m.length).map((l) => l.$2).join();
  final pct = m.contains('%') ? '%' : '';
  return '$before$body$inside$pct$after';
}

String _formatDate(DateTime d, String code, double serial) {
  final out = StringBuffer();
  var q = false;
  final hasAmPm = code.toLowerCase().contains('am/pm');
  final lower = code.toLowerCase();
  var i = 0;
  while (i < code.length) {
    final c = code[i];
    if (c == '"') {
      q = !q;
      i++;
      continue;
    }
    if (q) {
      out.write(c);
      i++;
      continue;
    }
    if (c == '\\' && i + 1 < code.length) {
      out.write(code[i + 1]);
      i += 2;
      continue;
    }
    if (lower.startsWith('am/pm', i)) {
      out.write(d.hour < 12 ? 'AM' : 'PM');
      i += 5;
      continue;
    }
    if (lower.startsWith('a/p', i)) {
      out.write(d.hour < 12 ? 'A' : 'P');
      i += 3;
      continue;
    }
    if (c == '[') {
      final end = code.indexOf(']', i);
      final t = code.substring(i + 1, end < 0 ? code.length : end).toLowerCase();
      final n = t.startsWith('h') ? (serial * 24).floor() : (t.startsWith('m') ? (serial * 1440).floor() : (serial * 86400).floor());
      out.write(n.toString().padLeft(t.length, '0'));
      i = end < 0 ? code.length : end + 1;
      continue;
    }
    final lc = c.toLowerCase();
    if ('ymdhs'.contains(lc)) {
      var n = 1;
      while (i + n < code.length && code[i + n].toLowerCase() == lc) {
        n++;
      }
      switch (lc) {
        case 'y':
          out.write(n <= 2 ? (d.year % 100).toString().padLeft(2, '0') : d.year.toString());
        case 'd':
          out.write(switch (n) {
            1 => d.day.toString(),
            2 => d.day.toString().padLeft(2, '0'),
            3 => _days[d.weekday - 1].substring(0, 3),
            _ => _days[d.weekday - 1],
          });
        case 'h':
          final h = hasAmPm ? ((d.hour + 11) % 12 + 1) : d.hour;
          out.write(n == 1 ? h.toString() : h.toString().padLeft(2, '0'));
        case 's':
          out.write(n == 1 ? d.second.toString() : d.second.toString().padLeft(2, '0'));
        case 'm':
          // Minutes when next to hours / seconds, else months.
          final prevH = RegExp(r'h[^a-z]*$', caseSensitive: false).hasMatch(code.substring(0, i)) && !RegExp(r'[dy]', caseSensitive: false).hasMatch(code.substring(math.max(0, i - 3), i));
          final nextS = RegExp(r'^[^a-z]*s', caseSensitive: false).hasMatch(code.substring(i + n));
          if (prevH || nextS) {
            out.write(n == 1 ? d.minute.toString() : d.minute.toString().padLeft(2, '0'));
          } else {
            out.write(switch (n) {
              1 => d.month.toString(),
              2 => d.month.toString().padLeft(2, '0'),
              3 => _months[d.month - 1].substring(0, 3),
              5 => _months[d.month - 1][0],
              _ => _months[d.month - 1],
            });
          }
      }
      i += n;
      continue;
    }
    if (c == '.' && i + 1 < code.length && code[i + 1] == '0') {
      var n = 0;
      while (i + 1 + n < code.length && code[i + 1 + n] == '0') {
        n++;
      }
      out.write('.${(d.millisecond / 1000).toStringAsFixed(n).substring(2)}');
      i += 1 + n;
      continue;
    }
    out.write(c);
    i++;
  }
  return out.toString();
}

// ------------------------------------------------------------------------------------------------ reader

/// "B12" → (11, 1) (0-based row, column).
(int, int) cellRef(String ref) {
  var c = 0, i = 0;
  for (; i < ref.length; i++) {
    final ch = ref.codeUnitAt(i);
    if (ch < 65 || ch > 90) break;
    c = c * 26 + (ch - 64);
  }
  return ((int.tryParse(ref.substring(i)) ?? 1) - 1, c - 1);
}

/// Digit '0' advance (em) of the workbook's Normal font, from the metric-compatible bundled face.
double _digitEm(String? family) => switch ((family ?? '').toLowerCase()) {
  'arial' || 'liberation sans' || 'helvetica' => .55615,
  'times new roman' || 'liberation serif' => .5,
  'cambria' || 'caladea' => .517,
  'courier new' || 'liberation mono' || 'consolas' => .6001,
  _ => .50684, // Calibri / Carlito and anything unknown
};

/// Excel's printed column width (pt) for a stored width in characters. The width is first quantised to screen pixels
/// with the Normal font's max digit width at 96 dpi, then laid out with the max digit width at the print resolution
/// (600 dpi), with no extra padding: the stored width already includes it. Calibri 11 (7 px / 47 device px):
/// 28 chars → 157.95 pt and 8.43 → 47.52 pt, exactly as in Excel's own PDF (the screen formula gave 150.75 / 48).
double colWidthPt(double chars, {double fontSize = 11, double digitEm = .50684}) {
  final screen = math.max(1, (fontSize * 4 / 3 * digitEm).round());
  final print = ((fontSize * _printDpi / 72).round() * digitEm).round();
  final px = ((256 * chars + 128 ~/ screen) / 256 * screen).truncate();
  return (px / screen * print).round() * 72 / _printDpi;
}

/// Default column width in characters when the sheet has no defaultColWidth: base width + 5 px padding (Calibri 11,
/// base 8 → 61 px → 8.71 chars → 49.06 pt printed, as measured in Excel 16's own PDF of test_assets xlsx_grid; the
/// earlier round-up to a multiple of 8 px printed every default column 5 % too wide).
double _defaultColChars(double base, double fontSize, double digitEm) {
  final screen = math.max(1, (fontSize * 4 / 3 * digitEm).round());
  return (base * screen + 5).truncate() / screen;
}

/// Printed row height (pt) for a row height in pt: Excel keeps the row's screen pixels and maps each one to
/// 145/24 device pixels at 600 dpi (measured on Excel 16: 15 pt → 14.52, 18.75 → 18.12, 23.25 → 22.44, 30 → 29.04).
double rowPrintPt(double pt) => ((pt * 4 / 3).round() * _rowPrintPx).round() * 72 / _printDpi;

const _printDpi = 600.0; // ponytail: Excel lays out at the printer's resolution; 600 dpi is the common driver value
const _rowPrintPx = 145 / 24; // device px per screen px (calibration knob, measured with Excel 16 + a 600-dpi driver)

XlsxWorkbook readXlsxLayout(Uint8List bytes, {int maxRows = 5000, int maxCols = 256}) {
  final a = ooxmlUnzip(bytes);
  final wb = xmlPart(a, 'xl/workbook.xml');
  if (wb == null) throw const PdfNovaFailure(FailureKind.unsupportedFile, detail: 'no xl/workbook.xml');
  final rels = relsOf(a, 'xl/workbook.xml');
  final types = relTypesOf(a, 'xl/workbook.xml');
  final themePath = types.entries.where((e) => e.value == 'theme').firstOrNull?.key.let((id) => rels[id]) ?? 'xl/theme/theme1.xml';
  final styles = _Styles(xmlPart(a, types.entries.where((e) => e.value == 'styles').firstOrNull?.key.let((id) => rels[id]) ?? 'xl/styles.xml'), themeColors(xmlPart(a, themePath)));
  final date1904 = attr(kid(wb.rootElement, 'workbookPr'), 'date1904')?.let((v) => v == '1' || v == 'true') ?? false;
  final shared = <String>[
    for (final si in kids(xmlPart(a, types.entries.where((e) => e.value == 'sharedStrings').firstOrNull?.key.let((id) => rels[id]) ?? 'xl/sharedStrings.xml')?.rootElement, 'si'))
      descendants(si, 't').map((t) => t.innerText).join(),
  ];
  // Print titles: <definedName name="_xlnm.Print_Titles" localSheetId="0">'Sheet'!$1:$1</definedName>
  final titles = <int, (int, int)>{};
  for (final dn in descendants(wb, 'definedName')) {
    if (attr(dn, 'name') != '_xlnm.Print_Titles') continue;
    final m = RegExp(r'\$(\d+):\$(\d+)').firstMatch(dn.innerText);
    final sheet = attrInt(dn, 'localSheetId');
    if (m != null && sheet != null) titles[sheet] = (int.parse(m.group(1)!) - 1, int.parse(m.group(2)!) - 1);
  }
  final sheets = <XlsxSheet>[];
  var index = -1;
  for (final s in descendants(wb, 'sheet')) {
    index++;
    if (attr(s, 'state') == 'hidden' || attr(s, 'state') == 'veryHidden') continue;
    final path = rels[relAttr(s, 'id') ?? ''];
    final doc = xmlPart(a, path);
    if (doc == null) continue;
    final root = doc.rootElement;
    final fmt = kid(root, 'sheetFormatPr');
    final defaultRowHeight = attrNum(fmt, 'defaultRowHeight') ?? 15;
    final normal = styles.defaultFont, digitEm = _digitEm(normal.font);
    final defaultColChars = attrNum(fmt, 'defaultColWidth') ?? _defaultColChars(attrNum(fmt, 'baseColWidth') ?? 8, normal.size, digitEm);
    // Columns: <col min max width hidden>.
    final colChars = <int, double>{};
    final hiddenCols = <int>{};
    for (final c in kids(kid(root, 'cols'), 'col')) {
      final min = (attrInt(c, 'min') ?? 1) - 1, max = (attrInt(c, 'max') ?? 1) - 1;
      final w = attrNum(c, 'width');
      for (var i = min; i <= math.min(max, maxCols - 1); i++) {
        if (w != null) colChars[i] = w;
        if (attr(c, 'hidden') == '1' || attr(c, 'hidden') == 'true') hiddenCols.add(i);
      }
    }
    final cells = <int, Map<int, XlsxCell>>{};
    final rowHt = <int, double>{};
    final hiddenRows = <int>{};
    var maxR = -1, maxC = -1;
    var rowIndex = -1;
    for (final row in descendants(root, 'row')) {
      rowIndex = (attrInt(row, 'r') ?? rowIndex + 2) - 1;
      if (rowIndex >= maxRows) break;
      if (attr(row, 'hidden') == '1' || attr(row, 'hidden') == 'true') hiddenRows.add(rowIndex);
      final ht = attrNum(row, 'ht');
      if (ht != null && (attr(row, 'customHeight') == '1' || attr(row, 'customHeight') == 'true' || ht != defaultRowHeight)) rowHt[rowIndex] = ht;
      var col = -1;
      for (final c in kids(row, 'c')) {
        final ref = attr(c, 'r');
        col = ref == null ? col + 1 : cellRef(ref).$2;
        if (col >= maxCols || col < 0) continue;
        final xf = styles.xfs.elementAtOrNull(attrInt(c, 's') ?? 0) ?? styles.defaultXf;
        final type = attr(c, 't');
        final v = kid(c, 'v')?.innerText;
        var text = '';
        var numeric = false;
        int? fmtColor;
        switch (type) {
          case 's':
            text = v == null ? '' : shared.elementAtOrNull(int.tryParse(v) ?? -1) ?? '';
          case 'inlineStr':
            text = descendants(kid(c, 'is'), 't').map((t) => t.innerText).join();
          case 'str' || 'e':
            text = v ?? '';
          case 'b':
            text = v == '1' ? 'TRUE' : 'FALSE';
          default:
            final n = double.tryParse(v ?? '');
            if (n != null) {
              numeric = true;
              if (xf.numFmt == '@') {
                text = _general(n);
              } else {
                final (t, col) = formatExcelNumber(n, xf.numFmt, date1904: date1904);
                text = t;
                fmtColor = col;
              }
            }
        }
        final decorated = xf.fill != null || xf.borders.left != null || xf.borders.top != null || xf.borders.right != null || xf.borders.bottom != null;
        if (text.isEmpty && !decorated) continue;
        (cells[rowIndex] ??= {})[col] = XlsxCell(
          text,
          fmtColor == null ? xf.font : xf.font.copyWith(color: fmtColor),
          fill: xf.fill,
          borders: xf.borders,
          hAlign: xf.hAlign,
          vAlign: xf.vAlign,
          wrap: xf.wrap,
          numeric: numeric,
          indent: xf.indent,
        );
        if (rowIndex > maxR) maxR = rowIndex;
        if (col > maxC) maxC = col;
      }
    }
    final merges = <XlsxMerge>[];
    for (final m in descendants(root, 'mergeCell')) {
      final parts = (attr(m, 'ref') ?? '').split(':');
      if (parts.length != 2) continue;
      final (r0, c0) = cellRef(parts[0]);
      final (r1, c1) = cellRef(parts[1]);
      merges.add(XlsxMerge(r0, c0, r1, c1));
      if (r1 > maxR) maxR = math.min(r1, maxRows - 1);
      if (c1 > maxC) maxC = math.min(c1, maxCols - 1);
    }
    // Page setup.
    final ps = kid(root, 'pageSetup');
    final landscape = attr(ps, 'orientation') == 'landscape';
    var (pw, ph) = _paperSizes[attrInt(ps, 'paperSize') ?? 9] ?? _paperSizes[9]!;
    if (landscape) (pw, ph) = (ph, pw);
    final pm = kid(root, 'pageMargins');
    double inch(String k, double def) => (attrNum(pm, k) ?? def) * 72;
    final fitToPage = attr(kid(kid(root, 'sheetPr'), 'pageSetUpPr'), 'fitToPage')?.let((v) => v == '1' || v == 'true') ?? false;
    final po = kid(root, 'printOptions');
    final hf = kid(root, 'headerFooter');
    sheets.add(
      XlsxSheet(
        name: attr(s, 'name') ?? 'Sheet',
        colWidths: [for (var c = 0; c <= maxC; c++) hiddenCols.contains(c) ? 0 : colWidthPt(colChars[c] ?? defaultColChars, fontSize: normal.size, digitEm: digitEm)],
        rowHeights: [for (var r = 0; r <= maxR; r++) hiddenRows.contains(r) ? 0 : rowHt[r]],
        defaultRowHeight: defaultRowHeight,
        cells: cells,
        merges: merges,
        pageWidth: pw,
        pageHeight: ph,
        margins: [inch('left', .7), inch('top', .75), inch('right', .7), inch('bottom', .75)],
        headerMargin: inch('header', .3),
        footerMargin: inch('footer', .3),
        scale: (attrNum(ps, 'scale') ?? 100) / 100,
        fitToWidth: fitToPage ? (attrInt(ps, 'fitToWidth') ?? 1) : null,
        fitToHeight: fitToPage ? (attrInt(ps, 'fitToHeight') ?? 1) : null,
        gridLines: attr(po, 'gridLines') == '1' || attr(po, 'gridLines') == 'true',
        hCenter: attr(po, 'horizontalCentered') == '1' || attr(po, 'horizontalCentered') == 'true',
        vCenter: attr(po, 'verticalCentered') == '1' || attr(po, 'verticalCentered') == 'true',
        titleRows: titles[index],
        header: kid(hf, 'oddHeader')?.innerText,
        footer: kid(hf, 'oddFooter')?.innerText,
      ),
    );
  }
  return XlsxWorkbook(sheets);
}
