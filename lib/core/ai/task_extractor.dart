import '../tts/sentences.dart';
import 'ai_models.dart';
import 'doc_index.dart';
import 'document_analyzer.dart';

/// On-device "Tasks & Deadlines": sentences that state an obligation, request or deadline, and items listed under
/// an "Action items / Next steps / To do" heading. Each task keeps the page it came from; responsible party,
/// deadline and amount are filled only when the sentence states them.
List<DocumentTask> extractTasks(AiCorpus corpus, {int? doc, int max = 40}) {
  final out = <DocumentTask>[];
  final seen = <String>{};
  void add(String raw, int d, int page) {
    var s = raw.replaceAll(RegExp(r'\s+'), ' ').replaceFirst(RegExp(r'^[\s•\-–*·▪►✓☐☑\[\]\d.)]+'), '').trim();
    if (s.length < 8) return;
    if (s.length > 260) s = '${s.substring(0, 257).trimRight()}…';
    if (!seen.add(s.toLowerCase())) return;
    out.add(
      DocumentTask(
        task: s,
        responsible: responsibleIn(s),
        deadline: deadlineIn(s),
        amount: DocumentAnalyzer.amountRe.firstMatch(s)?.group(0)?.trim(),
        source: SourceRef(d, page, quote: raw.trim()),
      ),
    );
  }

  for (final (d, pages) in corpus.pageTexts.indexed) {
    if (doc != null && d != doc) continue;
    for (final (page, text) in pages.indexed) {
      if (out.length >= max) break;
      // Items listed under an action heading count even without cue words ("Send the draft to legal").
      var inList = false;
      final listed = <String>{};
      for (final l in text.split('\n')) {
        final t = l.trim();
        if (_listHeading.hasMatch(t)) {
          inList = true;
          continue;
        }
        if (!inList) continue;
        if (t.isEmpty) continue;
        if (t.endsWith(':') && t.length < 40) {
          inList = false;
          continue;
        }
        listed.add(t);
        add(t, d, page);
      }
      // Sentences with an obligation / request / deadline cue.
      for (final para in paragraphs(text)) {
        for (final (s, e) in splitSentences(para)) {
          final sentence = para.substring(s, e);
          if (listed.any((l) => sentence.contains(l))) continue;
          if (_cue.hasMatch(sentence) && !_boilerplate.hasMatch(sentence)) add(sentence, d, page);
          if (out.length >= max) break;
        }
      }
    }
  }
  return out;
}

/// Rebuilds paragraphs from PDF text lines: a line break continues the sentence when the line doesn't end with
/// punctuation and the next line starts in lower case; labels, headings and new sentences start a new paragraph.
List<String> paragraphs(String text) {
  final out = <String>[];
  final buf = StringBuffer();
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) {
      if (buf.isNotEmpty) out.add(buf.toString());
      buf.clear();
      continue;
    }
    if (buf.isNotEmpty) {
      final prev = buf.toString();
      final continues = !RegExp(r'[.!?:;]$').hasMatch(prev) && RegExp(r'^[a-zà-ÿ(,]').hasMatch(line);
      if (continues) {
        buf.write(' ');
      } else {
        out.add(prev);
        buf.clear();
      }
    }
    buf.write(line);
  }
  if (buf.isNotEmpty) out.add(buf.toString());
  return out;
}

final _listHeading = RegExp(
  r'^(?:action items?|actions?|next steps|to[- ]?do|tasks|follow[- ]ups?|actions? à mener|prochaines étapes|tâches|à faire|acciones|próximos pasos|tareas|aufgaben|nächste schritte|maßnahmen|azioni|prossimi passi|attività|المهام|الإجراءات)\s*:?\s*$',
  caseSensitive: false,
);

final _cue = RegExp(
  r'\b(must|shall|is required to|are required to|required to|is responsible for|are responsible for|agrees? to|will (?:send|provide|deliver|submit|prepare|review|pay|complete|share|update|follow up)|please|kindly|deadline|due (?:by|on|date)|no later than|by the end of|to be (?:completed|submitted|delivered|paid)|action item|to do|follow up|'
  r'doit|doivent|devra|devront|s.engage à|est tenu de|veuillez|merci de|avant le|au plus tard|date limite|échéance|à rendre|'
  r'debe|deben|deberá|se compromete a|por favor|antes del|fecha límite|plazo|'
  r'muss|müssen|verpflichtet sich|bitte|bis zum|spätestens|frist|'
  r'deve|devono|dovrà|si impegna a|per favore|entro il|scadenza)\b|يجب|ينبغي|قبل تاريخ|آخر أجل|موعد نهائي|يرجى',
  caseSensitive: false,
  unicode: true,
);

/// Legal boilerplate that uses "shall" without being a task ("This Agreement shall be governed by…").
final _boilerplate = RegExp(
  r'shall be governed|shall be construed|shall not be deemed|shall survive|shall be severable|nothing in this agreement shall|headings? shall|shall mean|shall have the meaning',
  caseSensitive: false,
);

final _responsibleRe = <RegExp>[
  RegExp(
    r'^(?:[Tt]he\s+|[Ll][ea]\s+|[Ee]l\s+|[Dd](?:er|ie)\s+|[Ii]l\s+)?([A-Z][\w&.\-]*(?:\s+[A-Z][\w&.\-]*){0,3})\s+(?:shall|must|will|agrees? to|is responsible for|is required to|doit|devra|s.engage à|est tenu de|debe|deberá|se compromete a|muss|wird|verpflichtet sich|deve|dovrà|si impegna a)\b',
  ),
  RegExp(r'\b(?:responsible|owner|assigned to|assignee|responsable|verantwortlich|responsabile)\s*[:\-]\s*([^,;.\n]{2,40})', caseSensitive: false),
  RegExp(r'^([A-Z][a-z]+(?:\s+[A-Z][a-z]+)?)\s+to\s+[a-z]+\b'), // meeting notes: "Sarah to send the report"
  RegExp(r'@([A-Za-z][\w.\-]{1,30})'),
];

String? responsibleIn(String s) {
  for (final re in _responsibleRe) {
    final m = re.firstMatch(s);
    if (m == null) continue;
    final who = m.group(1)!.trim();
    if (const {'This', 'It', 'You', 'We', 'Please', 'All', 'Any', 'Each', 'Payment', 'Notice', 'Ce', 'Il', 'Elle'}.contains(who.split(' ').first)) continue;
    return who;
  }
  return null;
}

final _relativeDeadline = RegExp(
  r'\b(within \d+ (?:business |working |calendar )?(?:days?|weeks?|months?)(?: (?:of|from|after) [^,.;]{3,40})?|no later than [^,.;]{3,40}|by (?:the )?end of [^,.;]{3,25}|by (?:next )?(?:monday|tuesday|wednesday|thursday|friday|saturday|sunday|tomorrow|tonight|noon)|before [^,.;]{3,30}|'
  r'dans un délai de \d+ jours?|sous \d+ jours?|au plus tard (?:le )?[^,.;]{3,30}|avant (?:le |la )?[^,.;]{3,30}|d.ici (?:le |la )?[^,.;]{3,25}|'
  r'en un plazo de \d+ días|antes del? [^,.;]{3,30}|a más tardar [^,.;]{3,30}|'
  r'innerhalb von \d+ tagen|bis (?:zum |spätestens )?[^,.;]{3,30}|spätestens [^,.;]{3,30}|'
  r'entro (?:il |\d+ giorni)[^,.;]{0,30})',
  caseSensitive: false,
);

String? deadlineIn(String s) => DocumentAnalyzer.dateRe.firstMatch(s)?.group(0) ?? _relativeDeadline.firstMatch(s)?.group(0)?.trim();

const _monthPrefixes = {
  'juin': 6, 'juil': 7, // before the three-letter prefixes: "jui…" is both
  'jan': 1, 'ene': 1, 'gen': 1, 'feb': 2, 'fév': 2, 'fev': 2, 'mar': 3, 'mär': 3, 'apr': 4, 'avr': 4, 'abr': 4,
  'may': 5, 'mai': 5, 'mag': 5, 'jun': 6, 'giu': 6, 'jul': 7, 'lug': 7, 'aug': 8, 'aoû': 8, 'aou': 8, 'ago': 8,
  'sep': 9, 'set': 9, 'oct': 10, 'okt': 10, 'ott': 10, 'nov': 11, 'dec': 12, 'déc': 12, 'dic': 12, 'dez': 12,
};

/// The calendar date in a deadline written as [DocumentAnalyzer.dateRe] finds it ("2026-10-28", "28/10/2026",
/// "28 octobre 2026", "October 28, 2026"), or null (relative periods like "within 10 days" have no date).
/// Numeric dates are read day first unless only month first is valid.
DateTime? parseDeadlineDate(String? text) {
  final m = text == null ? null : DocumentAnalyzer.dateRe.firstMatch(text);
  if (m == null) return null;
  final s = m.group(0)!.toLowerCase();
  DateTime? valid(int y, int mo, int d) {
    if (y < 100) y += 2000;
    final dt = DateTime(y, mo, d);
    return mo >= 1 && mo <= 12 && dt.month == mo && dt.day == d ? dt : null;
  }

  if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s)) return DateTime.tryParse(s);
  final num = RegExp(r'^(\d{1,2})[/.\-](\d{1,2})[/.\-](\d{2,4})$').firstMatch(s);
  if (num != null) {
    final (a, b, y) = (int.parse(num.group(1)!), int.parse(num.group(2)!), int.parse(num.group(3)!));
    return valid(y, b, a) ?? valid(y, a, b);
  }
  final month = _monthPrefixes.entries.where((e) => RegExp('(^|[^a-zéûä])${e.key}').hasMatch(s)).firstOrNull?.value;
  final numbers = RegExp(r'\d+').allMatches(s).map((x) => int.parse(x.group(0)!)).toList();
  if (month == null || numbers.length < 2) return null;
  final (day, year) = numbers.first > 31 ? (numbers.last, numbers.first) : (numbers.first, numbers.last);
  return valid(year, month, day);
}
