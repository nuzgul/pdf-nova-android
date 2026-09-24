/// Search normalisation shared by tool search, file search and document text search.
///
/// Folding is case-, accent- and Arabic-diacritic-insensitive: "Résumé" == "resume", "إعادة" == "اعاده".
String foldText(String s) {
  final out = StringBuffer();
  for (final r in s.toLowerCase().runes) {
    if (_arabicMarks(r)) continue;
    out.write(_fold[r] ?? String.fromCharCode(r));
  }
  return out.toString();
}

/// Query words (folded, non-empty). Every word must match for a hit.
List<String> queryTokens(String query) => foldText(query).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

/// True when every query word occurs in at least one of [fields].
bool matchesAll(List<String> tokens, Iterable<String> fields) {
  if (tokens.isEmpty) return true;
  final hay = fields.map(foldText).join('\u0000');
  return tokens.every(hay.contains);
}

bool _arabicMarks(int r) => (r >= 0x064B && r <= 0x065F) || r == 0x0670 || r == 0x0640;

final Map<int, String> _fold = () {
  final m = <int, String>{};
  void map(String from, String to) {
    for (final r in from.runes) {
      m[r] = to;
    }
  }

  map('àáâãäåāăą', 'a');
  map('çćĉċč', 'c');
  map('ďđ', 'd');
  map('èéêëēĕėęě', 'e');
  map('ĝğġģ', 'g');
  map('ĥħ', 'h');
  map('ìíîïĩīĭįı', 'i');
  map('ĵ', 'j');
  map('ķ', 'k');
  map('ĺļľŀł', 'l');
  map('ñńņňŉ', 'n');
  map('òóôõöøōŏő', 'o');
  map('ŕŗř', 'r');
  map('śŝşš', 's');
  map('ţťŧ', 't');
  map('ùúûüũūŭůűų', 'u');
  map('ŵ', 'w');
  map('ýÿŷ', 'y');
  map('źżž', 'z');
  map('æ', 'ae');
  map('œ', 'oe');
  map('ß', 'ss');
  map('ʼ’‘`', "'");
  // Arabic letter variants people type interchangeably.
  map('أإآٱ', 'ا');
  map('ى', 'ي');
  map('ة', 'ه');
  map('ؤ', 'و');
  map('ئ', 'ي');
  return m;
}();
