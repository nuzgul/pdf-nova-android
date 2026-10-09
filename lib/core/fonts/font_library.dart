// The font library: ONE source of truth for the faces Add Text can use (round 11, owner items 10–16) and for the
// "full local / downloadable licensed font" steps of the existing-text FontResolver.
//
//   catalog   assets/fonts/library_manifest.json (tool/fonts/build_library.py): 40 OFL / UFL families, real static faces
//             only (weights 300–800, upright / italic as the family has them), each face bundled (asset) or pinned by
//             URL + SHA-256 + size (google/fonts at a fixed commit, or Google's own static instance on fonts.gstatic.com);
//   bytes     faceBytes / loadFace: bundled asset → app-support cache (hash re-checked) → download (hash + size checked,
//             written atomically) → error. Offline works for bundled and cached faces;
//   preview   flutterFamily registers the SAME bytes with FontLoader under a unique name per face, so the canvas shows
//             exactly what the PDF export embeds; picker rows use tiny renamed preview subsets (previewFamily);
//   custom    importFont validates a TTF / OTF (parseFontFile) and keeps it in app support; it lists under CUSTOM;
//   per user  recently used families; per document the fonts of the open PDF (setDocumentFonts, fed by the editor).
// Nothing here runs at app start: the manifest is read on the first load() (the picker / an export).
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'bundled_fonts.dart' show normalizeFontName;

const String fontLibraryManifest = 'assets/fonts/library_manifest.json';

/// Largest font file accepted for import (and for a download, whatever the manifest says).
const int maxFontFileBytes = 15 * 1024 * 1024;

enum FontCategory { sans, serif, mono, arabic, display, handwriting, custom }

/// One real face (one font file). Plain data.
class FontFaceInfo {
  const FontFaceInfo({required this.family, required this.weight, required this.italic, required this.psName, required this.bytes, this.asset, this.url, this.sha256, this.file});

  factory FontFaceInfo._fromJson(String family, Map<String, dynamic> j) => FontFaceInfo(
    family: family,
    weight: j['w'] as int,
    italic: j['i'] as bool,
    psName: j['ps'] as String,
    bytes: j['bytes'] as int,
    asset: j['asset'] as String?,
    url: j['url'] as String?,
    sha256: j['sha256'] as String?,
    file: j['file'] as String?,
  );

  final String family;

  /// CSS weight of the face (OS/2 usWeightClass): 300 Light … 800 ExtraBold.
  final int weight;
  final bool italic;

  /// The font's own PostScript name ("Montserrat-SemiBold"); the PDF export writes it renamed (novaPsName).
  final String psName;
  final int bytes;

  /// Bundled: asset path. Downloadable: pinned [url] + [sha256]. Imported: absolute [file] (+ [sha256]).
  final String? asset, url, sha256, file;

  bool get bundled => asset != null;
  bool get imported => file != null;
  String get key => '$family|$weight${italic ? 'i' : ''}';

  Map<String, dynamic> _toJson() => {'w': weight, 'i': italic, 'ps': psName, 'bytes': bytes, 'sha256': ?sha256, 'file': ?file};

  @override
  String toString() => key;
}

class FontFamilyInfo {
  const FontFamilyInfo({
    required this.name,
    required this.category,
    required this.faces,
    this.licence = '',
    this.copyright = '',
    this.source = '',
    this.compatible = const [],
    this.similar = const [],
    this.preview,
  });

  final String name;
  final FontCategory category;

  /// "OFL-1.1" | "UFL-1.0" | "Apache-2.0" ("" for imported fonts: the user's own file).
  final String licence, copyright, source;

  /// Fonts this family has the same advance widths as (Liberation Sans: Arial, Helvetica) and fonts it only looks like
  /// (Open Sans: Verdana): the picker says "compatible" for the first, "similar" for the second, never more.
  final List<String> compatible, similar;

  /// Asset of the picker's preview subset (null for imported fonts: their regular face previews itself).
  final String? preview;
  final List<FontFaceInfo> faces;

  bool get custom => category == FontCategory.custom;
  bool get hasItalic => faces.any((f) => f.italic);
  bool get arabic => category == FontCategory.arabic;

  /// Every face ships in the app (no download ever needed).
  bool get bundled => faces.every((f) => f.bundled || f.imported);

  /// Weights with a real face, ascending ([italic]: of the italic faces).
  List<int> weights({bool italic = false}) => ({
    for (final f in faces)
      if (f.italic == italic) f.weight,
  }.toList()..sort());

  /// The real face closest to [weight] / [italic]: the slant first (an upright face is never slanted, an italic one
  /// never straightened), then the weight; on a tie the heavier one from 500 up, the lighter one below (CSS matching).
  /// Never synthesises anything.
  FontFaceInfo face({int weight = 400, bool italic = false}) {
    int score(FontFaceInfo f) => (f.italic == italic ? 0 : 10000) + (f.weight - weight).abs() * 2 + ((f.weight > weight) == (weight >= 500) ? 0 : 1);
    return faces.reduce((a, b) => score(b) < score(a) ? b : a);
  }

  @override
  String toString() => name;
}

enum FontLoadError { offline, integrity, unavailable }

class FontLoadException implements Exception {
  const FontLoadException(this.error, this.face, [this.detail]);
  final FontLoadError error;
  final FontFaceInfo face;
  final String? detail;
  @override
  String toString() => 'FontLoadException(${error.name} $face${detail == null ? '' : ': $detail'})';
}

/// Downloads one URL; [onChunk] gets the bytes received so far. Swappable in tests (the default is package:http).
typedef FontFetcher = Future<Uint8List> Function(Uri url, {required int maxBytes, void Function(int received)? onChunk});

class FontLibrary {
  FontLibrary({AssetBundle? bundle, Future<Directory> Function()? storage, FontFetcher? fetch, String? manifest})
    : _bundle = bundle ?? rootBundle,
      _storage = storage ?? _defaultStorage,
      _fetch = fetch ?? _httpFetch,
      _manifestText = manifest;

  /// The app-wide library (tests may replace it).
  static FontLibrary instance = FontLibrary();

  final AssetBundle _bundle;
  final Future<Directory> Function() _storage;
  final FontFetcher _fetch;
  final String? _manifestText;

  List<FontFamilyInfo> _catalog = const [];
  final _custom = <FontFamilyInfo>[];
  final _recent = <String>[];
  var _document = const <FontFamilyInfo>[];
  final _cached = <String>{}; // sha256 of the faces in the download cache
  late Directory _dir;
  Future<void>? _loading;
  final _bytes = <String, Future<Uint8List>>{};
  final _flutter = <String, Future<String>>{};
  final _registered = <String>{};
  final _previews = <String, Future<String?>>{};

  static Future<Directory> _defaultStorage() async => Directory('${(await getApplicationSupportDirectory()).path}${Platform.pathSeparator}fonts');

  bool get loaded => _loading != null && _catalog.isNotEmpty;

  /// Reads the catalog, the imported fonts, the recent list and the cache index (once).
  Future<void> load() => _loading ??= _load().catchError((Object e) {
    _loading = null;
    throw e;
  });

  Future<void> _load() async {
    final j = jsonDecode(_manifestText ?? await _bundle.loadString(fontLibraryManifest)) as Map<String, dynamic>;
    _catalog = [for (final f in j['families'] as List) _familyFromJson(f as Map<String, dynamic>)];
    _dir = await _storage();
    await Directory('${_dir.path}/cache').create(recursive: true);
    for (final e in Directory('${_dir.path}/cache').listSync()) {
      final n = e.uri.pathSegments.last;
      if (n.endsWith('.ttf')) _cached.add(n.substring(0, n.length - 4));
    }
    final custom = _readJson('custom.json');
    if (custom is List) {
      for (final f in custom.cast<Map<String, dynamic>>()) {
        final faces = [
          for (final face in (f['faces'] as List).cast<Map<String, dynamic>>())
            if (File(face['file'] as String).existsSync()) FontFaceInfo._fromJson(f['name'] as String, face),
        ];
        if (faces.isNotEmpty) _custom.add(FontFamilyInfo(name: f['name'] as String, category: FontCategory.custom, faces: faces));
      }
    }
    final recent = _readJson('recent.json');
    if (recent is List) _recent.addAll(recent.whereType<String>());
  }

  static FontFamilyInfo _familyFromJson(Map<String, dynamic> j) {
    final name = j['name'] as String;
    return FontFamilyInfo(
      name: name,
      category: FontCategory.values.byName(j['category'] as String),
      licence: j['licence'] as String? ?? '',
      copyright: j['copyright'] as String? ?? '',
      source: j['source'] as String? ?? '',
      compatible: List<String>.from(j['compatible'] as List? ?? const []),
      similar: List<String>.from(j['similar'] as List? ?? const []),
      preview: j['preview'] as String?,
      faces: [for (final f in j['faces'] as List) FontFaceInfo._fromJson(name, f as Map<String, dynamic>)],
    );
  }

  Object? _readJson(String name) {
    try {
      final f = File('${_dir.path}/$name');
      return f.existsSync() ? jsonDecode(f.readAsStringSync()) : null;
    } catch (_) {
      return null; // a damaged list is only a convenience lost
    }
  }

  Future<void> _writeJson(String name, Object value) => _atomicWrite(File('${_dir.path}/$name'), utf8.encode(jsonEncode(value)));

  /// Catalog families in catalog order, then the imported ones.
  List<FontFamilyInfo> get families => [..._catalog, ..._custom];
  List<FontFamilyInfo> get customFamilies => List.unmodifiable(_custom);

  /// The family called [name] (case, space and hyphen insensitive; a PDF BaseFont such as "ABCDEE+Montserrat-SemiBold"
  /// is normalised first). Exact identity only: Arial is NOT Liberation Sans here (see [compatibleFamily]).
  FontFamilyInfo? family(String name) {
    final k = _key(name);
    for (final f in families) {
      if (_key(f.name) == k) return f;
    }
    final n = _key(normalizeFontName(name).family);
    for (final f in families) {
      if (_key(f.name) == n) return f;
    }
    return null;
  }

  /// A catalog family with the same advance widths as [name] ("Arial" / "ABCDEE+Arial-BoldMT" → Liberation Sans;
  /// "Calibri" → Carlito; "Cambria" → Caladea; "Georgia" → Gelasio; "Times New Roman" → Liberation Serif …).
  FontFamilyInfo? compatibleFamily(String name) => _byAlias(name, (f) => f.compatible);

  /// A catalog family that only looks like [name] (Verdana → Open Sans): not metric-compatible.
  FontFamilyInfo? similarFamily(String name) => _byAlias(name, (f) => f.similar);

  FontFamilyInfo? _byAlias(String name, List<String> Function(FontFamilyInfo) aliases) {
    final keys = {_key(name), _key(normalizeFontName(name).family)};
    for (final f in _catalog) {
      if (aliases(f).any((a) => keys.contains(_key(a)))) return f;
    }
    return null;
  }

  static String _key(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  /// Families whose name, category or compatible / similar names contain [query] (case and space insensitive), in
  /// catalog order, names starting with the query first; [category] filters (FontCategory.custom: the imported ones).
  List<FontFamilyInfo> search(String query, {FontCategory? category}) {
    final q = _key(query);
    final pool = [
      for (final f in families)
        if (category == null || f.category == category) f,
    ];
    if (q.isEmpty) return pool;
    bool hit(FontFamilyInfo f) => _key(f.name).contains(q) || f.category.name == q || [...f.compatible, ...f.similar].any((a) => _key(a).contains(q));
    final hits = pool.where(hit).toList();
    return [...hits.where((f) => _key(f.name).startsWith(q)), ...hits.where((f) => !_key(f.name).startsWith(q))];
  }

  /// Recently used families, most recent first.
  List<FontFamilyInfo> get recent => [for (final n in _recent) ?family(n)];

  Future<void> markUsed(String familyName) async {
    _recent
      ..remove(familyName)
      ..insert(0, familyName);
    if (_recent.length > 8) _recent.removeRange(8, _recent.length);
    await _writeJson('recent.json', _recent);
  }

  /// Library families for the fonts the open PDF uses (BaseFont / normalised names from the editor): the same family,
  /// else its metric-compatible one, else a similar one; each family once, in the order given.
  List<FontFamilyInfo> get documentFonts => _document;

  void setDocumentFonts(Iterable<String> pdfFontNames) {
    final out = <FontFamilyInfo>[];
    for (final n in pdfFontNames) {
      if (n.trim().isEmpty) continue;
      final f = family(n) ?? compatibleFamily(n) ?? similarFamily(n);
      if (f != null && !out.contains(f)) out.add(f);
    }
    _document = out;
  }

  /// The face needs no download: bundled, imported or already in the cache.
  bool isAvailable(FontFaceInfo f) => f.asset != null || f.file != null || _cached.contains(f.sha256) || _bytes.containsKey(f.key);

  /// Bytes of [family]'s real face closest to [weight] / [italic] ([FontFamilyInfo.face]), loading or downloading it;
  /// null when the family is unknown or the face cannot be had (offline and not cached, integrity failure).
  Future<Uint8List?> faceBytes(String family, {int weight = 400, bool italic = false}) async {
    await load();
    final fam = this.family(family);
    if (fam == null) return null;
    try {
      return await loadFace(fam.face(weight: weight, italic: italic));
    } on FontLoadException catch (e) {
      debugPrint('FontLibrary: $e');
      return null;
    }
  }

  /// Bytes of [face]; throws [FontLoadException]. Concurrent calls share one load; [onProgress] (0–1) reports a download.
  Future<Uint8List> loadFace(FontFaceInfo face, {void Function(double progress)? onProgress}) {
    return _bytes[face.key] ??= _loadFace(face, onProgress).catchError((Object e) {
      _bytes.remove(face.key);
      throw e;
    });
  }

  Future<Uint8List> _loadFace(FontFaceInfo face, void Function(double)? onProgress) async {
    if (face.asset != null) {
      final d = await _bundle.load(face.asset!);
      return d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes);
    }
    if (face.file != null) {
      final b = await File(face.file!).readAsBytes();
      if (face.sha256 != null && _sha(b) != face.sha256) throw FontLoadException(FontLoadError.integrity, face, 'imported file changed');
      return b;
    }
    final url = face.url, sha = face.sha256;
    if (url == null || sha == null) throw FontLoadException(FontLoadError.unavailable, face);
    await load();
    final cached = File('${_dir.path}/cache/$sha.ttf');
    if (cached.existsSync()) {
      final b = await cached.readAsBytes();
      if (_sha(b) == sha) return b;
      debugPrint('FontLibrary: cached $face damaged, downloading again');
      _cached.remove(sha);
      await cached.delete();
    }
    final Uint8List b;
    try {
      b = await _fetch(
        Uri.parse(url),
        maxBytes: face.bytes > maxFontFileBytes ? face.bytes : maxFontFileBytes,
        onChunk: onProgress == null || face.bytes <= 0 ? null : (n) => onProgress((n / face.bytes).clamp(0.0, 1.0)),
      );
    } on FontLoadException {
      rethrow;
    } catch (e) {
      throw FontLoadException(FontLoadError.offline, face, e.runtimeType.toString());
    }
    if (b.length != face.bytes || _sha(b) != sha) throw FontLoadException(FontLoadError.integrity, face, '${b.length} bytes');
    await _atomicWrite(cached, b);
    _cached.add(sha);
    return b;
  }

  static Future<Uint8List> _httpFetch(Uri url, {required int maxBytes, void Function(int received)? onChunk}) async {
    final client = http.Client();
    try {
      final res = await client.send(http.Request('GET', url)).timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}', uri: url);
      final out = BytesBuilder(copy: false);
      await for (final chunk in res.stream.timeout(const Duration(seconds: 30))) {
        out.add(chunk);
        if (out.length > maxBytes) throw const HttpException('too large');
        onChunk?.call(out.length);
      }
      return out.takeBytes();
    } finally {
      client.close();
    }
  }

  static String _sha(List<int> b) => crypto.sha256.convert(b).toString();

  /// Writes [bytes] to a temporary sibling, then renames it over [f]: a crash never leaves half a file under the name.
  static Future<void> _atomicWrite(File f, List<int> bytes) async {
    await f.parent.create(recursive: true);
    final tmp = File('${f.path}.part');
    await tmp.writeAsBytes(bytes, flush: true);
    await tmp.rename(f.path);
  }

  /// Registers [face]'s bytes (the same the PDF export embeds) with Flutter under a family name of its own and returns
  /// it; TextStyle should then ask for [face]'s own weight and slant so nothing is synthesised.
  Future<String> flutterFamily(FontFaceInfo face) => _flutter[face.key] ??=
      () async {
        final name = flutterFamilyName(face);
        final bytes = await loadFace(face);
        await (FontLoader(name)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
        _registered.add(face.key);
        return name;
      }().catchError((Object e) {
        _flutter.remove(face.key);
        throw e;
      });

  static String flutterFamilyName(FontFaceInfo face) => 'NovaLib ${face.key}';

  /// [flutterFamily]'s name once registered (synchronous, for build methods), else null.
  String? registeredFamily(FontFaceInfo face) => _registered.contains(face.key) ? flutterFamilyName(face) : null;

  /// Flutter family of [fam]'s picker preview (a few-glyph subset of the sample text; an imported family previews its
  /// own regular face), loaded on first request; null when it cannot be loaded.
  Future<String?> previewFamily(FontFamilyInfo fam) => _previews[fam.name] ??= () async {
    try {
      if (fam.preview == null) return await flutterFamily(fam.face());
      final name = 'NovaPreview ${fam.name}';
      await (FontLoader(name)..addFont(_bundle.load(fam.preview!))).load();
      return name;
    } catch (e) {
      debugPrint('FontLibrary preview ${fam.name}: $e');
      return null;
    }
  }();

  /// Validates [bytes] ([parseFontFile]) and adds the font under CUSTOM (kept in app support). A family name already in
  /// the catalog gets a number ("Roboto 2") so a document never confuses the two. Re-importing the same style replaces it.
  Future<FontFamilyInfo> importFont(Uint8List bytes) async {
    await load();
    final info = parseFontFile(bytes);
    final sha = _sha(bytes);
    final file = File('${_dir.path}/custom/$sha.${info.cff ? 'otf' : 'ttf'}');
    await _atomicWrite(file, bytes);
    var name = info.family;
    for (var n = 2; _catalog.any((f) => _key(f.name) == _key(name)); n++) {
      name = '${info.family} $n';
    }
    final face = FontFaceInfo(family: name, weight: info.weight, italic: info.italic, psName: info.psName, bytes: bytes.length, file: file.path, sha256: sha);
    final i = _custom.indexWhere((f) => f.name == name);
    final faces = [if (i >= 0) ...(_custom[i].faces.where((f) => f.weight != face.weight || f.italic != face.italic)), face]
      ..sort((a, b) => a.weight != b.weight ? a.weight - b.weight : (a.italic ? 1 : 0) - (b.italic ? 1 : 0));
    final fam = FontFamilyInfo(name: name, category: FontCategory.custom, faces: faces);
    if (i >= 0) {
      _custom[i] = fam;
    } else {
      _custom.add(fam);
    }
    _bytes.remove(face.key);
    _flutter.remove(face.key);
    _registered.remove(face.key);
    _previews.remove(name);
    await _writeJson('custom.json', [
      for (final f in _custom)
        {
          'name': f.name,
          'faces': [for (final x in f.faces) x._toJson()],
        },
    ]);
    return fam;
  }
}

/// Why an imported file was refused (the picker localises these).
enum FontImportError { tooLarge, notAFont, collection, damaged, missingTables, noUnicodeCmap, restrictedLicence }

class FontImportException implements Exception {
  const FontImportException(this.error, [this.detail]);
  final FontImportError error;
  final String? detail;
  @override
  String toString() => 'FontImportException(${error.name}${detail == null ? '' : ': $detail'})';
}

/// What [parseFontFile] read from a font file.
typedef FontFileInfo = ({String family, String subfamily, String psName, int weight, bool italic, bool cff, int glyphs});

/// Checks a TrueType / OpenType file without trusting it — nothing in it is executed or handed to a font engine first:
/// size ≤ [maxFontFileBytes]; sfnt version 0x00010000, 'true' or 'OTTO' (collections 'ttcf' refused); every table record
/// inside the file; cmap, head, hhea, hmtx, maxp, name present plus glyf + loca or CFF / CFF2; head magic and
/// unitsPerEm sane; a Unicode cmap subtable (format 4 or 12) in bounds; a readable family name; OS/2 fsType not
/// "restricted licence" (such a font may not be embedded in a PDF). Weight / slant from OS/2 (else head.macStyle).
FontFileInfo parseFontFile(Uint8List b) {
  if (b.length > maxFontFileBytes) throw const FontImportException(FontImportError.tooLarge);
  if (b.length < 12) throw const FontImportException(FontImportError.notAFont);
  final d = ByteData.sublistView(b);
  final version = d.getUint32(0);
  if (version == 0x74746366) throw const FontImportException(FontImportError.collection); // 'ttcf'
  if (version != 0x00010000 && version != 0x74727565 && version != 0x4F54544F) throw const FontImportException(FontImportError.notAFont);
  try {
    final tables = _tableDirectory(b, d);
    for (final t in const ['cmap', 'head', 'hhea', 'hmtx', 'maxp', 'name']) {
      if (!tables.containsKey(t)) throw FontImportException(FontImportError.missingTables, t);
    }
    final cff = tables.containsKey('CFF ') || tables.containsKey('CFF2');
    if (!cff && !(tables.containsKey('glyf') && tables.containsKey('loca'))) throw const FontImportException(FontImportError.missingTables, 'outlines');
    final head = tables['head']!, hhea = tables['hhea']!, maxp = tables['maxp']!, hmtx = tables['hmtx']!;
    if (head.length < 54 || d.getUint32(head.offset + 12) != 0x5F0F3CF5) throw const FontImportException(FontImportError.damaged, 'head');
    final upm = d.getUint16(head.offset + 18);
    if (upm < 16 || upm > 16384) throw const FontImportException(FontImportError.damaged, 'unitsPerEm');
    if (maxp.length < 6) throw const FontImportException(FontImportError.damaged, 'maxp');
    final glyphs = d.getUint16(maxp.offset + 4);
    if (hhea.length < 36) throw const FontImportException(FontImportError.damaged, 'hhea');
    final metrics = d.getUint16(hhea.offset + 34);
    if (glyphs == 0 || metrics == 0 || metrics > glyphs || hmtx.length < metrics * 4) throw const FontImportException(FontImportError.damaged, 'hmtx');
    if (_unicodeCmap(d, tables['cmap']!) == null) throw const FontImportException(FontImportError.noUnicodeCmap);
    final names = _names(b, d, tables['name']!);
    final family = (names[16] ?? names[1] ?? '').trim();
    if (family.isEmpty) throw const FontImportException(FontImportError.damaged, 'name');
    var weight = (d.getUint16(head.offset + 44) & 1) != 0 ? 700 : 400;
    var italic = (d.getUint16(head.offset + 44) & 2) != 0;
    final os2 = tables['OS/2'];
    if (os2 != null && os2.length >= 64) {
      final w = d.getUint16(os2.offset + 4);
      if (w >= 1 && w <= 1000) weight = ((w.clamp(100, 900) + 50) ~/ 100) * 100;
      final fsType = d.getUint16(os2.offset + 8);
      if ((fsType & 0x0002) != 0 && (fsType & 0x000C) == 0) throw const FontImportException(FontImportError.restrictedLicence);
      italic = italic || (d.getUint16(os2.offset + 62) & 1) != 0;
    }
    return (
      family: family.length > 64 ? family.substring(0, 64) : family,
      subfamily: (names[17] ?? names[2] ?? '').trim(),
      psName: (names[6] ?? family.replaceAll(' ', '')).trim(),
      weight: weight,
      italic: italic,
      cff: cff,
      glyphs: glyphs,
    );
  } on RangeError {
    throw const FontImportException(FontImportError.damaged, 'out of bounds');
  }
}

typedef _Table = ({int offset, int length});

Map<String, _Table> _tableDirectory(Uint8List b, ByteData d) {
  final n = d.getUint16(4);
  if (n == 0 || n > 100 || 12 + n * 16 > b.length) throw const FontImportException(FontImportError.damaged, 'table directory');
  final out = <String, _Table>{};
  for (var i = 0; i < n; i++) {
    final r = 12 + i * 16;
    final tag = String.fromCharCodes(b, r, r + 4);
    final off = d.getUint32(r + 8), len = d.getUint32(r + 12);
    if (off < 12 + n * 16 || off + len > b.length) throw FontImportException(FontImportError.damaged, 'table $tag');
    out[tag] = (offset: off, length: len);
  }
  return out;
}

/// Offset of the best Unicode cmap subtable (format 12 over 4) when it lies inside the table, else null.
int? _unicodeCmap(ByteData d, _Table cmap) {
  final n = d.getUint16(cmap.offset + 2);
  int? best;
  var bestFormat = 0;
  for (var i = 0; i < n; i++) {
    final r = cmap.offset + 4 + i * 8;
    if (r + 8 > cmap.offset + cmap.length) return best;
    final platform = d.getUint16(r), encoding = d.getUint16(r + 2), off = d.getUint32(r + 4);
    final unicode = platform == 0 || (platform == 3 && (encoding == 1 || encoding == 10));
    if (!unicode || off + 4 > cmap.length) continue;
    final sub = cmap.offset + off, format = d.getUint16(sub);
    final len = format == 12 ? d.getUint32(sub + 4) : d.getUint16(sub + 2);
    if ((format != 4 && format != 12) || off + len > cmap.length) continue;
    if (format > bestFormat) (best, bestFormat) = (sub, format);
  }
  return best;
}

/// Name records 1, 2, 6, 16, 17 (Windows Unicode preferred over Macintosh Roman / Unicode platform).
Map<int, String> _names(Uint8List b, ByteData d, _Table name) {
  final count = d.getUint16(name.offset + 2), strings = name.offset + d.getUint16(name.offset + 4);
  final out = <int, String>{}, rank = <int, int>{};
  for (var i = 0; i < count; i++) {
    final r = name.offset + 6 + i * 12;
    if (r + 12 > name.offset + name.length) break;
    final platform = d.getUint16(r), id = d.getUint16(r + 6), len = d.getUint16(r + 8), off = strings + d.getUint16(r + 10);
    if (!const {1, 2, 6, 16, 17}.contains(id) || off + len > b.length) continue;
    final utf16 = platform == 3 || platform == 0;
    final k = platform == 3 ? 0 : (platform == 0 ? 1 : 2);
    if ((rank[id] ?? 9) <= k) continue;
    final s = utf16 ? String.fromCharCodes([for (var j = 0; j + 1 < len; j += 2) d.getUint16(off + j)]) : String.fromCharCodes(b, off, off + len);
    final clean = s.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '');
    if (clean.trim().isEmpty) continue;
    out[id] = clean;
    rank[id] = k;
  }
  return out;
}

/// Whether [font] (TTF / OTF bytes) maps every non-space character of [text] in its Unicode cmap. Text drawn in a face
/// without the glyphs would come out as empty boxes in the PDF, so export falls back for it.
bool fontCoversText(Uint8List font, String text) {
  try {
    final d = ByteData.sublistView(font);
    final cmap = _tableDirectory(font, d)['cmap'];
    final sub = cmap == null ? null : _unicodeCmap(d, cmap);
    if (sub == null) return false;
    for (final r in text.runes) {
      if (r <= 0x20 || r == 0xA0 || r == 0x200F || r == 0x200E) continue;
      if (!_cmapHas(d, sub, r)) return false;
    }
    return true;
  } catch (_) {
    return false;
  }
}

/// Ascent / descent (fractions of the em, both positive) the way Flutter's text engine reads them: OS/2 typo metrics
/// when the font sets USE_TYPO_METRICS, else hhea. Null when the tables cannot be read.
({double ascent, double descent})? fontVerticalMetrics(Uint8List font) {
  try {
    final d = ByteData.sublistView(font);
    final t = _tableDirectory(font, d);
    final head = t['head'], hhea = t['hhea'], os2 = t['OS/2'];
    if (head == null || hhea == null) return null;
    final upm = d.getUint16(head.offset + 18);
    var asc = d.getInt16(hhea.offset + 4), desc = -d.getInt16(hhea.offset + 6);
    if (os2 != null && os2.length >= 74 && (d.getUint16(os2.offset + 62) & 0x80) != 0) {
      asc = d.getInt16(os2.offset + 68);
      desc = -d.getInt16(os2.offset + 70);
    }
    return upm <= 0 || asc + desc <= 0 ? null : (ascent: asc / upm, descent: desc / upm);
  } catch (_) {
    return null;
  }
}

bool _cmapHas(ByteData d, int sub, int cp) {
  if (d.getUint16(sub) == 12) {
    final n = d.getUint32(sub + 12);
    var lo = 0, hi = n - 1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1, g = sub + 16 + mid * 12;
      if (cp < d.getUint32(g)) {
        hi = mid - 1;
      } else if (cp > d.getUint32(g + 4)) {
        lo = mid + 1;
      } else {
        return d.getUint32(g + 8) + (cp - d.getUint32(g)) != 0;
      }
    }
    return false;
  }
  if (cp > 0xFFFF) return false;
  final segs = d.getUint16(sub + 6) ~/ 2;
  final ends = sub + 14, starts = ends + segs * 2 + 2, deltas = starts + segs * 2, ranges = deltas + segs * 2;
  for (var i = 0; i < segs; i++) {
    if (cp > d.getUint16(ends + i * 2)) continue;
    final start = d.getUint16(starts + i * 2);
    if (cp < start) return false;
    final ro = d.getUint16(ranges + i * 2);
    if (ro == 0) return (cp + d.getInt16(deltas + i * 2)) & 0xFFFF != 0;
    final g = d.getUint16(ranges + i * 2 + ro + (cp - start) * 2);
    return g != 0;
  }
  return false;
}
