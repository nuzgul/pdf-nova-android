// Round 22 — exact native text edits ("when I edit one letter, only that letter changes").
//
// PDFium can change a text object, but saving it means FPDFPage_GenerateContent: the WHOLE page's content stream is
// written again from PDFium's object model, which drops TJ kerning, Tc / Tw, clips, colour spaces (CMYK → RGB) … —
// measured in docs/round22: one digit changed in a heading moved ~9,000 pixels elsewhere on the page.
// This engine never regenerates anything. It reads the PDF itself (cross-reference table or stream, object streams),
// finds the text-showing operator (Tj / TJ / ' / ") that draws the edited line in the page's content stream, re-encodes
// only the changed characters in the line's OWN font (its ToUnicode map / encoding, and only codes the document
// already draws or the font is known to have), and writes the result as an incremental update: the original file's
// bytes stay as they are, one new content stream and the page dictionary are appended. Every other operator, object
// and page is untouched byte for byte.
//
// Two outcomes ([ExactMode]):
//  • locked — the same number of glyphs of (almost) the same widths: every other glyph keeps its position; a width
//    difference of up to 0.06 em is absorbed around the new glyph by TJ adjustments;
//  • flowed — letters added / removed / of other widths: the rest of the line moves by the change in width (the line's
//    later objects are shifted by a TJ adjustment; a right-aligned or centred line keeps its edge / centre).
// Anything this engine cannot prove safe throws [ExactUnsupported]; the caller then uses the PDFium engine
// (pdfium_edit.dart), which says which font it substitutes. Pure Dart, no PDFium: it runs in any isolate.
//
// ponytail: not handled here (→ PDFium engine): encrypted files, right-to-left text, text inside form XObjects, Type 3
// and vertical fonts, composite fonts not in Identity-H, changes across several text objects or of a space the PDF
// does not draw as a glyph, a letter-spaced line drawn glyph by glyph that changes length, moves / deletions / style
// changes. Add them here when a real document needs one.
import 'dart:convert';
import 'dart:io' show zlib;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pdf/pdf.dart' as dp;

import '../fonts/font_resolver.dart' show SfntFacts;

part 'exact_splice.dart';

/// Why an edit cannot be made exactly (the caller falls back to the PDFium engine).
class ExactUnsupported implements Exception {
  const ExactUnsupported(this.reason);
  final String reason;
  @override
  String toString() => 'ExactUnsupported: $reason';
}

/// One text object of the edited line as PDFium reads it: its text and its matrix origin (page space).
typedef ExactObject = ({String text, double x, double y});

/// A change of the words of one line: [objects] are the line's text objects left to right (one, or the words / glyphs
/// the editor joined), [oldText] the line as the editor showed it, [newText] what the user made of it. [align]: 0 left,
/// 1 centre, 2 right — the edge a line that changes width keeps. [twins]: the same words drawn again in the same
/// place (fake bold, shadow); they get the same change.
class ExactEdit {
  const ExactEdit({required this.page, required this.objects, required this.oldText, required this.newText, this.align = 0, this.twins = const [], this.move});
  final int page;
  final List<ExactObject> objects;
  final String oldText, newText;
  final int align;
  final List<ExactObject> twins;

  /// Round 24: the line moved by (dx, dy) in page space, its words unchanged ([newText] == [oldText]): each of its
  /// operators is drawn at the new place with its own bytes — kerning, spacing and font kept — and the text state the
  /// operators after it rely on is set back.
  final (double, double)? move;
}

enum ExactMode { locked, flowed, moved }

/// What became of one [ExactEdit]: [mode] when it was written, else the [reason] it was not. [growth]: how much wider
/// the line became (points along its baseline; 0 when locked).
class ExactOutcome {
  const ExactOutcome(this.mode, {this.growth = 0}) : reason = null;
  const ExactOutcome.unsupported(String this.reason) : mode = null, growth = 0;
  final ExactMode? mode;
  final String? reason;
  final double growth;
  bool get ok => mode != null;
  @override
  String toString() => ok ? '${mode!.name}${growth == 0 ? '' : ' ${growth.toStringAsFixed(2)}pt'}' : 'unsupported: $reason';
}

/// [pdf]: the new file when at least one edit was written (the original plus an incremental update), else null.
/// [signed]: the document carries a digital signature, which any change invalidates for the changed revision.
class ExactResult {
  const ExactResult(this.pdf, this.outcomes, {this.signed = false});
  final Uint8List? pdf;
  final List<ExactOutcome> outcomes;
  final bool signed;
}

/// Files above this size are left to the PDFium engine.
// ponytail: the file is held in memory twice (source + result); stream the copy when bigger files need this path.
const exactEditMaxBytes = 48 << 20;

/// A width difference a locked edit absorbs around the new glyph (thousandths of the font size): one step of the
/// classic 1/18-em metrics (a → c in Helvetica: 56) still leaves every other glyph where it was.
const _lockTolerance = 60.0;

/// Writes [edits] into [pdf] without regenerating anything. Never throws: an edit that cannot be made exactly comes
/// back as [ExactOutcome.unsupported].
ExactResult exactTextEdit(Uint8List pdf, List<ExactEdit> edits) {
  List<ExactOutcome> none(String why) => [for (final _ in edits) ExactOutcome.unsupported(why)];
  if (pdf.length > exactEditMaxBytes) return ExactResult(null, none('file too large'));
  final _Doc doc;
  try {
    doc = _Doc(pdf);
  } on ExactUnsupported catch (e) {
    return ExactResult(null, none(e.reason));
  } catch (e) {
    return ExactResult(null, none('unreadable structure'));
  }
  final outcomes = List<ExactOutcome>.filled(edits.length, const ExactOutcome.unsupported('not tried'));
  final update = _Update(doc);
  for (final page in {for (final e in edits) e.page}) {
    final mine = [for (final (i, e) in edits.indexed) if (e.page == page) i];
    _Page pt;
    try {
      pt = _Page(doc, page);
    } on ExactUnsupported catch (e) {
      for (final i in mine) {
        outcomes[i] = ExactOutcome.unsupported(e.reason);
      }
      continue;
    } catch (e) {
      for (final i in mine) {
        outcomes[i] = const ExactOutcome.unsupported('unreadable page');
      }
      continue;
    }
    for (final i in mine) {
      try {
        outcomes[i] = pt.apply(edits[i]);
      } on ExactUnsupported catch (e) {
        outcomes[i] = ExactOutcome.unsupported(e.reason);
      } catch (e) {
        outcomes[i] = const ExactOutcome.unsupported('unexpected content');
      }
    }
    if (pt.dirty.isNotEmpty) update.page(pt);
  }
  return ExactResult(update.isEmpty ? null : update.build(), outcomes, signed: doc.signed);
}

/// The text-showing operators of [page] as this engine reads them (tests, diagnostics): decoded text, origin in page
/// space, font resource name and the operator. Empty when the page cannot be read.
List<({String text, double x, double y, String font, String operator})> exactInspect(Uint8List pdf, int page) {
  try {
    final p = _Page(_Doc(pdf), page);
    return [for (final o in p.ops) (text: o.text, x: o.x, y: o.y, font: o.fontName, operator: o.operator)];
  } catch (e) {
    return const [];
  }
}

// ───────────────────────────────────────────── objects and lexer ─────────────────────────────────────────────

class PdfName {
  const PdfName(this.v);
  final String v;
  @override
  bool operator ==(Object other) => other is PdfName && other.v == v;
  @override
  int get hashCode => v.hashCode;
}

class PdfRef {
  const PdfRef(this.num, this.gen);
  final int num, gen;
}

class PdfStr {
  PdfStr(this.bytes, {this.hex = false});
  final Uint8List bytes;
  final bool hex;
}

/// A stream object: its dictionary and where its (encoded) data lies in the file.
class PdfStream {
  PdfStream(this.dict, this.start, this.end);
  final Map<String, Object?> dict;
  final int start, end;
}

class _Kw {
  const _Kw(this.s);
  final String s;
}

bool _ws(int c) => c == 32 || c == 10 || c == 13 || c == 9 || c == 12 || c == 0;
bool _delim(int c) => c == 0x28 || c == 0x29 || c == 0x3C || c == 0x3E || c == 0x5B || c == 0x5D || c == 0x7B || c == 0x7D || c == 0x2F || c == 0x25;
int _hexVal(int c) => c >= 0x30 && c <= 0x39 ? c - 0x30 : (c >= 0x41 && c <= 0x46 ? c - 0x37 : (c >= 0x61 && c <= 0x66 ? c - 0x57 : -1));

class _Lex {
  _Lex(this.b, [this.p = 0]);
  final Uint8List b;
  int p;

  bool get eof => p >= b.length;

  void skip() {
    while (p < b.length) {
      final c = b[p];
      if (_ws(c)) {
        p++;
      } else if (c == 0x25) {
        while (p < b.length && b[p] != 10 && b[p] != 13) {
          p++;
        }
      } else {
        break;
      }
    }
  }

  /// The next object, or a [_Kw] for an operator / keyword. [refs]: "n g R" is a reference (never in content streams).
  Object? read({bool refs = true}) {
    skip();
    if (eof) throw const ExactUnsupported('unexpected end of data');
    final c = b[p];
    if (c == 0x2F) return _name();
    if (c == 0x28) return _literal();
    if (c == 0x3C) {
      if (p + 1 < b.length && b[p + 1] == 0x3C) {
        p += 2;
        return _dict(refs);
      }
      return _hex();
    }
    if (c == 0x5B) {
      p++;
      final out = <Object?>[];
      while (true) {
        skip();
        if (eof) throw const ExactUnsupported('unexpected end of data');
        if (b[p] == 0x5D) {
          p++;
          return out;
        }
        out.add(read(refs: refs));
      }
    }
    if (c == 0x2B || c == 0x2D || c == 0x2E || (c >= 0x30 && c <= 0x39)) {
      final n = _number();
      if (refs && n is int && n >= 0) {
        final save = p;
        skip();
        if (!eof && b[p] >= 0x30 && b[p] <= 0x39) {
          final g = _number();
          skip();
          if (g is int && !eof && b[p] == 0x52 && (p + 1 >= b.length || _ws(b[p + 1]) || _delim(b[p + 1]))) {
            p++;
            return PdfRef(n, g);
          }
        }
        p = save;
      }
      return n;
    }
    final s = p;
    while (p < b.length && !_ws(b[p]) && !_delim(b[p])) {
      p++;
    }
    if (p == s) {
      p++; // a stray delimiter
      return _Kw(String.fromCharCode(c));
    }
    final w = String.fromCharCodes(b, s, p);
    return switch (w) {
      'true' => true,
      'false' => false,
      'null' => null,
      _ => _Kw(w),
    };
  }

  num _number() {
    final s = p;
    if (b[p] == 0x2B || b[p] == 0x2D) p++;
    var real = false;
    while (p < b.length && ((b[p] >= 0x30 && b[p] <= 0x39) || b[p] == 0x2E)) {
      if (b[p] == 0x2E) real = true;
      p++;
    }
    final t = String.fromCharCodes(b, s, p);
    return real ? (double.tryParse(t) ?? 0) : (int.tryParse(t) ?? 0);
  }

  PdfName _name() {
    p++;
    final sb = StringBuffer();
    while (p < b.length && !_ws(b[p]) && !_delim(b[p])) {
      if (b[p] == 0x23 && p + 2 < b.length && _hexVal(b[p + 1]) >= 0 && _hexVal(b[p + 2]) >= 0) {
        sb.writeCharCode(_hexVal(b[p + 1]) << 4 | _hexVal(b[p + 2]));
        p += 3;
      } else {
        sb.writeCharCode(b[p++]);
      }
    }
    return PdfName(sb.toString());
  }

  PdfStr _literal() {
    p++;
    final out = BytesBuilder();
    var depth = 1;
    while (p < b.length) {
      var c = b[p++];
      if (c == 0x5C) {
        if (p >= b.length) break;
        c = b[p++];
        if (c == 0x6E) {
          out.addByte(10);
        } else if (c == 0x72) {
          out.addByte(13);
        } else if (c == 0x74) {
          out.addByte(9);
        } else if (c == 0x62) {
          out.addByte(8);
        } else if (c == 0x66) {
          out.addByte(12);
        } else if (c == 13) {
          if (p < b.length && b[p] == 10) p++; // a line continuation
        } else if (c == 10) {
          // a line continuation
        } else if (c >= 0x30 && c <= 0x37) {
          var v = c - 0x30;
          for (var k = 0; k < 2 && p < b.length && b[p] >= 0x30 && b[p] <= 0x37; k++) {
            v = v * 8 + b[p++] - 0x30;
          }
          out.addByte(v & 0xFF);
        } else {
          out.addByte(c);
        }
      } else if (c == 0x28) {
        depth++;
        out.addByte(c);
      } else if (c == 0x29) {
        if (--depth == 0) break;
        out.addByte(c);
      } else {
        out.addByte(c);
      }
    }
    return PdfStr(out.toBytes());
  }

  PdfStr _hex() {
    p++;
    final out = BytesBuilder();
    var hi = -1;
    while (p < b.length && b[p] != 0x3E) {
      final v = _hexVal(b[p++]);
      if (v < 0) continue;
      if (hi < 0) {
        hi = v;
      } else {
        out.addByte(hi << 4 | v);
        hi = -1;
      }
    }
    if (hi >= 0) out.addByte(hi << 4);
    p++;
    return PdfStr(out.toBytes(), hex: true);
  }

  Map<String, Object?> _dict(bool refs) {
    final m = <String, Object?>{};
    while (true) {
      skip();
      if (eof) throw const ExactUnsupported('unexpected end of data');
      if (b[p] == 0x3E) {
        p += 2;
        return m;
      }
      final k = read(refs: refs);
      if (k is! PdfName) throw const ExactUnsupported('malformed dictionary');
      m[k.v] = read(refs: refs);
    }
  }
}

String _fmt(num v) {
  if (v is int) return '$v';
  if (v == v.roundToDouble() && v.abs() < 1e15) return '${v.round()}';
  final s = v.toStringAsFixed(6).replaceFirst(RegExp(r'0+$'), '');
  return s.endsWith('.') ? s.substring(0, s.length - 1) : s;
}

/// [o] in PDF syntax (ASCII: strings are written in hex).
String _ser(Object? o) => switch (o) {
  null => 'null',
  final bool v => '$v',
  final num v => _fmt(v),
  final PdfName v => '/${[for (final c in v.v.codeUnits) c < 33 || c > 126 || _delim(c) || c == 0x23 ? '#${c.toRadixString(16).padLeft(2, '0')}' : String.fromCharCode(c)].join()}',
  final PdfRef v => '${v.num} ${v.gen} R',
  final PdfStr v => '<${[for (final c in v.bytes) c.toRadixString(16).padLeft(2, '0')].join()}>',
  final List<Object?> v => '[${v.map(_ser).join(' ')}]',
  final Map<String, Object?> v => '<<${[for (final e in v.entries) '${_ser(PdfName(e.key))} ${_ser(e.value)}'].join(' ')}>>',
  _ => throw const ExactUnsupported('object'),
};

/// [data] inflated. A stream that unpacks to more than [limit] bytes is left alone: no page of text is that large,
/// and a few kilobytes crafted to unpack into gigabytes must not take the app down.
Uint8List _inflate(Uint8List data, {int limit = 64 << 20}) {
  final out = _Capped(limit);
  final sink = zlib.decoder.startChunkedConversion(out);
  for (var i = 0; i < data.length; i += 65536) {
    sink.add(Uint8List.sublistView(data, i, math.min(data.length, i + 65536)));
  }
  sink.close();
  return out.bytes.toBytes();
}

class _Capped implements Sink<List<int>> {
  _Capped(this.limit);
  final int limit;
  final bytes = BytesBuilder();
  @override
  void add(List<int> chunk) {
    if (bytes.length + chunk.length > limit) throw const ExactUnsupported('stream too large');
    bytes.add(chunk);
  }

  @override
  void close() {}
}

// ──────────────────────────────────────────────── the document ────────────────────────────────────────────────

class _Doc {
  _Doc(this.b) {
    final sx = _lastIndexOf('startxref');
    if (sx < 0) throw const ExactUnsupported('no cross-reference table');
    final off = _Lex(b, sx + 9).read(refs: false);
    if (off is! int) throw const ExactUnsupported('no cross-reference table');
    startXref = off;
    _loadXref(off, first: true);
    if (trailer['Encrypt'] != null) throw const ExactUnsupported('encrypted');
    final r = resolve(trailer['Root']);
    if (r is! Map<String, Object?>) throw const ExactUnsupported('no document catalog');
    root = r;
  }

  final Uint8List b;
  final xref = <int, (int, int, int)>{}; // number → (0 free | 1 at offset, generation | 2 in object stream, index)
  late Map<String, Object?> trailer, root;
  late int startXref;
  var xrefIsStream = false;
  final _seen = <int>{};
  final _cache = <int, Object?>{};
  final _objStms = <int, (Uint8List, int, List<int>)>{};
  final _fonts = <int, _Font>{};

  bool _at(int p, String s) {
    if (p < 0 || p + s.length > b.length) return false;
    for (var i = 0; i < s.length; i++) {
      if (b[p + i] != s.codeUnitAt(i)) return false;
    }
    return true;
  }

  int _lastIndexOf(String s) {
    for (var p = b.length - s.length; p >= 0; p--) {
      if (b[p] == s.codeUnitAt(0) && _at(p, s)) return p;
    }
    return -1;
  }

  int _indexOf(String s, int from) {
    for (var p = from; p + s.length <= b.length; p++) {
      if (b[p] == s.codeUnitAt(0) && _at(p, s)) return p;
    }
    return -1;
  }

  void _loadXref(int off, {bool first = false}) {
    if (off < 0 || off >= b.length || !_seen.add(off)) return;
    final lx = _Lex(b, off)..skip();
    if (_at(lx.p, 'xref')) {
      lx.p += 4;
      while (true) {
        final t = lx.read(refs: false);
        if (t is _Kw && t.s == 'trailer') break;
        final n = lx.read(refs: false);
        if (t is! int || n is! int) throw const ExactUnsupported('malformed cross-reference table');
        for (var i = 0; i < n; i++) {
          final o = lx.read(refs: false), g = lx.read(refs: false), k = lx.read(refs: false);
          if (o is! int || g is! int || k is! _Kw) throw const ExactUnsupported('malformed cross-reference table');
          xref.putIfAbsent(t + i, () => k.s == 'n' ? (1, o, g) : (0, 0, 0));
        }
      }
      final tr = lx.read();
      if (tr is! Map<String, Object?>) throw const ExactUnsupported('malformed trailer');
      if (first) trailer = tr;
      final xs = tr['XRefStm'], prev = tr['Prev'];
      if (xs is int) _loadXref(xs);
      if (prev is int) _loadXref(prev);
      return;
    }
    final n0 = lx.read(refs: false);
    lx.read(refs: false);
    final kw = lx.read(refs: false);
    if (n0 is! int || kw is! _Kw || kw.s != 'obj') throw const ExactUnsupported('malformed cross-reference');
    final s = _objAt(lx);
    if (s is! PdfStream) throw const ExactUnsupported('malformed cross-reference stream');
    if (first) {
      xrefIsStream = true;
      trailer = s.dict;
    }
    final w = [for (final x in s.dict['W'] as List) x as int];
    final index = s.dict['Index'] is List ? [for (final x in s.dict['Index'] as List) x as int] : [0, s.dict['Size'] as int];
    final data = decode(s);
    var p = 0;
    int field(int n) {
      var v = 0;
      for (var j = 0; j < n; j++) {
        v = v << 8 | data[p++];
      }
      return v;
    }

    for (var i = 0; i + 1 < index.length; i += 2) {
      for (var k = 0; k < index[i + 1] && p + w[0] + w[1] + w[2] <= data.length; k++) {
        final type = w[0] == 0 ? 1 : field(w[0]);
        final f2 = field(w[1]), f3 = field(w[2]);
        xref.putIfAbsent(index[i] + k, () => (type, f2, f3));
      }
    }
    final prev = s.dict['Prev'];
    if (prev is int) _loadXref(prev);
  }

  Object? resolve(Object? o) => o is PdfRef ? get(o.num) : o;

  Object? get(int num) {
    if (_cache.containsKey(num)) return _cache[num];
    final e = xref[num];
    Object? o;
    if (e == null || e.$1 == 0) {
      o = null;
    } else if (e.$1 == 1) {
      final lx = _Lex(b, e.$2);
      final n = lx.read(refs: false);
      lx.read(refs: false);
      final kw = lx.read(refs: false);
      if (n != num || kw is! _Kw || kw.s != 'obj') throw const ExactUnsupported('damaged cross-reference');
      o = _objAt(lx);
    } else {
      o = _fromObjStm(e.$2, e.$3, num);
    }
    return _cache[num] = o;
  }

  Object? _objAt(_Lex lx) {
    final o = lx.read();
    if (o is! Map<String, Object?>) return o;
    lx.skip();
    if (!_at(lx.p, 'stream')) return o;
    var s = lx.p + 6;
    if (s < b.length && b[s] == 13) s++;
    if (s < b.length && b[s] == 10) s++;
    final len = xref.isEmpty && o['Length'] is PdfRef ? null : resolve(o['Length']);
    var end = -1;
    if (len is int && len >= 0 && s + len <= b.length) {
      var q = s + len;
      while (q < b.length && q < s + len + 3 && _ws(b[q])) {
        q++;
      }
      if (_at(q, 'endstream')) end = s + len;
    }
    if (end < 0) {
      end = _indexOf('endstream', s);
      if (end < 0) throw const ExactUnsupported('damaged stream');
      if (end > s && b[end - 1] == 10) end--;
      if (end > s && b[end - 1] == 13) end--;
    }
    return PdfStream(o, s, end);
  }

  Object? _fromObjStm(int container, int index, int num) {
    var c = _objStms[container];
    if (c == null) {
      final s = get(container);
      if (s is! PdfStream) throw const ExactUnsupported('damaged object stream');
      final data = decode(s);
      final n = resolve(s.dict['N']), first = resolve(s.dict['First']);
      if (n is! int || first is! int) throw const ExactUnsupported('damaged object stream');
      final lx = _Lex(data);
      c = _objStms[container] = (data, first, [for (var i = 0; i < 2 * n; i++) lx.read(refs: false) as int]);
    }
    final (data, first, pairs) = c;
    var i = index;
    if (2 * i + 1 >= pairs.length || pairs[2 * i] != num) {
      i = -1;
      for (var k = 0; k + 1 < pairs.length; k += 2) {
        if (pairs[k] == num) i = k ~/ 2;
      }
      if (i < 0) return null;
    }
    return _Lex(data, first + pairs[2 * i + 1]).read();
  }

  /// The decoded data of [s] (none or Flate, with PNG predictors); other filters are not this engine's business.
  Uint8List decode(PdfStream s) {
    var data = Uint8List.sublistView(b, s.start, s.end);
    final f = resolve(s.dict['Filter']), dparms = resolve(s.dict['DecodeParms'] ?? s.dict['DP']);
    final filters = f == null ? const <Object?>[] : (f is List ? f : [f]);
    final parms = dparms is List ? dparms : [dparms];
    for (final (i, x) in filters.indexed) {
      final name = resolve(x);
      if (name is! PdfName || (name.v != 'FlateDecode' && name.v != 'Fl')) throw ExactUnsupported('stream filter ${name is PdfName ? name.v : '?'}');
      try {
        data = _inflate(data);
      } on ExactUnsupported {
        rethrow;
      } catch (e) {
        throw const ExactUnsupported('damaged compressed stream');
      }
      final p = i < parms.length ? resolve(parms[i]) : null;
      if (p is Map<String, Object?>) data = _unpredict(data, p);
    }
    return data;
  }

  Uint8List _unpredict(Uint8List d, Map<String, Object?> p) {
    int v(String k, int or) => (resolve(p[k]) as int?) ?? or;
    final pred = v('Predictor', 1);
    if (pred == 1) return d;
    if (pred < 10) throw const ExactUnsupported('TIFF predictor');
    final colors = v('Colors', 1), bpc = v('BitsPerComponent', 8), cols = v('Columns', 1);
    final bpp = math.max(1, colors * bpc ~/ 8), row = (colors * bpc * cols + 7) ~/ 8;
    final rows = d.length ~/ (row + 1);
    final out = Uint8List(rows * row);
    for (var r = 0; r < rows; r++) {
      final i = r * (row + 1), t = d[i], o = r * row;
      for (var x = 0; x < row; x++) {
        final raw = d[i + 1 + x], a = x >= bpp ? out[o + x - bpp] : 0, up = r > 0 ? out[o - row + x] : 0, c = x >= bpp && r > 0 ? out[o - row + x - bpp] : 0;
        final pa = (up - c).abs(), pb = (a - c).abs(), pc = (a + up - 2 * c).abs();
        out[o + x] =
            switch (t) {
              1 => raw + a,
              2 => raw + up,
              3 => raw + ((a + up) >> 1),
              4 => raw + (pa <= pb && pa <= pc ? a : (pb <= pc ? up : c)),
              _ => raw,
            } &
            0xFF;
      }
    }
    return out;
  }

  /// Page [index]: its dictionary, object number and the /Resources it uses (its own, else inherited).
  ({Map<String, Object?> dict, int num, Map<String, Object?> resources}) page(int index) {
    Object? node = root['Pages'], res;
    var left = index;
    for (var depth = 0; depth < 64; depth++) {
      final d = resolve(node);
      if (d is! Map<String, Object?>) break;
      res = d['Resources'] ?? res;
      final kids = resolve(d['Kids']);
      if (kids is! List) {
        if (left != 0 || node is! PdfRef) break;
        final r = resolve(res);
        return (dict: d, num: node.num, resources: r is Map<String, Object?> ? r : const {});
      }
      Object? next;
      for (final k in kids) {
        final kd = resolve(k);
        if (kd is! Map<String, Object?>) continue;
        final count = kd['Kids'] != null ? ((resolve(kd['Count']) as int?) ?? 0) : 1;
        if (left < count) {
          next = k;
          break;
        }
        left -= count;
      }
      if (next == null) break;
      node = next;
    }
    throw const ExactUnsupported('page not found');
  }

  int get pageCount {
    final p = resolve(root['Pages']);
    return p is Map<String, Object?> ? ((resolve(p['Count']) as int?) ?? 0) : 0;
  }

  /// How many times each content stream object is used by the pages (a stream shared by pages must outlive an edit of
  /// one of them). Null when the page tree is too odd to walk.
  late final Map<int, int>? contentUse = () {
    final use = <int, int>{};
    final todo = <Object?>[root['Pages']];
    var guard = 0;
    while (todo.isNotEmpty) {
      if (++guard > 200000) return null;
      final d = resolve(todo.removeLast());
      if (d is! Map<String, Object?>) continue;
      final kids = resolve(d['Kids']);
      if (kids is List) {
        todo.addAll(kids);
        continue;
      }
      final c = d['Contents'], rc = resolve(c);
      for (final r in rc is List ? rc : [c]) {
        if (r is PdfRef) use[r.num] = (use[r.num] ?? 0) + 1;
      }
    }
    return use;
  }();

  /// A signature exists (AcroForm /SigFlags, or a signed signature field).
  late final bool signed = () {
    try {
      final form = resolve(root['AcroForm']);
      if (form is! Map<String, Object?>) return false;
      final flags = resolve(form['SigFlags']);
      if (flags is int && flags & 1 != 0) return true;
      final fields = resolve(form['Fields']);
      if (fields is List) {
        for (final f in fields.take(500)) {
          final d = resolve(f);
          if (d is Map<String, Object?> && resolve(d['FT']) == const PdfName('Sig') && d['V'] != null) return true;
        }
      }
    } catch (e) {
      // an unreadable form: no signature this engine can see
    }
    return false;
  }();

  /// The font behind a /Font resource entry; one object per font dictionary, shared by every page that uses it.
  _Font font(Object? entry) {
    if (entry is PdfRef) return _fonts[entry.num] ??= _makeFont(resolve(entry));
    return _makeFont(entry);
  }

  var _allScanned = false;

  /// Reads every page once, so each font knows all the codes the document draws with it.
  // ponytail: the first 400 pages; a glyph only drawn after that goes to the PDFium engine.
  void scanAllPages() {
    if (_allScanned) return;
    _allScanned = true;
    final n = math.min(pageCount, 400);
    for (var i = 0; i < n; i++) {
      try {
        _Page(this, i);
      } catch (e) {
        // a page this engine cannot read contributes nothing
      }
    }
  }

  _Font _makeFont(Object? o) {
    final f = _Font();
    if (o is! Map<String, Object?>) return f..unusable = 'font';
    final sub = resolve(o['Subtype']), base = resolve(o['BaseFont']);
    final name = base is PdfName ? base.v : '';
    f.subset = RegExp(r'^[A-Z]{6}\+').hasMatch(name);
    final tu = resolve(o['ToUnicode']);
    if (tu is PdfStream) {
      try {
        _parseToUnicode(decode(tu), f.uni);
      } catch (e) {
        // no usable map: the encoding decides
      }
    }
    if (sub == const PdfName('Type0')) {
      if (resolve(o['Encoding']) != const PdfName('Identity-H')) return f..unusable = 'composite font encoding';
      if (f.uni.isEmpty) return f..unusable = 'font without a Unicode map';
      f.twoByte = true;
      final ds = resolve(o['DescendantFonts']);
      final d = ds is List && ds.isNotEmpty ? resolve(ds.first) : null;
      if (d is! Map<String, Object?>) return f..unusable = 'font';
      final desc = resolve(d['FontDescriptor']);
      f.embedded = desc is Map<String, Object?> && (desc['FontFile'] ?? desc['FontFile2'] ?? desc['FontFile3']) != null;
      final dw = (resolve(d['DW']) as num?)?.toDouble() ?? 1000;
      final w = <int, double>{};
      final wa = resolve(d['W']);
      if (wa is List) {
        for (var i = 0; i + 1 < wa.length;) {
          final c = resolve(wa[i]), n = resolve(wa[i + 1]);
          if (c is! num) break;
          if (n is List) {
            for (final (k, x) in n.indexed) {
              final v = resolve(x);
              if (v is num) w[c.toInt() + k] = v.toDouble();
            }
            i += 2;
          } else if (n is num && i + 2 < wa.length) {
            final v = resolve(wa[i + 2]);
            if (v is num) {
              for (var k = c.toInt(); k <= n.toInt() && k - c.toInt() < 65536; k++) {
                w[k] = v.toDouble();
              }
            }
            i += 3;
          } else {
            break;
          }
        }
      }
      f.width = (c) => w[c] ?? dw;
      return f;
    }
    if (sub != const PdfName('Type1') && sub != const PdfName('TrueType') && sub != const PdfName('MMType1')) return f..unusable = 'font type';
    final d0 = resolve(o['FontDescriptor']);
    final desc = d0 is Map<String, Object?> ? d0 : const <String, Object?>{};
    f.embedded = (desc['FontFile'] ?? desc['FontFile2'] ?? desc['FontFile3']) != null;
    f.program = sub == const PdfName('TrueType') ? desc['FontFile2'] : null;
    final flags = (resolve(desc['Flags']) as int?) ?? 0;
    final e = resolve(o['Encoding']);
    String? baseName;
    List<Object?>? diffs;
    if (e is PdfName) baseName = e.v;
    if (e is Map<String, Object?>) {
      final be = resolve(e['BaseEncoding']), df = resolve(e['Differences']);
      if (be is PdfName) baseName = be.v;
      if (df is List) diffs = df;
    }
    final bare = name.replaceFirst(RegExp(r'^[A-Z]{6}\+'), '');
    final symbolic = bare == 'Symbol' || bare == 'ZapfDingbats' || (flags & 4 != 0 && flags & 32 == 0 && f.embedded);
    final table = switch (baseName) {
      'WinAnsiEncoding' => _winAnsi,
      'MacRomanEncoding' => _macRoman,
      'StandardEncoding' => _standardEncoding,
      null => symbolic ? null : (sub == const PdfName('TrueType') ? _winAnsi : _standardEncoding),
      _ => null,
    };
    if (table != null) f.enc.addAll(table);
    if (diffs != null) {
      var c = 0;
      for (final x in diffs) {
        final v = resolve(x);
        if (v is int) {
          c = v;
        } else if (v is PdfName) {
          final u = _glyphUnicode(v.v);
          u == null ? f.enc.remove(c) : f.enc[c] = u;
          c++;
        }
      }
    }
    if (f.uni.isEmpty && f.enc.isEmpty) return f..unusable = 'font without a known encoding';
    final ws = resolve(o['Widths']);
    if (ws is List) {
      final first = (resolve(o['FirstChar']) as int?) ?? 0;
      final missing = (resolve(desc['MissingWidth']) as num?)?.toDouble() ?? 0;
      final list = [for (final x in ws) (resolve(x) as num?)?.toDouble() ?? 0];
      f.width = (c) => c >= first && c - first < list.length ? list[c - first] : missing;
    } else {
      final std = _standard14(bare);
      if (std == null) {
        f.widthsKnown = false;
      } else {
        f.width = (c) => std(f.text(c));
      }
    }
    return f;
  }
}

// ──────────────────────────────────────────────────── fonts ────────────────────────────────────────────────────

class _Font {
  /// Why this engine cannot read text in this font (null: it can).
  String? unusable;
  var twoByte = false, embedded = false, subset = false, widthsKnown = true;
  final uni = <int, String>{}; // code → text, by the ToUnicode map
  final enc = <int, String>{}; // simple fonts: code → text, by the encoding
  double Function(int code) width = (_) => 0; // thousandths of the font size
  final used = <int>{}; // codes the document draws with this font (as far as it was read)
  Object? program; // a simple TrueType font's embedded program (/FontFile2)
  Set<int>? _programRunes;
  var _programRead = false;
  Map<int, List<int>>? _reverse;

  String? text(int code) => uni[code] ?? enc[code];

  List<int> codes(Uint8List bytes) => twoByte ? [for (var i = 0; i + 1 < bytes.length; i += 2) bytes[i] << 8 | bytes[i + 1]] : bytes;

  /// The code that draws [rune] in this font, or null when nothing proves the font has that glyph: a code the document
  /// already draws; any encoded character of a font that is not embedded (the reader's own font draws it); a
  /// character the complete embedded TrueType program maps.
  int? encode(int rune, _Doc doc) {
    final r = _reverse ??= () {
      final m = <int, List<int>>{};
      for (final c in {...enc.keys, ...uni.keys}) {
        final t = text(c);
        if (t != null && t.runes.length == 1) (m[t.runes.first] ??= []).add(c);
      }
      return m;
    }();
    final cands = r[rune] ?? (rune == 0x20 ? r[0xA0] : null);
    if (cands == null) return null;
    int? pick() => cands.where(used.contains).firstOrNull;
    final hit = pick();
    if (hit != null) return hit;
    if (!embedded && !twoByte) return cands.first;
    if (program != null && !subset) {
      if (!_programRead) {
        _programRead = true;
        try {
          final s = doc.resolve(program);
          if (s is PdfStream) _programRunes = SfntFacts.parse(doc.decode(s))?.glyphs;
        } catch (e) {
          // an unreadable program proves nothing
        }
      }
      if (_programRunes?.contains(rune) ?? false) return cands.first;
    }
    doc.scanAllPages();
    return pick();
  }
}

void _parseToUnicode(Uint8List cmap, Map<int, String> out) {
  final s = latin1.decode(cmap);
  final hex = RegExp(r'<([0-9A-Fa-f\s]*)>');
  String clean(String h) => h.replaceAll(RegExp(r'[<>\s]'), '');
  List<int> units(String h) => [for (var i = 0; i + 3 < h.length; i += 4) int.parse(h.substring(i, i + 4), radix: 16), if (h.length == 2) int.parse(h, radix: 16)];
  for (final m in RegExp(r'beginbfchar(.*?)endbfchar', dotAll: true).allMatches(s)) {
    final hs = [for (final x in hex.allMatches(m[1]!)) clean(x[0]!)];
    for (var i = 0; i + 1 < hs.length; i += 2) {
      if (hs[i].isEmpty) continue;
      final u = units(hs[i + 1]);
      if (u.isNotEmpty) out[int.parse(hs[i], radix: 16)] = String.fromCharCodes(u);
    }
  }
  for (final m in RegExp(r'beginbfrange(.*?)endbfrange', dotAll: true).allMatches(s)) {
    final t = [for (final x in RegExp(r'<[0-9A-Fa-f\s]*>|\[|\]').allMatches(m[1]!)) x[0]!];
    var i = 0;
    while (i + 2 < t.length) {
      final lo = int.tryParse(clean(t[i]), radix: 16), hi = int.tryParse(clean(t[i + 1]), radix: 16);
      if (lo == null || hi == null) break;
      if (t[i + 2] == '[') {
        var j = i + 3, c = lo;
        while (j < t.length && t[j] != ']') {
          final u = units(clean(t[j]));
          if (u.isNotEmpty) out[c] = String.fromCharCodes(u);
          c++;
          j++;
        }
        i = j + 1;
      } else {
        final u = units(clean(t[i + 2]));
        if (u.isNotEmpty) {
          for (var c = lo; c <= hi && c - lo < 65536; c++) {
            out[c] = String.fromCharCodes([...u.take(u.length - 1), u.last + c - lo]);
          }
        }
        i += 3;
      }
    }
  }
}

const _winAnsiHigh = '€\u0000‚ƒ„…†‡ˆ‰Š‹Œ\u0000Ž\u0000\u0000‘’“”•–—˜™š›œ\u0000žŸ';
const _macRomanHigh =
    'ÄÅÇÉÑÖÜáàâäãåçéèêëíìîïñóòôöõúùûü'
    '†°¢£§•¶ß®©™´¨\u0000ÆØ\u0000±\u0000\u0000¥µ\u0000\u0000\u0000\u0000\u0000ªº\u0000æø'
    '¿¡¬\u0000ƒ\u0000\u0000«»… ÀÃÕŒœ–—“”‘’÷\u0000ÿŸ⁄¤‹›ﬁﬂ'
    '‡·‚„‰ÂÊÁËÈÍÎÏÌÓÔ\u0000ÒÚÛÙıˆ˜¯˘˙˚¸˝˛ˇ';

Map<int, String> _highTable(String high, int from, {bool latin1High = false}) => {
  for (var c = 0x20; c < 0x7F; c++) c: String.fromCharCode(c),
  for (final (i, u) in high.codeUnits.indexed)
    if (u != 0) from + i: String.fromCharCode(u),
  if (latin1High)
    for (var c = 0xA0; c <= 0xFF; c++) c: String.fromCharCode(c),
};

final _winAnsi = _highTable(_winAnsiHigh, 0x80, latin1High: true);
final _macRoman = _highTable(_macRomanHigh, 0x80);
final _standardEncoding = <int, String>{
  for (var c = 0x20; c < 0x7F; c++) c: String.fromCharCode(c),
  0x27: '’',
  0x60: '‘',
  0xA1: '¡', 0xA2: '¢', 0xA3: '£', 0xA4: '⁄', 0xA5: '¥', 0xA6: 'ƒ', 0xA7: '§', 0xA8: '¤', 0xA9: "'", 0xAA: '“', 0xAB: '«', //
  0xAC: '‹', 0xAD: '›', 0xAE: 'ﬁ', 0xAF: 'ﬂ', 0xB1: '–', 0xB2: '†', 0xB3: '‡', 0xB4: '·', 0xB6: '¶', 0xB7: '•', 0xB8: '‚', //
  0xB9: '„', 0xBA: '”', 0xBB: '»', 0xBC: '…', 0xBD: '‰', 0xBF: '¿', 0xC1: '`', 0xC2: '´', 0xC3: 'ˆ', 0xC4: '˜', 0xC5: '¯', //
  0xC6: '˘', 0xC7: '˙', 0xC8: '¨', 0xCA: '˚', 0xCB: '¸', 0xCD: '˝', 0xCE: '˛', 0xCF: 'ˇ', 0xD0: '—', 0xE1: 'Æ', 0xE3: 'ª', //
  0xE8: 'Ł', 0xE9: 'Ø', 0xEA: 'Œ', 0xEB: 'º', 0xF1: 'æ', 0xF5: 'ı', 0xF8: 'ł', 0xF9: 'ø', 0xFA: 'œ', 0xFB: 'ß',
};

/// Adobe glyph names of the Latin sets (/Differences arrays) → text; "uniXXXX" / "uXXXX" forms are computed.
final _glyphNames = () {
  final m = <String, String>{};
  void run(int from, String names) {
    for (final (i, n) in names.split(' ').indexed) {
      if (n != '-') m[n] = String.fromCharCode(from + i);
    }
  }

  run(0x20, 'space exclam quotedbl numbersign dollar percent ampersand quotesingle parenleft parenright asterisk plus comma hyphen period slash zero one two three four five six seven eight nine colon semicolon less equal greater question at');
  run(0x5B, 'bracketleft backslash bracketright asciicircum underscore grave');
  run(0x7B, 'braceleft bar braceright asciitilde');
  run(
    0xA0,
    'nbspace exclamdown cent sterling currency yen brokenbar section dieresis copyright ordfeminine guillemotleft logicalnot sfthyphen registered macron degree plusminus twosuperior threesuperior acute mu '
    'paragraph periodcentered cedilla onesuperior ordmasculine guillemotright onequarter onehalf threequarters questiondown Agrave Aacute Acircumflex Atilde Adieresis Aring AE Ccedilla Egrave Eacute '
    'Ecircumflex Edieresis Igrave Iacute Icircumflex Idieresis Eth Ntilde Ograve Oacute Ocircumflex Otilde Odieresis multiply Oslash Ugrave Uacute Ucircumflex Udieresis Yacute Thorn germandbls agrave aacute '
    'acircumflex atilde adieresis aring ae ccedilla egrave eacute ecircumflex edieresis igrave iacute icircumflex idieresis eth ntilde ograve oacute ocircumflex otilde odieresis divide oslash ugrave uacute '
    'ucircumflex udieresis yacute thorn ydieresis',
  );
  for (var c = 0x41; c <= 0x5A; c++) {
    m[String.fromCharCode(c)] = String.fromCharCode(c);
    m[String.fromCharCode(c + 32)] = String.fromCharCode(c + 32);
  }
  m.addAll(const {
    'Euro': '€', 'quotesinglbase': '‚', 'florin': 'ƒ', 'quotedblbase': '„', 'ellipsis': '…', 'dagger': '†', 'daggerdbl': '‡', 'circumflex': 'ˆ', //
    'perthousand': '‰', 'Scaron': 'Š', 'guilsinglleft': '‹', 'OE': 'Œ', 'Zcaron': 'Ž', 'quoteleft': '‘', 'quoteright': '’', 'quotedblleft': '“', //
    'quotedblright': '”', 'bullet': '•', 'endash': '–', 'emdash': '—', 'tilde': '˜', 'trademark': '™', 'scaron': 'š', 'guilsinglright': '›', //
    'oe': 'œ', 'zcaron': 'ž', 'Ydieresis': 'Ÿ', 'ff': 'ﬀ', 'fi': 'ﬁ', 'fl': 'ﬂ', 'ffi': 'ﬃ', 'ffl': 'ﬄ', 'fraction': '⁄', 'dotlessi': 'ı', //
    'Lslash': 'Ł', 'lslash': 'ł', 'minus': '−', 'nonbreakingspace': ' ', 'caron': 'ˇ', 'breve': '˘', 'dotaccent': '˙', 'ring': '˚', //
    'ogonek': '˛', 'hungarumlaut': '˝',
  });
  return m;
}();

String? _glyphUnicode(String name) {
  final known = _glyphNames[name];
  if (known != null) return known;
  final m = RegExp(r'^(?:uni([0-9A-F]{4})|u([0-9A-F]{4,6}))$').firstMatch(name);
  final v = m == null ? null : int.tryParse(m[1] ?? m[2]!, radix: 16);
  return v == null ? null : String.fromCharCode(v);
}

dp.PdfDocument? _metricsDoc;
final _standardFonts = <String, dp.PdfFont?>{};
final _winAnsiCodes = {for (final e in _winAnsi.entries) e.value: e.key};

/// Advance widths (thousandths) of a standard-14 text face that carries no /Widths, by character.
double Function(String? ch)? _standard14(String name) {
  if (name.startsWith('Courier')) return (_) => 600;
  final f = _standardFonts.putIfAbsent(name, () {
    final d = _metricsDoc ??= dp.PdfDocument();
    return switch (name) {
      'Helvetica' => dp.PdfFont.helvetica(d),
      'Helvetica-Bold' => dp.PdfFont.helveticaBold(d),
      'Helvetica-Oblique' => dp.PdfFont.helveticaOblique(d),
      'Helvetica-BoldOblique' => dp.PdfFont.helveticaBoldOblique(d),
      'Times-Roman' => dp.PdfFont.times(d),
      'Times-Bold' => dp.PdfFont.timesBold(d),
      'Times-Italic' => dp.PdfFont.timesItalic(d),
      'Times-BoldItalic' => dp.PdfFont.timesBoldItalic(d),
      _ => null,
    };
  });
  if (f == null) return null;
  return (ch) {
    final code = ch == null ? null : _winAnsiCodes[ch];
    if (code == null) return 0;
    try {
      return f.glyphMetrics(code).advanceWidth * 1000;
    } catch (e) {
      return 0;
    }
  };
}

// ───────────────────────────────────────────── the page's content ─────────────────────────────────────────────

/// One element of a text-showing operator: a string (its [codes]; [first] = index of its first code among the
/// operator's codes) or a TJ adjustment, with the bytes [s, e) it was read from.
class _Item {
  _Item(this.value, this.s, this.e);
  final Object? value;
  final int s, e;
  var first = 0;
  List<int> codes = const [];
}

class _GS {
  List<double> ctm = const [1, 0, 0, 1, 0, 0];
  _Font? font;
  var fontName = '';
  double size = 0, tc = 0, tw = 0, th = 1, tl = 0, rise = 0;
  var tr = 0;
  _GS copy() =>
      _GS()
        ..ctm = ctm
        ..font = font
        ..fontName = fontName
        ..size = size
        ..tc = tc
        ..tw = tw
        ..th = th
        ..tl = tl
        ..rise = rise
        ..tr = tr;
}

List<double> _mul(List<double> a, List<double> b) => [
  a[0] * b[0] + a[1] * b[2],
  a[0] * b[1] + a[1] * b[3],
  a[2] * b[0] + a[3] * b[2],
  a[2] * b[1] + a[3] * b[3],
  a[4] * b[0] + a[5] * b[2] + b[4],
  a[4] * b[1] + a[5] * b[3] + b[5],
];

/// A text-showing operator (Tj, TJ, ', ") with the state it runs in.
class _Op {
  _Op(this.operator, this.stream, this.start, this.end, this.items, _GS g, this.m, this.originKnown, this.prev, this.patchable, this.quote, this.tm, this.tlm)
    : ctm = g.ctm,
      font = g.font,
      fontName = g.fontName,
      size = g.size,
      tc = g.tc,
      tw = g.tw,
      th = g.th,
      rise = g.rise,
      tr = g.tr;
  final String operator;

  /// The text matrix and text line matrix the glyphs start from (after the line move of ' and "), and the CTM.
  final List<double> tm, tlm, ctm;
  final int stream, start, end; // operands and operator: bytes [start, end) of the page's stream #[stream]
  final List<_Item> items;
  final _Font? font;
  final String fontName;
  final double size, tc, tw, th, rise;
  final int tr; // text rendering mode (4–7 add the glyphs to the clip)
  final List<double> m; // text matrix × CTM where the operator starts
  final bool originKnown;

  /// The operator before this one when this one starts where that one left the pen (nothing positions it).
  final _Op? prev;

  /// Operands and operator lie in one stream (they could be cut across the streams of a /Contents array).
  final bool patchable;

  /// For ": the bytes of its word- and letter-spacing operands.
  final (List<int>, List<int>)? quote;

  double get x => m[4];
  double get y => m[5];
  double get scale => math.sqrt(m[0] * m[0] + m[1] * m[1]);
  late final List<int> codes = [for (final i in items) ...i.codes];
  late final String text = font == null ? '' : codes.map((c) => font!.text(c) ?? '�').join();

  /// Pen advance of [code], thousandths of the font size (width + letter spacing + word spacing for a space).
  double adv(int code) => font!.width(code) + (tc + (code == 32 && !font!.twoByte ? tw : 0)) * 1000 / size;
}

/// Bytes [start, end) of stream #[stream] of a page replaced by [bytes].
class _Patch {
  _Patch(_Op op, this.bytes) : stream = op.stream, start = op.start, end = op.end;
  _Patch.at(this.stream, this.start, this.end, this.bytes);
  final int stream, start, end;
  final List<int> bytes;
}

/// An XObject drawn by Do, or an inline image (BI … EI): where, and the CTM it is drawn with.
class _Draw {
  _Draw(this.stream, this.start, this.end, this.ctm, {required this.image, required this.patchable});
  final int stream, start, end;
  final List<double> ctm;
  final bool image, patchable;
}

bool _isSpace(String? s) => s == ' ' || s == ' ';

/// How PDFium's text extraction may spell what one code draws (compatibility forms it expands).
const _expanded = {
  'ﬀ': 'ff',
  'ﬁ': 'fi',
  'ﬂ': 'fl',
  'ﬃ': 'ffi',
  'ﬄ': 'ffl',
  'ﬅ': 'ft',
  'ﬆ': 'st',
  '…': '...',
  '™': 'TM',
  '²': '2',
  '³': '3',
  '¹': '1',
  'ª': 'a',
  'º': 'o',
  '­': '-',
};

class _Page {
  _Page(this.doc, this.index) {
    final pg = doc.page(index);
    dict = pg.dict;
    objNum = pg.num;
    resources = pg.resources;
    final fr = doc.resolve(pg.resources['Font']);
    _fontRes = fr is Map<String, Object?> ? fr : const {};
    final xr = doc.resolve(pg.resources['XObject']);
    _xobjRes = xr is Map<String, Object?> ? xr : const {};
    final c = dict['Contents'], rc = doc.resolve(c);
    if (rc is PdfStream && c is PdfRef) {
      refs = [c];
    } else if (rc is List) {
      refs = [for (final x in rc) x is PdfRef ? x : throw const ExactUnsupported('page content')];
    } else {
      throw const ExactUnsupported('page without content');
    }
    for (final r in refs) {
      final s = doc.get(r.num);
      if (s is! PdfStream) throw const ExactUnsupported('page content');
      streams.add(doc.decode(s));
    }
    _scan();
  }

  final _Doc doc;
  final int index;
  late final Map<String, Object?> dict;
  late final int objNum;
  late final List<PdfRef> refs;
  late final Map<String, Object?> resources;
  late final Map<String, Object?> _fontRes, _xobjRes;
  final streams = <Uint8List>[];
  final dirty = <int>{};
  final ops = <_Op>[];

  /// Round 24 (splice): the XObjects / inline images the content draws, and how it nests q / Q — [underflow]: a Q
  /// without its q somewhere (readers ignore it; a wrapping q would not), [endDepth]: q left open at the end,
  /// [endInText]: the content ends inside BT … ET.
  final draws = <_Draw>[];
  var underflow = false, endInText = false;
  var endDepth = 0;
  final _fontByName = <String, _Font>{};

  void _scan() {
    ops.clear();
    draws.clear();
    underflow = endInText = false;
    var inText = false;
    var g = _GS();
    final stack = <_GS>[];
    var tm = const <double>[1, 0, 0, 1, 0, 0], tlm = tm;
    var penKnown = true;
    _Op? last; // the operator the pen continues from (null after anything that positions text)
    final args = <(Object?, int, int, int)>[]; // operand, stream, start, end

    double n(int fromEnd) {
      final i = args.length - 1 - fromEnd;
      final v = i < 0 ? null : args[i].$1;
      return v is num ? v.toDouble() : 0;
    }

    void newLine(double tx, double ty) {
      tlm = _mul([1, 0, 0, 1, tx, ty], tlm);
      tm = tlm;
      penKnown = true;
      last = null;
    }

    for (final (si, bytes) in streams.indexed) {
      final lx = _Lex(bytes);
      while (true) {
        lx.skip();
        if (lx.eof) break;
        final start = lx.p;
        if (bytes[start] == 0x5B) {
          lx.p++;
          final items = <_Item>[];
          while (true) {
            lx.skip();
            if (lx.eof) break;
            if (bytes[lx.p] == 0x5D) {
              lx.p++;
              break;
            }
            final s = lx.p;
            items.add(_Item(lx.read(refs: false), s, lx.p));
          }
          args.add((items, si, start, lx.p));
          continue;
        }
        final tok = lx.read(refs: false);
        if (tok is! _Kw) {
          args.add((tok, si, start, lx.p));
          continue;
        }

        void show(String operator, int operands) {
          if (args.length < operands) return;
          final a = args.sublist(args.length - operands);
          final v = a.last.$1;
          final items = v is List<_Item> ? v : [_Item(v, a.last.$3, a.last.$4)];
          final f = g.font;
          var k = 0;
          for (final it in items) {
            final s = it.value;
            if (s is PdfStr && f != null) {
              it
                ..first = k
                ..codes = f.codes(s.bytes);
              k += it.codes.length;
            }
          }
          final op = _Op(
            operator,
            si,
            a.first.$3,
            lx.p,
            items,
            g,
            _mul(tm, g.ctm),
            penKnown,
            last,
            a.every((x) => x.$2 == si),
            operands == 3 ? (bytes.sublist(a[0].$3, a[0].$4), bytes.sublist(a[1].$3, a[1].$4)) : null,
            tm,
            tlm,
          );
          ops.add(op);
          if (f == null || f.unusable != null || g.size == 0) {
            penKnown = false;
          } else {
            var tx = 0.0;
            for (final it in items) {
              final s = it.value;
              if (s is num) tx -= s / 1000 * g.size * g.th;
              for (final c in it.codes) {
                f.used.add(c);
                tx += (f.width(c) / 1000 * g.size + g.tc + (c == 32 && !f.twoByte ? g.tw : 0)) * g.th;
              }
            }
            if (!f.widthsKnown) penKnown = false;
            tm = _mul([1, 0, 0, 1, tx, 0], tm);
          }
          last = op;
        }

        switch (tok.s) {
          case 'q':
            stack.add(g.copy());
          case 'Q':
            if (stack.isNotEmpty) {
              g = stack.removeLast();
            } else {
              underflow = true;
            }
          case 'cm':
            g.ctm = _mul([n(5), n(4), n(3), n(2), n(1), n(0)], g.ctm);
          case 'ET':
            inText = false;
          case 'BT':
            inText = true;
            tm = tlm = const [1, 0, 0, 1, 0, 0];
            penKnown = true;
            last = null;
          case 'Tf':
            final name = args.length >= 2 ? args[args.length - 2].$1 : null;
            g.fontName = name is PdfName ? name.v : '';
            g.size = n(0);
            g.font = _fontByName[g.fontName] ??= doc.font(_fontRes[g.fontName]);
          case 'Tc':
            g.tc = n(0);
          case 'Tw':
            g.tw = n(0);
          case 'Tz':
            g.th = n(0) / 100;
          case 'TL':
            g.tl = n(0);
          case 'Ts':
            g.rise = n(0);
          case 'Tr':
            g.tr = n(0).toInt();
          case 'Do':
            final a = args.isEmpty ? null : args.last;
            if (a != null && a.$1 is PdfName) {
              final x = doc.resolve(_xobjRes[(a.$1 as PdfName).v]);
              final image = x is PdfStream && doc.resolve(x.dict['Subtype']) == const PdfName('Image');
              draws.add(_Draw(si, a.$3, lx.p, g.ctm, image: image, patchable: a.$2 == si));
            }
          case 'Td':
            newLine(n(1), n(0));
          case 'TD':
            g.tl = -n(0);
            newLine(n(1), n(0));
          case 'Tm':
            tm = tlm = [n(5), n(4), n(3), n(2), n(1), n(0)];
            penKnown = true;
            last = null;
          case 'T*':
            newLine(0, -g.tl);
          case 'Tj':
            show('Tj', 1);
          case 'TJ':
            show('TJ', 1);
          case "'":
            newLine(0, -g.tl);
            show("'", 1);
          case '"':
            g.tw = n(2);
            g.tc = n(1);
            newLine(0, -g.tl);
            show('"', 3);
          case 'BI':
            // An inline image: its dictionary up to ID, then binary data up to a free-standing EI.
            while (!lx.eof) {
              lx.skip();
              if (lx.eof) break;
              final t = lx.read(refs: false);
              if (t is _Kw && t.s == 'ID') break;
            }
            var q = lx.p + 1;
            while (q + 1 < bytes.length && !(bytes[q] == 0x45 && bytes[q + 1] == 0x49 && _ws(bytes[q - 1]) && (q + 2 >= bytes.length || _ws(bytes[q + 2])))) {
              q++;
            }
            lx.p = math.min(bytes.length, q + 2);
            draws.add(_Draw(si, start, lx.p, g.ctm, image: true, patchable: true));
        }
        args.clear();
      }
    }
    endDepth = stack.length;
    endInText = inText;
  }

  /// For each character of [text] (PDFium's reading of what [op] draws), the index of the code that draws it; -1 for a
  /// space PDFium made up from a gap. Null when the text is not what the codes spell.
  static List<int>? _alignText(_Op op, String text) {
    final f = op.font;
    if (f == null || f.unusable != null) return null;
    final codes = op.codes;
    final out = List<int>.filled(text.length, -1);
    var ci = 0, ti = 0;
    outer:
    while (ti < text.length) {
      final space = text.codeUnitAt(ti) <= 32 || text.codeUnitAt(ti) == 0xA0;
      if (ci < codes.length) {
        final s = f.text(codes[ci]);
        if (s != null && s.isNotEmpty) {
          for (final v in [s, ?_expanded[s]]) {
            if (text.startsWith(v, ti)) {
              out.fillRange(ti, ti + v.length, ci);
              ti += v.length;
              ci++;
              continue outer;
            }
          }
          if (_isSpace(s) && space) {
            out[ti++] = ci++;
            continue;
          }
        }
      }
      if (space) {
        ti++; // made up by the reader
      } else if (ci < codes.length && _isSpace(f.text(codes[ci]))) {
        ci++; // a space the reader dropped
      } else {
        return null;
      }
    }
    for (; ci < codes.length; ci++) {
      if (!_isSpace(f.text(codes[ci]))) return null;
    }
    return out;
  }

  _Op _find(ExactObject o, Set<_Op> taken) {
    bool near(_Op op, double x, double y) => (x - o.x).abs() < .5 && (y - o.y).abs() < .5;
    bool spells(_Op op) => !taken.contains(op) && op.patchable && _alignText(op, o.text) != null;
    var cands = [
      for (final op in ops)
        if (op.originKnown && (near(op, op.x, op.y) || near(op, op.x + op.rise * op.m[2], op.y + op.rise * op.m[3])) && spells(op)) op,
    ];
    if (cands.isEmpty) {
      cands = [
        for (final op in ops)
          if (!op.originKnown && spells(op)) op,
      ];
      if (cands.length > 1) throw const ExactUnsupported('the same words several times, at places this engine cannot tell apart');
    }
    if (cands.isEmpty) throw const ExactUnsupported('text not found in the page content (inside a form, or in a font this engine cannot read)');
    taken.add(cands.first);
    return cands.first;
  }

  /// Writes [e] into the page's streams; throws [ExactUnsupported] before changing anything.
  ExactOutcome apply(ExactEdit e) {
    if (e.move != null && e.objects.isNotEmpty && e.oldText == e.newText) return _move(e, e.move!);
    if (e.objects.isEmpty || e.oldText == e.newText) throw const ExactUnsupported('nothing to change');
    if (_rtl.hasMatch(e.oldText) || _rtl.hasMatch(e.newText)) throw const ExactUnsupported('right-to-left text');
    if (e.twins.isNotEmpty && e.objects.length != 1) throw const ExactUnsupported('a line of several objects drawn twice');
    final taken = <_Op>{};
    final patches = <_Patch>[];
    final outcome = _change([for (final o in e.objects) _find(o, taken)], e.objects, e, patches);
    for (final t in e.twins) {
      _change([_find(t, taken)], [t], e, patches);
    }
    _patch(patches);
    _scan();
    return outcome;
  }

  /// Round 24: the operators of [e]'s line (and its twins) drawn [d] (page space) away, glyph bytes untouched.
  ExactOutcome _move(ExactEdit e, (double, double) d) {
    final taken = <_Op>{};
    final line = [for (final o in [...e.objects, ...e.twins]) _find(o, taken)];
    _patch([for (final op in line) _Patch(op, latin1.encode(_movedOp(op, d)))]);
    _scan();
    return const ExactOutcome(ExactMode.moved);
  }

  /// [op] drawn [d] (page space) away: its text matrix shifted for its glyphs only, then the text line matrix — which
  /// Td / T* / ' / " after it are relative to — and, when the next operator continues from its pen, the pen set back
  /// to where the original left them.
  String _movedOp(_Op op, (double, double) d) {
    if (op.tr >= 4) throw const ExactUnsupported('text that clips');
    if (!op.originKnown) throw const ExactUnsupported('text position unknown');
    final f = op.font;
    if (f == null || f.unusable != null || !f.widthsKnown || op.size == 0 || op.th == 0) throw const ExactUnsupported('font without widths');
    final c = op.ctm, det = c[0] * c[3] - c[1] * c[2];
    if (det.abs() < 1e-12) throw const ExactUnsupported('degenerate matrix');
    // A page-space shift d is d × L⁻¹ in the space the text matrix maps to (L: the CTM's linear part).
    final t = op.tm, l = op.tlm;
    final moved = [t[0], t[1], t[2], t[3], t[4] + (d.$1 * c[3] - d.$2 * c[2]) / det, t[5] + (-d.$1 * c[1] + d.$2 * c[0]) / det];
    String mat(List<double> m) => '${m.map(_fmt).join(' ')} Tm';
    final lead = switch (op.operator) {
      "'" => 'T* ',
      '"' => '${latin1.decode(op.quote!.$1)} Tw ${latin1.decode(op.quote!.$2)} Tc T* ',
      _ => '',
    };
    final shown = lead.isEmpty ? latin1.decode(streams[op.stream].sublist(op.start, op.end)) : '${latin1.decode(streams[op.stream].sublist(op.items.single.s, op.items.single.e))} Tj';
    var restore = mat(l);
    if (ops.any((o) => o.prev == op)) {
      // The pen the original left: its start (s along the line, text space) plus its own advance.
      if ((t[0] - l[0]).abs() > 1e-9 || (t[1] - l[1]).abs() > 1e-9 || (t[2] - l[2]).abs() > 1e-9 || (t[3] - l[3]).abs() > 1e-9) throw const ExactUnsupported('text matrix not on its line');
      final s = l[0].abs() >= l[1].abs() ? (t[4] - l[4]) / l[0] : (t[5] - l[5]) / l[1];
      var tx = 0.0;
      for (final it in op.items) {
        final v = it.value;
        if (v is num) tx -= v / 1000 * op.size * op.th;
        for (final code in it.codes) {
          tx += (f.width(code) / 1000 * op.size + op.tc + (code == 32 && !f.twoByte ? op.tw : 0)) * op.th;
        }
      }
      restore += ' [${_fmt(-(s + tx) * 1000 / (op.size * op.th))}] TJ';
    }
    return '$lead${mat(moved)} $shown $restore';
  }

  /// Writes [patches] into the streams (later bytes first, so earlier offsets stay valid).
  void _patch(List<_Patch> patches) {
    patches.sort((a, b) => a.stream != b.stream ? b.stream - a.stream : b.start - a.start);
    for (final p in patches) {
      final s = streams[p.stream];
      streams[p.stream] = (BytesBuilder(copy: false)
            ..add(Uint8List.sublistView(s, 0, p.start))
            ..add(p.bytes)
            ..add(Uint8List.sublistView(s, p.end)))
          .toBytes();
      dirty.add(p.stream);
    }
  }

  static final _rtl = RegExp('[֐-ࣿיִ-﷿ﹰ-﻿]');

  ExactOutcome _change(List<_Op> line, List<ExactObject> objs, ExactEdit e, List<_Patch> patches) {
    // 1. Which code draws each character of the line as the editor showed it.
    final old = e.oldText;
    final map = List<(int, int)>.filled(old.length, (-1, -1));
    var pos = 0;
    for (final (k, op) in line.indexed) {
      var piece = objs[k].text;
      if (line.length > 1 || !old.startsWith(piece, pos)) piece = piece.trim();
      if (k > 0 && pos < old.length && old.codeUnitAt(pos) == 32 && !old.startsWith(piece, pos)) pos++;
      final al = old.startsWith(piece, pos) ? _alignText(op, piece) : null;
      if (al == null) throw const ExactUnsupported('the line reads differently from its objects');
      for (var i = 0; i < piece.length; i++) {
        if (al[i] >= 0) map[pos + i] = (k, al[i]);
      }
      pos += piece.length;
    }
    if (old.substring(pos).trim().isNotEmpty) throw const ExactUnsupported('the line reads differently from its objects');

    // 2. The change, in whole codes of one object: codes [c0, c1) of object k become [text].
    var a = 0;
    while (a < old.length && a < e.newText.length && old.codeUnitAt(a) == e.newText.codeUnitAt(a)) {
      a++;
    }
    var tail = 0;
    while (tail < old.length - a && tail < e.newText.length - a && old.codeUnitAt(old.length - 1 - tail) == e.newText.codeUnitAt(e.newText.length - 1 - tail)) {
      tail++;
    }
    final b = old.length - tail, typed = e.newText.substring(a, e.newText.length - tail);
    final int k, c0, c1;
    final String text;
    if (a == b) {
      if (a > 0 && map[a - 1].$1 >= 0) {
        final at = map[a - 1];
        if (a < old.length && map[a] == at) {
          // typed inside the characters one code draws (a ligature): that code is re-set whole
          var lo = a, hi = a;
          while (lo > 0 && map[lo - 1] == at) {
            lo--;
          }
          while (hi < old.length && map[hi] == at) {
            hi++;
          }
          (k, c0, c1, text) = (at.$1, at.$2, at.$2 + 1, old.substring(lo, a) + typed + old.substring(a, hi));
        } else {
          (k, c0, c1, text) = (at.$1, at.$2 + 1, at.$2 + 1, typed);
        }
      } else if (a < old.length && map[a].$1 >= 0) {
        (k, c0, c1, text) = (map[a].$1, map[a].$2, map[a].$2, typed);
      } else {
        throw const ExactUnsupported('typed where the PDF draws no character');
      }
    } else {
      for (var i = a; i < b; i++) {
        if (map[i].$1 < 0) throw const ExactUnsupported('the change takes in a space the PDF does not draw');
        if (map[i].$1 != map[a].$1) throw const ExactUnsupported('the change spans several text objects');
      }
      var lo = a, hi = b;
      while (lo > 0 && map[lo - 1] == map[a]) {
        lo--;
      }
      while (hi < old.length && map[hi] == map[b - 1]) {
        hi++;
      }
      (k, c0, c1, text) = (map[a].$1, map[a].$2, map[b - 1].$2 + 1, old.substring(lo, a) + typed + old.substring(b, hi));
    }

    // 3. The new codes, in the object's own font.
    final op = line[k], f = op.font!;
    if (!f.widthsKnown || op.size == 0 || op.th == 0) throw const ExactUnsupported('font without widths');
    final fresh = <int>[];
    for (final r in text.runes) {
      final c = f.encode(r, doc);
      if (c == null) throw ExactUnsupported('the font has no glyph for "${String.fromCharCode(r)}"');
      fresh.add(c);
    }
    final replaced = op.codes.sublist(c0, c1);
    if (fresh.isEmpty && replaced.length == op.codes.length) throw const ExactUnsupported('the whole object emptied');
    final lock = fresh.length == replaced.length && fresh.isNotEmpty && [for (var i = 0; i < fresh.length; i++) (op.adv(fresh[i]) - op.adv(replaced[i])).abs()].every((d) => d <= _lockTolerance);

    // A line drawn one glyph per object (a letter-spaced heading) keeps its tracking BETWEEN the objects: a letter added
    // to one of them would sit closer than the others. The PDFium engine re-sets such a line with its tracking.
    if (!lock && line.length > 2 && line.every((o) => o.codes.where((c) => !_isSpace(o.font!.text(c))).length <= 1)) {
      throw const ExactUnsupported('a line drawn glyph by glyph changes length');
    }

    // 4. The object's elements again: untouched ones byte for byte, the touched strings rebuilt.
    final strings = [for (final it in op.items) if (it.value is PdfStr) it];
    final i0 = op.items.indexOf(strings.lastWhere((it) => it.first <= (c0 == c1 && c0 > 0 ? c0 - 1 : c0), orElse: () => strings.first));
    final i1 = c1 > c0 ? op.items.indexOf(strings.lastWhere((it) => it.first <= c1 - 1)) : i0;
    final cells = <Object>[]; // int: a code; double: a TJ adjustment
    var dropped = 0.0, emitted = false;
    void adjust(double v) {
      if (v == 0) return;
      cells.isNotEmpty && cells.last is double ? cells.last = (cells.last as double) + v : cells.add(v);
    }

    for (final it in op.items.sublist(i0, i1 + 1)) {
      final v = it.value;
      if (v is num) {
        lock ? cells.add(v.toDouble()) : dropped += v;
        continue;
      }
      for (final (j, code) in it.codes.indexed) {
        final gi = it.first + j;
        if (gi == c0 && !lock && !emitted) {
          cells.addAll(fresh);
          emitted = true;
        }
        if (gi >= c0 && gi < c1) {
          if (lock) {
            final d = op.adv(code) - op.adv(fresh[gi - c0]); // the new glyph sits in the middle of the old one's room
            adjust(-d / 2);
            cells.add(fresh[gi - c0]);
            adjust(-d / 2);
          }
          continue;
        }
        cells.add(code);
      }
    }
    if (!lock && !emitted) cells.addAll(fresh);

    // 5. Width change and who moves: a locked edit moves nothing.
    var growth = 0.0;
    final shift = <_Op, double>{}; // TJ adjustment put before an object's first glyph
    if (!lock) {
      final d1000 = fresh.fold(0.0, (s, c) => s + op.adv(c)) - replaced.fold(0.0, (s, c) => s + op.adv(c)) + dropped;
      growth = d1000 / 1000 * op.size * op.th * op.scale;
      final endShift = <_Op, double>{};
      for (final (j, o) in line.indexed) {
        final want = switch (e.align) {
          2 => j <= k ? -growth : 0.0,
          1 => j <= k ? -growth / 2 : growth / 2,
          _ => j <= k ? 0.0 : growth,
        };
        final need = want - (endShift[o.prev] ?? 0); // what the pen it starts from does not already carry
        if (need.abs() > 1e-6) {
          if (o.size == 0 || o.th == 0 || o.scale == 0) throw const ExactUnsupported('degenerate text matrix');
          shift[o] = -need / o.scale * 1000 / (o.size * o.th);
        }
        endShift[o] = want + (j == k ? growth : 0);
      }
    }

    // 6. Bytes.
    for (final o in line) {
      if (o != op && shift[o] == null) continue;
      final el = <String>[if (shift[o] != null) _fmt(shift[o]!)];
      String raw(_Item it) => latin1.decode(streams[o.stream].sublist(it.s, it.e));
      if (o != op) {
        el.addAll(o.items.map(raw));
      } else {
        el.addAll(o.items.take(i0).map(raw));
        final hex = f.twoByte || strings.first.value is PdfStr && (strings.first.value as PdfStr).hex;
        final run = <int>[];
        void flush() {
          if (run.isNotEmpty) el.add(_string(run, f.twoByte, hex));
          run.clear();
        }

        for (final c in cells) {
          if (c is int) {
            run.add(c);
          } else {
            flush();
            el.add(_fmt(c as double));
          }
        }
        flush();
        el.addAll(o.items.skip(i1 + 1).map(raw));
      }
      final single = el.length == 1 && !RegExp(r'^[-+.\d]').hasMatch(el.single);
      final lead = switch (o.operator) {
        "'" => 'T* ',
        '"' => '${latin1.decode(o.quote!.$1)} Tw ${latin1.decode(o.quote!.$2)} Tc T* ',
        _ => '',
      };
      final body = StringBuffer();
      for (final (i, x) in el.indexed) {
        if (i > 0 && RegExp(r'^[-+.\d]').hasMatch(x) && RegExp(r'[\d.]$').hasMatch(el[i - 1])) body.write(' ');
        body.write(x);
      }
      patches.add(_Patch(o, latin1.encode(single ? '$lead$body Tj' : '$lead[$body] TJ')));
    }
    return ExactOutcome(lock ? ExactMode.locked : ExactMode.flowed, growth: growth);
  }

  static String _string(List<int> codes, bool twoByte, bool hex) {
    if (hex) return '<${[for (final c in codes) c.toRadixString(16).padLeft(twoByte ? 4 : 2, '0')].join()}>';
    final sb = StringBuffer('(');
    for (final c in codes) {
      if (c == 0x28 || c == 0x29 || c == 0x5C) {
        sb
          ..write(r'\')
          ..writeCharCode(c);
      } else if (c < 32 || c > 126) {
        sb.write('\\${c.toRadixString(8).padLeft(3, '0')}');
      } else {
        sb.writeCharCode(c);
      }
    }
    return (sb..write(')')).toString();
  }
}

// ───────────────────────────────────────────── the incremental update ─────────────────────────────────────────────

class _Update {
  _Update(this.doc) : _next = math.max((doc.resolve(doc.trailer['Size']) as int?) ?? 0, doc.xref.keys.fold(0, math.max) + 1);
  final _Doc doc;
  int _next;
  final _objects = <int, (int, List<int>)>{}; // number → (generation, body)
  final _scrub = <(int, int)>[];

  bool get isEmpty => _objects.isEmpty;

  /// The changed streams of [p] as new objects and its dictionary pointing at them. The streams they replace are
  /// blanked in the copy when nothing else uses them and the file is not signed, so the old words are not left
  /// readable in the file's earlier revision.
  ///
  /// Round 24 (splice): [suffix] — content drawn after the page's own (the page's content is then wrapped in q … Q by
  /// a stream of its own in front; [suffix] starts with the matching Q); [resources] — the page's new /Resources.
  void page(_Page p, {List<int>? suffix, Map<String, Object?>? resources}) {
    final refs = <Object?>[...p.refs];
    for (final i in p.dirty) {
      final n = stream(p.streams[i]);
      final old = doc.get(p.refs[i].num);
      if (old is PdfStream && !doc.signed && doc.contentUse?[p.refs[i].num] == 1) _scrub.add((old.start, old.end));
      refs[i] = PdfRef(n, 0);
    }
    if (suffix != null) {
      refs
        ..insert(0, PdfRef(stream(latin1.encode('q\n'), compress: false), 0))
        ..add(PdfRef(stream(suffix), 0));
    }
    final e = doc.xref[p.objNum]!;
    _objects[p.objNum] = (e.$1 == 1 ? e.$3 : 0, latin1.encode(_ser({...p.dict, 'Contents': refs.length == 1 ? refs.single : refs, 'Resources': ?resources})));
  }

  /// A new stream object holding [data] (Flate-compressed unless [compress] is false); its number.
  int stream(List<int> data, {bool compress = true}) {
    final d = compress ? zlib.encode(data) : data;
    return put([...latin1.encode('<<${compress ? '/Filter/FlateDecode' : ''}/Length ${d.length}>>\nstream\n'), ...d, ...latin1.encode('\nendstream')]);
  }

  /// A new object with the serialised [body]; its number. [at]: a number [reserve] handed out.
  int put(List<int> body, {int? at}) {
    final n = at ?? _next++;
    _objects[n] = (0, body);
    return n;
  }

  /// A fresh object number, filled later by [put].
  int reserve() => _next++;

  Uint8List build() {
    // The appended part first (its offsets count from the end of the source), then one buffer for the result.
    final src = doc.b;
    final pad = src.isEmpty || (src.last != 10 && src.last != 13) ? 1 : 0, base = src.length + pad;
    final out = BytesBuilder(copy: false);
    final offsets = <int, int>{};
    final nums = _objects.keys.toList()..sort();
    for (final n in nums) {
      offsets[n] = base + out.length;
      out
        ..add(latin1.encode('$n ${_objects[n]!.$1} obj\n'))
        ..add(_objects[n]!.$2)
        ..add(latin1.encode('\nendobj\n'));
    }
    final keep = {
      for (final k in const ['Root', 'Info', 'ID'])
        if (doc.trailer[k] != null) k: doc.trailer[k],
    };
    final xpos = base + out.length;
    if (doc.xrefIsStream) {
      final xnum = _next++;
      offsets[xnum] = xpos;
      final all = [...nums, xnum];
      final data = BytesBuilder();
      for (final n in all) {
        final o = offsets[n]!, g = _objects[n]?.$1 ?? 0;
        data.add([1, o >> 24 & 0xFF, o >> 16 & 0xFF, o >> 8 & 0xFF, o & 0xFF, g >> 8 & 0xFF, g & 0xFF]);
      }
      final d = {
        'Type': const PdfName('XRef'),
        'Size': _next,
        'W': [1, 4, 2],
        'Index': [for (final n in all) ...[n, 1]],
        ...keep,
        'Prev': doc.startXref,
        'Length': data.length,
      };
      out
        ..add(latin1.encode('$xnum 0 obj\n${_ser(d)}\nstream\n'))
        ..add(data.toBytes())
        ..add(latin1.encode('\nendstream\nendobj\n'));
    } else {
      final sb = StringBuffer('xref\n');
      for (final n in nums) {
        sb.write('$n 1\n${offsets[n].toString().padLeft(10, '0')} ${_objects[n]!.$1.toString().padLeft(5, '0')} n \n');
      }
      sb.write('trailer\n${_ser({'Size': _next, ...keep, 'Prev': doc.startXref})}\n');
      out.add(latin1.encode(sb.toString()));
    }
    out.add(latin1.encode('startxref\n$xpos\n%%EOF\n'));
    final tail = out.toBytes();
    final file = Uint8List(base + tail.length)
      ..setRange(0, src.length, src)
      ..setRange(base, base + tail.length, tail);
    if (pad == 1) file[src.length] = 10;
    for (final (s, e) in _scrub) {
      file.fillRange(s, e, 0x20);
    }
    return file;
  }
}
