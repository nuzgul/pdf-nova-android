// Font library (round 11, owner items 10–16, 30): catalog, search, category filter, compatible / similar lookup,
// pinned downloads (local HTTP server + file fixtures standing in for the internet), cache integrity, import
// validation, and the CRITICAL path: Add Text in a chosen family / weight / slant → applyEdits → reopen with PDFium →
// the embedded font is that face (PostScript name + program size) and its glyphs render like a reference PDF set in
// the same face by package:pdf.
import 'dart:io';
import 'dart:math' as math;

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show PdfColors, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/fonts/font_library.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdfrx/pdfrx.dart';

/// Asset bundle reading the repo files (no build step needed).
class FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(File(key).readAsBytesSync());
}

String sha(List<int> b) => crypto.sha256.convert(b).toString();

/// "The internet": the pinned files of test/fixtures/fonts, served by their SHA-256 like the real URLs would.
FontFetcher fixtureFetcher(String manifest, {Set<Uri>? log}) {
  final bySha = {for (final f in Directory('test/fixtures/fonts').listSync().whereType<File>().where((f) => f.path.endsWith('.ttf'))) sha(f.readAsBytesSync()): f};
  final lib = FontLibrary(manifest: manifest, bundle: FileBundle(), storage: () async => Directory.systemTemp);
  return (url, {required maxBytes, onChunk}) async {
    log?.add(url);
    await lib.load();
    final face = lib.families.expand((f) => f.faces).where((f) => f.url == url.toString()).firstOrNull;
    final file = face == null ? null : bySha[face.sha256];
    if (file == null) throw const SocketException('offline (no fixture)');
    final b = file.readAsBytesSync();
    onChunk?.call(b.length);
    return b;
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final manifest = File(fontLibraryManifest).readAsStringSync();
  late Directory tmp;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('font_library');
  });

  FontLibrary library(String name, {FontFetcher? fetch, String? manifestText}) =>
      FontLibrary(manifest: manifestText ?? manifest, bundle: FileBundle(), storage: () async => Directory('${tmp.path}/$name'), fetch: fetch ?? fixtureFetcher(manifest));

  group('catalog', () {
    late FontLibrary lib;
    setUpAll(() async {
      lib = library('catalog');
      await lib.load();
    });

    test('owner list present, real faces only, every category filled', () {
      final names = lib.families.map((f) => f.name).toSet();
      for (final n in [
        'Inter', 'Roboto', 'Open Sans', 'Lato', 'Montserrat', 'Poppins', 'Nunito', 'Source Sans 3', 'Work Sans', 'Noto Sans', 'Ubuntu', 'Raleway', //
        'Liberation Sans', 'Arimo', 'Carlito', 'Liberation Serif', 'Tinos', 'Gelasio', 'Caladea', 'Noto Serif', 'Source Serif 4', 'Merriweather', //
        'Lora', 'Libre Baskerville', 'Roboto Mono', 'Source Code Pro', 'Noto Sans Mono', 'Noto Sans Arabic', 'Noto Naskh Arabic',
      ]) {
        expect(names, contains(n));
      }
      expect(lib.families.length, greaterThanOrEqualTo(40));
      for (final c in FontCategory.values.where((c) => c != FontCategory.custom)) {
        expect(lib.search('', category: c), isNotEmpty, reason: c.name);
      }
      // Weight rows list only the faces that exist: Lora has no Light, Montserrat has SemiBold italic.
      expect(lib.family('Lora')!.weights(), [400, 500, 600, 700]);
      expect(lib.family('Montserrat')!.weights(italic: true), [300, 400, 500, 600, 700, 800]);
      expect(lib.family('Noto Sans Arabic')!.hasItalic, isFalse);
      for (final f in lib.families) {
        expect(f.licence, anyOf('OFL-1.1', 'UFL-1.0', 'Apache-2.0'), reason: f.name);
        expect(f.preview, isNotNull, reason: f.name);
        expect(File(f.preview!).existsSync(), isTrue, reason: f.preview);
      }
    });

    test('every face is pinned: bundled assets match their hash, downloads have URL + SHA-256 + size', () {
      for (final face in lib.families.expand((f) => f.faces)) {
        expect(face.sha256, matches(RegExp(r'^[0-9a-f]{64}$')), reason: '$face');
        if (face.bundled) {
          final b = File(face.asset!).readAsBytesSync();
          expect([b.length, sha(b)], [face.bytes, face.sha256], reason: '$face');
        } else {
          expect(face.url, anyOf(startsWith('https://raw.githubusercontent.com/google/fonts/'), startsWith('https://fonts.gstatic.com/s/')), reason: '$face');
          expect(face.bytes, inInclusiveRange(1000, maxFontFileBytes), reason: '$face');
        }
      }
      final bundled = lib.families.expand((f) => f.faces).where((f) => f.bundled).length;
      expect(bundled, greaterThanOrEqualTo(40), reason: 'the core set ships in the APK');
    });

    test('search, category filter, compatible and similar lookup', () {
      expect(lib.search('mont').first.name, 'Montserrat');
      expect(lib.search('MONO').map((f) => f.name), containsAll(['Roboto Mono', 'Source Code Pro', 'Noto Sans Mono']));
      expect(lib.search('arial').map((f) => f.name), containsAll(['Liberation Sans', 'Arimo']), reason: 'compatible names are searchable');
      expect(lib.search('', category: FontCategory.serif).every((f) => f.category == FontCategory.serif), isTrue);
      expect(lib.search('noto', category: FontCategory.arabic).map((f) => f.name), ['Noto Naskh Arabic', 'Noto Sans Arabic', 'Noto Kufi Arabic']);
      expect(lib.search('zzzz'), isEmpty);
      expect(lib.family('ABCDEE+Montserrat-SemiBold')?.name, 'Montserrat');
      expect(lib.family('Arial'), isNull, reason: 'identity only');
      expect(lib.compatibleFamily('ABCDEE+Arial-BoldMT')?.name, 'Liberation Sans');
      expect(lib.compatibleFamily('Calibri')?.name, 'Carlito');
      expect(lib.compatibleFamily('Cambria')?.name, 'Caladea');
      expect(lib.compatibleFamily('Georgia')?.name, 'Gelasio');
      expect(lib.compatibleFamily('TimesNewRomanPSMT')?.name, 'Liberation Serif');
      expect(lib.compatibleFamily('Verdana'), isNull, reason: 'no metric-compatible open font: not claimed');
      expect(lib.similarFamily('Verdana')?.name, 'Open Sans');
      lib.setDocumentFonts(['ABCDEE+Arial-BoldMT', 'Calibri-Bold', 'XYZABC+Lora-Italic', 'Verdana', 'Unknown-Font', 'ArialMT']);
      expect(lib.documentFonts.map((f) => f.name), ['Liberation Sans', 'Carlito', 'Lora', 'Open Sans']);
    });

    test('face(): nearest REAL face, never a synthesised one', () {
      final lora = lib.family('Lora')!;
      expect(lora.face(weight: 300).weight, 400);
      expect(lora.face(weight: 800).weight, 700);
      expect(lora.face(weight: 600, italic: true).key, 'Lora|600i');
      final naskh = lib.family('Noto Naskh Arabic')!;
      expect(naskh.face(italic: true).italic, isFalse, reason: 'no italic face: upright, not slanted');
      expect(lib.family('Inter')!.face(weight: 550).weight, 600, reason: 'CSS: heavier first from 500');
      expect(lib.family('Inter')!.face(weight: 350).weight, 300);
    });

    test('recently used survives a restart', () async {
      await lib.markUsed('Lora');
      await lib.markUsed('Montserrat');
      await lib.markUsed('Lora');
      final again = library('catalog');
      await again.load();
      expect(again.recent.map((f) => f.name).take(2), ['Lora', 'Montserrat']);
    });
  });

  group('download + cache', () {
    late HttpServer server;
    late Uint8List served;
    var payload = Uint8List(0);
    late String remoteManifest;
    HttpOverrides? overrides;
    setUpAll(() async {
      overrides = HttpOverrides.current;
      HttpOverrides.global = null; // the test binding answers every request with 400: talk to the real local server
      served = File('assets/fonts/hf/Arimo-Regular.ttf').readAsBytesSync();
      payload = served;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((r) {
        r.response.add(payload);
        r.response.close();
      });
      remoteManifest =
          '{"families":[{"name":"Remote Sans","category":"sans","licence":"OFL-1.1","faces":[{"w":400,"i":false,"ps":"Arimo-Regular","bytes":${served.length},"sha256":"${sha(served)}","url":"http://127.0.0.1:${server.port}/Arimo-Regular.ttf"}]}]}';
    });
    tearDownAll(() async {
      await server.close(force: true);
      HttpOverrides.global = overrides;
    });

    test('real HTTP download, hash-checked, cached atomically, then offline from the cache', () async {
      final lib = FontLibrary(manifest: remoteManifest, bundle: FileBundle(), storage: () async => Directory('${tmp.path}/http'));
      await lib.load();
      final face = lib.family('Remote Sans')!.face();
      expect(lib.isAvailable(face), isFalse);
      final progress = <double>[];
      final t = Stopwatch()..start();
      final b = await lib.loadFace(face, onProgress: progress.add);
      debugPrintTimings('first download (local server) ${t.elapsedMilliseconds} ms');
      expect(b, served);
      expect(progress.last, 1.0);
      expect(lib.isAvailable(face), isTrue);
      final cached = File('${tmp.path}/http/cache/${face.sha256}.ttf');
      expect(cached.existsSync(), isTrue);
      expect(Directory('${tmp.path}/http/cache').listSync().where((e) => e.path.endsWith('.part')), isEmpty);
      // A new process, the server gone: the cache serves it.
      final offline = FontLibrary(
        manifest: remoteManifest,
        bundle: FileBundle(),
        storage: () async => Directory('${tmp.path}/http'),
        fetch: (u, {required maxBytes, onChunk}) => throw const SocketException('offline'),
      );
      expect(await offline.faceBytes('Remote Sans'), served);
    });

    test('damaged cache file is detected and fetched again; a wrong download is refused and not cached', () async {
      final dir = '${tmp.path}/integrity';
      var lib = FontLibrary(manifest: remoteManifest, bundle: FileBundle(), storage: () async => Directory(dir));
      final face = (await lib.load().then((_) => lib.family('Remote Sans')!)).face();
      await lib.loadFace(face);
      final cached = File('$dir/cache/${face.sha256}.ttf');
      cached.writeAsBytesSync([...cached.readAsBytesSync().take(1000)]); // truncated on disk
      lib = FontLibrary(manifest: remoteManifest, bundle: FileBundle(), storage: () async => Directory(dir));
      await lib.load();
      expect(await lib.loadFace(face), served, reason: 'hash mismatch → downloaded again');
      expect(sha(cached.readAsBytesSync()), face.sha256);
      // The server now sends other bytes (tampered / changed upstream): refused, nothing cached.
      cached.deleteSync();
      payload = File('assets/fonts/hf/Arimo-Bold.ttf').readAsBytesSync();
      lib = FontLibrary(manifest: remoteManifest, bundle: FileBundle(), storage: () async => Directory(dir));
      await lib.load();
      await expectLater(lib.loadFace(face), throwsA(isA<FontLoadException>().having((e) => e.error, 'error', FontLoadError.integrity)));
      expect(cached.existsSync(), isFalse);
      expect(await lib.faceBytes('Remote Sans'), isNull);
      payload = served;
    });

    test('offline and not cached: a clear offline error', () async {
      final lib = FontLibrary(
        manifest: manifest,
        bundle: FileBundle(),
        storage: () async => Directory('${tmp.path}/offline'),
        fetch: (u, {required maxBytes, onChunk}) => throw const SocketException('no route'),
      );
      await lib.load();
      final poppins = lib.family('Poppins')!.face(weight: 600);
      await expectLater(lib.loadFace(poppins), throwsA(isA<FontLoadException>().having((e) => e.error, 'error', FontLoadError.offline)));
      expect(await lib.faceBytes('Inter'), isNotNull, reason: 'bundled faces need no network');
    });
  });

  group('import validation', () {
    final ttf = File('assets/fonts/nova/Caladea-Bold.ttf').readAsBytesSync();
    Uint8List patched(void Function(ByteData d) f) {
      final b = Uint8List.fromList(ttf);
      f(ByteData.sublistView(b));
      return b;
    }

    int table(ByteData d, String tag) {
      for (var i = 0; i < d.getUint16(4); i++) {
        if (String.fromCharCodes(List.generate(4, (k) => d.getUint8(12 + i * 16 + k))) == tag) return 12 + i * 16;
      }
      throw StateError(tag);
    }

    void expectRefused(Uint8List b, FontImportError e) => expect(() => parseFontFile(b), throwsA(isA<FontImportException>().having((x) => x.error, 'error', e)));

    test('valid TTF / CFF OTF read; malformed files refused without being handed to a font engine', () {
      final info = parseFontFile(ttf);
      expect([info.family, info.weight, info.italic, info.cff], ['Caladea', 700, false, false]);
      expect(parseFontFile(File('assets/fonts/OpenDyslexic-Regular.otf').readAsBytesSync()).cff, isTrue);
      expectRefused(Uint8List.fromList(List.generate(4000, (i) => (i * 7919) & 0xFF)), FontImportError.notAFont);
      expectRefused(Uint8List(8), FontImportError.notAFont);
      expectRefused(Uint8List(maxFontFileBytes + 1), FontImportError.tooLarge);
      expectRefused(patched((d) => d.setUint32(0, 0x74746366)), FontImportError.collection);
      expectRefused(Uint8List.sublistView(ttf, 0, ttf.length ~/ 2), FontImportError.damaged);
      expectRefused(patched((d) => d.setUint32(table(d, 'glyf') + 12, 0x7FFFFFFF)), FontImportError.damaged);
      expectRefused(patched((d) => d.setUint16(4, 0)), FontImportError.damaged);
      expectRefused(patched((d) => d.setUint8(table(d, 'cmap'), 0x78)), FontImportError.missingTables);
      expectRefused(patched((d) => d.setUint32(d.getUint32(table(d, 'head') + 8) + 12, 0)), FontImportError.damaged);
      expectRefused(patched((d) => d.setUint16(d.getUint32(table(d, 'OS/2') + 8) + 8, 0x0002)), FontImportError.restrictedLicence);
    });

    test('importFont stores the file, lists it under CUSTOM, keeps catalog names unique, survives a restart', () async {
      final lib = library('import');
      await lib.load();
      final fam = await lib.importFont(ttf);
      expect(fam.name, 'Caladea 2', reason: 'the catalog already has Caladea');
      expect(fam.category, FontCategory.custom);
      expect(lib.search('', category: FontCategory.custom).single.name, 'Caladea 2');
      expect(await lib.faceBytes('Caladea 2', weight: 700), ttf);
      final again = library('import');
      await again.load();
      expect(again.customFamilies.single.faces.single.weight, 700);
      await expectLater(lib.importFont(Uint8List(100)), throwsA(isA<FontImportException>()));
    });
  });

  group('export embeds the chosen face', () {
    late Directory dir;
    late String blank;
    final requested = <Uri>{};
    setUpAll(() async {
      Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
      await pdfrxInitialize();
      dir = await Directory.systemTemp.createTemp('font_export');
      FontLibrary.instance = FontLibrary(
        manifest: manifest,
        bundle: FileBundle(),
        storage: () async => Directory('${dir.path}/lib'),
        fetch: fixtureFetcher(manifest, log: requested),
      );
      await FontLibrary.instance.load();
      final doc = pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.SizedBox()));
      blank = '${dir.path}/blank.pdf';
      File(blank).writeAsBytesSync(await doc.save());
    });

    // (label, family, weight, italic, text)
    final cases = [
      ('Montserrat SemiBold', 'Montserrat', 600, false, 'Quarterly Report 2026'),
      ('Lora Italic', 'Lora', 400, true, 'Signed with care'),
      ('Roboto Mono', 'Roboto Mono', 400, false, 'INV-0042 = 17.50'),
      ('Noto Naskh Arabic', 'Noto Naskh Arabic', 400, false, 'مرحبا بالعالم'),
      ('Liberation Serif Bold (bundled)', 'Liberation Serif', 700, false, 'Times compatible'),
    ];

    Future<String> export(List<TextItem> items, String name) async {
      final out = '${dir.path}/$name.pdf';
      File(out).writeAsBytesSync(await applyEdits(blank, items));
      return out;
    }

    test('family / weight / slant reach the PDF: embedded PostScript name and program are the face', () async {
      final items = [
        for (final (i, c) in cases.indexed) TextItem(page: 0, box: Rect.fromLTWH(60, 80.0 + i * 70, 400, 40), text: c.$5, size: 26, family: c.$2, weight: c.$3, italic: c.$4, bold: c.$3 >= 600),
      ];
      final out = await export(items, 'families');
      final objs = await readTextObjects(out, 0);
      for (final (i, c) in cases.indexed) {
        final face = FontLibrary.instance.family(c.$2)!.face(weight: c.$3, italic: c.$4);
        final o = objs.firstWhere((o) => (o.viewRect.center.dy - (80 + i * 70 + 20)).abs() < 30, orElse: () => throw StateError('no text for ${c.$1}'));
        expect(o.style.fontName, novaPsName(face.psName), reason: c.$1);
        expect(o.style.source!.embedded, isTrue, reason: c.$1);
        expect(o.style.source!.fontDataLength, face.bytes, reason: '${c.$1}: the whole face is embedded (renamed in place)');
        expect(o.style.size, closeTo(26, .01), reason: c.$1);
      }
      // The three downloadable faces came through the (fixture) download path; the bundled ones did not.
      expect(requested.length, 3);
    });

    test('glyphs render like a reference PDF set in the same face (render diff), and unlike another weight', () async {
      final scores = <String, double>{};
      for (final c in cases) {
        final face = FontLibrary.instance.family(c.$2)!.face(weight: c.$3, italic: c.$4);
        final bytes = await FontLibrary.instance.loadFace(face);
        final out = await export([
          TextItem(page: 0, box: const Rect.fromLTWH(60, 100, 460, 60), text: c.$5, size: 30, family: c.$2, weight: c.$3, italic: c.$4),
        ], 'r_${face.key.replaceAll(RegExp(r'\W'), '_')}');
        final ours = await inkPatch(out);
        final ref = await inkPatch(await referencePdf(dir, bytes, c.$5, rtl: c.$2.contains('Arabic')));
        scores[c.$1] = ncc(ours, ref);
        expect(scores[c.$1], greaterThan(.9), reason: '${c.$1}: ${scores[c.$1]}');
      }
      // Control: Montserrat SemiBold export vs a Montserrat Regular reference must score clearly lower.
      final regular = await FontLibrary.instance.loadFace(FontLibrary.instance.family('Montserrat')!.face());
      final ours = await inkPatch(await export([TextItem(page: 0, box: const Rect.fromLTWH(60, 100, 460, 60), text: cases[0].$5, size: 30, family: 'Montserrat', weight: 600)], 'ctl'));
      final control = ncc(ours, await inkPatch(await referencePdf(dir, regular, cases[0].$5)));
      debugPrintTimings('render NCC $scores, control (SemiBold vs Regular) $control');
      expect(control, lessThan(scores['Montserrat SemiBold']! - .05));
    });

    test('an imported TTF is usable for Add Text and embedded', () async {
      final fam = await FontLibrary.instance.importFont(File('assets/fonts/nova/Gelasio-BoldItalic.ttf').readAsBytesSync());
      final out = await export([TextItem(page: 0, box: const Rect.fromLTWH(60, 100, 400, 40), text: 'Custom font', size: 24, family: fam.name, weight: 700, italic: true)], 'custom');
      final o = (await readTextObjects(out, 0)).single;
      expect(o.style.fontName, novaPsName('Gelasio-BoldItalic'));
      expect(o.style.source!.fontDataLength, File('assets/fonts/nova/Gelasio-BoldItalic.ttf').lengthSync());
    });

    test('text the face cannot draw falls back to the default faces instead of empty boxes', () async {
      final out = await export([TextItem(page: 0, box: const Rect.fromLTWH(60, 100, 400, 40), text: 'سلام', size: 24, family: 'Montserrat', weight: 600)], 'fallback');
      final o = (await readTextObjects(out, 0)).single;
      expect(o.style.fontName, isNot(contains('Montserrat')));
      expect(o.style.fontName, contains('Naskh'));
    });

    test('centred and right-aligned runs sit on the measured width', () async {
      final out = await export([
        TextItem(page: 0, box: const Rect.fromLTWH(100, 100, 300, 40), text: 'Centre', size: 24, family: 'Montserrat', weight: 600, align: TextAlignKind.center),
        TextItem(page: 0, box: const Rect.fromLTWH(100, 200, 300, 40), text: 'Right', size: 24, family: 'Montserrat', weight: 600, align: TextAlignKind.right),
      ], 'align');
      final objs = await readTextObjects(out, 0);
      final centre = objs.firstWhere((o) => o.text.contains('Centre')).viewRect, right = objs.firstWhere((o) => o.text.contains('Right')).viewRect;
      // The ink: centred within its side bearings, the right end on the box edge (less the last glyph's side bearing).
      expect(centre.center.dx, closeTo(250, 2));
      expect(right.right, inInclusiveRange(397, 400.5));
    });
  });
}

void debugPrintTimings(String s) => stdout.writeln('[font_library_test] $s');

/// A PDF with [text] set by package:pdf in [font] (its own embedding and layout): the reference rendering.
Future<String> referencePdf(Directory dir, Uint8List font, String text, {bool rtl = false}) async {
  final f = pw.Font.ttf(ByteData.sublistView(font));
  final doc = pw.Document()
    ..addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (_) => pw.Padding(
          padding: const pw.EdgeInsets.only(left: 60, top: 60),
          child: pw.Text(
            text,
            style: pw.TextStyle(font: f, fontSize: 30, color: PdfColors.black),
            textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
          ),
        ),
      ),
    );
  final path = '${dir.path}/ref_${sha(font).substring(0, 8)}_${text.hashCode}.pdf';
  File(path).writeAsBytesSync(await doc.save());
  return path;
}

/// Darkness (0–1) of the page's ink, cropped to its bounding box (rendered at 144 dpi).
Future<Patch> inkPatch(String path) async {
  final doc = await PdfDocument.openFile(path);
  try {
    final r = await renderPageBgra(doc.pages[0], 144);
    var (x0, y0, x1, y1) = (r.width, r.height, -1, -1);
    double dark(int x, int y) {
      final o = (y * r.width + x) * 4;
      return 1 - (r.bgra[o] + r.bgra[o + 1] + r.bgra[o + 2]) / (3 * 255);
    }

    for (var y = 0; y < r.height; y++) {
      for (var x = 0; x < r.width; x++) {
        if (dark(x, y) > .3) (x0, y0, x1, y1) = (math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y));
      }
    }
    expect(x1, greaterThan(x0), reason: 'no ink in $path');
    final w = x1 - x0 + 1, h = y1 - y0 + 1;
    return (
      v: [
        for (var y = y0; y <= y1; y++)
          for (var x = x0; x <= x1; x++) dark(x, y),
      ],
      w: w,
      h: h,
    );
  } finally {
    await doc.dispose();
  }
}

typedef Patch = ({List<double> v, int w, int h});

/// Best normalised cross-correlation of two ink patches over shifts of up to 2 px (anti-aliasing / sub-pixel placement),
/// times a size penalty: another face or weight changes the ink box, so it scores low on both counts.
double ncc(Patch a, Patch b) {
  var best = 0.0;
  for (var dy = -2; dy <= 2; dy++) {
    for (var dx = -2; dx <= 2; dx++) {
      best = math.max(best, _ncc(a, b, dx, dy));
    }
  }
  return best * math.min(a.w, b.w) / math.max(a.w, b.w) * math.min(a.h, b.h) / math.max(a.h, b.h);
}

double _ncc(Patch a, Patch b, int dx, int dy) {
  // b shifted by (dx, dy) against a, over the common area.
  final x0 = math.max(0, -dx), y0 = math.max(0, -dy);
  final w = math.min(a.w, b.w - dx) - x0, h = math.min(a.h, b.h - dy) - y0;
  if (w <= 0 || h <= 0) return 0;
  double av(int x, int y) => a.v[(y + y0) * a.w + x + x0];
  double bv(int x, int y) => b.v[(y + y0 + dy) * b.w + x + x0 + dx];
  var ma = 0.0, mb = 0.0;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      ma += av(x, y);
      mb += bv(x, y);
    }
  }
  ma /= w * h;
  mb /= w * h;
  var sab = 0.0, saa = 0.0, sbb = 0.0;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final da = av(x, y) - ma, db = bv(x, y) - mb;
      sab += da * db;
      saa += da * da;
      sbb += db * db;
    }
  }
  return saa == 0 || sbb == 0 ? 0 : sab / math.sqrt(saa * sbb);
}
