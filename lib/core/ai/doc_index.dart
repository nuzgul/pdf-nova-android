import 'dart:math' as math;

import '../tts/sentences.dart';

/// A retrievable slice of a document page. [doc] indexes the documents in a (multi-)PDF session.
class Passage {
  const Passage({required this.doc, required this.page, required this.text});
  final int doc;
  final int page; // 0-based
  final String text;
}

const _stop = {
  // English
  'the', 'a', 'an', 'and', 'or', 'of', 'to', 'in', 'on', 'for', 'is', 'are', 'was', 'were', 'be', 'by', 'with', 'that', 'this', 'it', 'as', 'at',
  'from', 'what', 'which', 'who', 'how', 'when', 'where', 'why', 'do', 'does', 'did', 'has', 'have', 'had', 'not', 'no', 'can', 'will', 'its', 'their',
  // French
  'le', 'la', 'les', 'un', 'une', 'des', 'et', 'ou', 'de', 'du', 'en', 'dans', 'pour', 'par', 'sur', 'est', 'sont', 'que', 'qui', 'quoi', 'au', 'aux', 'ce',
  // Arabic particles
  'في', 'من', 'على', 'إلى', 'عن', 'ما', 'هل', 'هذا', 'هذه', 'و',
};

final _token = RegExp(r'[\p{L}\p{N}]+', unicode: true);

List<String> tokenize(String s) => [
  for (final m in _token.allMatches(s.toLowerCase()))
    if (m.group(0)!.length > 1 && !_stop.contains(m.group(0))) m.group(0)!,
];

/// On-device lexical index (BM25) over page passages. Answers "where does the document talk about X",
/// with real page numbers. It never generates text.
class DocIndex {
  DocIndex(this.passages) {
    for (final p in passages) {
      final tf = <String, int>{};
      for (final t in tokenize(p.text)) {
        tf[t] = (tf[t] ?? 0) + 1;
      }
      _tf.add(tf);
      _len.add(tf.values.fold(0, (a, b) => a + b));
      for (final t in tf.keys) {
        _df[t] = (_df[t] ?? 0) + 1;
      }
    }
    _avgLen = _len.isEmpty ? 0 : _len.reduce((a, b) => a + b) / _len.length;
  }

  final List<Passage> passages;
  final _tf = <Map<String, int>>[];
  final _len = <int>[];
  final _df = <String, int>{};
  late final double _avgLen;

  bool get isEmpty => passages.every((p) => p.text.trim().isEmpty);

  /// Splits page text into passages of roughly [size] characters on sentence boundaries.
  static List<Passage> chunk(int doc, int page, String text, {int size = 700}) {
    final out = <Passage>[];
    final buf = StringBuffer();
    for (final (s, e) in splitSentences(text)) {
      final sentence = text.substring(s, e).replaceAll(RegExp(r'\s+'), ' ');
      if (buf.length + sentence.length > size && buf.isNotEmpty) {
        out.add(Passage(doc: doc, page: page, text: buf.toString()));
        buf.clear();
      }
      if (buf.isNotEmpty) buf.write(' ');
      buf.write(sentence);
    }
    if (buf.isNotEmpty) out.add(Passage(doc: doc, page: page, text: buf.toString()));
    return out;
  }

  double _idf(String t) {
    final n = passages.length, df = _df[t] ?? 0;
    return math.log(1 + (n - df + .5) / (df + .5));
  }

  /// Top [k] passages for [query] (BM25, k1 = 1.2, b = 0.75). Empty when nothing matches.
  List<({Passage passage, double score})> search(String query, {int k = 5}) {
    final q = tokenize(query).toSet();
    if (q.isEmpty) return const [];
    final scored = <({Passage passage, double score})>[];
    for (var i = 0; i < passages.length; i++) {
      var score = 0.0;
      for (final t in q) {
        final f = _tf[i][t];
        if (f == null) continue;
        score += _idf(t) * f * 2.2 / (f + 1.2 * (.25 + .75 * _len[i] / (_avgLen == 0 ? 1 : _avgLen)));
      }
      if (score > 0) scored.add((passage: passages[i], score: score));
    }
    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.take(k).toList();
  }

  /// Extractive summary: the [k] sentences that best represent the document's vocabulary
  /// (mean TF-IDF of their terms), returned in reading order with their page. Quoted, not generated.
  List<({Passage passage, String sentence})> keySentences({int k = 6}) {
    final docTf = <String, int>{};
    for (final tf in _tf) {
      tf.forEach((t, f) => docTf[t] = (docTf[t] ?? 0) + f);
    }
    final candidates = <({Passage passage, String sentence, double score, int order})>[];
    var order = 0;
    for (final p in passages) {
      for (final (s, e) in splitSentences(p.text)) {
        final sentence = p.text.substring(s, e);
        final toks = tokenize(sentence);
        if (toks.length < 5 || toks.length > 60) continue;
        final score = toks.map((t) => math.log(1 + docTf[t]!) * _idf(t)).reduce((a, b) => a + b) / math.sqrt(toks.length);
        candidates.add((passage: p, sentence: sentence, score: score, order: order++));
      }
    }
    candidates.sort((a, b) => b.score.compareTo(a.score));
    final picked = <({Passage passage, String sentence, double score, int order})>[];
    for (final c in candidates) {
      // Skip near-duplicates (same leading words).
      final head = tokenize(c.sentence).take(6).join(' ');
      if (picked.any((p) => tokenize(p.sentence).take(6).join(' ') == head)) continue;
      picked.add(c);
      if (picked.length == k) break;
    }
    picked.sort((a, b) => a.order.compareTo(b.order));
    return [for (final p in picked) (passage: p.passage, sentence: p.sentence)];
  }
}

/// Documents prepared for AI features: raw page text (line breaks kept, for field and list extraction) plus the
/// passage index (for retrieval, key sentences and cloud context). [names] are display names, one per document.
class AiCorpus {
  AiCorpus(this.names, this.pageTexts)
    : index = DocIndex([
        for (final (d, pages) in pageTexts.indexed)
          for (final (p, text) in pages.indexed) ...DocIndex.chunk(d, p, text),
      ]);

  final List<String> names;
  final List<List<String>> pageTexts; // [doc][page]
  final DocIndex index;

  List<Passage> get passages => index.passages;
  bool get isEmpty => index.isEmpty;
  int pageCount(int doc) => pageTexts[doc].length;
}

/// Page texts and corpora (passages + BM25 index) per document version, so a second AI tool on the same document
/// (Summarize, then Ask, Study, Translate…) neither extracts, OCRs nor indexes it again. Keys are given by the caller
/// and must change when the document does (path + size + modification time + OCR language).
class CorpusCache {
  // ponytail: session-only LRUs; a few MB of text at most.
  final _texts = <String, List<String>>{}; // insertion-ordered: least recently used first
  final _corpora = <String, AiCorpus>{};
  int reads = 0, indexed = 0;

  static V? _touch<V>(Map<String, V> m, String key) {
    final v = m.remove(key);
    if (v != null) m[key] = v;
    return v;
  }

  static void _bound<V>(Map<String, V> m, int max) {
    while (m.length > max) {
      m.remove(m.keys.first);
    }
  }

  /// The page texts of the document version [key], read with [read] only the first time.
  Future<List<String>> texts(String key, Future<List<String>> Function() read) async {
    final hit = _touch(_texts, key);
    if (hit != null) return hit;
    reads++;
    final t = await read();
    _texts[key] = t;
    _bound(_texts, 12);
    return t;
  }

  /// The corpus of these documents (one key per document, in order), indexed once.
  AiCorpus corpus(List<String> keys, List<String> names, List<List<String>> pageTexts) {
    final key = [...keys, '|', ...names].join('\u0000');
    final hit = _touch(_corpora, key);
    if (hit != null) return hit;
    indexed++;
    final c = AiCorpus(names, pageTexts);
    _corpora[key] = c;
    _bound(_corpora, 6);
    return c;
  }
}

/// Find dates (on-device, no AI): numeric, ISO and written dates in English and French.
final dateRe = RegExp(
  r'\b(\d{1,2}[/.-]\d{1,2}[/.-]\d{2,4}|\d{4}-\d{2}-\d{2}|\d{1,2} (?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec|janv|févr|mars|avr|mai|juin|juil|août|sept|oct|nov|déc)[a-zé]*\.? \d{4}|(?:January|February|March|April|May|June|July|August|September|October|November|December) \d{1,2},? \d{4})\b',
  caseSensitive: false,
);

/// Find amounts (on-device, no AI): a number with a currency sign or code before (€ 12, EUR 4,850.00) or after it
/// (12 €, 4 850 EUR); a code followed by a number belongs to that number ("2027 EUR 4,850" is EUR 4,850).
final amountRe = RegExp(r'(?:[$€£]\s?\d[\d,. ]*\d|\b(?:EUR|USD|GBP|CHF|CAD|TND|MAD|DZD|AED|SAR)\s?\d[\d,. ]*\d|\d[\d,. ]*\d\s?(?:€|EUR|USD|TND|DT|MAD|GBP|\$)(?!\s?\d))');

/// Every match of [re] in [corpus] with its document and 0-based page (at most [max]).
List<({int doc, int page, String text})> findInCorpus(AiCorpus corpus, RegExp re, {int max = 40}) => [
  for (final p in corpus.passages)
    for (final m in re.allMatches(p.text)) (doc: p.doc, page: p.page, text: m.group(0)!.trim()),
].take(max).toList();
