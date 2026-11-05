// Office → PDF renderer on package:pdf's low-level API (PdfPage / PdfGraphics / PdfTtfFont): its own line breaker,
// bidi word ordering, Arabic shaping, line pitch from the fonts' hhea metrics (what Word and PowerPoint use), and a
// paginator with widow / orphan / keep-with-next rules, repeated table header rows, text columns and per-section
// headers / footers with PAGE / NUMPAGES. Three entry points: [docxToPdf], [xlsxToPdf], [pptxToPdf] (each renders in
// an isolate; the *Sync variants exist for tests). Known limits: no hyphenation, no kerning, tab stops are the
// default 0.5 in grid, a merged table cell cannot break across pages, gradients are painted as vertical bands.
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart' show Matrix4;
import 'package:pdf/pdf.dart';
// ignore: implementation_imports
import 'package:pdf/src/pdf/font/arabic.dart' as arabic;

import 'docx_read.dart';
import 'office_fonts.dart';
import 'office_layout.dart';
import 'pptx_read.dart';
import 'xlsx_read.dart';

Future<Uint8List> docxToPdf(DocxDocument doc, OfficeFontPack pack) => Isolate.run(() => docxToPdfSync(doc, pack));
Future<Uint8List> xlsxToPdf(XlsxWorkbook wb, OfficeFontPack pack) => Isolate.run(() => xlsxToPdfSync(wb, pack));
Future<Uint8List> pptxToPdf(PptxDeck deck, OfficeFontPack pack) => Isolate.run(() => pptxToPdfSync(deck, pack));

Future<Uint8List> docxToPdfSync(DocxDocument doc, OfficeFontPack pack) {
  final r = _Renderer(pack);
  _DocxPainter(r, doc).run();
  return r.save();
}

Future<Uint8List> xlsxToPdfSync(XlsxWorkbook wb, OfficeFontPack pack) {
  final r = _Renderer(pack);
  _XlsxPainter(r, wb).run();
  return r.save();
}

Future<Uint8List> pptxToPdfSync(PptxDeck deck, OfficeFontPack pack) {
  final r = _Renderer(pack);
  _PptxPainter(r, deck).run();
  return r.save();
}

const _defaultTab = 36.0; // Word / PowerPoint default tab stop, pt

// ------------------------------------------------------------------------------------------------ canvas

/// A page with top-down coordinates (y grows downwards), an optional offset / scale (XLSX print scaling).
/// An RTL word in visual order: shaped Arabic, with its leading / trailing punctuation moved to the other side
/// (the full stop of "الاتجاه." ends up on the left, as in Word).
String visualRtlWord(String word) {
  final m = _edgePunct.firstMatch(word)!;
  String rev(String t) => String.fromCharCodes(t.runes.toList().reversed);
  return '${rev(m[3]!)}${arabic.convert(m[2]!)}${rev(m[1]!)}';
}

final _edgePunct = RegExp(r'^([^\p{L}\p{N}]*)(.*?)([^\p{L}\p{N}]*)$', unicode: true, dotAll: true);

/// [line] for a left-to-right PDF paragraph (the pdf package shapes Arabic only in right-to-left ones): each run of
/// Arabic words is shaped and laid out right-to-left where it stands; punctuation at the run's two ends stays outside
/// it, as the Unicode bidi rules place it. ponytail: a run that wraps across two PDF lines keeps one visual order.
String ltrLineWithRtlRuns(String line, RegExp rtl) {
  final words = line.split(' ');
  final out = <String>[];
  for (var i = 0; i < words.length;) {
    if (!rtl.hasMatch(words[i])) {
      out.add(words[i++]);
      continue;
    }
    final run = <String>[];
    while (i < words.length && rtl.hasMatch(words[i])) {
      run.add(words[i++]);
    }
    final lead = _edgePunct.firstMatch(run.first)![1]!, trail = _edgePunct.firstMatch(run.last)![3]!;
    run[0] = run[0].substring(lead.length);
    run[run.length - 1] = run.last.substring(0, run.last.length - trail.length);
    out.add('$lead${run.reversed.map(visualRtlWord).join(' ')}$trail');
  }
  return out.join(' ');
}

class _Canvas {
  _Canvas(this.r, this.page) : g = page.getGraphics(), pageH = page.pageFormat.height;
  final _Renderer r;
  final PdfPage page;
  final PdfGraphics g;
  final double pageH;
  double ox = 0, oy = 0, s = 1;

  double tx(double x) => ox + x * s;
  double ty(double y) => pageH - (oy + y * s); // PDF y of a top-down y

  void fillRect(int argb, double x, double y, double w, double h) {
    if (w <= 0 || h <= 0) return;
    g.setFillColor(PdfColor.fromInt(argb));
    g.drawRect(tx(x), ty(y + h), w * s, h * s);
    g.fillPath();
  }

  void line(OfficeSide side, double x1, double y1, double x2, double y2) {
    g.setStrokeColor(PdfColor.fromInt(side.color));
    g.setLineWidth(side.width * s);
    if (side.dashed) g.setLineDashPattern([3 * s, 2 * s]);
    g.drawLine(tx(x1), ty(y1), tx(x2), ty(y2));
    g.strokePath();
    if (side.dashed) g.setLineDashPattern();
  }

  void image(PdfImage img, double x, double y, double w, double h) => g.drawImage(img, tx(x), ty(y + h), w * s, h * s);

  void clip(double x, double y, double w, double h) {
    g.saveContext();
    g.drawRect(tx(x), ty(y + h), w * s, h * s);
    g.clipPath();
  }

  void unclip() => g.restoreContext();

  void text(PdfFont font, double size, String t, double x, double baseline, int argb, {double charSpace = 0, double rise = 0}) {
    g.setFillColor(PdfColor.fromInt(argb));
    g.drawString(font, size * s, t, tx(x), ty(baseline) + rise * s, charSpace: charSpace == 0 ? null : charSpace * s);
  }
}

class _Renderer {
  _Renderer(OfficeFontPack pack) : doc = PdfDocument() {
    fonts = OfficeFontSet(pack, doc);
  }
  final PdfDocument doc;
  late final OfficeFontSet fonts;
  final _images = <Object, PdfImage?>{};
  double? noteWidth; // footnote width (the DOCX section's text width), null = the column's

  PdfImage? image(Uint8List bytes) {
    if (_images.containsKey(bytes)) return _images[bytes];
    PdfImage? img;
    try {
      img = PdfImage.file(doc, bytes: bytes);
    } catch (_) {
      img = null; // EMF / WMF / TIFF and other formats the library can't decode are skipped
    }
    return _images[bytes] = img;
  }

  _Canvas page(double w, double h) => _Canvas(this, PdfPage(doc, pageFormat: PdfPageFormat(w, h)));

  Future<Uint8List> save() {
    if (doc.pdfPageList.pages.isEmpty) page(PdfPageFormat.a4.width, PdfPageFormat.a4.height);
    return doc.save();
  }

  // ---- text layout

  /// Tokens of a paragraph: words (glyph-complete pieces, Arabic shaped), spaces, tabs, hard breaks, inline images.
  List<_Tok> tokens(OfficePara p) {
    final out = <_Tok>[];
    for (final inl in p.inlines) {
      switch (inl) {
        case OfficeInlineRun():
          _runTokens(inl.run, out);
        case OfficeImage():
          if (inl.wrap != OfficeWrap.inline) break;
          final img = image(inl.bytes);
          if (img != null) out.add(_Tok.image(img, inl.width, inl.height));
        case OfficeGraphic():
          if (inl.wrap == OfficeWrap.inline) out.add(_Tok.graphic(inl));
        case OfficeTextBox():
          break; // laid out as a block / overlay by the caller
      }
    }
    return out;
  }

  void _runTokens(OfficeRun r, List<_Tok> out) {
    final size = r.vertAlign == 0 ? r.size : r.size * .65;
    final rise = r.vertAlign > 0 ? r.size * .33 : (r.vertAlign < 0 ? -r.size * .12 : 0.0);
    final text = r.text;
    var i = 0;
    while (i < text.length) {
      final ch = text[i];
      if (ch == '\n' || ch == '\u000B') {
        out.add(_Tok.br());
        i++;
      } else if (ch == '\t') {
        out.add(_Tok.tab(r, size));
        i++;
      } else if (ch == ' ') {
        final f = fonts.fontFor(fonts.runAsset(r));
        out.add(_Tok(' ', f, size, r, (f.stringMetrics(' ').advanceWidth * size) + r.spacing, space: true, asc: 0, desc: 0, pitch: 0));
        i++;
      } else {
        var j = i;
        while (j < text.length && text[j] != ' ' && text[j] != '\t' && text[j] != '\n' && text[j] != '\u000B') {
          j++;
        }
        final word = text.substring(i, j);
        final rtl = rtlScript.hasMatch(word);
        final primary = fonts.fontFor(rtl ? officeArabicAsset : fonts.assetOf(r.font, bold: r.bold, italic: r.italic));
        var first = true;
        for (final (piece, f) in fonts.pieces(rtl ? visualRtlWord(word) : word, primary)) {
          final m = fonts.lineMetrics(r.font, f, bold: r.bold, italic: r.italic);
          final w = f.stringMetrics(piece, letterSpacing: r.spacing / size).advanceWidth * size;
          out.add(_Tok(piece, f, size, r, w, glue: !first, rtl: rtl, asc: m.ascent * size, desc: -m.descent * size, pitch: m.single * size, rise: rise));
          first = false;
        }
        i = j;
      }
    }
  }

  /// Breaks [p] into lines of at most [width] pt (first line may be offset by indents / a list marker).
  List<_Line> layoutPara(OfficePara p, double width) {
    final toks = tokens(p);
    final lines = <_Line>[];
    // Marker (bullet / number) geometry.
    _Tok? marker;
    if (p.marker != null && p.marker!.isNotEmpty) {
      final mr = (p.markerRun ?? p.runs.firstOrNull ?? const OfficeRun('')).copyWith(text: p.marker);
      final mt = <_Tok>[];
      _runTokens(mr, mt);
      if (mt.isNotEmpty) {
        final w = mt.fold(0.0, (a, t) => a + t.width);
        marker = _Tok(p.marker!, mt.first.font, mt.first.size, mr, w, asc: mt.first.asc, desc: mt.first.desc, pitch: mt.first.pitch, parts: mt);
      }
    }
    final emptyRun = p.markerRun ?? p.runs.firstOrNull ?? const OfficeRun('');
    final emptyFont = fonts.fontFor(fonts.runAsset(emptyRun));
    final em = fonts.lineMetrics(emptyRun.font, emptyFont, bold: emptyRun.bold, italic: emptyRun.italic);
    final emptyAsc = em.ascent * emptyRun.size, emptyDesc = -em.descent * emptyRun.size, emptyPitch = em.single * emptyRun.size;

    var i = 0;
    var first = true;
    do {
      // Horizontal extent of this line.
      var start = first ? p.indentLeft + p.firstLine - p.hanging : p.indentLeft;
      if (start < 0) start = 0;
      double markerX = 0;
      if (first && marker != null) {
        markerX = start;
        // Text starts at the left indent (the hanging tab stop); a marker wider than the hanging gap pushes it right.
        final end = markerX + marker.width;
        start = end <= p.indentLeft ? p.indentLeft : (p.hanging > 0 ? _nextTab(end) : end + marker.size * .25);
      }
      final avail = math.max(1.0, width - p.indentRight - start);
      // Collect tokens.
      var x = 0.0;
      var j = i;
      var lastBreak = -1;
      var xAtBreak = 0.0;
      var hard = false;
      while (j < toks.length) {
        final t = toks[j];
        if (t.isBreak) {
          j++;
          hard = true;
          break;
        }
        if (t.isTab) {
          final next = _nextTab(start + x) - start;
          t.width = next - x > 0 ? next - x : _defaultTab;
          x += t.width;
          lastBreak = j + 1;
          xAtBreak = x;
          j++;
          continue;
        }
        if (t.isSpace) {
          x += t.width;
          lastBreak = j + 1;
          xAtBreak = x;
          j++;
          continue;
        }
        if (p.wrap && x + t.width > avail + .01 && j > i) {
          if (lastBreak > i && !(toks[j].glue && lastBreak == j)) {
            j = lastBreak;
            x = xAtBreak;
          } else if (toks[j].glue) {
            // Glued pieces: go back to the start of the word.
            var k = j;
            while (k > i && toks[k].glue) {
              k--;
            }
            if (k > i) j = k;
          }
          break;
        }
        if (p.wrap && t.width > avail && j == i && t.text.length > 1) {
          // A single word longer than the line: split it by characters.
          final split = _splitTok(t, avail);
          toks.replaceRange(j, j + 1, split);
          continue;
        }
        x += t.width;
        j++;
      }
      final items = toks.sublist(i, j).where((t) => !t.isBreak).toList();
      final last = j >= toks.length || hard;
      lines.add(_buildLine(p, items, start, avail, markerX, first ? marker : null, last, emptyAsc, emptyDesc, emptyPitch));
      i = j;
      first = false;
    } while (i < toks.length);
    return lines;
  }

  static double _nextTab(double x) => (x / _defaultTab).floor() * _defaultTab + _defaultTab;

  List<_Tok> _splitTok(_Tok t, double avail) {
    final out = <_Tok>[];
    var buf = '';
    for (final rune in t.text.runes) {
      final ch = String.fromCharCode(rune);
      final w = t.font!.stringMetrics(buf + ch).advanceWidth * t.size;
      if (w > avail && buf.isNotEmpty) {
        out.add(t.copy(buf, t.font!.stringMetrics(buf).advanceWidth * t.size, glue: out.isNotEmpty || t.glue));
        buf = '';
      }
      buf += ch;
    }
    if (buf.isNotEmpty) out.add(t.copy(buf, t.font!.stringMetrics(buf).advanceWidth * t.size, glue: out.isNotEmpty || t.glue));
    return out;
  }

  _Line _buildLine(OfficePara p, List<_Tok> items, double start, double avail, double markerX, _Tok? marker, bool last, double emptyAsc, double emptyDesc, double emptyPitch) {
    // Vertical metrics.
    var asc = 0.0, desc = 0.0, pitch = 0.0, textPitch = 0.0;
    for (final t in [...items, ?marker]) {
      if (t.isSpace || t.isTab) continue;
      asc = math.max(asc, t.asc);
      desc = math.max(desc, t.desc);
      pitch = math.max(pitch, t.pitch);
      if (t.font != null) textPitch = math.max(textPitch, t.pitch);
    }
    if (pitch == 0) {
      asc = emptyAsc;
      desc = emptyDesc;
      pitch = emptyPitch;
    }
    if (textPitch == 0) textPitch = emptyPitch;
    double height, baseline;
    if (p.lineExact != null) {
      height = p.lineExact!;
      baseline = height < asc + desc ? height * asc / (asc + desc) : height - desc;
    } else {
      // Word adds the extra of a multiple (1.15, double …) below the text; it comes from the font's pitch, so a line
      // holding a picture or chart is the picture's height plus that extra (a 252 pt chart at 1.08 → 253.1 pt).
      height = pitch + (p.lineMultiple - 1) * textPitch;
      baseline = math.max(asc, (p.lineMultiple > 1 ? pitch : height) - desc);
    }
    // Trailing spaces do not count for alignment.
    var n = items.length;
    while (n > 0 && (items[n - 1].isSpace || items[n - 1].isTab)) {
      n--;
    }
    final visible = items.sublist(0, n);
    final content = visible.fold(0.0, (a, t) => a + t.width);
    final spaces = visible.where((t) => t.isSpace).length;
    var align = p.align;
    if (p.rtl) align = align == OfficeAlign.left ? OfficeAlign.right : (align == OfficeAlign.right ? OfficeAlign.left : align);
    var offset = 0.0;
    var extra = 0.0;
    switch (align) {
      case OfficeAlign.center:
        offset = (avail - content) / 2;
      case OfficeAlign.right:
        offset = avail - content;
      case OfficeAlign.justify:
        if (!last && spaces > 0 && content < avail) extra = (avail - content) / spaces;
      case OfficeAlign.left:
        break;
    }
    // Bidi: runs of the opposite direction are reversed; an RTL paragraph is then mirrored as a whole.
    final visual = _reorder(visible, p.rtl);
    final placed = <_Placed>[];
    var x = start + (offset < 0 ? 0 : offset);
    for (final t in visual) {
      final w = t.width + (t.isSpace ? extra : 0);
      placed.add(_Placed(t, x, w));
      x += w;
    }
    if (p.rtl) {
      for (final pl in placed) {
        pl.x = start + avail - (pl.x - start) - pl.w;
      }
    }
    return _Line(placed, height, baseline, asc, desc, start, avail, marker: marker, markerX: p.rtl ? start + avail - (markerX - start) - (marker?.width ?? 0) : markerX);
  }

  static List<_Tok> _reorder(List<_Tok> toks, bool rtl) {
    if (toks.isEmpty) return toks;
    // Neutral tokens (spaces, tabs, pictures) take the direction of the strong text on both sides when it agrees,
    // else the paragraph's (UBA rules N1 / N2): the spaces around "PDF" in an Arabic sentence stay with the Arabic.
    bool neutral(_Tok t) => t.isSpace || t.isTab || t.image != null || t.graphic != null;
    final dir = List<bool>.filled(toks.length, rtl);
    for (var i = 0; i < toks.length; i++) {
      if (!neutral(toks[i])) {
        dir[i] = toks[i].rtl;
        continue;
      }
      var b = i - 1, a = i + 1;
      while (b >= 0 && neutral(toks[b])) {
        b--;
      }
      while (a < toks.length && neutral(toks[a])) {
        a++;
      }
      final before = b < 0 ? rtl : toks[b].rtl, after = a >= toks.length ? rtl : toks[a].rtl;
      dir[i] = before == after ? before : rtl;
    }
    final out = <_Tok>[];
    var i = 0;
    while (i < toks.length) {
      var j = i;
      while (j < toks.length && dir[j] == dir[i]) {
        j++;
      }
      final run = toks.sublist(i, j);
      out.addAll(dir[i] != rtl ? run.reversed : run);
      i = j;
    }
    return rtl ? out.reversed.toList() : out;
  }

  void drawLine(_Canvas c, _Line l, double x, double y) {
    final base = y + l.baseline;
    if (l.marker != null) {
      var mx = x + l.markerX;
      for (final t in l.marker!.parts ?? [l.marker!]) {
        c.text(t.font!, t.size, t.text, mx, base, t.run.color, charSpace: t.run.spacing, rise: t.rise);
        mx += t.width;
      }
    }
    for (final pl in l.items) {
      final t = pl.t;
      if (t.image != null) {
        c.image(t.image!, x + pl.x, base - t.asc, t.width, t.asc);
        continue;
      }
      if (t.graphic != null) {
        drawItems(c, t.graphic!.items, x + pl.x, base - t.asc);
        continue;
      }
      if (t.isTab) continue;
      final r = t.run;
      if (r.highlight != null) c.fillRect(r.highlight!, x + pl.x, base - l.asc, pl.w, l.asc + l.desc);
      if (t.isSpace && !r.underline && !r.strike) continue;
      if (!t.isSpace) c.text(t.font!, t.size, t.text, x + pl.x, base, r.color, charSpace: r.spacing, rise: t.rise);
      if (r.underline) c.line(OfficeSide(math.max(.5, t.size * .055), r.color), x + pl.x, base + t.size * .11, x + pl.x + pl.w, base + t.size * .11);
      if (r.strike) c.line(OfficeSide(math.max(.5, t.size * .055), r.color), x + pl.x, base - t.size * .26, x + pl.x + pl.w, base - t.size * .26);
    }
  }

  // ---- blocks → units

  /// Lays out [blocks] in a [width]-wide column into stackable units (paragraph lines, table rows, images …).
  List<_Unit> layoutBlocks(List<OfficeBlock> blocks, double width) {
    final out = <_Unit>[];
    var pendingBreak = false;
    OfficePara? prev;
    for (var bi = 0; bi < blocks.length; bi++) {
      final b = blocks[bi];
      final startCount = out.length;
      switch (b) {
        case OfficePara():
          final next = blocks.skip(bi + 1).whereType<OfficeBlock>().firstOrNull;
          final nextPara = next is OfficePara ? next : null;
          var before = p0(b.before), after = p0(b.after);
          if (b.contextualSpacing && prev != null && prev.styleId == b.styleId) before = 0;
          if (b.contextualSpacing && nextPara != null && nextPara.styleId == b.styleId) after = 0;
          _paraUnits(b, width, before, after, out);
          prev = b;
        case OfficeTable():
          out.addAll(_tableUnits(b, width));
          prev = null;
        case OfficeColumns():
          final colWidth = (width - b.space * (b.count - 1)) / b.count;
          out.add(_Unit(0, (_, _, _) {}, columns: _Columns(layoutBlocks(b.blocks, colWidth), b.count, colWidth, b.space)));
          prev = null;
        case OfficePageBreak():
          pendingBreak = true;
          continue;
      }
      if (pendingBreak && out.length > startCount) {
        out[startCount].breakBefore = true;
        pendingBreak = false;
      }
    }
    return out;
  }

  static double p0(double v) => v < 0 ? 0 : v;

  void _paraUnits(OfficePara p, double width, double before, double after, List<_Unit> out) {
    // Anchored pictures / text boxes: blocks of their own above the text (square / top-bottom wrap) or overlays.
    final overlays = <OfficeInline>[];
    for (final inl in p.inlines) {
      if (inl is OfficeImage && inl.wrap == OfficeWrap.block) {
        final img = image(inl.bytes);
        if (img == null) continue;
        final w = math.min(inl.width, width), h = inl.height * (w / inl.width);
        final ax = switch (inl.align) {
          OfficeAlign.center => (width - w) / 2,
          OfficeAlign.right => width - w,
          _ => math.min(inl.x, width - w),
        };
        out.add(_Unit(h, (c, x, y) => c.image(img, x + ax, y, w, h)));
      } else if (inl is OfficeTextBox && inl.wrap == OfficeWrap.block) {
        out.add(_textBoxUnit(inl, width));
      } else if (inl is OfficeGraphic && inl.wrap == OfficeWrap.block) {
        final ax = switch (inl.align) {
          OfficeAlign.center => (width - inl.width) / 2,
          OfficeAlign.right => width - inl.width,
          _ => math.max(0.0, math.min(inl.x, width - inl.width)),
        };
        out.add(_Unit(inl.height, (c, x, y) => drawItems(c, inl.items, x + ax, y)));
      } else if ((inl is OfficeImage && inl.wrap == OfficeWrap.overlay) || (inl is OfficeTextBox && inl.wrap == OfficeWrap.overlay) || (inl is OfficeGraphic && inl.wrap == OfficeWrap.overlay)) {
        overlays.add(inl);
      }
    }
    final lines = layoutPara(p, width);
    final paraId = Object();
    for (final (li, l) in lines.indexed) {
      final isFirst = li == 0, isLast = li == lines.length - 1;
      final h = l.height + (isFirst ? before : 0) + (isLast ? after : 0);
      // Footnotes referenced on this line go to the bottom of the page the line lands on.
      final seen = Set<Object>.identity();
      final notes = [
        for (final pl in l.items)
          if (pl.t.run.note != null && seen.add(pl.t.run.note!)) ...layoutBlocks(pl.t.run.note!, noteWidth ?? width),
      ];
      out.add(
        _Unit(
          h,
          (c, x, y) {
            final top = y + (isFirst ? before : 0);
            if (p.fill != null) c.fillRect(p.fill!, x + p.indentLeft, top, width - p.indentLeft - p.indentRight, l.height);
            if (isFirst) {
              for (final o in overlays) {
                if (o is OfficeImage) {
                  final img = image(o.bytes);
                  if (img != null) c.image(img, x + o.x, top + o.y, o.width, o.height);
                } else if (o is OfficeTextBox) {
                  _textBoxUnit(o, o.width).draw(c, x + o.x, top + o.y);
                } else if (o is OfficeGraphic) {
                  drawItems(c, o.items, x + o.x, top + o.y);
                }
              }
            }
            drawLine(c, l, x, top);
            // Note separator: Word's 2 in rule, a little above the baseline of its (empty) line.
            if (p.noteSeparator && isFirst) {
              final ry = top + l.baseline - (l.asc + l.desc) * .17;
              c.line(const OfficeSide(.5, 0xFF000000), x + p.indentLeft, ry, x + p.indentLeft + 144, ry);
            }
          },
          breakBefore: isFirst && p.pageBreakBefore,
          keepWithNext: isLast && p.keepNext,
          para: paraId,
          lineIndex: li,
          lineCount: lines.length,
          spaceBefore: isFirst ? before : 0,
          notes: notes.isEmpty ? null : notes,
        ),
      );
    }
  }

  _Unit _textBoxUnit(OfficeTextBox box, double width) {
    const insL = 7.2, insT = 3.6;
    final w = math.min(box.width, width);
    final inner = layoutBlocks(box.blocks, math.max(1, w - insL * 2));
    final innerH = inner.fold(0.0, (a, u) => a + u.height);
    final h = math.max(box.height, innerH + insT * 2);
    return _Unit(h, (c, x, y) {
      if (box.fill != null) c.fillRect(box.fill!, x, y, w, h);
      if (box.border != null) {
        final b = box.border!;
        c.line(b, x, y, x + w, y);
        c.line(b, x + w, y, x + w, y + h);
        c.line(b, x + w, y + h, x, y + h);
        c.line(b, x, y + h, x, y);
      }
      var cy = y + insT;
      for (final u in inner) {
        u.draw(c, x + insL, cy);
        cy += u.height;
      }
    });
  }

  List<_Unit> _tableUnits(OfficeTable t, double width) {
    final cols = t.colWidths;
    final total = t.width;
    final x0 = switch (t.align) {
      OfficeAlign.center => (width - total) / 2,
      OfficeAlign.right => width - total,
      _ => t.indent,
    };
    // Cell layouts and row heights.
    final cellUnits = <List<List<_Unit>>>[];
    final rowH = <double>[];
    final colStart = <List<int>>[]; // grid column of each cell
    for (final row in t.rows) {
      final units = <List<_Unit>>[];
      final starts = <int>[];
      var col = 0;
      var h = row.minHeight;
      for (final cell in row.cells) {
        starts.add(col);
        final cw = _span(cols, col, cell.colSpan);
        final inner = cell.vMerge == OfficeVMerge.cont ? <_Unit>[] : layoutBlocks(cell.blocks, math.max(1, cw - cell.padding[0] - cell.padding[2]));
        units.add(inner);
        if (cell.vMerge != OfficeVMerge.cont) h = math.max(h, inner.fold(0.0, (a, u) => a + u.height) + cell.padding[1] + cell.padding[3]);
        col += cell.colSpan;
      }
      cellUnits.add(units);
      colStart.add(starts);
      rowH.add(row.exactHeight ?? h);
    }
    // Vertical merges: the height a restart cell spans.
    double mergedHeight(int ri, int gridCol) {
      var h = rowH[ri];
      for (var r = ri + 1; r < t.rows.length; r++) {
        final cell = _cellAt(t.rows[r], colStart[r], gridCol);
        if (cell == null || cell.vMerge != OfficeVMerge.cont) break;
        h += rowH[r];
      }
      return h;
    }

    final out = <_Unit>[];
    final headers = <_Unit>[];
    for (final (ri, row) in t.rows.indexed) {
      final h = rowH[ri];
      void draw(_Canvas c, double x, double y) {
        final left = x + x0;
        for (final (ci, cell) in row.cells.indexed) {
          final cx = left + _span(cols, 0, colStart[ri][ci]);
          final cw = _span(cols, colStart[ri][ci], cell.colSpan);
          final isCont = cell.vMerge == OfficeVMerge.cont;
          final ch = cell.vMerge == OfficeVMerge.restart ? mergedHeight(ri, colStart[ri][ci]) : h;
          if (cell.fill != null && !isCont) c.fillRect(cell.fill!, cx, y, cw, ch);
          if (!isCont) {
            final inner = cellUnits[ri][ci];
            final innerH = inner.fold(0.0, (a, u) => a + u.height);
            var cy =
                y +
                switch (cell.vAlign) {
                  OfficeVAlign.center => (ch - innerH) / 2,
                  OfficeVAlign.bottom => ch - cell.padding[3] - innerH,
                  _ => cell.padding[1],
                };
            c.clip(cx, y, cw, ch);
            for (final u in inner) {
              u.draw(c, cx + cell.padding[0], cy);
              cy += u.height;
            }
            c.unclip();
          }
          final b = cell.borders;
          if (b.top != null && !isCont) c.line(b.top!, cx, y, cx + cw, y);
          if (b.bottom != null && cell.vMerge != OfficeVMerge.restart) c.line(b.bottom!, cx, y + h, cx + cw, y + h);
          if (b.left != null) c.line(b.left!, cx, y, cx, y + h);
          if (b.right != null) c.line(b.right!, cx + cw, y, cx + cw, y + h);
        }
      }

      final u = _Unit(h, draw, keepWithNext: row.header, headerRows: row.header ? null : List.of(headers));
      if (row.header) headers.add(u);
      out.add(u);
    }
    return out;
  }

  static double _span(List<double> cols, int from, int n) {
    var w = 0.0;
    for (var i = from; i < math.min(cols.length, from + n); i++) {
      w += cols[i];
    }
    return w;
  }

  static OfficeCell? _cellAt(OfficeRow row, List<int> starts, int gridCol) {
    for (final (i, c) in row.cells.indexed) {
      if (starts[i] == gridCol) return c;
    }
    return null;
  }

  // ---- shapes, charts

  /// DrawingML items (PPTX slides, DOCX charts and SmartArt): shapes, pictures, tables and charts at absolute pt
  /// positions on a canvas (a DOCX graphic shifts the canvas origin to its frame).
  void drawItems(_Canvas c, List<OfficeDrawable> items, double x, double y) {
    final saved = (c.ox, c.oy);
    c.ox += x * c.s;
    c.oy += y * c.s;
    for (final it in items.whereType<PptxItem>()) {
      drawItem(c, it);
    }
    c.ox = saved.$1;
    c.oy = saved.$2;
  }

  void drawItem(_Canvas c, PptxItem it) {
    final rotated = it.rot != 0 || it.flipH || it.flipV;
    if (rotated) {
      final cx = c.tx(it.x + it.w / 2), cy = c.ty(it.y + it.h / 2);
      c.g.saveContext();
      final m = Matrix4.translationValues(cx, cy, 0)
        ..multiply(Matrix4.rotationZ(-it.rot * math.pi / 180))
        ..multiply(Matrix4.diagonal3Values(it.flipH ? -1 : 1, it.flipV ? -1 : 1, 1))
        ..multiply(Matrix4.translationValues(-cx, -cy, 0));
      c.g.setTransform(m);
    }
    switch (it) {
      case PptxPicture():
        final img = image(it.bytes);
        if (img != null) {
          final cl = it.crop[0], ct = it.crop[1], cr = it.crop[2], cb = it.crop[3];
          if (cl > 0 || ct > 0 || cr > 0 || cb > 0) {
            final fw = it.w / math.max(.01, 1 - cl - cr), fh = it.h / math.max(.01, 1 - ct - cb);
            c.clip(it.x, it.y, it.w, it.h);
            c.image(img, it.x - cl * fw, it.y - ct * fh, fw, fh);
            c.unclip();
          } else {
            c.image(img, it.x, it.y, it.w, it.h);
          }
        }
      case PptxTable():
        final units = layoutBlocks([it.table], it.w);
        var y = it.y;
        for (final u in units) {
          u.draw(c, it.x, y);
          y += u.height;
        }
      case PptxShape():
        if (it.geom == 'line') {
          if (it.line != null) c.line(it.line!, it.x, it.y, it.x + it.w, it.y + it.h);
        } else if (it.geom != 'none' && it.geom != 'other') {
          fillShape(c, it.fill, it.x, it.y, it.w, it.h, it.geom, it.adj);
          if (it.line != null) {
            _shapePath(c, it.x, it.y, it.w, it.h, it.geom, it.adj);
            c.g.setStrokeColor(PdfColor.fromInt(it.line!.color));
            c.g.setLineWidth(it.line!.width * c.s);
            if (it.line!.dashed) c.g.setLineDashPattern([3, 2]);
            c.g.strokePath();
            if (it.line!.dashed) c.g.setLineDashPattern();
          }
        }
        if (it.paras.isNotEmpty) _shapeText(c, it);
      case PptxChart():
        _chart(c, it);
    }
    if (rotated) c.g.restoreContext();
  }

  void _shapePath(_Canvas c, double x, double y, double w, double h, String geom, double adj) {
    switch (geom) {
      case 'ellipse':
        c.g.drawEllipse(c.tx(x + w / 2), c.ty(y + h / 2), w / 2 * c.s, h / 2 * c.s);
      case 'roundRect':
        final rad = math.min(w, h) * adj * c.s;
        c.g.drawRRect(c.tx(x), c.ty(y + h), w * c.s, h * c.s, rad, rad);
      case 'rightArrow' || 'leftArrow' || 'upArrow' || 'downArrow' || 'chevron' || 'homePlate' || 'triangle' || 'diamond':
        // Preset outlines at their default adjust values (SmartArt process arrows, chevrons …), as unit-square points.
        final hx = 1 - math.min(w, h) * .5 / w, hy = 1 - math.min(w, h) * .5 / h, a = math.min(w, h) * .5 / w;
        final t0 = .5 - (adj == .16667 ? .5 : adj) / 2, t1 = 1 - t0; // arrow shaft (adj1, default 50 %)
        final pts = switch (geom) {
          'rightArrow' => [(0.0, t0), (hx, t0), (hx, 0.0), (1.0, .5), (hx, 1.0), (hx, t1), (0.0, t1)],
          'leftArrow' => [(1.0, t0), (1 - hx, t0), (1 - hx, 0.0), (0.0, .5), (1 - hx, 1.0), (1 - hx, t1), (1.0, t1)],
          'downArrow' => [(t0, 0.0), (t0, hy), (0.0, hy), (.5, 1.0), (1.0, hy), (t1, hy), (t1, 0.0)],
          'upArrow' => [(t0, 1.0), (t0, 1 - hy), (0.0, 1 - hy), (.5, 0.0), (1.0, 1 - hy), (t1, 1 - hy), (t1, 1.0)],
          'chevron' => [(0.0, 0.0), (1 - a, 0.0), (1.0, .5), (1 - a, 1.0), (0.0, 1.0), (a, .5)],
          'homePlate' => [(0.0, 0.0), (1 - a, 0.0), (1.0, .5), (1 - a, 1.0), (0.0, 1.0)],
          'triangle' => [(.5, 0.0), (1.0, 1.0), (0.0, 1.0)],
          _ => [(.5, 0.0), (1.0, .5), (.5, 1.0), (0.0, .5)],
        };
        for (final (i, (px, py)) in pts.indexed) {
          i == 0 ? c.g.moveTo(c.tx(x + px * w), c.ty(y + py * h)) : c.g.lineTo(c.tx(x + px * w), c.ty(y + py * h));
        }
        c.g.closePath();
      default:
        c.g.drawRect(c.tx(x), c.ty(y + h), w * c.s, h * c.s);
    }
  }

  void fillShape(_Canvas c, PptxFill? f, double x, double y, double w, double h, String geom, double adj) {
    if (f == null) return;
    if (f.gradient != null && f.gradient!.length > 1) {
      c.g.saveContext();
      _shapePath(c, x, y, w, h, geom, adj);
      c.g.clipPath();
      const bands = 48;
      final stops = f.gradient!;
      for (var i = 0; i < bands; i++) {
        final t = (i + .5) / bands;
        var k = 0;
        while (k < stops.length - 2 && stops[k + 1].$2 < t) {
          k++;
        }
        final (c0, p0) = stops[k];
        final (c1, p1) = stops[k + 1];
        final u = p1 <= p0 ? 0.0 : ((t - p0) / (p1 - p0)).clamp(0.0, 1.0);
        int ch(int s) => (((c0 >> s) & 255) * (1 - u) + ((c1 >> s) & 255) * u).round();
        c.fillRect(0xFF000000 | ch(16) << 16 | ch(8) << 8 | ch(0), x, y + h * i / bands, w, h / bands + .5);
      }
      c.g.restoreContext();
    } else if (f.image != null) {
      final img = image(f.image!);
      if (img == null) return;
      c.g.saveContext();
      _shapePath(c, x, y, w, h, geom, adj);
      c.g.clipPath();
      c.image(img, x, y, w, h);
      c.g.restoreContext();
    } else if (f.color != null) {
      c.g.setFillColor(PdfColor.fromInt(f.color!));
      _shapePath(c, x, y, w, h, geom, adj);
      c.g.fillPath();
    }
  }

  void _shapeText(_Canvas c, PptxShape s) {
    final (bx, by, bw, bh) = s.textBox == null ? (s.x, s.y, s.w, s.h) : (s.textBox![0], s.textBox![1], s.textBox![2], s.textBox![3]);
    final width = math.max(1.0, bw - s.insets[0] - s.insets[2]);
    final laid = [for (final p in s.paras) (p, layoutPara(p, width))];
    // PowerPoint drops the space before the first and after the last paragraph (bodyPr spcFirstLastPara="0").
    double before(int i) => i == 0 ? 0 : laid[i].$1.before;
    double after(int i) => i == laid.length - 1 ? 0 : laid[i].$1.after;
    var total = 0.0;
    for (final (i, (_, lines)) in laid.indexed) {
      total += before(i) + after(i) + lines.fold(0.0, (b, l) => b + l.height);
    }
    var y = switch (s.anchor) {
      OfficeVAlign.center => by + s.insets[1] + (bh - s.insets[1] - s.insets[3] - total) / 2,
      OfficeVAlign.bottom => by + bh - s.insets[3] - total,
      _ => by + s.insets[1],
    };
    for (final (i, (_, lines)) in laid.indexed) {
      y += before(i);
      for (final l in lines) {
        drawLine(c, l, bx + s.insets[0], y);
        y += l.height;
      }
      y += after(i);
    }
  }

  // ---- charts: Office's default layout (measured on Word / PowerPoint 365 exports): title on top, legend in its
  // band, value labels left of the plot, category labels below; value axis 0 … a 1-2-5 step with 5 % headroom.

  _Line _label(String t, OfficeChart ch, double size, {int? color, bool bold = false}) =>
      layoutPara(OfficePara([OfficeInlineRun(OfficeRun(t, font: ch.font, size: size, color: color ?? ch.textColor, bold: bold))], wrap: false), 1e5).first;

  static double _lineW(_Line l) => l.items.fold(0.0, (a, p) => math.max(a, p.x + p.w));

  /// Draws [l] with its left edge at [x] (or centred on / right-aligned to [x]) and its line box top at [top].
  void _put(_Canvas c, _Line l, double x, double top, [OfficeAlign align = OfficeAlign.left]) {
    final w = _lineW(l);
    drawLine(c, l, x - (align == OfficeAlign.center ? w / 2 : (align == OfficeAlign.right ? w : 0)), top);
  }

  static (double, double, double) _axis(double lo, double hi, double? fixMin, double? fixMax) {
    lo = math.min(0, lo);
    hi = math.max(0, hi);
    if (hi <= lo) hi = lo + 1;
    final range = hi - lo;
    final top = hi > 0 ? hi + range * .05 : hi, bottom = lo < 0 ? lo - range * .05 : lo;
    final span = (fixMax ?? top) - (fixMin ?? bottom);
    var step = 1.0;
    final mag = math.pow(10, (math.log(span / 10) / math.ln10).floor()).toDouble();
    for (final m in const [1, 2, 5, 10, 20, 50]) {
      step = m * mag;
      if (span / step <= 10) break;
    }
    final min = fixMin ?? (bottom / step).floor() * step, max = fixMax ?? (top / step).ceil() * step;
    return (min, max, step);
  }

  static String _num(double v, double step) {
    final d = step >= 1 ? 0 : math.min(6, (-math.log(step) / math.ln10).ceil());
    return v.toStringAsFixed(d);
  }

  void _chart(_Canvas c, PptxChart it) {
    final ch = it.chart;
    final x0 = it.x, y0 = it.y, x1 = it.x + it.w, y1 = it.y + it.h;
    final f = ch.fontSize;
    if (ch.fill != null) c.fillRect(ch.fill!, x0, y0, it.w, it.h);
    if (ch.border != null) {
      final b = ch.border!;
      c.line(b, x0, y0, x1, y0);
      c.line(b, x1, y0, x1, y1);
      c.line(b, x1, y1, x0, y1);
      c.line(b, x0, y1, x0, y0);
    }
    var top = y0 + 7.0, bottom = y1 - 7.5, left = x0 + 6.5, right = x1 - 10.9;
    if (ch.title != null) {
      final t = _label(ch.title!, ch, ch.titleSize);
      _put(c, t, (x0 + x1) / 2, top, OfficeAlign.center);
      top += t.height + 9;
    }
    final round = ch.kind == 'pie' || ch.kind == 'doughnut';
    final known = ch.kind == 'bar' || ch.kind == 'line' || round;
    // Legend entries: categories (pie, doughnut) or series.
    final entries = <(String, int)>[
      if (round && ch.series.isNotEmpty)
        for (final (i, cat) in ch.categories.indexed) (cat, ch.series.first.pointColors.elementAtOrNull(i) ?? ch.series.first.color)
      else
        for (final s in ch.series) (s.name, s.color),
    ];
    if (known && ch.legend != null && entries.isNotEmpty) {
      final labels = [for (final e in entries) _label(e.$1, ch, f)];
      final sym = f * .62, gap = f * .3, between = f * .6;
      final lineSym = ch.kind == 'line';
      final symW = lineSym ? f * 2 : sym;
      void key(int i, double x, double cy) {
        if (lineSym) {
          c.line(OfficeSide(math.min(2.25, ch.series[i].lineWidth), entries[i].$2), x, cy, x + symW, cy);
        } else {
          c.fillRect(entries[i].$2, x, cy - sym / 2, sym, sym);
        }
      }

      final lh = labels.first.height;
      if (ch.legend == 'r' || ch.legend == 'l' || ch.legend == 'tr') {
        final w = labels.fold(0.0, (a, l) => math.max(a, _lineW(l))) + symW + gap;
        final x = ch.legend == 'l' ? left : right - w;
        var y = (top + bottom) / 2 - lh * labels.length / 2;
        for (final (i, l) in labels.indexed) {
          key(i, x, y + lh / 2);
          _put(c, l, x + symW + gap, y);
          y += lh;
        }
        if (ch.legend == 'l') {
          left += w + 7;
        } else {
          right -= w + 7;
        }
      } else {
        final total = labels.fold(0.0, (a, l) => a + symW + gap + _lineW(l)) + between * (labels.length - 1);
        var x = (x0 + x1) / 2 - total / 2;
        final y = ch.legend == 't' ? top : bottom - lh - f * .19;
        for (final (i, l) in labels.indexed) {
          key(i, x, y + lh / 2);
          _put(c, l, x + symW + gap, y);
          x += symW + gap + _lineW(l) + between;
        }
        if (ch.legend == 't') {
          top += lh + 9;
        } else {
          bottom -= lh + 9;
        }
      }
    }
    if (!known || ch.series.isEmpty) {
      // A chart type the renderer does not draw: a labelled box, never an empty frame.
      final box = OfficeSide(.75, ch.gridColor ?? 0xFFBFBFBF);
      c.fillRect(0xFFF2F2F2, left, top, right - left, bottom - top);
      for (final (ax, ay, bx, by) in [(left, top, right, top), (right, top, right, bottom), (right, bottom, left, bottom), (left, bottom, left, top)]) {
        c.line(box, ax, ay, bx, by);
      }
      final l = _label('${ch.title ?? 'Chart'} (${ch.kind.replaceAll(RegExp(r'Chart$'), '')} chart)', ch, f);
      _put(c, l, (left + right) / 2, (top + bottom - l.height) / 2, OfficeAlign.center);
      return;
    }
    if (round) {
      _pie(c, ch, left, top + 4, right, bottom - 11);
      return;
    }
    // Value range.
    final stacked = ch.grouping == 'stacked' || ch.grouping == 'percentStacked';
    final percent = ch.grouping == 'percentStacked';
    final n = ch.categories.length;
    var lo = 0.0, hi = 0.0;
    for (var i = 0; i < n; i++) {
      var pos = 0.0, neg = 0.0;
      for (final s in ch.series) {
        final v = s.values.elementAtOrNull(i) ?? 0;
        if (stacked) {
          v >= 0 ? pos += v : neg += v;
        } else {
          hi = math.max(hi, v);
          lo = math.min(lo, v);
        }
      }
      if (stacked) {
        hi = math.max(hi, percent ? 1 : pos);
        lo = math.min(lo, percent ? (neg < 0 ? -1 : 0) : neg);
      }
    }
    final (vMin, vMax, step) = percent ? (lo < 0 ? -1.0 : 0.0, 1.0, .1) : _axis(lo, hi, ch.min, ch.max);
    String fmt(double v) => percent ? '${(v * 100).round()}%' : _num(v, step);
    final valueLabels = [for (var v = vMin; v <= vMax + step * 1e-6; v += step) (v, _label(fmt(v), ch, f))];
    final catLabels = [for (final t in ch.categories) _label(t, ch, f)];
    final lh = catLabels.isEmpty ? f * 1.22 : catLabels.first.height;
    final gridSide = OfficeSide(.75, ch.gridColor ?? 0xFFD9D9D9);
    final axisSide = OfficeSide(.75, ch.axisColor ?? 0xFFD9D9D9);
    if (ch.horizontal) {
      // Bars along x: categories bottom → top on the left, values below the plot.
      final catW = catLabels.fold(0.0, (a, l) => math.max(a, _lineW(l)));
      final pl = left + catW + f * .92, pr = right - f, pb = bottom - lh - 4, pt = top + 2;
      double vx(double v) => pl + (v - vMin) / (vMax - vMin) * (pr - pl);
      for (final (v, l) in valueLabels) {
        if (ch.gridColor != null) c.line(gridSide, vx(v), pt, vx(v), pb);
        _put(c, l, vx(v), pb + 4, OfficeAlign.center);
      }
      final band = (pb - pt) / math.max(1, n);
      for (final (i, l) in catLabels.indexed) {
        _put(c, l, pl - f * .92, pb - band * (i + .5) - l.height / 2, OfficeAlign.right);
      }
      _bars(c, ch, n, band, (i) => pb - band * (i + 1), vx, stacked, percent, horizontal: true);
      c.line(axisSide, vx(0), pt, vx(0), pb);
      return;
    }
    final labelW = valueLabels.fold(0.0, (a, e) => math.max(a, _lineW(e.$2)));
    final pl = left + labelW + f * .92, pr = right, pt = top + lh / 2, pb = bottom - lh - 6;
    double vy(double v) => pb - (v - vMin) / (vMax - vMin) * (pb - pt);
    for (final (v, l) in valueLabels) {
      if (ch.gridColor != null) c.line(gridSide, pl, vy(v), pr, vy(v));
      _put(c, l, pl - f * .92, vy(v) - l.height / 2 - f * .22, OfficeAlign.right); // Office sets labels ~0.2 em high
    }
    final band = (pr - pl) / math.max(1, n);
    for (final (i, l) in catLabels.indexed) {
      _put(c, l, pl + band * (i + .5), pb + 6 - f * .21, OfficeAlign.center);
    }
    if (ch.kind == 'bar') {
      _bars(c, ch, n, band, (i) => pl + band * i, vy, stacked, percent, horizontal: false);
    } else {
      c.g.setLineCap(PdfLineCap.round);
      c.g.setLineJoin(PdfLineJoin.round);
      final base = List<double>.filled(n, 0);
      for (final s in ch.series) {
        c.g.setStrokeColor(PdfColor.fromInt(s.color));
        c.g.setLineWidth(s.lineWidth * c.s);
        var open = false;
        for (var i = 0; i < n; i++) {
          final v = s.values.elementAtOrNull(i);
          if (v == null) {
            open = false;
            continue;
          }
          final total = percent ? ch.series.fold(0.0, (a, t) => a + (t.values.elementAtOrNull(i) ?? 0).abs()) : 1.0;
          final y = vy(stacked ? (base[i] += v / (total == 0 ? 1 : total)) : v);
          final x = pl + band * (i + .5);
          open ? c.g.lineTo(c.tx(x), c.ty(y)) : c.g.moveTo(c.tx(x), c.ty(y));
          open = true;
        }
        c.g.strokePath();
      }
      c.g.setLineCap(PdfLineCap.butt);
      c.g.setLineJoin(PdfLineJoin.miter);
    }
    c.line(axisSide, pl, vy(math.max(vMin, 0)), pr, vy(math.max(vMin, 0)));
  }

  /// Bars of every series in [n] category bands ([bandStart]: band's left / top edge), clustered or stacked.
  void _bars(_Canvas c, OfficeChart ch, int n, double band, double Function(int) bandStart, double Function(double) pos, bool stacked, bool percent, {required bool horizontal}) {
    final k = ch.series.length;
    final ov = stacked ? 1.0 : (ch.overlap / 100).clamp(-1.0, 1.0), gap = ch.gapWidth / 100;
    final b = band / (stacked ? 1 + gap : k - (k - 1) * ov + gap);
    for (var i = 0; i < n; i++) {
      var up = 0.0, down = 0.0;
      final total = percent ? ch.series.fold(0.0, (a, s) => a + (s.values.elementAtOrNull(i) ?? 0).abs()) : 1.0;
      for (final (si, s) in ch.series.indexed) {
        var v = s.values.elementAtOrNull(i);
        if (v == null) continue;
        if (percent) v /= total == 0 ? 1 : total;
        final from = stacked ? (v >= 0 ? up : down) : 0.0;
        final to = from + v;
        if (stacked) v >= 0 ? up = to : down = to;
        final off = gap * b / 2 + (stacked ? 0 : si * b * (1 - ov));
        final color = s.pointColors.elementAtOrNull(i) ?? s.color;
        final p0 = pos(from), p1 = pos(to);
        if (horizontal) {
          final y = bandStart(i) + band - off - b;
          c.fillRect(color, math.min(p0, p1), y, (p1 - p0).abs(), b);
        } else {
          c.fillRect(color, bandStart(i) + off, math.min(p0, p1), b, (p1 - p0).abs());
        }
      }
    }
  }

  void _pie(_Canvas c, OfficeChart ch, double left, double top, double right, double bottom) {
    final s = ch.series.first;
    final total = s.values.fold(0.0, (a, v) => a + math.max(0, v ?? 0));
    if (total <= 0) return;
    final cx = (left + right) / 2, cy = (top + bottom) / 2, r = math.max(1.0, math.min(right - left, bottom - top) / 2);
    var a = (ch.firstSliceAngle - 90) * math.pi / 180;
    final edge = ch.fill ?? 0xFFFFFFFF;
    for (final (i, v) in s.values.indexed) {
      final sweep = math.max(0, v ?? 0) / total * 2 * math.pi;
      if (sweep <= 0) continue;
      c.g.moveTo(c.tx(cx), c.ty(cy));
      c.g.lineTo(c.tx(cx + r * math.cos(a)), c.ty(cy + r * math.sin(a)));
      _arc(c, cx, cy, r, a, a + sweep);
      c.g.closePath();
      c.g.setFillColor(PdfColor.fromInt(s.pointColors.elementAtOrNull(i) ?? s.color));
      c.g.setStrokeColor(PdfColor.fromInt(edge));
      c.g.setLineWidth(1.5 * c.s);
      c.g.fillPath();
      c.g.moveTo(c.tx(cx), c.ty(cy));
      c.g.lineTo(c.tx(cx + r * math.cos(a)), c.ty(cy + r * math.sin(a)));
      _arc(c, cx, cy, r, a, a + sweep);
      c.g.closePath();
      c.g.strokePath();
      a += sweep;
    }
    if (ch.kind == 'doughnut') {
      final hr = r * ch.holeSize.clamp(10, 90) / 100;
      c.g.setFillColor(PdfColor.fromInt(edge));
      c.g.drawEllipse(c.tx(cx), c.ty(cy), hr * c.s, hr * c.s);
      c.g.fillPath();
    }
  }

  /// Appends a circular arc (top-down angles, clockwise on the page) as cubic Béziers of at most 90°.
  void _arc(_Canvas c, double cx, double cy, double r, double a0, double a1) {
    final n = math.max(1, ((a1 - a0) / (math.pi / 2)).ceil());
    final d = (a1 - a0) / n, k = 4 / 3 * math.tan(d / 4);
    for (var i = 0; i < n; i++) {
      final t0 = a0 + d * i, t1 = t0 + d;
      final (c0, s0, c1, s1) = (math.cos(t0), math.sin(t0), math.cos(t1), math.sin(t1));
      c.g.curveTo(c.tx(cx + r * (c0 - k * s0)), c.ty(cy + r * (s0 + k * c0)), c.tx(cx + r * (c1 + k * s1)), c.ty(cy + r * (s1 - k * c1)), c.tx(cx + r * c1), c.ty(cy + r * s1));
    }
  }
}

class _Tok {
  _Tok(this.text, this.font, this.size, this.run, this.width, {bool? glue, bool? rtl, bool? space, bool? tab, bool? br, this.asc = 0, this.desc = 0, this.pitch = 0, this.rise = 0, this.parts})
    : glue = glue ?? false,
      rtl = rtl ?? false,
      isSpace = space ?? false,
      isTab = tab ?? false,
      isBreak = br ?? false,
      image = null,
      graphic = null;
  _Tok.br() : this('', null, 0, const OfficeRun(''), 0, br: true);
  _Tok.tab(OfficeRun r, double size) : this('\t', null, size, r, 0, tab: true);
  _Tok.image(PdfImage img, double w, double h)
    : text = '',
      font = null,
      size = 0,
      run = const OfficeRun(''),
      width = w,
      glue = false,
      rtl = false,
      isSpace = false,
      isTab = false,
      isBreak = false,
      asc = h,
      desc = 0,
      pitch = h,
      rise = 0,
      image = img,
      graphic = null,
      parts = null;
  _Tok.graphic(OfficeGraphic g)
    : text = '',
      font = null,
      size = 0,
      run = const OfficeRun(''),
      width = g.width,
      glue = false,
      rtl = false,
      isSpace = false,
      isTab = false,
      isBreak = false,
      asc = g.height,
      desc = 0,
      pitch = g.height,
      rise = 0,
      image = null,
      graphic = g,
      parts = null;
  final String text;
  final PdfFont? font; // null for breaks / tabs / images
  final double size;
  final OfficeRun run;
  double width;
  final bool glue; // no break opportunity before this token
  final bool rtl, isSpace, isTab, isBreak;
  final double asc, desc, pitch, rise;
  final PdfImage? image;
  final OfficeGraphic? graphic;
  final List<_Tok>? parts; // marker pieces

  _Tok copy(String t, double w, {required bool glue}) => _Tok(t, font, size, run, w, glue: glue, rtl: rtl, asc: asc, desc: desc, pitch: pitch, rise: rise);
}

class _Placed {
  _Placed(this.t, this.x, this.w);
  final _Tok t;
  double x;
  final double w;
}

class _Line {
  _Line(this.items, this.height, this.baseline, this.asc, this.desc, this.start, this.avail, {this.marker, this.markerX = 0});
  final List<_Placed> items;
  final double height, baseline, asc, desc, start, avail;
  final _Tok? marker;
  final double markerX;
}

class _Columns {
  _Columns(this.units, this.count, this.colWidth, this.space);
  final List<_Unit> units;
  final int count;
  final double colWidth, space;
}

/// A stackable piece of content with its height and a painter at (x, top y).
class _Unit {
  _Unit(
    this.height,
    this.draw, {
    this.breakBefore = false,
    this.keepWithNext = false,
    this.para,
    this.lineIndex = 0,
    this.lineCount = 1,
    this.spaceBefore = 0,
    this.headerRows,
    this.columns,
    this.notes,
  });
  final double height;
  final void Function(_Canvas c, double x, double y) draw;
  bool breakBefore;
  final bool keepWithNext;
  final Object? para; // identity of the paragraph for widow / orphan control
  final int lineIndex, lineCount;
  final double spaceBefore; // dropped when an automatic page break puts this line at the top of a page
  final List<_Unit>? headerRows; // table header rows to repeat when this row starts a page
  final _Columns? columns;
  final List<_Unit>? notes; // laid-out footnotes referenced by this line
}

// ------------------------------------------------------------------------------------------------ paginated flow

class _Flow {
  _Flow(this.r, {required this.left, required this.top, required this.bottom, required this.width, required this.newCanvas});
  final _Renderer r;
  final double left, top, bottom, width;
  final _Canvas Function() newCanvas;
  _Canvas? c;
  double y = 0;
  int placedOnPage = 0;
  List<_Unit> separator = const []; // footnote separator (DOCX)
  final _notes = <_Unit>[]; // footnotes of the current page
  double _notesH = 0;

  /// Bottom of the text area above this page's footnotes.
  double get limit => bottom - _notesH;

  double _noteNeed(_Unit u) => u.notes == null ? 0 : u.notes!.fold(_notes.isEmpty ? separator.fold(0.0, (a, s) => a + s.height) : 0.0, (a, n) => a + n.height);

  void _takeNotes(_Unit u) {
    if (u.notes == null) return;
    _notesH += _noteNeed(u);
    _notes.addAll(u.notes!);
  }

  /// Footnotes of the finished page, stacked down to the bottom margin under the separator.
  void finishPage() {
    if (_notes.isEmpty || c == null) return;
    var ny = bottom - _notesH;
    for (final u in [...separator, ..._notes]) {
      u.draw(c!, left, ny);
      ny += u.height;
    }
    _notes.clear();
    _notesH = 0;
  }

  void newPage() {
    finishPage();
    c = newCanvas();
    y = top;
    placedOnPage = 0;
  }

  void place(List<_Unit> units) {
    for (var i = 0; i < units.length; i++) {
      final u = units[i];
      if (c == null || (u.breakBefore && placedOnPage > 0)) newPage();
      if (u.columns != null) {
        _placeColumns(u.columns!, balance: i < units.length - 1); // Word balances only before a continuous break
        continue;
      }
      final need = _need(u, i + 1 < units.length ? units[i + 1] : null) + _noteNeed(u);
      var cut = 0.0;
      if (y + need > limit + .01 && placedOnPage > 0) {
        newPage();
        cut = u.spaceBefore;
        if (u.headerRows != null) {
          for (final h in u.headerRows!) {
            h.draw(c!, left, y);
            y += h.height;
          }
        }
      }
      u.draw(c!, left, y - cut);
      y += u.height - cut;
      placedOnPage++;
      _takeNotes(u);
    }
  }

  /// Height [u] needs at the bottom of a page / column: with the next line when widow / orphan control or
  /// keep-with-next ties them together.
  static double _need(_Unit u, _Unit? next) {
    if (next == null) return u.height;
    final samePara = u.para != null && next.para == u.para;
    final orphan = samePara && u.lineIndex == 0 && u.lineCount > 1;
    final widow = samePara && u.lineCount >= 3 && u.lineIndex == u.lineCount - 2;
    return u.height + (u.keepWithNext || orphan || widow ? next.height : 0);
  }

  void _placeColumns(_Columns cols, {required bool balance}) {
    var remaining = List.of(cols.units);
    if (remaining.isEmpty) return;
    while (true) {
      final regionTop = y;
      final capacity = limit - regionTop;
      final totalH = remaining.fold(0.0, (a, u) => a + u.height);
      final even = balance && totalH <= capacity * cols.count;
      final target = even ? totalH / cols.count : double.infinity;
      var maxBottom = regionTop;
      for (var col = 0; col < cols.count && remaining.isNotEmpty; col++) {
        final cx = left + col * (cols.colWidth + cols.space);
        var cy = regionTop;
        var colH = 0.0;
        while (remaining.isNotEmpty) {
          final u = remaining.first;
          // ponytail: a footnote taken in a later column can overlap the bottom of an earlier one.
          if (cy + _need(u, remaining.elementAtOrNull(1)) + _noteNeed(u) > limit + .01 && colH > 0) break;
          if (even && col < cols.count - 1 && colH >= target - .01) break;
          u.draw(c!, cx, cy);
          cy += u.height;
          colH += u.height;
          remaining.removeAt(0);
          placedOnPage++;
          _takeNotes(u);
        }
        maxBottom = math.max(maxBottom, cy);
      }
      if (remaining.isEmpty) {
        y = maxBottom;
        return;
      }
      newPage(); // the rest continues from the top of the new page
    }
  }
}

// ------------------------------------------------------------------------------------------------ DOCX

class _PageInfo {
  _PageInfo(this.canvas, this.section, this.indexInSection, this.number);
  final _Canvas canvas;
  final DocxSection section;
  final int indexInSection, number;
}

class _DocxPainter {
  _DocxPainter(this.r, this.doc);
  final _Renderer r;
  final DocxDocument doc;
  final pages = <_PageInfo>[];

  void run() {
    var number = 0;
    for (final sec in doc.sections) {
      if (sec.pageStart != null) number = sec.pageStart! - 1;
      final headerH = _hfHeight(sec, sec.titlePage ? (sec.firstHeader ?? sec.header) : sec.header, sec.textWidth);
      final footerH = _hfHeight(sec, sec.titlePage ? (sec.firstFooter ?? sec.footer) : sec.footer, sec.textWidth);
      final defaultHeaderH = _hfHeight(sec, sec.header, sec.textWidth), defaultFooterH = _hfHeight(sec, sec.footer, sec.textWidth);
      var index = 0;
      final flow = _Flow(
        r,
        left: sec.margins[0],
        top: math.max(sec.margins[1], sec.headerDist + math.max(headerH, defaultHeaderH)),
        bottom: math.min(sec.height - sec.margins[3], sec.height - sec.footerDist - math.max(footerH, defaultFooterH)),
        width: sec.textWidth,
        newCanvas: () {
          final c = r.page(sec.width, sec.height);
          pages.add(_PageInfo(c, sec, index++, ++number));
          return c;
        },
      );
      r.noteWidth = sec.textWidth;
      flow.separator = r.layoutBlocks(doc.footnoteSeparator, sec.textWidth);
      flow.newPage();
      flow.place(r.layoutBlocks(sec.blocks, sec.textWidth));
      flow.finishPage();
    }
    r.noteWidth = null;
    // Headers / footers once every page exists (NUMPAGES).
    final total = pages.length;
    for (final p in pages) {
      final sec = p.section;
      final first = p.indexInSection == 0 && sec.titlePage;
      final header = first ? (sec.firstHeader ?? sec.header) : sec.header;
      final footer = first ? (sec.firstFooter ?? sec.footer) : sec.footer;
      if (header != null) {
        final units = r.layoutBlocks(_fields(header, p.number, total), sec.textWidth);
        var y = sec.headerDist;
        for (final u in units) {
          u.draw(p.canvas, sec.margins[0], y);
          y += u.height;
        }
      }
      if (footer != null) {
        final units = r.layoutBlocks(_fields(footer, p.number, total), sec.textWidth);
        var y = sec.height - sec.footerDist - units.fold(0.0, (a, u) => a + u.height);
        for (final u in units) {
          u.draw(p.canvas, sec.margins[0], y);
          y += u.height;
        }
      }
    }
  }

  double _hfHeight(DocxSection sec, List<OfficeBlock>? blocks, double width) => blocks == null ? 0 : r.layoutBlocks(_fields(blocks, 1, 1), width).fold(0.0, (a, u) => a + u.height);

  static List<OfficeBlock> _fields(List<OfficeBlock> blocks, int page, int total) => [
    for (final b in blocks)
      switch (b) {
        OfficePara() => b.copyWith(
          inlines: [for (final i in b.inlines) i is OfficeInlineRun && i.run.field != null ? OfficeInlineRun(i.run.copyWith(text: i.run.field == 'PAGE' ? '$page' : '$total')) : i],
        ),
        OfficeTable() => OfficeTable(
          b.colWidths,
          [
            for (final row in b.rows)
              OfficeRow(
                [for (final c in row.cells) OfficeCell(_fields(c.blocks, page, total), colSpan: c.colSpan, vMerge: c.vMerge, fill: c.fill, borders: c.borders, padding: c.padding, vAlign: c.vAlign)],
                minHeight: row.minHeight,
                exactHeight: row.exactHeight,
                header: row.header,
              ),
          ],
          indent: b.indent,
          align: b.align,
        ),
        OfficeColumns() => OfficeColumns(_fields(b.blocks, page, total), b.count, b.space),
        OfficePageBreak() => b,
      },
  ];
}

// ------------------------------------------------------------------------------------------------ XLSX

class _XlsxPainter {
  _XlsxPainter(this.r, this.wb);
  final _Renderer r;
  final XlsxWorkbook wb;

  void run() {
    for (final sheet in wb.sheets) {
      if (sheet.isEmpty) continue;
      _sheet(sheet);
    }
  }

  void _sheet(XlsxSheet sh) {
    final cols = sh.colWidths;
    // Printed geometry: row heights at the print resolution (xlsx_read rowPrintPt); column widths are already printed.
    final rows = <double>[for (var i = 0; i < sh.rowCount; i++) rowPrintPt(sh.rowHeights[i] ?? _autoHeight(sh, i))];
    final availW = sh.pageWidth - sh.margins[0] - sh.margins[2], availH = sh.pageHeight - sh.margins[1] - sh.margins[3];
    final totalW = cols.fold(0.0, (a, b) => a + b), totalH = rows.fold(0.0, (a, b) => a + b);
    var s = sh.scale;
    if (sh.fitToWidth != null) {
      // Excel fits with a whole percentage and keeps a device pixel (0.12 pt) per gridline: 69.04 % → 68 % (measured).
      final fw = sh.fitToWidth == 0 ? 1.0 : math.min(1.0, (availW * sh.fitToWidth! - cols.length * .12) / totalW);
      final fh = (sh.fitToHeight ?? 0) == 0 ? 1.0 : math.min(1.0, (availH * sh.fitToHeight! - rows.length * .12) / totalH);
      s = (math.min(fw, fh) * 100).floor() / 100;
    }
    s = s.clamp(.1, 4.0);
    final capW = availW / s, capH = availH / s;
    // Column page groups.
    final colGroups = <(int, int)>[];
    var c0 = 0;
    while (c0 < cols.length) {
      var w = 0.0;
      var c1 = c0;
      while (c1 < cols.length && (w + cols[c1] <= capW + .01 || c1 == c0)) {
        w += cols[c1];
        c1++;
      }
      colGroups.add((c0, c1));
      c0 = c1;
    }
    // Row page groups (print titles repeated after the first page).
    final titles = sh.titleRows;
    final titleH = titles == null ? 0.0 : [for (var i = titles.$1; i <= math.min(titles.$2, rows.length - 1); i++) rows[i]].fold(0.0, (a, b) => a + b);
    final rowGroups = <(int, int)>[];
    var r0 = 0;
    while (r0 < rows.length) {
      var h = rowGroups.isEmpty ? 0.0 : titleH;
      var r1 = r0;
      while (r1 < rows.length && (h + rows[r1] <= capH + .01 || r1 == r0)) {
        h += rows[r1];
        r1++;
      }
      rowGroups.add((r0, r1));
      r0 = r1;
    }
    final colX = <double>[0];
    for (final w in cols) {
      colX.add(colX.last + w);
    }
    final rowY = <double>[0];
    for (final h in rows) {
      rowY.add(rowY.last + h);
    }
    var pageNo = 0;
    final totalPages = colGroups.length * rowGroups.length;
    for (final (gc0, gc1) in colGroups) {
      for (final (gi, (gr0, gr1)) in rowGroups.indexed) {
        pageNo++;
        final c = r.page(sh.pageWidth, sh.pageHeight);
        final groupW = colX[gc1] - colX[gc0];
        c.s = s;
        c.ox = sh.margins[0] + (sh.hCenter ? (availW - groupW * s) / 2 : 0);
        c.oy = sh.margins[1] + (sh.vCenter ? (availH - (rowY[gr1] - rowY[gr0] + (gi > 0 && titles != null && titles.$1 < gr0 ? titleH : 0)) * s) / 2 : 0);
        // Row bands on this page: repeated titles, then the group.
        final bands = <(int, int, double)>[]; // r0, r1, y offset
        var yOff = 0.0;
        if (gi > 0 && titles != null && titles.$1 < gr0) {
          bands.add((titles.$1, math.min(titles.$2 + 1, rows.length), yOff));
          yOff += titleH;
        }
        bands.add((gr0, gr1, yOff - rowY[gr0]));
        for (final (b0, b1, off) in bands) {
          _band(c, sh, cols, rows, colX, rowY, gc0, gc1, b0, b1, off - 0, colX[gc0]);
        }
        _headerFooter(c, sh, pageNo, totalPages);
      }
    }
  }

  double _autoHeight(XlsxSheet sh, int row) {
    var h = sh.defaultRowHeight;
    final cells = sh.cells[row];
    if (cells == null) return h;
    for (final e in cells.entries) {
      final cell = e.value;
      // Excel's automatic height in 96-dpi pixels: rounded line pitch per line + 2 px (Calibri 11 → 20 px = 15 pt,
      // Calibri 18 → 31 px, Arial 10 → 17 px = 12.75 pt).
      final run = cell.run;
      final f = r.fonts.fontFor(r.fonts.runAsset(run.copyWith(text: cell.text)));
      final linePx = (run.size * 4 / 3 * r.fonts.lineMetrics(run.font, f, bold: run.bold, italic: run.italic).single).round();
      var n = 1;
      if (cell.wrap && cell.text.isNotEmpty) {
        final w = _mergedWidth(sh, row, e.key) - (1 + run.size / 8 + run.size * 4 / 11);
        n = math.max(1, r.layoutPara(_para(cell, run.copyWith(text: cell.text)), math.max(1, w)).length);
      }
      h = math.max(h, (n * linePx + 2) * .75);
    }
    return h;
  }

  double _mergedWidth(XlsxSheet sh, int row, int col) {
    for (final m in sh.merges) {
      if (m.r0 == row && m.c0 == col) return [for (var c = m.c0; c <= math.min(m.c1, sh.colCount - 1); c++) sh.colWidths[c]].fold(0.0, (a, b) => a + b);
    }
    return sh.colWidths[col];
  }

  static OfficePara _para(XlsxCell cell, OfficeRun run) => OfficePara(
    [OfficeInlineRun(run)],
    align: cell.align,
    wrap: cell.wrap,
    rtl: run.text.isNotEmpty && rtlScript.hasMatch(run.text[0]),
    indentLeft: cell.align == OfficeAlign.left ? cell.indent * 9 : 0,
    indentRight: cell.align == OfficeAlign.right ? cell.indent * 9 : 0,
  );

  void _band(_Canvas c, XlsxSheet sh, List<double> cols, List<double> rows, List<double> colX, List<double> rowY, int gc0, int gc1, int r0, int r1, double yOff, double xOff) {
    double x(int col) => colX[col] - xOff;
    double y(int row) => rowY[row] + yOff;
    // Merged regions touching this band / column group: top-left cell draws the whole region.
    XlsxMerge? mergeAt(int row, int col) {
      for (final m in sh.merges) {
        if (row >= m.r0 && row <= m.r1 && col >= m.c0 && col <= m.c1) return m;
      }
      return null;
    }

    (double, double, double, double) rect(int row, int col) {
      final m = mergeAt(row, col);
      if (m == null) return (x(col), y(row), cols[col], rows[row]);
      final cEnd = math.min(m.c1 + 1, cols.length), rEnd = math.min(m.r1 + 1, rows.length);
      return (x(m.c0), y(m.r0), colX[cEnd] - colX[m.c0], rowY[rEnd] - rowY[m.r0]);
    }

    if (sh.gridLines) {
      const grid = OfficeSide(.4, 0xFFC0C0C0);
      for (var row = r0; row <= r1; row++) {
        c.line(grid, x(gc0), y(row), x(gc1), y(row));
      }
      for (var col = gc0; col <= gc1; col++) {
        c.line(grid, x(col), y(r0), x(col), y(r1));
      }
    }
    // Fills.
    for (var row = r0; row < r1; row++) {
      for (var col = gc0; col < gc1; col++) {
        final cell = sh.cells[row]?[col];
        final m = mergeAt(row, col);
        if (m != null && (m.r0 != row || m.c0 != col)) continue;
        if (cell?.fill == null) continue;
        final (rx, ry, rw, rh) = rect(row, col);
        c.fillRect(cell!.fill!, rx, ry, rw, rh);
      }
    }
    // Text.
    for (var row = r0; row < r1; row++) {
      for (var col = gc0; col < gc1; col++) {
        final cell = sh.cells[row]?[col];
        if (cell == null || cell.text.isEmpty) continue;
        final m = mergeAt(row, col);
        if (m != null && (m.r0 != row || m.c0 != col)) continue;
        var (rx, ry, rw, rh) = rect(row, col);
        final run = cell.run.copyWith(text: cell.text);
        final para = _para(cell, run);
        // Excel's cell padding (measured, Calibri 11: text origin 2.4 pt from the left edge, 4 pt from the right).
        final padL = 1 + run.size / 8, padR = run.size * 4 / 11;
        var lines = r.layoutPara(para, math.max(1, rw - padL - padR));
        final textW = lines.fold(0.0, (a, l) => math.max(a, l.items.fold(0.0, (b, p) => math.max(b, p.x + p.w))));
        if (!cell.wrap && m == null && textW > rw - padL - padR) {
          // Spill into empty neighbours (Excel shows long text over blank cells).
          var left = col, right = col;
          if (cell.align != OfficeAlign.right) {
            while (right + 1 < gc1 && (sh.cells[row]?[right + 1]?.text.isEmpty ?? true) && mergeAt(row, right + 1) == null && colX[right + 2] - colX[left] - padL - padR < textW) {
              right++;
            }
          }
          if (cell.align != OfficeAlign.left) {
            while (left - 1 >= gc0 && (sh.cells[row]?[left - 1]?.text.isEmpty ?? true) && mergeAt(row, left - 1) == null && colX[right + 1] - colX[left - 1] - padL - padR < textW) {
              left--;
            }
          }
          rx = x(left);
          rw = colX[right + 1] - colX[left];
          lines = r.layoutPara(para, math.max(1, rw - padL - padR));
        }
        final textH = lines.fold(0.0, (a, l) => a + l.height);
        var ty = switch (cell.vAlign) {
          OfficeVAlign.top => ry + 1,
          OfficeVAlign.center => ry + (rh - textH) / 2,
          _ => ry + rh - textH - 1,
        };
        c.clip(rx, ry, rw, rh);
        for (final l in lines) {
          r.drawLine(c, l, rx + padL, ty);
          ty += l.height;
        }
        c.unclip();
      }
    }
    // Borders.
    for (var row = r0; row < r1; row++) {
      for (var col = gc0; col < gc1; col++) {
        final cell = sh.cells[row]?[col];
        if (cell == null) continue;
        final m = mergeAt(row, col);
        if (m != null && (m.r0 != row || m.c0 != col)) continue;
        final (rx, ry, rw, rh) = rect(row, col);
        final b = cell.borders;
        if (b.top != null) c.line(b.top!, rx, ry, rx + rw, ry);
        if (b.bottom != null) c.line(b.bottom!, rx, ry + rh, rx + rw, ry + rh);
        if (b.left != null) c.line(b.left!, rx, ry, rx, ry + rh);
        if (b.right != null) c.line(b.right!, rx + rw, ry, rx + rw, ry + rh);
      }
    }
  }

  void _headerFooter(_Canvas c, XlsxSheet sh, int page, int total) {
    final saved = (c.ox, c.oy, c.s);
    c.ox = 0;
    c.oy = 0;
    c.s = 1;
    for (final (code, isHeader) in [(sh.header, true), (sh.footer, false)]) {
      if (code == null || code.trim().isEmpty) continue;
      final parts = {'L': '', 'C': '', 'R': ''};
      var cur = 'C';
      final re = RegExp(r'&([LCRPNADF])');
      var i = 0;
      final text = code.replaceAllMapped(RegExp(r'&"[^"]*"|&\d+'), (_) => ''); // font / size codes dropped
      for (final m in re.allMatches(text)) {
        parts[cur] = parts[cur]! + text.substring(i, m.start);
        i = m.end;
        switch (m.group(1)) {
          case 'L' || 'C' || 'R':
            cur = m.group(1)!;
          case 'P':
            parts[cur] = '${parts[cur]}$page';
          case 'N':
            parts[cur] = '${parts[cur]}$total';
          case 'A':
            parts[cur] = parts[cur]! + sh.name;
          case 'D':
            parts[cur] = parts[cur]! + DateTime.now().toIso8601String().substring(0, 10);
          case 'F':
            break;
        }
      }
      parts[cur] = parts[cur]! + text.substring(i);
      final width = sh.pageWidth - sh.margins[0] - sh.margins[2];
      for (final e in parts.entries) {
        if (e.value.trim().isEmpty) continue;
        final align = e.key == 'L' ? OfficeAlign.left : (e.key == 'C' ? OfficeAlign.center : OfficeAlign.right);
        final lines = r.layoutPara(OfficePara([OfficeInlineRun(OfficeRun(e.value, font: 'Calibri', size: 11))], align: align), width);
        var y = isHeader ? sh.headerMargin : sh.pageHeight - sh.footerMargin - lines.fold(0.0, (a, l) => a + l.height);
        for (final l in lines) {
          r.drawLine(c, l, sh.margins[0], y);
          y += l.height;
        }
      }
    }
    c.ox = saved.$1;
    c.oy = saved.$2;
    c.s = saved.$3;
  }
}

// ------------------------------------------------------------------------------------------------ PPTX

class _PptxPainter {
  _PptxPainter(this.r, this.deck);
  final _Renderer r;
  final PptxDeck deck;

  void run() {
    for (final slide in deck.slides) {
      final c = r.page(deck.width, deck.height);
      r.fillShape(c, slide.background, 0, 0, deck.width, deck.height, 'rect', 0);
      for (final item in slide.items) {
        r.drawItem(c, item);
      }
    }
    if (deck.slides.isEmpty) r.page(deck.width, deck.height);
  }
}
