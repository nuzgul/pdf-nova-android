import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/fonts/bundled_fonts.dart';

/// Asset bundle backed by the repo's files (the test does not need `flutter test` asset packaging).
class _FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(await File(key).readAsBytes());
}

/// Table directory of a TrueType font: tag → (offset, length); throws on a malformed header.
Map<String, (int, int)> ttfTables(Uint8List b) {
  final d = ByteData.sublistView(b);
  final sfnt = d.getUint32(0);
  expect(sfnt, anyOf(0x00010000, 0x74727565), reason: 'sfnt version'); // 1.0 or 'true'
  final n = d.getUint16(4);
  final tables = <String, (int, int)>{};
  for (var i = 0; i < n; i++) {
    final o = 12 + i * 16;
    final tag = String.fromCharCodes(b, o, o + 4), off = d.getUint32(o + 8), len = d.getUint32(o + 12);
    expect(off + len <= b.length, isTrue, reason: '$tag out of bounds');
    tables[tag] = (off, len);
  }
  return tables;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late BundledFonts reg;
  setUpAll(() async {
    reg = BundledFonts.fromJson(File(bundledFontsManifest).readAsStringSync(), bundle: _FileBundle());
  });

  test('manifest parses and covers the required families in all four styles', () {
    expect(reg.fonts.length, greaterThanOrEqualTo(40));
    for (final fam in ['Liberation Sans', 'Liberation Serif', 'Liberation Mono', 'Carlito', 'Caladea', 'Gelasio', 'Roboto', 'Open Sans', 'Montserrat', 'Lato', 'Inter']) {
      final faces = reg.fonts.where((f) => f.family == fam);
      expect(faces.map((f) => f.style).toSet(), fam == 'Inter' ? {'Italic', 'BoldItalic'} : {'Regular', 'Bold', 'Italic', 'BoldItalic'}, reason: fam);
      for (final f in faces) {
        expect(f.unitsPerEm, greaterThan(0));
        expect(f.ascender, greaterThan(0));
        expect(f.descender, lessThan(0));
        expect(f.xHeight, greaterThan(0));
        expect(f.avgCharWidth, greaterThan(0));
        expect(f.glyphCount, greaterThan(300));
        expect(f.psName, isNotEmpty);
      }
    }
    expect(reg.fonts.where((f) => f.mono).map((f) => f.family).toSet(), {'Liberation Mono'});
    expect(reg.fonts.where((f) => f.serif).map((f) => f.family).toSet(), {'Liberation Serif', 'Caladea', 'Gelasio'});
  });

  test('every asset exists, is a valid TTF with the needed tables, matches the manifest and fits the size budget', () {
    var novaBytes = 0;
    for (final f in reg.fonts) {
      final file = File(f.asset);
      expect(file.existsSync(), isTrue, reason: f.asset);
      final b = file.readAsBytesSync();
      expect(b.length, f.bytes, reason: '${f.asset} size differs from manifest');
      final t = ttfTables(b);
      for (final tag in ['cmap', 'name', 'OS/2', 'post', 'hhea', 'hmtx', 'glyf', 'loca', 'head', 'maxp']) {
        expect(t.containsKey(tag), isTrue, reason: '${f.asset} lacks $tag');
      }
      expect(readPsName(b), f.psName, reason: f.asset);
      if (f.asset.startsWith('assets/fonts/nova/')) {
        novaBytes += b.length;
        expect(t.containsKey('fpgm'), isFalse, reason: '${f.asset} should be unhinted');
        expect(b.length, inInclusiveRange(25 * 1024, 95 * 1024), reason: f.asset);
      }
    }
    for (final e in Directory('assets/fonts/nova').listSync().whereType<File>()) {
      if (!e.path.endsWith('.ttf')) novaBytes += e.lengthSync();
    }
    expect(File('assets/fonts/nova/LICENSES.txt').readAsStringSync(), contains('SIL OPEN FONT LICENSE'));
    expect(novaBytes, lessThanOrEqualTo(3 * 1024 * 1024), reason: 'nova assets over the 3 MB budget');
  });

  test('normalizeFontName', () {
    expect(normalizeFontName('ABCDEE+Arial-BoldMT'), (family: 'Arial', bold: true, italic: false, weightHint: 700));
    expect(normalizeFontName('TimesNewRomanPS-ItalicMT'), (family: 'Times New Roman', bold: false, italic: true, weightHint: null));
    expect(normalizeFontName('TimesNewRomanPSMT'), (family: 'Times New Roman', bold: false, italic: false, weightHint: null));
    expect(normalizeFontName('TimesNewRomanPS-BoldMT').family, 'Times New Roman');
    expect(normalizeFontName('Calibri-Light'), (family: 'Calibri', bold: false, italic: false, weightHint: 300));
    expect(normalizeFontName('Helvetica-BoldOblique'), (family: 'Helvetica', bold: true, italic: true, weightHint: 700));
    expect(normalizeFontName('Helvetica').family, 'Helvetica');
    expect(normalizeFontName('Times-Roman'), (family: 'Times', bold: false, italic: false, weightHint: null)); // the standard-14 regular face name as a whole
    expect(normalizeFontName('Times-Bold').bold, isTrue);
    expect(normalizeFontName('CourierNewPSMT').family, 'Courier New');
    expect(normalizeFontName('Courier-Oblique'), (family: 'Courier', bold: false, italic: true, weightHint: null));
    expect(normalizeFontName('ArialMT').family, 'Arial');
    expect(normalizeFontName('Arial,BoldItalic'), (family: 'Arial', bold: true, italic: true, weightHint: 700));
    expect(normalizeFontName('Arial Black'), (family: 'Arial', bold: true, italic: false, weightHint: 900));
    expect(normalizeFontName('Cambria').family, 'Cambria');
    expect(normalizeFontName('Georgia-Italic').italic, isTrue);
    expect(normalizeFontName('Verdana-Bold'), (family: 'Verdana', bold: true, italic: false, weightHint: 700));
    expect(normalizeFontName('Tahoma').family, 'Tahoma');
    expect(normalizeFontName('SegoeUI-Semibold'), (family: 'Segoe UI', bold: true, italic: false, weightHint: 600));
    expect(normalizeFontName('Roboto-Regular'), (family: 'Roboto', bold: false, italic: false, weightHint: 400));
    expect(normalizeFontName('OpenSans-SemiboldItalic'), (family: 'Open Sans', bold: true, italic: true, weightHint: 600));
    expect(normalizeFontName('Montserrat-Medium'), (family: 'Montserrat', bold: false, italic: false, weightHint: 500));
    expect(normalizeFontName('Lato-Bold').family, 'Lato');
    expect(normalizeFontName('Inter-Regular').family, 'Inter');
    expect(normalizeFontName('NotoNaskhArabic-Regular').family, 'Noto Naskh Arabic');
    expect(normalizeFontName('XYZABC+MyriadPro-Regular'), (family: 'Myriad', bold: false, italic: false, weightHint: 400));
    expect(normalizeFontName('Garamond-CondensedBold'), (family: 'Garamond', bold: true, italic: false, weightHint: 700));
  });

  test('resolve: aliases, normalised names and style matching', () {
    expect(reg.resolve(family: 'ABCDEE+Arial-BoldMT').toString(), 'Liberation Sans Bold (LiberationSans-Bold)');
    expect(reg.resolve(family: 'TimesNewRomanPS-ItalicMT').toString(), 'Liberation Serif Italic (LiberationSerif-Italic)');
    expect(reg.resolve(family: 'TimesNewRomanPS-BoldMT')!.psName, 'LiberationSerif-Bold');
    expect(reg.resolve(family: 'Calibri-Light')!.psName, 'Carlito-Regular');
    expect(reg.resolve(family: 'Calibri', bold: true, italic: true)!.psName, 'Carlito-BoldItalic');
    expect(reg.resolve(family: 'Cambria')!.psName, 'Caladea-Regular');
    expect(reg.resolve(family: 'Georgia', bold: true)!.psName, 'Gelasio-Bold');
    expect(reg.resolve(family: 'Georgia', italic: true)!.psName, 'Gelasio-Italic');
    expect(reg.resolve(family: 'Helvetica')!.psName, 'LiberationSans');
    expect(reg.resolve(family: 'Helvetica-BoldOblique')!.psName, 'LiberationSans-BoldItalic');
    expect(reg.resolve(family: 'helvetica neue', bold: true)!.psName, 'LiberationSans-Bold');
    expect(reg.resolve(family: 'Times-Roman')!.psName, 'LiberationSerif');
    expect(reg.resolve(family: 'Courier')!.psName, 'LiberationMono');
    expect(reg.resolve(family: 'CourierNewPSMT', bold: true)!.psName, 'LiberationMono-Bold');
    expect(reg.resolve(family: 'time s-new-ROMAN')!.family, 'Liberation Serif');
    expect(reg.resolve(family: 'Roboto', italic: true)!.asset, 'assets/fonts/nova/Roboto-Italic.ttf');
    expect(reg.resolve(family: 'Roboto', bold: true)!.asset, 'assets/fonts/hf/Roboto-Bold.ttf');
    expect(reg.resolve(family: 'OpenSans-BoldItalic')!.psName, 'OpenSans-BoldItalic');
    expect(reg.resolve(family: 'Lato-Italic')!.psName, 'Lato-Italic');
    expect(reg.resolve(family: 'Inter', italic: true)!.psName, 'Inter-Italic');
    expect(reg.resolve(family: 'Inter', bold: true, italic: true)!.psName, 'Inter-BoldItalic');
    // Inter upright is not in the registry (the app ships it as a full font elsewhere): closest style wins.
    expect(reg.resolve(family: 'Inter')!.psName, 'Inter-Italic');
    expect(reg.resolve(family: 'Verdana'), isNull);
    expect(reg.resolve(family: 'Garamond-Bold'), isNull);
    expect(reg.families, containsAll(['Liberation Sans', 'Carlito', 'Caladea']));
    expect(reg.resolve(family: 'Arial')!.flutterFamily, 'Nova LiberationSans');
  });

  test('nearest: metric fallback', () {
    // Unknown serif → a bundled serif, Liberation Serif preferred among equals.
    expect(reg.nearest(serif: true).family, 'Liberation Serif');
    expect(reg.nearest(serif: true, weight: 700, italic: true).psName, 'LiberationSerif-BoldItalic');
    expect(reg.nearest(mono: true, weight: 700).psName, 'LiberationMono-Bold');
    expect(reg.nearest(serif: false).psName, 'LiberationSans');
    // Verdana metrics (upem 2048: xHeight 1117, xAvgCharWidth 1116): a proportional sans with a similarly tall x-height.
    final v = reg.nearest(serif: false, xHeightRatio: 1117 / 2048, avgWidthRatio: 1116 / 2048);
    expect(v.serif, isFalse);
    expect(v.mono, isFalse);
    expect(v.italic, isFalse);
    expect((v.xHeightRatio - 1117 / 2048).abs(), lessThan(0.03));
    // A serif with Cambria/Caladea proportions (x-height 0.467 em, average width 0.51 em) → Caladea, not the default Liberation Serif.
    expect(reg.nearest(serif: true, xHeightRatio: 0.467, avgWidthRatio: 0.51).family, 'Caladea');
    expect(reg.nearest(serif: true, weight: 700, xHeightRatio: 0.467, avgWidthRatio: 0.51).psName, 'Caladea-Bold');
  });

  test('psRename keeps the byte length and the new name reads back', () async {
    final f = reg.resolve(family: 'Arial', bold: true)!;
    final src = await reg.bytes(f);
    expect(readPsName(src), 'LiberationSans-Bold');
    final renamed = psRename(src, 'NovaSansB');
    expect(renamed.length, src.length);
    expect(readPsName(renamed), 'NovaSansBNovaFont01'); // padded to 19 chars
    expect(readPsName(psRename(src, 'A-Very-Long-PostScript-Name-Here')), 'A-Very-Long-PostScr'); // truncated
    expect(readPsName(psRename(src, 'Nova Sans B!')), 'NovaSansBNovaFont01'); // illegal chars stripped
    // Byte-identical outside the name strings: all table offsets/lengths unchanged.
    expect(ttfTables(renamed), ttfTables(src));
    expect(identical(renamed, src), isFalse);
    expect(readPsName(src), 'LiberationSans-Bold', reason: 'input must not be mutated');
    // Both platform records were rewritten (Mac 1-byte and Windows UTF-16).
    final d = ByteData.sublistView(renamed);
    final (off, _) = ttfTables(renamed)['name']!;
    final count = d.getUint16(off + 2), strOff = off + d.getUint16(off + 4);
    var seen = 0;
    for (var r = 0; r < count; r++) {
      final rec = off + 6 + r * 12;
      if (d.getUint16(rec + 6) != 6) continue;
      final plat = d.getUint16(rec), len = d.getUint16(rec + 8), so = strOff + d.getUint16(rec + 10);
      final s = plat == 3 ? String.fromCharCodes([for (var k = 1; k < len; k += 2) renamed[so + k]]) : String.fromCharCodes(renamed, so, so + len);
      expect(s, 'NovaSansBNovaFont01', reason: 'platform $plat');
      seen++;
    }
    expect(seen, 2);
    // bytes() is cached.
    expect(identical(await reg.bytes(f), src), isTrue);
  });

  test('fromJson round trip (isolate use) and manifest JSON shape', () {
    final raw = jsonDecode(File(bundledFontsManifest).readAsStringSync()) as Map<String, dynamic>;
    final first = (raw['fonts'] as List).first as Map<String, dynamic>;
    expect(
      first.keys,
      containsAll([
        'family',
        'aliases',
        'psName',
        'weight',
        'italic',
        'mono',
        'serif',
        'unitsPerEm',
        'ascender',
        'descender',
        'capHeight',
        'xHeight',
        'avgCharWidth',
        'usWeightClass',
        'usWidthClass',
        'glyphCount',
        'asset',
        'bytes',
      ]),
    );
    final again = BundledFonts.fromJson(jsonEncode(raw));
    expect(again.fonts.length, reg.fonts.length);
    expect(again.resolve(family: 'Arial')!.psName, 'LiberationSans');
  });
}
