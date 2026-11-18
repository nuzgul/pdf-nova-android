import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../errors/pdf_nova_failure.dart';
import '../pdf/scan_patch.dart' show minTilt, uprightBox;

export '../pdf/scan_patch.dart' show minTilt, unuprightBox, unuprightCorners, unuprightPoint, uprightBox, uprightPoint;

class OcrWord {
  const OcrWord(this.text, this.box, {this.upright});
  final String text;
  final Rect box; // image pixels, top-left origin
  final Rect? upright; // in its line's upright frame ([OcrLine.angle])
}

class OcrLine {
  const OcrLine(this.text, this.box, this.words, {this.rtl = false, this.confidence, this.turns = 0, this.angle, this.upright});
  final String text;
  final Rect box;
  final List<OcrWord> words;
  final bool rtl;
  final double? confidence; // 0..1 when the engine reports it (ML Kit)

  /// Quarter turns the image must be turned counter-clockwise for the line to read left to right (round 18: packaging
  /// photographed sideways): 1 = it reads downwards, 3 = upwards, 2 = upside down. [box] / word boxes stay the image's.
  final int turns;

  /// A line tilted off its quarter turn (round 18: packaging photographed at a slant): the direction it reads in
  /// (degrees, clockwise from the image's x axis, y down), and its box in its upright frame — the image turned by
  /// -[angle] about its origin ([uprightPoint]), where the line reads left to right; word boxes have theirs too.
  final double? angle;
  final Rect? upright;

  OcrLine scaled(double k) {
    Rect s(Rect r) => Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);
    Rect? su(Rect? r) => r == null ? null : s(r);
    return k == 1
        ? this
        : OcrLine(text, s(box), [for (final w in words) OcrWord(w.text, s(w.box), upright: su(w.upright))], rtl: rtl, confidence: confidence, turns: turns, angle: angle, upright: su(upright));
  }
}

/// [OcrLine.turns] from an engine's corner points (its text's top-left, top-right, …): which way the line reads.
int turnsOf(List<math.Point<int>> corners) {
  if (corners.length < 2) return 0;
  final dx = corners[1].x - corners[0].x, dy = corners[1].y - corners[0].y;
  if (dx.abs() >= dy.abs()) return dx >= 0 ? 0 : 2;
  return dy > 0 ? 1 : 3;
}

/// [OcrLine.angle] from an engine's corner points: null when the line reads within [minTilt] of a quarter turn.
double? tiltOf(List<math.Point<int>> corners) {
  if (corners.length < 2) return null;
  final a = math.atan2((corners[1].y - corners[0].y).toDouble(), (corners[1].x - corners[0].x).toDouble()) * 180 / math.pi;
  return ((a / 90).round() * 90 - a).abs() < minTilt ? null : a;
}

class OcrPage {
  const OcrPage(this.lines, {required this.engine, required this.language});
  final List<OcrLine> lines;
  final String engine; // mlkit-latin | tesseract | mlkit+tesseract
  final String language; // en, fr, es, de, it (Latin script) | ar

  String get text => lines.map((l) => l.text).join('\n');
  int get charCount => lines.fold(0, (s, l) => s + l.text.replaceAll(' ', '').length);
  bool get isEmpty => charCount == 0;

  /// The same reading with every box multiplied by [k] (another rendering of the page).
  OcrPage scaled(double k) => k == 1 ? this : OcrPage([for (final l in lines) l.scaled(k)], engine: engine, language: language);
}

/// The six PDF NOVA languages plus Automatic. English, French, Spanish, German and Italian are Latin script and are
/// read by ML Kit's Latin recognizer (one model covers them all; it has no per-language setting). Arabic is read by
/// Tesseract (ara+eng), since ML Kit has no Arabic model. Automatic reads with ML Kit and adds a Tesseract pass
/// when the page looks like another script (little text, or lines ML Kit itself is unsure of), keeping the
/// Arabic lines Tesseract finds and ML Kit's Latin lines elsewhere, so bilingual Arabic/French pages work.
enum OcrLanguage {
  auto,
  en,
  fr,
  ar,
  es,
  de,
  it;

  bool get latin => this != auto && this != ar;
}

abstract class OcrEngine {
  Future<OcrPage> recognize(String imagePath);
}

/// Google ML Kit on-device text recognition (Latin script: English, French, …). No network.
class MlKitLatinEngine implements OcrEngine {
  TextRecognizer? _recognizer;

  @override
  Future<OcrPage> recognize(String imagePath) async {
    final r = _recognizer ??= TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await r.processImage(InputImage.fromFilePath(imagePath));
      final lines = <OcrLine>[
        for (final b in result.blocks)
          for (final l in b.lines)
            () {
              final a = tiltOf(l.cornerPoints);
              Rect? up(List<math.Point<int>> c) => a == null || c.length < 4 ? null : uprightBox([for (final p in c) Offset(p.x.toDouble(), p.y.toDouble())], a);
              return OcrLine(
                l.text,
                l.boundingBox,
                [for (final e in l.elements) OcrWord(e.text, e.boundingBox, upright: up(e.cornerPoints))],
                confidence: l.confidence,
                turns: turnsOf(l.cornerPoints),
                angle: a == null || up(l.cornerPoints) == null ? null : a,
                upright: up(l.cornerPoints),
              );
            }(),
      ];
      final langs = {for (final b in result.blocks) ...b.recognizedLanguages};
      return OcrPage(
        lines,
        engine: 'mlkit-latin',
        language: const ['fr', 'es', 'de', 'it'].firstWhere(langs.contains, orElse: () => 'en'),
      );
    } catch (e) {
      throw PdfNovaFailure(FailureKind.ocrFailed, detail: e.runtimeType.toString());
    }
  }

  Future<void> close() async => _recognizer?.close();
}

/// Tesseract 4 via Tesseract4Android (MainActivity "pdfnova/tesseract"); tessdata_fast ara+eng bundled.
class TesseractEngine implements OcrEngine {
  TesseractEngine({this.language = 'ara+eng'});
  final String language;
  static const _ch = MethodChannel('pdfnova/tesseract');
  static Future<String>? _dataPath;

  /// Copies bundled traineddata to app storage once (Tesseract reads files, not assets).
  /// Written to a `.part` file then renamed, and checked against the asset's size: a copy cut short (app killed
  /// mid-write) used to stay forever and break OCR until the app's data was cleared. A failed copy is retried.
  static Future<String> _ensureData() => _dataPath ??= () async {
    final root = (await getApplicationSupportDirectory()).path;
    final dir = await Directory(p.join(root, 'tessdata')).create(recursive: true);
    for (final name in const ['ara.traineddata', 'eng.traineddata']) {
      final f = File(p.join(dir.path, name));
      final data = await rootBundle.load('assets/tessdata/$name');
      if (await f.exists() && await f.length() == data.lengthInBytes) continue;
      final part = File('${f.path}.part');
      await part.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
      await part.rename(f.path);
    }
    return root;
  }().catchError((Object e) {
    _dataPath = null;
    throw e;
  });

  @override
  Future<OcrPage> recognize(String imagePath) async {
    try {
      // The page may be read downscaled (see MainActivity): boxes come back in that image's pixels.
      final r = await _ch.invokeMapMethod<String, Object?>('hocr', {'imagePath': imagePath, 'dataPath': await _ensureData(), 'language': language});
      final scale = (r?['scale'] as num?)?.toDouble() ?? 1;
      return OcrPage([for (final l in parseHocr(r?['hocr'] as String? ?? '')) l.scaled(1 / scale)], engine: 'tesseract', language: 'ar');
    } catch (e) {
      throw PdfNovaFailure(FailureKind.ocrFailed, detail: e.runtimeType.toString());
    }
  }
}

final _bboxRe = RegExp(r'bbox (\d+) (\d+) (\d+) (\d+)');
final _confRe = RegExp(r'x_wconf (\d+)');
final _lineRe = RegExp(
  r"""<span class=['"]ocr_(?:line|header|caption|textfloat)['"][^>]*title=['"]([^'"]*)['"][^>]*>(.*?)</span>\s*(?=<span class=['"]ocr_(?:line|header|caption|textfloat)|</p>)""",
  dotAll: true,
);
final _wordRe = RegExp(r"""<span class=['"]ocrx_word['"][^>]*title=['"]([^'"]*)['"][^>]*>(.*?)</span>""", dotAll: true);
final _tagRe = RegExp(r'<[^>]+>');
final _arabicRe = RegExp('[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿]');

String _unescape(String s) =>
    s.replaceAll(_tagRe, '').replaceAll('&amp;', '&').replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&quot;', '"').replaceAll('&#39;', "'").replaceAll('&apos;', "'").trim();

Rect? _bbox(String title) {
  final m = _bboxRe.firstMatch(title);
  if (m == null) return null;
  double v(int i) => double.parse(m.group(i)!);
  return Rect.fromLTRB(v(1), v(2), v(3), v(4));
}

/// hOCR → lines/words (pure; unit tested).
List<OcrLine> parseHocr(String hocr) {
  final lines = <OcrLine>[];
  for (final lm in _lineRe.allMatches(hocr)) {
    final lineBox = _bbox(lm.group(1)!);
    if (lineBox == null) continue;
    final words = <OcrWord>[];
    final confs = <int>[];
    for (final wm in _wordRe.allMatches(lm.group(2)!)) {
      final box = _bbox(wm.group(1)!);
      final text = _unescape(wm.group(2)!);
      if (box != null && text.isNotEmpty) {
        words.add(OcrWord(text, box));
        if (_confRe.firstMatch(wm.group(1)!) case final m?) confs.add(int.parse(m.group(1)!));
      }
    }
    if (words.isEmpty) continue;
    final text = words.map((w) => w.text).join(' ');
    // Tesseract's word confidences (x_wconf, 0..100) averaged: the line's confidence, as ML Kit reports it.
    lines.add(OcrLine(text, lineBox, words, rtl: _arabicRe.hasMatch(text), confidence: confs.isEmpty ? null : confs.reduce((a, b) => a + b) / confs.length / 100));
  }
  return lines;
}

bool isArabicText(String s) => _arabicRe.hasMatch(s);

class OcrService {
  OcrService({OcrEngine? latin, OcrEngine? arabic}) : _latin = latin ?? MlKitLatinEngine(), _arabic = arabic ?? TesseractEngine();
  final OcrEngine _latin;
  final OcrEngine _arabic;

  /// Pages of PDFs this service has read, shared by every tool that uses it (see [OcrPageCache]).
  final cache = OcrPageCache();

  Future<OcrPage> recognize(String imagePath, OcrLanguage lang) async {
    if (lang == OcrLanguage.ar) return _arabic.recognize(imagePath);
    final latin = await _latin.recognize(imagePath);
    if (lang.latin) return OcrPage(latin.lines, engine: latin.engine, language: lang.name);
    // Automatic. ML Kit reads Arabic script as a few low-confidence Latin-looking lines, or not at all.
    if (!looksLikeOtherScript(latin)) return latin;
    return mergeAuto(latin, await _arabic.recognize(imagePath));
  }
}

/// ML Kit's result hints at a script it can't read: little text, or a good share of lines it is unsure of.
bool looksLikeOtherScript(OcrPage latin) {
  if (latin.charCount < 40) return true;
  final rated = latin.lines.where((l) => l.confidence != null).toList();
  if (rated.isEmpty) return false;
  return rated.where((l) => l.confidence! < .55).length >= rated.length * .2;
}

/// Tesseract lines below this confidence are guesses, not text: on the emulator a handwritten page came back as
/// "Arabic" lines at 0.29–0.39 and the stamp and photo of a coloured Latin page at 0.36–0.56, while printed Arabic
/// read at 0.66–0.92. In Automatic they neither replace ML Kit's lines nor count as the page's text.
const autoArabicMinConfidence = .6;

/// Automatic mode's merge: Tesseract's Arabic lines, plus ML Kit's lines that don't sit on one of them (the Latin
/// text of a bilingual page, read by the better Latin engine). Without Arabic lines, the richer result wins.
OcrPage mergeAuto(OcrPage latin, OcrPage arabic) {
  final trusted = OcrPage(
    [
      for (final l in arabic.lines)
        if ((l.confidence ?? 1) >= autoArabicMinConfidence) l,
    ],
    engine: arabic.engine,
    language: arabic.language,
  );
  final arLines = trusted.lines.where((l) => l.rtl && l.text.replaceAll(RegExp(r'[^؀-ۿ]'), '').length >= 2).toList();
  if (arLines.isEmpty) return trusted.charCount > latin.charCount ? trusted : latin;
  bool onArabic(OcrLine l) => arLines.any((a) {
    final i = a.box.intersect(l.box);
    return i.width > 0 && i.height > 0 && i.width * i.height >= l.box.width * l.box.height * .3;
  });
  final keep = [
    for (final l in latin.lines)
      if (!onArabic(l) && (l.confidence ?? 1) >= .55) l,
  ];
  final lines = [...arLines, ...keep]..sort((a, b) => a.box.top.compareTo(b.box.top));
  return OcrPage(lines, engine: keep.isEmpty ? 'tesseract' : 'mlkit+tesseract', language: 'ar');
}

OcrLanguage ocrLanguageFromSetting(String code) => OcrLanguage.values.where((e) => e.name == code).firstOrNull ?? OcrLanguage.auto;

/// Bump when an engine, its model or the page pre-processing changes: readings of an older engine are not reused.
const ocrEngineVersion = 'mlkit-latin-0.17|tess4-ara+eng-fast|r7'; // r7: lines keep their turns (round 18)

/// A cached reading of one PDF page: [ocr] in the pixels of the image that was read, [pxToPt] from those pixels to
/// view points, and how the page was rendered for it.
typedef CachedOcr = ({OcrPage ocr, double pxToPt, double dpi, bool enhance});

/// Recognition results per document content (SHA-1 of the file), page, language and [ocrEngineVersion]: a page is
/// read once and reused by Searchable PDF, OCR Text, Edit Text, AI, Read Aloud and conversions. An edited or replaced
/// file has another hash, so a stale reading is never reused. Kept in memory and, once [diskDir] is set (start-up),
/// on disk too — one small JSON per page reading — so leaving the editor or restarting the app never asks for the same
/// OCR again (round 18, owner: "OCR once").
class OcrPageCache {
  OcrPageCache({this.maxPages = 400, Directory? dir}) : _dir = dir;
  final int maxPages;
  final Directory? _dir;
  final _pages = <String, CachedOcr>{}; // insertion-ordered: least recently used first

  /// The app's reading store (app support dir), set by bootstrap; null in tests unless a cache is given its own.
  static Directory? diskDir;
  Directory? get _disk => _dir ?? diskDir;
  int _writes = 0;
  final _hashes = <String, Future<String>>{};
  int hits = 0, misses = 0;

  /// SHA-1 of the file's bytes (in an isolate), computed once per path, size and modification time.
  Future<String> docHash(String path) {
    final st = File(path).statSync();
    final key = '$path|${st.size}|${st.modified.microsecondsSinceEpoch}';
    if (_hashes.length > 64) _hashes.clear();
    return _hashes[key] ??= Isolate.run(() => sha1.convert(File(path).readAsBytesSync()).toString());
  }

  static String _key(String hash, int page, OcrLanguage lang, bool enhance) => '$hash|$page|${lang.name}|$ocrEngineVersion|${enhance ? 'e' : 'p'}';

  File? _file(String key) {
    final d = _disk;
    return d == null ? null : File(p.join(d.path, '${sha1.convert(utf8.encode(key))}.json'));
  }

  /// The language some reading of [page] was made in (memory, then disk), so a reopened page is restored in it.
  OcrLanguage? languageOf(String hash, int page) {
    for (final lang in OcrLanguage.values) {
      for (final e in [false, true]) {
        final key = _key(hash, page, lang, e);
        if (_pages.containsKey(key) || (_file(key)?.existsSync() ?? false)) return lang;
      }
    }
    return null;
  }

  CachedOcr? _load(String key) {
    try {
      final f = _file(key);
      if (f == null || !f.existsSync()) return null;
      final j = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      Rect r(List<dynamic> v) => Rect.fromLTRB((v[0] as num).toDouble(), (v[1] as num).toDouble(), (v[2] as num).toDouble(), (v[3] as num).toDouble());
      final lines = [
        for (final l in j['lines'] as List<dynamic>)
          OcrLine(
            l['t'] as String,
            r(l['b'] as List<dynamic>),
            [for (final w in l['w'] as List<dynamic>) OcrWord(w[0] as String, r((w as List<dynamic>).sublist(1)), upright: w.length >= 9 ? r(w.sublist(5)) : null)],
            rtl: l['r'] == true,
            confidence: (l['c'] as num?)?.toDouble(),
            turns: (l['q'] as num?)?.toInt() ?? 0,
            angle: (l['a'] as num?)?.toDouble(),
            upright: l['u'] == null ? null : r(l['u'] as List<dynamic>),
          ),
      ];
      final reading = (ocr: OcrPage(lines, engine: j['engine'] as String, language: j['language'] as String), pxToPt: (j['pxToPt'] as num).toDouble(), dpi: (j['dpi'] as num).toDouble(), enhance: j['enhance'] == true);
      _pages[key] = reading;
      return reading;
    } catch (_) {
      return null; // a damaged entry is a miss
    }
  }

  Future<void> _save(String key, CachedOcr c) async {
    final f = _file(key);
    if (f == null) return;
    try {
      List<double> r(Rect b) => [b.left, b.top, b.right, b.bottom];
      await f.parent.create(recursive: true);
      await f.writeAsString(
        jsonEncode({
          'engine': c.ocr.engine,
          'language': c.ocr.language,
          'pxToPt': c.pxToPt,
          'dpi': c.dpi,
          'enhance': c.enhance,
          'lines': [
            for (final l in c.ocr.lines)
              {
                't': l.text,
                'b': r(l.box),
                'r': l.rtl,
                'c': l.confidence,
                'q': l.turns,
                'a': ?l.angle,
                'u': ?(l.upright == null ? null : r(l.upright!)),
                'w': [
                  for (final w in l.words) [w.text, ...r(w.box), ...?(w.upright == null ? null : r(w.upright!))],
                ],
              },
          ],
        }),
      );
      // ponytail: bounded by count (a reading is a few KB); oldest third dropped past 3000 files.
      if (++_writes % 50 == 0) {
        final all = f.parent.listSync().whereType<File>().toList();
        if (all.length > 3000) {
          all.sort((a, b) => a.statSync().modified.compareTo(b.statSync().modified));
          for (final old in all.take(1000)) {
            old.deleteSync();
          }
        }
      }
    } catch (_) {
      // Storage full or gone: the reading stays in memory for this session.
    }
  }

  /// A reading of [page] made at [dpi] or more; [enhance] null = with or without the contrast clean-up.
  CachedOcr? get(String hash, int page, OcrLanguage lang, {required double dpi, bool? enhance}) {
    for (final e in [
      ?enhance,
      if (enhance == null) ...[false, true],
    ]) {
      final key = _key(hash, page, lang, e);
      final hit = _pages.remove(key) ?? _load(key);
      if (hit == null) continue;
      _pages.remove(key);
      _pages[key] = hit; // most recently used last
      if (hit.dpi >= dpi) {
        hits++;
        return hit;
      }
    }
    misses++;
    return null;
  }

  void put(String hash, int page, OcrLanguage lang, CachedOcr reading) {
    final key = _key(hash, page, lang, reading.enhance);
    _pages[key] = reading;
    unawaited(_save(key, reading));
    while (_pages.length > maxPages) {
      _pages.remove(_pages.keys.first);
    }
  }
}
