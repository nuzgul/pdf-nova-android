/// Splits page text into speakable sentences as [start, end) offsets into [text], so the reader can
/// highlight exactly what is being spoken. Handles Latin and Arabic punctuation; long runs without
/// punctuation are cut at whitespace near [maxLen] (TTS engines reject very long utterances).
List<(int, int)> splitSentences(String text, {int maxLen = 280}) {
  final out = <(int, int)>[];
  // Sentence punctuation (not after a short section number like "14."), blank lines, and single line
  // breaks that end a short heading-like line before a capitalised/numbered line.
  final ends = <int>{
    for (final m in RegExp(r'(?<!(?:^|\s)\d{1,3})[.!?؟。…]+["”’)\]]*(?=\s)|\n{2,}').allMatches(text)) m.end,
    for (final m in RegExp(r'\n(?=\s*[A-Z0-9؀-ۿ])').allMatches(text))
      if (m.start - (text.lastIndexOf('\n', m.start - 1) + 1) < 50) m.end,
  }.toList()
    ..sort();
  var start = 0;
  void emit(int end) {
    // trim whitespace inside the span
    var s = start, e = end;
    while (s < e && _isSpace(text.codeUnitAt(s))) {
      s++;
    }
    while (e > s && _isSpace(text.codeUnitAt(e - 1))) {
      e--;
    }
    while (e - s > maxLen) {
      var cut = text.lastIndexOf(RegExp(r'\s'), s + maxLen);
      if (cut <= s) cut = s + maxLen;
      out.add((s, cut));
      s = cut;
      while (s < e && _isSpace(text.codeUnitAt(s))) {
        s++;
      }
    }
    if (e > s && text.substring(s, e).trim().isNotEmpty) out.add((s, e));
  }

  for (final e in ends) {
    emit(e);
    start = e;
  }
  emit(text.length);
  return out;
}

bool _isSpace(int c) => c == 0x20 || c == 0x0A || c == 0x0D || c == 0x09 || c == 0xA0;

/// BCP-47 tag for a sentence: Arabic script → ar, otherwise the preferred language.
String speechLanguageFor(String sentence, String preferred) => RegExp('[؀-ۿ]').hasMatch(sentence) ? 'ar' : preferred;
