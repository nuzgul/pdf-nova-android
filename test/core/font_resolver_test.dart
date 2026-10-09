// FontResolver (owner, round 11 items 3 / 6): identity normalisation, the weight rule, what an embedded program says
// about itself, and the face plan order — pure Dart, no PDFium.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/fonts/bundled_fonts.dart';
import 'package:pdf_nova/core/fonts/font_resolver.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart';

Uint8List ttf(String name) => File('assets/fonts/nova/$name').readAsBytesSync();

void main() {
  late BundledFonts reg;
  setUpAll(() => reg = BundledFonts.fromJson(File(bundledFontsManifest).readAsStringSync()));

  test('normalised identity of the names the owner listed', () {
    expect(normalizeFontName('ABCDEE+ArialMT'), (family: 'Arial', bold: false, italic: false, weightHint: null));
    expect(normalizeFontName('ABCDEE+Arial-BoldMT'), (family: 'Arial', bold: true, italic: false, weightHint: 700));
    expect(normalizeFontName('Calibri'), (family: 'Calibri', bold: false, italic: false, weightHint: null));
    expect(normalizeFontName('Calibri-Bold'), (family: 'Calibri', bold: true, italic: false, weightHint: 700));
    expect(normalizeFontName('HelveticaNeue'), (family: 'Helvetica Neue', bold: false, italic: false, weightHint: null));
    expect(normalizeFontName('TimesNewRomanPSMT'), (family: 'Times New Roman', bold: false, italic: false, weightHint: null));
    expect(normalizeFontName('Roboto-Regular'), (family: 'Roboto', bold: false, italic: false, weightHint: 400));
    expect(normalizeFontName('NotoNaskhArabic-Regular'), (family: 'Noto Naskh Arabic', bold: false, italic: false, weightHint: 400));
    expect(normalizeFontName('OpenSans-SemiBoldItalic'), (family: 'Open Sans', bold: true, italic: true, weightHint: 600));
    expect(normalizeFontName('Calibri-Light'), (family: 'Calibri', bold: false, italic: false, weightHint: 300));
    expect(normalizeFontName('NvCarlitoRegula').family, 'Carlito', reason: 'a face PDF NOVA embedded under its Nova name');
  });

  test('weight: the name token, then the program, then ForceBold; StemV only tells bold from regular', () {
    expect(resolveWeight('Arial-BoldMT', stemWeight: 690), 700);
    expect(resolveWeight('Calibri-Light', weightClass: 300), 300);
    expect(resolveWeight('ArialMT', stemWeight: 200), 400, reason: 'Word writes StemV 40 for regular Arial: PDFium says 200, which is not Light');
    expect(resolveWeight('Calibri', stemWeight: 300), 400);
    expect(resolveWeight('Calibri', weightClass: 400, stemWeight: 300), 400);
    expect(resolveWeight('SomeFont', weightClass: 600), 600);
    expect(resolveWeight('SomeFont', weightClass: 640), 600);
    expect(resolveWeight('SomeFont', flags: 1 << 18), 700);
    expect(resolveWeight('SomeFont', stemWeight: 690), 700);
    expect(resolveWeight('SomeFont'), 400);
  });

  test('sfnt facts: OS/2 weight / slant / fsType and the glyphs the program really draws', () {
    final bold = SfntFacts.parse(ttf('LiberationSans-Bold.ttf'))!;
    expect([bold.weightClass, bold.italic, bold.fsType], [700, false, 0]);
    final italic = SfntFacts.parse(ttf('LiberationSerif-Italic.ttf'))!;
    expect([italic.weightClass, italic.italic], [400, true]);
    final regular = SfntFacts.parse(ttf('Carlito-Regular.ttf'))!;
    expect(regular.hasGlyph('A'.runes.first), isTrue);
    expect(regular.hasGlyph('é'.runes.first), isTrue);
    expect(regular.hasGlyph(0x0627), isFalse, reason: 'the Latin subset has no Arabic alef');
    expect(regular.hasGlyph(0x4E2D), isFalse);
    expect(regular.glyphs!.length, greaterThan(300));
    expect(SfntFacts.parse(Uint8List.fromList([1, 0, 0, 0, 0])), isNull, reason: 'too short');
    expect(SfntFacts.parse(Uint8List.fromList(List.filled(64, 0x25))), isNull, reason: 'not an sfnt');
  });

  test('reachable Arabic forms: an isolated form whose glyph the font shares with the base letter is set as the base letter', () {
    final naskh = SfntFacts.parse(File('assets/fonts/NotoNaskhArabic-Regular.ttf').readAsBytesSync())!;
    expect(naskh.arabicGids, isNotNull);
    expect(naskh.arabicGids![0xFEED], naskh.arabicGids![0x0648], reason: 'isolated waw = base waw glyph in Noto Naskh');
    // جدول shaped: jeem initial FE9F, dal final FEAA, waw isolated FEED, lam isolated FEDD.
    final shaped = '\u{FE9F}\u{FEAA}\u{FEED}\u{FEDD}';
    expect(naskh.reachableForms(shaped), '\u{FE9F}\u{FEAA}\u{0648}\u{0644}', reason: 'unique glyphs keep their form, shared ones become the base letter');
    expect(naskh.reachableForms('abc 123'), 'abc 123');
    expect(SfntFacts(glyphs: const {}).reachableForms(shaped), shaped, reason: 'no cmap knowledge: unchanged');
  });

  PdfFontDescriptor style({String baseFont = 'ArialMT', String family = 'Arial', String cls = 'sans', bool bold = false, bool italic = false, int weight = 400, bool embedded = true, int handle = 1, int fsType = 0}) =>
      PdfFontDescriptor(baseFont: baseFont, family: family, genericClass: cls, bold: bold, italic: italic, weight: weight, embedded: embedded, fontHandle: handle, fsType: fsType, size: 11, effectiveSize: 11);

  test('plan: an embedded program with the glyphs is re-set in place (EXACT) before anything else', () {
    final plan = planFaces(style(), 'Invoice 4917', bold: false, italic: false, allowOwn: true, ownCovers: true, registry: reg);
    expect(plan.first.source, FaceSource.own);
    expect([plan.first.match, plan.first.notice], [FontMatch.exact, FontNotice.reusedEmbedded]);
    expect(plan.first.reason, contains('re-set in place'));
  });

  test('plan: an embedded Arial subset lacking a glyph goes to the bundled twin (MATCHED) before the viewer-dependent standard Helvetica', () {
    final plan = planFaces(style(), 'Zqx', bold: false, italic: false, allowOwn: true, ownCovers: false, registry: reg);
    expect(plan.map((c) => c.source).toList(), [FaceSource.bundled, FaceSource.nearest, FaceSource.standard, FaceSource.script].where((s) => plan.any((c) => c.source == s)).toList());
    expect(plan.first.family, 'Liberation Sans');
    expect([plan.first.match, plan.first.notice], [FontMatch.metricCompatible, FontNotice.metricCompatible]);
    expect(plan.first.reason, contains('same advance widths'));
    final std = plan.firstWhere((c) => c.source == FaceSource.standard);
    expect([std.standardName, std.match], ['Helvetica', FontMatch.fallback]);
    expect(plan.last.family, 'Inter', reason: 'Inter only as the last resort');
  });

  test('plan: a NON-embedded Helvetica asked for bold gets the standard Helvetica-Bold (same family, EXACT)', () {
    final plan = planFaces(style(baseFont: 'Helvetica', family: 'Helvetica', embedded: false), 'Total', bold: true, italic: false, allowOwn: false, ownCovers: false, registry: reg);
    expect(plan.first.source, FaceSource.standard);
    expect([plan.first.standardName, plan.first.match, plan.first.notice], ['Helvetica-Bold', FontMatch.exact, FontNotice.none]);
  });

  test('plan: Calibri / Cambria / Georgia / Times New Roman / Courier New map to their metric twins', () {
    String twin(String base, String fam, String cls) => planFaces(style(baseFont: base, family: fam, cls: cls), 'Zqx', bold: false, italic: false, allowOwn: true, ownCovers: false, registry: reg).first.family;
    expect(twin('Calibri', 'Calibri', 'sans'), 'Carlito');
    expect(twin('Cambria', 'Cambria', 'serif'), 'Caladea');
    expect(twin('Georgia-Bold', 'Georgia', 'serif'), 'Gelasio');
    expect(twin('TimesNewRomanPSMT', 'Times New Roman', 'serif'), 'Liberation Serif');
    expect(twin('CourierNewPSMT', 'Courier New', 'mono'), 'Liberation Mono');
  });

  test('plan: a full face of the same family from the font library beats the metric twin', () {
    final lib = [(family: 'Calibri', weight: 400, italic: false, key: 'lib/calibri.ttf'), (family: 'Calibri', weight: 700, italic: false, key: 'lib/calibri-b.ttf')];
    final plan = planFaces(style(baseFont: 'Calibri', family: 'Calibri'), 'Zqx', bold: false, italic: false, allowOwn: true, ownCovers: false, registry: reg, library: lib);
    expect([plan.first.source, plan.first.key, plan.first.match, plan.first.notice], [FaceSource.library, 'lib/calibri.ttf', FontMatch.exact, FontNotice.sameFamily]);
    expect(plan[1].family, 'Carlito');
  });

  test('plan: an unknown family falls back to the nearest bundled face of its class, tagged FALLBACK', () {
    final plan = planFaces(style(baseFont: 'Garamond-Italic', family: 'Garamond', cls: 'serif', italic: true), 'Zqx', bold: false, italic: true, allowOwn: true, ownCovers: false, registry: reg);
    expect(plan.first.source, FaceSource.nearest);
    expect([plan.first.match, plan.first.notice], [FontMatch.fallback, FontNotice.nearestFallback]);
    expect(reg.resolve(family: plan.first.family)!.serif, isTrue);
    expect(plan.first.italic, isTrue, reason: 'a real italic face, not a slanted upright one');
  });

  test('plan: upright Inter keeps the shipped Inter; Arabic goes to Noto Naskh (shaped); a Naskh line keeps Naskh for digits', () {
    expect(planFaces(style(baseFont: 'Inter-Regular', family: 'Inter'), 'Zqx', bold: false, italic: false, allowOwn: true, ownCovers: false, registry: reg).first.family, 'Inter');
    final ar = planFaces(style(), 'فاتورة', bold: false, italic: false, allowOwn: true, ownCovers: true, registry: reg);
    expect([ar.single.family, ar.single.shape, ar.single.match], ['Noto Naskh Arabic', true, FontMatch.fallback]);
    final digits = planFaces(style(baseFont: 'NotoNaskhArabic-Regular', family: 'Noto Naskh Arabic'), '7777', bold: false, italic: false, allowOwn: true, ownCovers: false, registry: reg);
    expect([digits.first.family, digits.first.match], ['Noto Naskh Arabic', FontMatch.exact]);
  });

  test('plan: a restricted-licence program is never re-set; text outside the Latin subsets skips the registry', () {
    expect(planFaces(style(fsType: 2), 'Hi', bold: false, italic: false, allowOwn: true, ownCovers: true, registry: reg).first.source, isNot(FaceSource.own));
    final cjk = planFaces(style(), '中文', bold: false, italic: false, allowOwn: true, ownCovers: false, registry: reg);
    expect(cjk.map((c) => c.source), isNot(contains(FaceSource.bundled)));
  });
}
