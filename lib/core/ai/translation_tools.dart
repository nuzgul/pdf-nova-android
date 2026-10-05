/// On-device helpers around cloud translation: source-language guess, glossary / entity locking, and pairing the
/// paragraphs of a text with its translation for bilingual output.
library;

const _stopwords = {
  'en': {'the', 'and', 'of', 'to', 'is', 'in', 'that', 'for', 'with', 'this', 'are', 'be', 'shall', 'on'},
  'fr': {'le', 'la', 'les', 'et', 'des', 'du', 'est', 'une', 'pour', 'dans', 'que', 'qui', 'sur', 'au'},
  'es': {'el', 'los', 'las', 'y', 'del', 'es', 'una', 'para', 'en', 'que', 'por', 'con', 'se', 'al'},
  'de': {'der', 'die', 'das', 'und', 'ist', 'ein', 'eine', 'für', 'mit', 'nicht', 'den', 'von', 'zu', 'auf'},
  'it': {'il', 'gli', 'della', 'che', 'per', 'una', 'sono', 'con', 'del', 'non', 'nel', 'alla', 'di', 'è'},
};

/// The likely language of [text] among en/fr/ar/es/de/it, or null when there is too little text to tell.
String? detectLanguage(String text) {
  final arabic = RegExp('[؀-ۿ]').allMatches(text).length;
  final latin = RegExp('[A-Za-zÀ-ÿ]').allMatches(text).length;
  if (arabic > 20 && arabic >= latin) return 'ar';
  final words = RegExp(r'[a-zà-ÿ]+').allMatches(text.toLowerCase()).map((m) => m.group(0)!).take(4000).toList();
  if (words.length < 5) return null;
  String? best;
  var bestScore = 0;
  for (final e in _stopwords.entries) {
    final score = words.where(e.value.contains).length;
    if (score > bestScore) {
      best = e.key;
      bestScore = score;
    }
  }
  return bestScore >= 2 ? best : null;
}

/// Emails, links and amounts with a currency are always kept as written.
final _entities = RegExp(r'[\w.+-]+@[\w-]+\.[\w.]+|https?://\S+|www\.\S+|[$€£¥]\s?\d[\d.,\s]*\d|\d[\d.,\s]*\d\s?(?:USD|EUR|GBP|TND|MAD|CHF)\b');

/// Replaces [terms] (case-sensitive, whole occurrences) and detected entities with `[[n]]` tokens the model keeps
/// unchanged; [unlockTerms] puts the originals back.
({String text, List<String> locked}) lockTerms(String text, Iterable<String> terms) {
  final locked = <String>[];
  String token(String original) {
    var i = locked.indexOf(original);
    if (i < 0) {
      locked.add(original);
      i = locked.length - 1;
    }
    return '[[${i + 1}]]';
  }

  var out = text.replaceAllMapped(_entities, (m) => token(m.group(0)!));
  final sorted = terms.map((t) => t.trim()).where((t) => t.length > 1).toSet().toList()..sort((a, b) => b.length.compareTo(a.length));
  for (final t in sorted) {
    out = out.replaceAllMapped(RegExp('(?<![\\w])${RegExp.escape(t)}(?![\\w])'), (m) => token(m.group(0)!));
  }
  return (text: out, locked: locked);
}

String unlockTerms(String text, List<String> locked) => text.replaceAllMapped(RegExp(r'\[\[\s*(\d+)\s*\]\]'), (m) {
  final i = int.parse(m.group(1)!) - 1;
  return i >= 0 && i < locked.length ? locked[i] : m.group(0)!;
});

/// Paragraph pairs for a two-column bilingual layout; when the counts differ, the whole texts face each other.
List<(String, String)> pairParagraphs(String source, String translation) {
  List<String> split(String s) => s.split(RegExp(r'\n\s*\n')).map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
  final a = split(source), b = split(translation);
  if (a.length == b.length && a.isNotEmpty) return [for (var i = 0; i < a.length; i++) (a[i], b[i])];
  return [(source.trim(), translation.trim())];
}
