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
  const OcrLine(this.text, this.box, this.words, {this.rtl = false});
  final String text;
  final Rect box;
  final List<OcrWord> words;
  final bool rtl;
}

class OcrPage {
  const OcrPage(this.lines, {required this.engine, required this.language});
  final List<OcrLine> lines;
  final String engine; // mlkit-latin | tesseract
  final String language; // en/fr (latin) | ar

  String get text => lines.map((l) => l.text).join('\n');
  int get charCount => lines.fold(0, (s, l) => s + l.text.replaceAll(' ', '').length);
  bool get isEmpty => charCount == 0;
}

/// Language options exposed in the UI. 'auto' tries Latin (ML Kit) first and falls back to Arabic
/// (Tesseract) when the Latin pass finds little text — Arabic is not supported by ML Kit.
enum OcrLanguage { auto, en, fr, ar }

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
            OcrLine(l.text, l.boundingBox, [for (final e in l.elements) OcrWord(e.text, e.boundingBox)]),
      ];
      final langs = {for (final b in result.blocks) ...b.recognizedLanguages};
      return OcrPage(lines, engine: 'mlkit-latin', language: langs.contains('fr') ? 'fr' : 'en');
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
      final hocr = await _ch.invokeMethod<String>('hocr', {'imagePath': imagePath, 'dataPath': await _ensureData(), 'language': language});
      return OcrPage(parseHocr(hocr ?? ''), engine: 'tesseract', language: 'ar');
    } catch (e) {
      throw PaperlyFailure(FailureKind.ocrFailed, detail: e.runtimeType.toString());
    }
  }
}

final _bboxRe = RegExp(r'bbox (\d+) (\d+) (\d+) (\d+)');
final _lineRe = RegExp(r"""<span class=['"]ocr_(?:line|header|caption|textfloat)['"][^>]*title=['"]([^'"]*)['"][^>]*>(.*?)</span>\s*(?=<span class=['"]ocr_(?:line|header|caption|textfloat)|</p>)""", dotAll: true);
final _wordRe = RegExp(r"""<span class=['"]ocrx_word['"][^>]*title=['"]([^'"]*)['"][^>]*>(.*?)</span>""", dotAll: true);
final _tagRe = RegExp(r'<[^>]+>');
final _arabicRe = RegExp('[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿]');

String _unescape(String s) => s
    .replaceAll(_tagRe, '')
    .replaceAll('&amp;', '&')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&apos;', "'")
    .trim();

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
  OcrService({OcrEngine? latin, OcrEngine? arabic})
      : _latin = latin ?? MlKitLatinEngine(),
        _arabic = arabic ?? TesseractEngine();
  final OcrEngine _latin;
  final OcrEngine _arabic;

  Future<OcrPage> recognize(String imagePath, OcrLanguage lang) async {
    switch (lang) {
      case OcrLanguage.ar:
        return _arabic.recognize(imagePath);
      case OcrLanguage.en:
      case OcrLanguage.fr:
        return _latin.recognize(imagePath);
      case OcrLanguage.auto:
        final latin = await _latin.recognize(imagePath);
        // ML Kit returns little or nothing for Arabic script; fall back to Tesseract then keep the richer result.
        if (latin.charCount >= 40) return latin;
        final ar = await _arabic.recognize(imagePath);
        return ar.charCount > latin.charCount ? ar : latin;
    }
  }
}

OcrLanguage ocrLanguageFromSetting(String code) => OcrLanguage.values.where((e) => e.name == code).firstOrNull ?? OcrLanguage.auto;
