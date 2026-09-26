import 'dart:io';

import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../errors/paperly_failure.dart';

class OcrWord {
  const OcrWord(this.text, this.box);
  final String text;
  final Rect box; // image pixels, top-left origin
}

class OcrLine {
  const OcrLine(this.text, this.box, this.words, {this.rtl = false, this.confidence});
  final String text;
  final Rect box;
  final List<OcrWord> words;
  final bool rtl;
  final double? confidence; // 0..1 when the engine reports it (ML Kit)

  OcrLine scaled(double k) {
    Rect s(Rect r) => Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);
    return k == 1 ? this : OcrLine(text, s(box), [for (final w in words) OcrWord(w.text, s(w.box))], rtl: rtl, confidence: confidence);
  }
}

class OcrPage {
  const OcrPage(this.lines, {required this.engine, required this.language});
  final List<OcrLine> lines;
  final String engine; // mlkit-latin | tesseract | mlkit+tesseract
  final String language; // en, fr, es, de, it (Latin script) | ar

  String get text => lines.map((l) => l.text).join('\n');
  int get charCount => lines.fold(0, (s, l) => s + l.text.replaceAll(' ', '').length);
  bool get isEmpty => charCount == 0;
}

/// The six Paperly languages plus Automatic. English, French, Spanish, German and Italian are Latin script and are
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
          for (final l in b.lines) OcrLine(l.text, l.boundingBox, [for (final e in l.elements) OcrWord(e.text, e.boundingBox)], confidence: l.confidence),
      ];
      final langs = {for (final b in result.blocks) ...b.recognizedLanguages};
      return OcrPage(
        lines,
        engine: 'mlkit-latin',
        language: const ['fr', 'es', 'de', 'it'].firstWhere(langs.contains, orElse: () => 'en'),
      );
    } catch (e) {
      throw PaperlyFailure(FailureKind.ocrFailed, detail: e.runtimeType.toString());
    }
  }

  Future<void> close() async => _recognizer?.close();
}

/// Tesseract 4 via Tesseract4Android (MainActivity "paperly/tesseract"); tessdata_fast ara+eng bundled.
class TesseractEngine implements OcrEngine {
  TesseractEngine({this.language = 'ara+eng'});
  final String language;
  static const _ch = MethodChannel('paperly/tesseract');
  static Future<String>? _dataPath;

  /// Copies bundled traineddata to app storage once (Tesseract reads files, not assets).
  static Future<String> _ensureData() => _dataPath ??= () async {
    final root = (await getApplicationSupportDirectory()).path;
    final dir = await Directory(p.join(root, 'tessdata')).create(recursive: true);
    for (final name in const ['ara.traineddata', 'eng.traineddata']) {
      final f = File(p.join(dir.path, name));
      if (!await f.exists()) {
        final data = await rootBundle.load('assets/tessdata/$name');
        await f.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
      }
    }
    return root;
  }();

  @override
  Future<OcrPage> recognize(String imagePath) async {
    try {
      // The page may be read downscaled (see MainActivity): boxes come back in that image's pixels.
      final r = await _ch.invokeMapMethod<String, Object?>('hocr', {'imagePath': imagePath, 'dataPath': await _ensureData(), 'language': language});
      final scale = (r?['scale'] as num?)?.toDouble() ?? 1;
      return OcrPage([for (final l in parseHocr(r?['hocr'] as String? ?? '')) l.scaled(1 / scale)], engine: 'tesseract', language: 'ar');
    } catch (e) {
      throw PaperlyFailure(FailureKind.ocrFailed, detail: e.runtimeType.toString());
    }
  }
}

final _bboxRe = RegExp(r'bbox (\d+) (\d+) (\d+) (\d+)');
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
    for (final wm in _wordRe.allMatches(lm.group(2)!)) {
      final box = _bbox(wm.group(1)!);
      final text = _unescape(wm.group(2)!);
      if (box != null && text.isNotEmpty) words.add(OcrWord(text, box));
    }
    if (words.isEmpty) continue;
    final text = words.map((w) => w.text).join(' ');
    lines.add(OcrLine(text, lineBox, words, rtl: _arabicRe.hasMatch(text)));
  }
  return lines;
}

bool isArabicText(String s) => _arabicRe.hasMatch(s);

class OcrService {
  OcrService({OcrEngine? latin, OcrEngine? arabic}) : _latin = latin ?? MlKitLatinEngine(), _arabic = arabic ?? TesseractEngine();
  final OcrEngine _latin;
  final OcrEngine _arabic;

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

/// Automatic mode's merge: Tesseract's Arabic lines, plus ML Kit's lines that don't sit on one of them (the Latin
/// text of a bilingual page, read by the better Latin engine). Without Arabic lines, the richer result wins.
OcrPage mergeAuto(OcrPage latin, OcrPage arabic) {
  final arLines = arabic.lines.where((l) => l.rtl && l.text.replaceAll(RegExp(r'[^؀-ۿ]'), '').length >= 2).toList();
  if (arLines.isEmpty) return arabic.charCount > latin.charCount ? arabic : latin;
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
