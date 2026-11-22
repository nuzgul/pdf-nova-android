// Round 24 — splice save: every edit that is not a plain retype, without regenerating the page.
//
// Until round 24 a move, a deletion, a style change, a letter the line's font lacks, Fit / Wrap, new text / pictures /
// shapes / white-out and edits of scanned lines made PDFium write the WHOLE page's content stream again
// (FPDFPage_GenerateContent), which dropped TJ kerning, Tc / Tw, clips and CMYK colours of every other line of that
// page (docs/round24: 3,809 pixels changed outside the edit on the designed invoice at 144 dpi).
//
// Now the PDFium engine runs in "splice mode" (PdfiumEditor.spliceMode): on each page it changes, it records the
// original objects the edits removed or changed ([SpliceObject]) and keeps on the page ONLY what the edits made or
// changed before it generates the content. That page — the overlay — then holds exactly the new drawing. [exactSplice]
// writes the result into the original file as an incremental update:
//  1. the operators of the removed / changed objects are taken out of the page's own content stream — a text-showing
//     operator becomes the pen advance it had (so the rest of its text object stays where it was), an image's Do or
//     inline image becomes nothing; every other byte of the stream stays as it is;
//  2. the overlay's content is appended after the page's own, which is wrapped in q … Q so it starts from the page's
//     initial graphics state (as PDFium drew it on the overlay page alone);
//  3. the resources the overlay uses are the page's own where they are the same objects (a moved line keeps its font
//     resource), else copied in under fresh names.
// The caller checks the result through PDFium (edit_items.dart) and falls back to the old regenerating save when a
// page cannot be spliced or does not read back as expected.
part of 'exact_text_edit.dart';

/// What kind of page object the PDFium pass took out or changed.
enum SpliceKind { text, image, form, path, shading, other }

/// An object's signature in the check of a spliced page: its kind, and its text without white space.
String spliceSignature(SpliceKind kind, String text) => kind == SpliceKind.text ? 't:${text.replaceAll(_anySpace, '')}' : kind.name;

final _anySpace = RegExp(r'\s');

/// One original page object the PDFium pass removed or changed: [matrix] (a b c d e f, FPDFPageObj_GetMatrix) and,
/// for text, PDFium's reading of it — enough to find its operator in the content stream. [sig]: its signature in the
/// check of the result (kind and text without white space).
class SpliceObject {
  const SpliceObject(this.kind, this.matrix, {this.text = '', this.sig = ''});
  final SpliceKind kind;
  final List<double> matrix;
  final String text;
  final String sig;
  @override
  String toString() => '${kind.name}${text.isEmpty ? '' : ' "$text"'} @${matrix.map((v) => v.toStringAsFixed(2)).join(',')}';
}

/// A page the PDFium pass wrote in splice mode: the original objects to take out, and whether the overlay page holds
/// anything to append.
class SplicePage {
  const SplicePage(this.page, this.remove, {required this.overlay});
  final int page;
  final List<SpliceObject> remove;
  final bool overlay;
}

/// [pdf]: the spliced file, null when a page could not be spliced ([declined] says why, by page).
class SpliceResult {
  const SpliceResult(this.pdf, this.declined);
  final Uint8List? pdf;
  final Map<int, String> declined;
  bool get ok => pdf != null && declined.isEmpty;
}

/// Writes the [pages] of [overlay] (the PDFium pass's output in splice mode) into [base] (the file it worked on).
/// Never throws.
SpliceResult exactSplice(Uint8List base, Uint8List overlay, List<SplicePage> pages) {
  Map<int, String> all(String why) => {for (final p in pages) p.page: why};
  if (base.length > exactEditMaxBytes) return SpliceResult(null, all('file too large'));
  final _Doc doc, ov;
  try {
    doc = _Doc(base);
    ov = _Doc(overlay);
  } on ExactUnsupported catch (e) {
    return SpliceResult(null, all(e.reason));
  } catch (e) {
    return SpliceResult(null, all('unreadable structure'));
  }
  if (doc.pageCount != ov.pageCount) return SpliceResult(null, all('page count differs'));
  final update = _Update(doc);
  final copier = _Copier(ov, update);
  final declined = <int, String>{};
  for (final sp in pages) {
    try {
      _splicePage(_Page(doc, sp.page), sp, ov, update, copier);
    } on ExactUnsupported catch (e) {
      declined[sp.page] = e.reason;
    } catch (e) {
      declined[sp.page] = 'unexpected content';
    }
  }
  if (declined.isNotEmpty || update.isEmpty) return SpliceResult(null, declined);
  return SpliceResult(update.build(), declined);
}

void _splicePage(_Page pt, SplicePage sp, _Doc ov, _Update update, _Copier copier) {
  if (pt.underflow) throw const ExactUnsupported('the page restores more graphics states than it saves');
  if (pt.endInText) throw const ExactUnsupported('the page content ends inside a text object');
  final patches = <_Patch>[];
  final takenOps = <_Op>{};
  final takenDraws = <_Draw>{};
  for (final o in sp.remove) {
    switch (o.kind) {
      case SpliceKind.text:
        final op = pt._findRemoved(o, takenOps);
        patches.add(_Patch(op, latin1.encode(pt._removal(op))));
      case SpliceKind.image:
        final d = pt._findImage(o, takenDraws);
        patches.add(_Patch.at(d.stream, d.start, d.end, const [0x20]));
      default:
        throw ExactUnsupported('a changed ${o.kind.name} object');
    }
  }
  pt._patch(patches);
  List<int>? suffix;
  Map<String, Object?>? resources;
  if (sp.overlay) {
    final op = ov.page(sp.page);
    final g = _Graft(pt, ov, op.resources, copier)..run(_contentOf(ov, op.dict));
    suffix = [...latin1.encode('\n${'Q\n' * (pt.endDepth + 1)}'), ...g.content, 10];
    resources = g.resources;
  }
  update.page(pt, suffix: suffix, resources: resources);
}

/// The decoded content of the page [dict] of [d], its streams joined.
Uint8List _contentOf(_Doc d, Map<String, Object?> dict) {
  final c = d.resolve(dict['Contents']);
  final out = BytesBuilder(copy: false);
  for (final r in c is List ? c : [dict['Contents']]) {
    final s = d.resolve(r);
    if (s is! PdfStream) continue;
    out
      ..add(d.decode(s))
      ..addByte(10);
  }
  return out.toBytes();
}

extension on _Page {
  /// The operator of the removed text object [o]: the one starting at its origin (its spelling decides between
  /// several there), else the only one on the page that spells it.
  _Op _findRemoved(SpliceObject o, Set<_Op> taken) {
    final x = o.matrix[4], y = o.matrix[5];
    bool near(double ax, double ay) => (ax - x).abs() < .5 && (ay - y).abs() < .5;
    final at = [
      for (final op in ops)
        if (!taken.contains(op) && op.patchable && op.originKnown && (near(op.x, op.y) || near(op.x + op.rise * op.m[2], op.y + op.rise * op.m[3]))) op,
    ];
    List<_Op> spelled(Iterable<_Op> c) => [for (final op in c) if (_Page._alignText(op, o.text) != null) op];
    var pick = at.length == 1 ? at : spelled(at);
    if (pick.isEmpty) {
      final s = spelled(ops.where((op) => !taken.contains(op) && op.patchable));
      if (s.length == 1) pick = s;
    }
    if (pick.isEmpty) throw const ExactUnsupported('a changed text object was not found in the page content');
    taken.add(pick.first);
    return pick.first;
  }

  /// What [op] becomes when its text goes: nothing — or, when the next operator continues from its pen, the pen
  /// advance it made as a TJ adjustment; ' and " keep their line move (and " its spacing).
  String _removal(_Op op) {
    if (op.tr >= 4) throw const ExactUnsupported('text that clips');
    final lead = switch (op.operator) {
      "'" => 'T* ',
      '"' => '${latin1.decode(op.quote!.$1)} Tw ${latin1.decode(op.quote!.$2)} Tc T* ',
      _ => '',
    };
    if (!ops.any((o) => o.prev == op)) return lead.isEmpty ? ' ' : lead;
    final f = op.font;
    if (f == null || f.unusable != null || !f.widthsKnown || op.size == 0 || op.th == 0) throw const ExactUnsupported('font without widths');
    var tx = 0.0;
    for (final it in op.items) {
      final v = it.value;
      if (v is num) tx -= v / 1000 * op.size * op.th;
      for (final c in it.codes) {
        tx += (f.width(c) / 1000 * op.size + op.tc + (c == 32 && !f.twoByte ? op.tw : 0)) * op.th;
      }
    }
    return '$lead[${_fmt(-tx * 1000 / (op.size * op.th))}] TJ';
  }

  /// The Do / inline image that draws the removed image [o] (its CTM is the image's matrix).
  _Draw _findImage(SpliceObject o, Set<_Draw> taken) {
    final m = o.matrix;
    final tol = .01 + 1e-4 * m.fold(0.0, (s, v) => s + v.abs());
    for (final d in draws) {
      if (taken.contains(d) || !d.image || !d.patchable) continue;
      var ok = true;
      for (var i = 0; i < 6 && ok; i++) {
        ok = (d.ctm[i] - m[i]).abs() <= tol;
      }
      if (ok) {
        taken.add(d);
        return d;
      }
    }
    throw const ExactUnsupported('a changed image was not found in the page content');
  }
}

/// The overlay page's content moved onto the original page: resource names the content uses are mapped to the page's
/// own resources when they are the same objects, else to copies under fresh names ([resources] is then the page's new
/// /Resources; null when nothing was added).
class _Graft {
  _Graft(this.page, this.ov, this.ovRes, this.copier);
  final _Page page;
  final _Doc ov;
  final Map<String, Object?> ovRes;
  final _Copier copier;
  late Uint8List content;
  Map<String, Object?>? resources;
  final _added = <String, Map<String, Object?>>{};
  final _names = <(String, String), String>{};
  final _memo = <(int, int), bool>{};

  static const _device = {'DeviceGray', 'DeviceRGB', 'DeviceCMYK', 'Pattern', 'G', 'RGB', 'CMYK'};
  static const _encoding = {'Length', 'Filter', 'DecodeParms', 'DL'};

  void run(Uint8List src) {
    final lx = _Lex(src);
    final args = <(Object?, int, int)>[];
    final cuts = <(int, int, String)>[];
    void use(int i, String cat) {
      if (i < 0 || i >= args.length) return;
      final (v, s, e) = args[i];
      if (v is! PdfName) return;
      if (cat == 'ColorSpace' && _device.contains(v.v)) return;
      final to = _target(cat, v.v);
      if (to != v.v) cuts.add((s, e, _ser(PdfName(to))));
    }

    while (true) {
      lx.skip();
      if (lx.eof) break;
      final s = lx.p;
      final t = lx.read(refs: false);
      if (t is! _Kw) {
        args.add((t, s, lx.p));
        continue;
      }
      switch (t.s) {
        case 'Tf':
          use(args.length - 2, 'Font');
        case 'Do':
          use(args.length - 1, 'XObject');
        case 'gs':
          use(args.length - 1, 'ExtGState');
        case 'cs' || 'CS':
          use(args.length - 1, 'ColorSpace');
        case 'scn' || 'SCN':
          use(args.length - 1, 'Pattern');
        case 'sh':
          use(args.length - 1, 'Shading');
        case 'BDC' || 'DP':
          use(args.length - 1, 'Properties');
        case 'BI':
          throw const ExactUnsupported('an inline image in the new content');
      }
      args.clear();
    }
    cuts.sort((a, b) => b.$1 - a.$1);
    var out = src;
    for (final (s, e, name) in cuts) {
      out = (BytesBuilder(copy: false)
            ..add(Uint8List.sublistView(out, 0, s))
            ..add(latin1.encode(name))
            ..add(Uint8List.sublistView(out, e)))
          .toBytes();
    }
    content = out;
    if (_added.isNotEmpty) {
      resources = {...page.resources};
      for (final MapEntry(key: cat, value: add) in _added.entries) {
        final had = page.doc.resolve(page.resources[cat]);
        resources![cat] = {if (had is Map<String, Object?>) ...had, ...add};
      }
    }
  }

  /// The name the original page knows the overlay's resource [cat] / [name] by.
  String _target(String cat, String name) => _names[(cat, name)] ??= () {
    final cats = ov.resolve(ovRes[cat]);
    final entry = cats is Map<String, Object?> ? cats[name] : null;
    if (entry == null) throw ExactUnsupported('the new content uses a missing $cat');
    final own = page.doc.resolve(page.resources[cat]);
    final mine = own is Map<String, Object?> ? own : const <String, Object?>{};
    if (mine.containsKey(name) && _same(mine[name], page.doc, entry, ov, 0)) return name;
    for (final MapEntry(:key, :value) in mine.entries) {
      if (_same(value, page.doc, entry, ov, 0)) return key;
    }
    final add = _added[cat] ??= {};
    var k = 1;
    String fresh() => 'NV${cat.substring(0, 1)}$k';
    while (mine.containsKey(fresh()) || add.containsKey(fresh())) {
      k++;
    }
    add[fresh()] = copier.copy(entry);
    return fresh();
  }();

  /// Whether [a] of [da] and [b] of [db] are the same object (references followed; streams by their bytes).
  bool _same(Object? a, _Doc da, Object? b, _Doc db, int depth) {
    if (depth > 48) return false;
    if (a is PdfRef && b is PdfRef) {
      final k = (a.num, b.num);
      final known = _memo[k];
      if (known != null) return known;
      _memo[k] = true; // a cycle compares equal while it is being compared
      return _memo[k] = _same(da.get(a.num), da, db.get(b.num), db, depth + 1);
    }
    if (a is PdfRef) return _same(da.resolve(a), da, b, db, depth + 1);
    if (b is PdfRef) return _same(a, da, db.resolve(b), db, depth + 1);
    switch ((a, b)) {
      case (final num x, final num y):
        return x == y;
      case (final PdfName x, final PdfName y):
        return x == y;
      case (final PdfStr x, final PdfStr y):
        return _bytesEqual(x.bytes, y.bytes);
      case (final List<Object?> x, final List<Object?> y):
        if (x.length != y.length) return false;
        for (var i = 0; i < x.length; i++) {
          if (!_same(x[i], da, y[i], db, depth + 1)) return false;
        }
        return true;
      case (final Map<String, Object?> x, final Map<String, Object?> y):
        return _sameDict(x, da, y, db, depth, const {});
      case (final PdfStream x, final PdfStream y):
        // The same data, however it is encoded (PDFium compresses a stream the source left uncompressed).
        if (!_sameDict(x.dict, da, y.dict, db, depth, _encoding)) return false;
        final coded = _same(x.dict['Filter'], da, y.dict['Filter'], db, depth + 1) && _same(x.dict['DecodeParms'], da, y.dict['DecodeParms'], db, depth + 1);
        if (coded && _bytesEqual(Uint8List.sublistView(da.b, x.start, x.end), Uint8List.sublistView(db.b, y.start, y.end))) return true;
        try {
          return _bytesEqual(da.decode(x), db.decode(y));
        } catch (e) {
          return false; // a filter this engine does not decode: only identical bytes count
        }
      default:
        return a == b;
    }
  }

  bool _sameDict(Map<String, Object?> x, _Doc da, Map<String, Object?> y, _Doc db, int depth, Set<String> skip) {
    final kx = x.keys.where((k) => !skip.contains(k)).toSet(), ky = y.keys.where((k) => !skip.contains(k)).toSet();
    if (kx.length != ky.length || !kx.containsAll(ky)) return false;
    for (final k in kx) {
      if (!_same(x[k], da, y[k], db, depth + 1)) return false;
    }
    return true;
  }
}

bool _bytesEqual(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Copies objects of [src] into [u] under new numbers (each object once; streams keep their encoded bytes).
class _Copier {
  _Copier(this.src, this.u);
  final _Doc src;
  final _Update u;
  final _map = <int, int>{};

  Object? copy(Object? o, [int depth = 0]) {
    if (depth > 64) throw const ExactUnsupported('resource nested too deep');
    return switch (o) {
      final PdfRef r => PdfRef(_object(r.num, depth), 0),
      final Map<String, Object?> m => _dict(m, depth),
      final List<Object?> l => [for (final x in l) copy(x, depth + 1)],
      _ => o,
    };
  }

  Map<String, Object?> _dict(Map<String, Object?> m, int depth) {
    final t = src.resolve(m['Type']);
    if (t == const PdfName('Page') || t == const PdfName('Pages') || t == const PdfName('Catalog')) throw const ExactUnsupported('a resource that points at the page tree');
    return {for (final e in m.entries) e.key: copy(e.value, depth + 1)};
  }

  int _object(int num, int depth) {
    final known = _map[num];
    if (known != null) return known;
    final n = _map[num] = u.reserve();
    final o = src.get(num);
    if (o is PdfStream) {
      final d = _dict({...o.dict}..remove('Length'), depth)..['Length'] = o.end - o.start;
      u.put([...latin1.encode('${_ser(d)}\nstream\n'), ...Uint8List.sublistView(src.b, o.start, o.end), ...latin1.encode('\nendstream')], at: n);
    } else {
      u.put(latin1.encode(_ser(copy(o, depth + 1))), at: n);
    }
    return n;
  }
}
