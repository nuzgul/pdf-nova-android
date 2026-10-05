import 'dart:math' show Random;

import '../errors/pdf_nova_failure.dart';
import 'doc_index.dart';

/// A place in the corpus: document index (in the current session) and 0-based page. Only ever built from a
/// passage we actually have, so a page shown to the user always exists.
class SourceRef {
  const SourceRef(this.doc, this.page, {this.quote});
  final int doc;
  final int page;
  final String? quote;
  @override
  bool operator ==(Object other) => other is SourceRef && other.doc == doc && other.page == page;
  @override
  int get hashCode => Object.hash(doc, page);
}

enum DocType { invoice, receipt, contract, cv, letter, report, bankStatement, specification, meetingNotes, academic, legal, generic }

/// Every field a summary can show. Which ones appear depends on the [DocType] ([summaryFieldsFor]).
enum FieldKey {
  title,
  date,
  author,
  pages,
  invoiceNumber,
  issueDate,
  dueDate,
  seller,
  buyer,
  subtotal,
  tax,
  total,
  currency,
  paymentTerms,
  merchant,
  paymentMethod,
  parties,
  effectiveDate,
  term,
  termination,
  governingLaw,
  payment,
  name,
  email,
  phone,
  role,
  skills,
  education,
  experience,
  sender,
  recipient,
  subject,
  accountHolder,
  accountNumber,
  period,
  openingBalance,
  closingBalance,
  attendees,
  decisions,
  abstract,
  keywords,
  court,
  caseNumber,
}

const Map<DocType, List<FieldKey>> summaryFieldsFor = {
  DocType.invoice: [
    FieldKey.invoiceNumber,
    FieldKey.seller,
    FieldKey.buyer,
    FieldKey.issueDate,
    FieldKey.dueDate,
    FieldKey.subtotal,
    FieldKey.tax,
    FieldKey.total,
    FieldKey.currency,
    FieldKey.paymentTerms,
  ],
  DocType.receipt: [FieldKey.merchant, FieldKey.date, FieldKey.total, FieldKey.tax, FieldKey.currency, FieldKey.paymentMethod],
  DocType.contract: [FieldKey.title, FieldKey.parties, FieldKey.effectiveDate, FieldKey.term, FieldKey.payment, FieldKey.termination, FieldKey.governingLaw],
  DocType.cv: [FieldKey.name, FieldKey.role, FieldKey.email, FieldKey.phone, FieldKey.experience, FieldKey.education, FieldKey.skills],
  DocType.letter: [FieldKey.sender, FieldKey.recipient, FieldKey.date, FieldKey.subject],
  DocType.report: [FieldKey.title, FieldKey.author, FieldKey.date],
  DocType.bankStatement: [FieldKey.accountHolder, FieldKey.accountNumber, FieldKey.period, FieldKey.openingBalance, FieldKey.closingBalance, FieldKey.currency],
  DocType.specification: [FieldKey.title, FieldKey.author, FieldKey.date],
  DocType.meetingNotes: [FieldKey.title, FieldKey.date, FieldKey.attendees, FieldKey.decisions],
  DocType.academic: [FieldKey.title, FieldKey.author, FieldKey.date, FieldKey.abstract, FieldKey.keywords],
  DocType.legal: [FieldKey.title, FieldKey.court, FieldKey.caseNumber, FieldKey.parties, FieldKey.date],
  DocType.generic: [FieldKey.title, FieldKey.author, FieldKey.date],
};

class SummaryField {
  const SummaryField(this.key, this.value, {this.source});
  final FieldKey key;
  final String? value; // null → the UI shows "Not specified"
  final SourceRef? source;
}

class KeyPoint {
  const KeyPoint(this.text, {this.source});
  final String text;
  final SourceRef? source;
}

/// Structured, document-type-aware summary. [generated] = written by a model (cloud); false = extracted on-device
/// (every value is text found in the document, with its page).
class DocumentSummary {
  const DocumentSummary({required this.type, required this.fields, this.overview, this.keyPoints = const [], required this.generated, this.pageCount = 0});
  final DocType type;
  final List<SummaryField> fields;
  final String? overview;
  final List<KeyPoint> keyPoints;
  final bool generated;
  final int pageCount;
}

class DocumentTask {
  const DocumentTask({required this.task, this.responsible, this.deadline, this.amount, this.source});
  final String task;
  final String? responsible, deadline, amount;
  final SourceRef? source;
}

/// AI Study modes. Learn: notes … compare. Practise: flashcards … review (and "Ask me", built on [exam]).
enum StudyKind { notes, concepts, glossary, explain, summary, outline, mindmap, formulas, compare, flashcards, quiz, qa, exam, likely, review }

/// Modes whose items form one structure for the whole scope (merged across parts of a long document).
const structuredStudyKinds = {StudyKind.summary, StudyKind.outline, StudyKind.mindmap};

class StudyItem {
  const StudyItem({required this.front, this.back, this.options = const [], this.answer, this.level = 0, this.source});
  final String front; // note / question / term / heading
  final String? back; // answer / definition / explanation
  final List<String> options; // quiz choices
  final int? answer; // index into options
  final int level; // outline / mind map depth: 0 topic, 1 subtopic, 2 key point
  final SourceRef? source;

  Map<String, Object?> toJson() => {'front': front, 'back': back, 'options': options, 'answer': answer, 'level': level, 'doc': source?.doc, 'page': source?.page};

  static StudyItem fromJson(Map<String, Object?> j) => StudyItem(
    front: j['front'] as String? ?? '',
    back: j['back'] as String?,
    options: [for (final o in (j['options'] as List?) ?? const []) '$o'],
    answer: j['answer'] as int?,
    level: j['level'] as int? ?? 0,
    source: j['page'] == null ? null : SourceRef(j['doc'] as int? ?? 0, j['page'] as int),
  );
}

/// A tutor's check of the user's answer ("Ask me"): only against the document.
class StudyAssessment {
  const StudyAssessment({required this.score, required this.verdict, required this.feedback, this.missing = const [], this.source});
  final int score; // 0..100
  final String verdict; // correct | partly | incorrect
  final String feedback;
  final List<String> missing;
  final SourceRef? source;
}

class StudyMaterial {
  const StudyMaterial(this.kind, this.items);
  final StudyKind kind;
  final List<StudyItem> items;
}

// ---------------------------------------------------------------------------------------------------------------
// Parsing model JSON. The same schemas are used by the PDF NOVA backend and by the debug-only direct providers.
// Rule: a reference is kept only if it points at a chunk id we sent; quotes must occur in that chunk.

SourceRef? refFor(Object? id, List<Passage> sent, {Object? quote}) {
  if (id is! int || id < 0 || id >= sent.length) return null;
  final p = sent[id];
  final q = quote is String && quote.trim().isNotEmpty && p.text.toLowerCase().contains(quote.toLowerCase().trim()) ? quote : null;
  return SourceRef(p.doc, p.page, quote: q);
}

String? _str(Object? v) {
  if (v is! String) return null;
  final s = withoutModelMarks(v);
  return s.isNotEmpty && !const {'null', 'n/a', 'not specified', 'unknown', '-'}.contains(s.toLowerCase()) ? s : null;
}

final _modelMarks = RegExp(r'\s*【[^】]*】|\s*\((?:cited|source|citation)\)', caseSensitive: false);

/// [text] without the citation marks some models write inline (【1†"…"】, "(cited)"): the app shows its own
/// validated page chips instead.
String withoutModelMarks(String text) => text.replaceAll(_modelMarks, '').trim();

Map<String, Object?> _map(Object? decoded) {
  if (decoded is! Map) throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'not an object');
  return decoded.cast<String, Object?>();
}

DocumentSummary parseSummaryJson(Object? decoded, List<Passage> sent, {DocType? fallbackType, int pageCount = 0}) {
  final m = _map(decoded);
  final type = DocType.values.asNameMap()[m['documentType']] ?? fallbackType ?? DocType.generic;
  final byKey = <FieldKey, SummaryField>{};
  for (final f in (m['fields'] as List?) ?? const []) {
    if (f is! Map) continue;
    final key = FieldKey.values.asNameMap()[f['key']];
    if (key == null) continue;
    byKey[key] = SummaryField(key, _str(f['value']), source: refFor(f['chunk'], sent));
  }
  final points = <KeyPoint>[
    for (final k in (m['keyPoints'] as List?) ?? const [])
      if (k is Map && _str(k['text']) != null) KeyPoint(_str(k['text'])!, source: refFor(k['chunk'], sent)),
  ];
  final overview = _str(m['overview']);
  if (overview == null && points.isEmpty && byKey.values.every((f) => f.value == null)) {
    throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'empty summary');
  }
  return DocumentSummary(
    type: type,
    fields: [for (final k in summaryFieldsFor[type]!) byKey[k] ?? SummaryField(k, null)],
    overview: overview,
    keyPoints: points,
    generated: true,
    pageCount: pageCount,
  );
}

List<DocumentTask> parseTasksJson(Object? decoded, List<Passage> sent) {
  final m = _map(decoded);
  final list = m['tasks'];
  if (list is! List) throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'no tasks array');
  return [
    for (final t in list)
      if (t is Map && _str(t['task']) != null)
        DocumentTask(
          task: _str(t['task'])!,
          responsible: _str(t['responsible']),
          deadline: _str(t['deadline']),
          amount: _str(t['amount']),
          source: refFor(t['chunk'], sent, quote: t['quote']),
        ),
  ];
}

StudyMaterial parseStudyJson(Object? decoded, List<Passage> sent, StudyKind kind) {
  final m = _map(decoded);
  final items = <StudyItem>[];
  for (final i in (m['items'] as List?) ?? const []) {
    if (i is! Map || _str(i['front']) == null) continue;
    final options = [
      for (final o in (i['options'] as List?) ?? const [])
        if (o is String && o.trim().isNotEmpty) o.trim(),
    ];
    final answer = i['answer'] is int && (i['answer'] as int) >= 0 && (i['answer'] as int) < options.length ? i['answer'] as int : null;
    if (kind == StudyKind.quiz && (options.length < 2 || answer == null)) continue; // a quiz item without a valid key is useless
    var opts = options, key = answer;
    if (kind == StudyKind.quiz) {
      // Models tend to put the right answer first; shuffle (stable per question) and follow the key.
      final correct = options[answer!];
      opts = [...options]..shuffle(Random(_str(i['front'])!.hashCode));
      key = opts.indexOf(correct);
    }
    final level = i['level'] is int ? (i['level'] as int).clamp(0, 3) : 0;
    items.add(StudyItem(front: _str(i['front'])!, back: _str(i['back']), options: opts, answer: key, level: level, source: refFor(i['chunk'], sent)));
  }
  if (items.isEmpty) throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'no study items');
  return StudyMaterial(kind, items);
}

/// Document insights the model finds over the whole document: who is involved, what happens when, and the terms
/// or clauses that matter. Every item points to the page it comes from (never invented: see [refFor]).
enum InsightKind { people, timeline, terms }

class InsightItem {
  const InsightItem({required this.title, this.detail, this.type, this.source});
  final String title; // name / date as written / term or clause
  final String? detail; // role / event / what it says
  final String? type; // people: person | organization; terms: clause | term
  final SourceRef? source;
}

/// Empty when the document has none (no dates, no names); a reply without "items" is an error.
List<InsightItem> parseInsightsJson(Object? decoded, List<Passage> sent) {
  final items = _map(decoded)['items'];
  if (items is! List) throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'no insights');
  return [
    for (final i in items)
      if (i is Map && _str(i['title']) != null) InsightItem(title: _str(i['title'])!, detail: _str(i['detail']), type: _str(i['type'])?.toLowerCase(), source: refFor(i['chunk'], sent)),
  ];
}

StudyAssessment parseAssessmentJson(Object? decoded, List<Passage> sent) {
  final m = _map(decoded);
  final score = m['score'] is num ? (m['score'] as num).round().clamp(0, 100) : null;
  final feedback = _str(m['feedback']);
  if (score == null || feedback == null) throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'no assessment');
  final verdict = const {'correct', 'partly', 'incorrect'}.contains(m['verdict']) ? m['verdict'] as String : (score >= 80 ? 'correct' : (score >= 40 ? 'partly' : 'incorrect'));
  return StudyAssessment(
    score: score,
    verdict: verdict,
    feedback: feedback,
    missing: [
      for (final x in (m['missing'] as List?) ?? const [])
        if (x is String && x.trim().isNotEmpty) x.trim(),
    ],
    source: refFor(m['chunk'], sent),
  );
}

String parseTranslationJson(Object? decoded) {
  final t = _str(_map(decoded)['translation']);
  if (t == null) throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'no translation');
  return t;
}

/// JSON schemas the model must follow (sent to the direct providers; the backend enforces the same ones).
const aiSchemas = <String, Map<String, Object>>{
  'insights': {
    'type': 'object',
    'additionalProperties': false,
    'required': ['items'],
    'properties': {
      'items': {
        'type': 'array',
        'items': {
          'type': 'object',
          'additionalProperties': false,
          'required': ['title', 'detail', 'type', 'chunk'],
          'properties': {
            'title': {'type': 'string'},
            'detail': {
              'type': ['string', 'null'],
            },
            'type': {
              'type': ['string', 'null'],
            },
            'chunk': {
              'type': ['integer', 'null'],
            },
          },
        },
      },
    },
  },
  'summarize': {
    'type': 'object',
    'additionalProperties': false,
    'required': ['documentType', 'fields', 'overview', 'keyPoints'],
    'properties': {
      'documentType': {'type': 'string'},
      'overview': {'type': 'string'},
      'fields': {
        'type': 'array',
        'items': {
          'type': 'object',
          'additionalProperties': false,
          'required': ['key', 'value', 'chunk'],
          'properties': {
            'key': {'type': 'string'},
            'value': {
              'type': ['string', 'null'],
            },
            'chunk': {
              'type': ['integer', 'null'],
            },
          },
        },
      },
      'keyPoints': {
        'type': 'array',
        'items': {
          'type': 'object',
          'additionalProperties': false,
          'required': ['text', 'chunk'],
          'properties': {
            'text': {'type': 'string'},
            'chunk': {
              'type': ['integer', 'null'],
            },
          },
        },
      },
    },
  },
  'tasks': {
    'type': 'object',
    'additionalProperties': false,
    'required': ['tasks'],
    'properties': {
      'tasks': {
        'type': 'array',
        'items': {
          'type': 'object',
          'additionalProperties': false,
          'required': ['task', 'responsible', 'deadline', 'amount', 'chunk', 'quote'],
          'properties': {
            'task': {'type': 'string'},
            'responsible': {
              'type': ['string', 'null'],
            },
            'deadline': {
              'type': ['string', 'null'],
            },
            'amount': {
              'type': ['string', 'null'],
            },
            'chunk': {
              'type': ['integer', 'null'],
            },
            'quote': {
              'type': ['string', 'null'],
            },
          },
        },
      },
    },
  },
  'ask': {
    'type': 'object',
    'additionalProperties': false,
    'required': ['answer', 'citations'],
    'properties': {
      'answer': {'type': 'string'},
      'citations': {
        'type': 'array',
        'items': {
          'type': 'object',
          'additionalProperties': false,
          'required': ['id', 'quote'],
          'properties': {
            'id': {'type': 'integer'},
            'quote': {
              'type': ['string', 'null'],
            },
          },
        },
      },
    },
  },
  'translate': {
    'type': 'object',
    'additionalProperties': false,
    'required': ['translation'],
    'properties': {
      'translation': {'type': 'string'},
    },
  },
  'study': {
    'type': 'object',
    'additionalProperties': false,
    'required': ['items'],
    'properties': {
      'items': {
        'type': 'array',
        'items': {
          'type': 'object',
          'additionalProperties': false,
          'required': ['front', 'back', 'options', 'answer', 'level', 'chunk'],
          'properties': {
            'front': {'type': 'string'},
            'back': {
              'type': ['string', 'null'],
            },
            'options': {
              'type': 'array',
              'items': {'type': 'string'},
            },
            'answer': {
              'type': ['integer', 'null'],
            },
            'level': {
              'type': ['integer', 'null'],
            },
            'chunk': {
              'type': ['integer', 'null'],
            },
          },
        },
      },
    },
  },
  'study_assess': {
    'type': 'object',
    'additionalProperties': false,
    'required': ['score', 'verdict', 'feedback', 'missing', 'chunk'],
    'properties': {
      'score': {'type': 'integer'},
      'verdict': {'type': 'string'},
      'feedback': {'type': 'string'},
      'missing': {
        'type': 'array',
        'items': {'type': 'string'},
      },
      'chunk': {
        'type': ['integer', 'null'],
      },
    },
  },
};
