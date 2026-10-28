import 'package:google_mlkit_translation/google_mlkit_translation.dart';

/// On-device translation (Google ML Kit): the text never leaves the phone. Each language needs its model
/// (about 30 MB, downloaded once, reused afterwards, deletable); English is built in.
class OfflineTranslation {
  OfflineTranslation({OnDeviceTranslatorModelManager? models}) : _models = models ?? OnDeviceTranslatorModelManager();
  final OnDeviceTranslatorModelManager _models;

  /// PDF NOVA's six languages.
  static const languages = ['en', 'fr', 'ar', 'es', 'de', 'it'];

  static TranslateLanguage language(String code) => TranslateLanguage.values.firstWhere((t) => t.bcpCode == code, orElse: () => TranslateLanguage.english);

  Future<bool> isDownloaded(String code) => code == 'en' ? Future.value(true) : _models.isModelDownloaded(language(code).bcpCode);

  /// Downloads a language model (any network unless [wifiOnly]); true when it is ready.
  Future<bool> download(String code, {bool wifiOnly = false}) => _models.downloadModel(language(code).bcpCode, isWifiRequired: wifiOnly);

  Future<bool> delete(String code) => code == 'en' ? Future.value(false) : _models.deleteModel(language(code).bcpCode);

  /// Models still missing to translate [from] → [to].
  Future<List<String>> missing(String from, String to) async => [
    for (final c in {from, to})
      if (!await isDownloaded(c)) c,
  ];

  /// Translates [text] on the device, paragraph by paragraph (progress through [onProgress]).
  Future<String> translate(String text, {required String from, required String to, void Function(int done, int total)? onProgress}) async {
    if (from == to) return text;
    final parts = splitForTranslation(text);
    final t = OnDeviceTranslator(sourceLanguage: language(from), targetLanguage: language(to));
    try {
      final out = StringBuffer();
      for (var i = 0; i < parts.length; i++) {
        final (piece, sep) = parts[i];
        out
          ..write(piece.trim().isEmpty ? piece : await t.translateText(piece))
          ..write(sep);
        onProgress?.call(i + 1, parts.length);
      }
      return out.toString();
    } finally {
      await t.close();
    }
  }

  /// Each of [texts] translated on the device with one engine (round 20, the paragraphs of "Preserve exact layout"),
  /// in order; a long one in pieces ([splitForTranslation]). Progress per text.
  Future<List<String>> translateAll(List<String> texts, {required String from, required String to, void Function(int done, int total)? onProgress}) async {
    if (from == to) return texts;
    final t = OnDeviceTranslator(sourceLanguage: language(from), targetLanguage: language(to));
    try {
      final out = <String>[];
      for (var i = 0; i < texts.length; i++) {
        final b = StringBuffer();
        for (final (piece, sep) in splitForTranslation(texts[i])) {
          b
            ..write(piece.trim().isEmpty ? piece : await t.translateText(piece))
            ..write(sep);
        }
        out.add(b.toString());
        onProgress?.call(i + 1, texts.length);
      }
      return out;
    } finally {
      await t.close();
    }
  }
}

/// [text] cut at paragraph breaks into pieces of at most [max] characters (long paragraphs at sentence ends),
/// each with the separator that followed it, so the translation keeps the layout of paragraphs.
List<(String, String)> splitForTranslation(String text, {int max = 1500}) {
  final out = <(String, String)>[];
  final re = RegExp(r'\n\s*\n');
  var start = 0;
  for (final m in [...re.allMatches(text), null]) {
    final end = m?.start ?? text.length;
    final para = text.substring(start, end);
    final sep = m == null ? '' : m.group(0)!;
    if (para.length <= max) {
      out.add((para, sep));
    } else {
      // Long paragraph: sentence by sentence, packed up to [max].
      final sentences = RegExp(r'[^.!?؟。]+[.!?؟。]*\s*').allMatches(para).map((s) => s.group(0)!).toList();
      var buf = StringBuffer();
      for (final s in sentences) {
        if (buf.length + s.length > max && buf.isNotEmpty) {
          out.add((buf.toString(), ''));
          buf = StringBuffer();
        }
        buf.write(s);
      }
      out.add((buf.toString(), sep));
    }
    start = m?.end ?? text.length;
  }
  return out;
}
