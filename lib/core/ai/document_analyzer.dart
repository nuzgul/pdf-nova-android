import 'dart:math' as math;

import '../ocr/receipt_parser.dart';
import '../scanner/business_card.dart';
import 'ai_models.dart';
import 'doc_index.dart';

/// On-device, offline document understanding: what kind of document this is and the facts that matter for that
/// kind, each with the page it was found on. It extracts; it never writes new sentences. When a fact isn't in
/// the text the field stays empty ("Not specified").
class DocumentAnalyzer {
  DocumentAnalyzer(AiCorpus corpus, {this.doc = 0}) : pages = {for (final (i, t) in corpus.pageTexts[doc].indexed) i: t}, _passages = corpus.passages.where((p) => p.doc == doc).toList();

  final int doc;

  /// Page index → raw text (line breaks kept), in reading order.
  final Map<int, String> pages;
  final List<Passage> _passages;

  String get _all => pages.values.join('\n');
  String get _front => pages.values.take(2).join('\n');
  int get pageCount => pages.length;

  /// First page containing [value] (case-insensitive).
  SourceRef? locate(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final v = value.trim().toLowerCase();
    for (final e in pages.entries) {
      if (e.value.toLowerCase().contains(v)) return SourceRef(doc, e.key);
    }
    return null;
  }

  // ------------------------------------------------------------------------------------------------ classifier

  static final _typeCues = <DocType, List<(RegExp, int)>>{
    DocType.invoice:
        _cues(3, [r'\binvoice\b', r'\bfacture\b', r'\bfactura\b', r'\brechnung\b', r'\bfattura\b', 'فاتورة', r'tax invoice']) +
        _cues(2, [
          r'bill(?:ed)? to',
          r'amount due',
          r'due date',
          r'date d.échéance',
          r'total ttc',
          r'montant (?:dû|total)',
          r'invoice (?:no|number|#)',
          r'n° de facture',
          r'\bsubtotal\b',
          r'sous-total',
        ]),
    DocType.receipt:
        _cues(3, [r'\breceipt\b', r'\breçu\b', r'ticket de caisse', r'\brecibo\b', r'kassenbon', r'scontrino', 'إيصال']) +
        _cues(2, [r'\bcashier\b', r'\bcaissier\b', r'\bchange\b', r'thank you for (?:shopping|your purchase)', r'merci de votre visite', r'\bcard\s*\*+\d{4}']),
    DocType.contract:
        _cues(3, [r'\bagreement\b', r'\bcontract\b', r'\bcontrat\b', r'\bcontrato\b', r'\bvertrag\b', r'\bcontratto\b', 'عقد']) +
        _cues(2, [
          r'hereinafter',
          r'ci-après',
          r'\bwhereas\b',
          r'in witness whereof',
          r'the parties',
          r'les parties',
          r'governing law',
          r'droit applicable',
          r'termination',
          r'résiliation',
          r'shall\b',
        ]),
    DocType.cv:
        _cues(4, [r'curriculum vitae', r'\bresume\b', r'\brésumé\b(?! of)', r'lebenslauf', 'السيرة الذاتية']) +
        _cues(2, [
          r'work experience',
          r'professional experience',
          r'expérience professionnelle',
          r'\beducation\b',
          r'\bformation\b',
          r'\bskills\b',
          r'compétences',
          r'experiencia',
          r'kenntnisse',
          r'languages',
        ]),
    DocType.letter: _cues(2, [
      r'^\s*dear\b',
      r'\bsincerely\b',
      r'yours (?:faithfully|truly)',
      r'best regards',
      r'kind regards',
      r'^\s*(?:madame|monsieur)',
      r'cordialement',
      r'veuillez agréer',
      r'^\s*estimad[oa]',
      r'sehr geehrte',
      r'^\s*gentile',
      r'^\s*(?:subject|objet|re)\s*:',
    ]),
    DocType.report:
        _cues(3, [r'\breport\b', r'\brapport\b', r'\binforme\b', r'\bbericht\b', r'\brelazione\b', 'تقرير']) +
        _cues(2, [r'executive summary', r'résumé exécutif', r'\bfindings\b', r'\brecommendations?\b', r'\bconclusions?\b', r'table of contents', r'sommaire']),
    DocType.bankStatement:
        _cues(3, [r'bank statement', r'account statement', r'relevé de compte', r'relevé bancaire', r'extracto', r'kontoauszug', r'estratto conto', 'كشف حساب']) +
        _cues(2, [r'opening balance', r'closing balance', r'solde (?:initial|final|précédent|nouveau)', r'\biban\b', r'\bbic\b', r'account (?:no|number)']),
    DocType.specification:
        _cues(3, [r'specification', r'cahier des charges', r'spécifications?', r'requirements document', r'lastenheft', r'pliego']) +
        _cues(2, [r'functional requirements', r'non-functional', r'\bshall support\b', r'\bscope\b', r'use cases?', r'acceptance criteria']),
    DocType.meetingNotes:
        _cues(3, [r'minutes', r'meeting notes', r'compte[- ]rendu', r'procès-verbal', r'\bacta\b', r'protokoll', r'verbale']) +
        _cues(2, [r'attendees', r'participants', r'\bagenda\b', r'ordre du jour', r'action items', r'next meeting', r'prochaine réunion', r'decisions?']),
    DocType.academic:
        _cues(3, [r'^\s*abstract\b', r'\bdoi\b', r'arxiv', r'\bet al\.']) +
        _cues(2, [r'\bkeywords\b', r'\breferences\b', r'methodology', r'\buniversity\b', r'\bjournal\b', r'\bhypothesis\b', r'bibliograph']),
    DocType.legal:
        _cues(3, [r'\bcourt\b', r'\btribunal\b', r'\bjudgment\b', r'\bjugement\b', r'\bdecree\b', r'\bdécret\b', r'\bsentencia\b', r'\bgericht\b']) +
        _cues(2, [r'plaintiff', r'defendant', r'demandeur', r'défendeur', r'pursuant to', r'loi n°', r'law no\.?', r'article \d+']),
  };

  static List<(RegExp, int)> _cues(int w, List<String> patterns) => [for (final p in patterns) (RegExp(p, caseSensitive: false, multiLine: true), w)];

  /// Most likely type and a 0..1 confidence. Cues on the first two pages count double.
  (DocType, double) classify() {
    final front = _front, rest = pages.values.skip(2).take(20).join('\n');
    var best = DocType.generic;
    var bestScore = 0.0, total = 0.0;
    for (final e in _typeCues.entries) {
      var s = 0.0;
      for (final (re, w) in e.value) {
        if (re.hasMatch(front)) {
          s += w * 2;
        } else if (re.hasMatch(rest)) {
          s += w;
        }
      }
      total += s;
      if (s > bestScore) {
        bestScore = s;
        best = e.key;
      }
    }
    if (bestScore < 6) return (DocType.generic, 0);
    return (best, (bestScore / math.max(total, 1)).clamp(0.0, 1.0));
  }

  // ------------------------------------------------------------------------------------------------ fields

  static final dateRe = RegExp(
    r'\b(\d{1,2}[/.\-]\d{1,2}[/.\-]\d{2,4}|\d{4}-\d{2}-\d{2}|\d{1,2}(?:st|nd|rd|th)?\s+(?:jan|feb|fév|fev|mar|apr|avr|may|mai|jun|juin|jul|juil|aug|aoû|sep|oct|nov|dec|déc|ene|abr|ago|dic|gen|mag|giu|lug|set|ott|dez|mär|okt)[a-zéûä]*\.?,?\s+\d{4}|(?:january|february|march|april|may|june|july|august|september|october|november|december)\s+\d{1,2}(?:st|nd|rd|th)?,?\s+\d{4})\b',
    caseSensitive: false,
  );
  static final amountRe = RegExp(r'(?:[$€£]\s?\d[\d,. ]*\d(?:[.,]\d{1,2})?|\d[\d,. ]*\d\s?(?:€|EUR|USD|TND|DT|MAD|GBP|CHF|CAD|\$|د\.ت))');
  static final _email = RegExp(r'[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}');
  static final _phone = RegExp(r'(?:\+|00)\d[\d\s().\-]{7,}\d|\b0\d(?:[\s.\-]?\d{2}){4}\b');

  List<String> get _lines => [
    for (final e in pages.entries)
      for (final l in e.value.split('\n'))
        if (l.trim().isNotEmpty) l.trim(),
  ];

  /// Value after a label on the same line ("Due date: 12/05/2026"), or on the next line.
  String? _labelled(RegExp label, {RegExp? value, int maxLen = 90}) {
    final lines = _lines;
    for (var i = 0; i < lines.length; i++) {
      final m = label.firstMatch(lines[i]);
      if (m == null) continue;
      var rest = lines[i].substring(m.end).replaceFirst(RegExp(r'^\s*[:#.\-–—]*\s*'), '').trim();
      if (rest.isEmpty && i + 1 < lines.length) rest = lines[i + 1];
      if (value != null) {
        final v = value.firstMatch(rest)?.group(0);
        if (v != null) return v.trim();
        continue;
      }
      if (rest.isNotEmpty && rest.length <= maxLen) return rest;
    }
    return null;
  }

  String? _firstSentence(RegExp cue, {int maxLen = 220}) {
    for (final p in _passages) {
      for (final s in p.text.split(RegExp(r'(?<=[.!?])\s+'))) {
        if (cue.hasMatch(s)) return s.length > maxLen ? '${s.substring(0, maxLen).trimRight()}…' : s.trim();
      }
    }
    return null;
  }

  String? get _title {
    for (final l in (pages.values.firstOrNull ?? '').split('\n').take(8)) {
      final t = l.trim();
      if (t.length < 4 || t.length > 120 || dateRe.hasMatch(t) || _email.hasMatch(t) || RegExp(r'^[\d\W]+$').hasMatch(t)) continue;
      return t;
    }
    return null;
  }

  String? get _firstDate => dateRe.firstMatch(_front)?.group(0) ?? dateRe.firstMatch(_all)?.group(0);

  String? _mask(String? account) {
    if (account == null) return null;
    final compact = account.replaceAll(RegExp(r'\s'), '');
    if (compact.length <= 4) return compact;
    return '•••• ${compact.substring(compact.length - 4)}'; // never display a full account number
  }

  Map<FieldKey, String?> _extract(DocType type) {
    final all = _all;
    String? lbl(String re, {RegExp? value, int maxLen = 90}) => _labelled(RegExp(re, caseSensitive: false), value: value, maxLen: maxLen);
    switch (type) {
      case DocType.invoice || DocType.receipt:
        final r = parseReceipt(all);
        final amount = RegExp(r'\d[\d,. ]*\d(?:[.,]\d{1,2})?');
        return {
          FieldKey.invoiceNumber: r.invoiceNumber,
          FieldKey.seller: lbl(r'\b(?:from|seller|vendor|supplier|émetteur|fournisseur|vendedor|verkäufer|fornitore)\b') ?? r.vendor,
          FieldKey.merchant: r.vendor,
          FieldKey.buyer: lbl(r'\b(?:bill(?:ed)? to|invoice to|customer|client|facturé à|destinataire|cliente|kunde|rechnungsempfänger)\b'),
          FieldKey.issueDate:
              lbl(r'\b(?:invoice date|date of issue|issue date|date de (?:la )?facture|date d.émission|fecha(?: de emisión)?|rechnungsdatum|data (?:della )?fattura)\b', value: dateRe) ?? r.date,
          FieldKey.date: r.date,
          FieldKey.dueDate: lbl(r'\b(?:due date|payment due|pay(?:able)? by|date d.échéance|échéance|à payer avant|fecha de vencimiento|fällig(?:keitsdatum)?|zahlbar bis|scadenza)\b', value: dateRe),
          FieldKey.subtotal: lbl(r'\b(?:sub\s*-?\s*total|sous[- ]total|total ht|base imponible|zwischensumme|imponibile)\b', value: amount),
          FieldKey.tax: r.tax,
          FieldKey.total: r.total,
          FieldKey.currency: r.currency,
          FieldKey.paymentTerms:
              lbl(r'\b(?:payment terms|terms of payment|conditions de (?:paiement|règlement)|condiciones de pago|zahlungsbedingungen|termini di pagamento)\b') ??
              RegExp(r'\bnet\s*\d{1,3}\b', caseSensitive: false).firstMatch(all)?.group(0),
          FieldKey.paymentMethod: RegExp(
            r'\b(visa|mastercard|amex|american express|cash|espèces|carte bancaire|cb|efectivo|tarjeta|bar|contanti|paypal|apple pay|google pay)\b',
            caseSensitive: false,
          ).firstMatch(all)?.group(0),
        };
      case DocType.contract:
        // "between A (the "Provider") and B (the "Client")": party names stop at a parenthesis, comma or period.
        final between = RegExp(
          r'\b(?:between|entre|zwischen|tra)\s+([^(,;\n]{3,90}?)\s*(?:\([^)]{0,80}\)\s*|,\s*)?\b(?:and|et|y|und|e)\s+([^(,;.\n]{3,90}?)\s*(?:\(|,|;|\.|$)',
          caseSensitive: false,
          multiLine: true,
        ).firstMatch(_front);
        return {
          FieldKey.title: _title,
          FieldKey.parties: between == null ? null : '${between.group(1)!.trim()} · ${between.group(2)!.trim()}',
          FieldKey.effectiveDate:
              lbl(r'\b(?:effective date|commencement date|date d.effet|entrée en vigueur|fecha de entrada en vigor|inkrafttreten|data di decorrenza)\b', value: dateRe) ??
              _firstSentence(RegExp(r'effective (?:as of|from|on)|prend effet|entre en vigueur', caseSensitive: false)) ??
              _firstDate,
          FieldKey.term: RegExp(
            r'\b(?:for (?:a|an initial) (?:period|term) of|term of|pour une durée de|durée de|por un (?:período|plazo) de|für (?:eine )?(?:dauer|laufzeit) von|per (?:un periodo|una durata) di)\s+[^.;\n]{2,60}',
            caseSensitive: false,
          ).firstMatch(all)?.group(0),
          FieldKey.payment: _firstSentence(RegExp(r'(?:shall pay|agrees to pay|payment of|fee of|s.engage à payer|montant de|pagará|zahlt|pagherà)', caseSensitive: false)),
          FieldKey.termination: _firstSentence(RegExp(r'terminat|résili|rescisi|kündig|recesso|risoluzione', caseSensitive: false)),
          FieldKey.governingLaw: RegExp(
            r'(?:governed by (?:and construed in accordance with )?the laws? of|governing law[:\s]+|régi par (?:le )?(?:droit|la loi)|droit applicable[:\s]+|se regirá por las leyes de|unterliegt dem recht|regolato dalla legge)\s*([^.;\n]{2,60})',
            caseSensitive: false,
          ).firstMatch(all)?.group(1)?.trim(),
        };
      case DocType.cv:
        final head = parseBusinessCard((pages.values.firstOrNull ?? '').split('\n').take(14).join('\n'));
        String? section(String heading) {
          final lines = _lines;
          final h = RegExp('^(?:$heading)\\s*:?\\s*\$', caseSensitive: false);
          for (var i = 0; i < lines.length - 1; i++) {
            if (h.hasMatch(lines[i])) return lines.sublist(i + 1, math.min(lines.length, i + 4)).take(3).join(' · ');
          }
          return null;
        }

        return {
          FieldKey.name: head.name,
          FieldKey.role: head.title,
          FieldKey.email: head.emails.firstOrNull ?? _email.firstMatch(all)?.group(0),
          FieldKey.phone: head.phones.firstOrNull ?? _phone.firstMatch(all)?.group(0),
          FieldKey.experience: section('work experience|professional experience|experience|expérience(?: professionnelle)?|experiencia(?: laboral)?|berufserfahrung|esperienza(?: lavorativa)?'),
          FieldKey.education: section('education|formation|éducation|educación|formación|ausbildung|istruzione|formazione'),
          FieldKey.skills: section('skills|compétences|competencias|habilidades|kenntnisse|fähigkeiten|competenze'),
        };
      case DocType.letter:
        final lines = _lines;
        String? signer;
        final close = RegExp(
          r'^(?:sincerely|yours (?:faithfully|truly|sincerely)|best regards|kind regards|regards|cordialement|bien à vous|atentamente|saludos|mit freundlichen grüßen|cordiali saluti|distinti saluti)',
          caseSensitive: false,
        );
        for (var i = 0; i < lines.length - 1; i++) {
          if (close.hasMatch(lines[i])) {
            signer = lines[i + 1];
            break;
          }
        }
        return {
          FieldKey.sender: signer,
          FieldKey.recipient: RegExp(r'^(?:dear|cher|chère|estimad[oa]|sehr geehrte[r]?|gentile|caro|cara)\s+([^,\n]{2,60})', caseSensitive: false, multiLine: true).firstMatch(all)?.group(1)?.trim(),
          FieldKey.date: _firstDate,
          FieldKey.subject: lbl(r'^(?:subject|re|objet|asunto|betreff|oggetto)\b'),
        };
      case DocType.bankStatement:
        return {
          FieldKey.accountHolder: lbl(r'\b(?:account holder|account name|titulaire(?: du compte)?|titular|kontoinhaber|intestatario)\b'),
          FieldKey.accountNumber: _mask(
            lbl(r'\b(?:iban|account (?:no|number)|n° de compte|numéro de compte|número de cuenta|kontonummer|numero di conto)\b', value: RegExp(r'[A-Z]{2}\d{2}[A-Z0-9 ]{8,30}|\d[\d ]{5,30}\d')),
          ),
          FieldKey.period: RegExp(
            r'(?:from|du|period|période|del|vom|dal)\s*:?\s*(' + dateRe.pattern + r')\s*(?:to|au|-|–|al|bis)\s*(' + dateRe.pattern + r')',
            caseSensitive: false,
          ).firstMatch(all)?.group(0),
          FieldKey.openingBalance: lbl(r'\b(?:opening balance|previous balance|solde (?:initial|précédent|ancien)|saldo (?:inicial|anterior)|anfangssaldo|saldo iniziale)\b', value: amountRe),
          FieldKey.closingBalance: lbl(r'\b(?:closing balance|new balance|ending balance|solde (?:final|nouveau)|saldo final|endsaldo|saldo finale)\b', value: amountRe),
          FieldKey.currency: parseReceipt(all).currency,
        };
      case DocType.meetingNotes:
        return {
          FieldKey.title: _title,
          FieldKey.date: _firstDate,
          FieldKey.attendees: lbl(r'\b(?:attendees|participants|present|présents|asistentes|teilnehmer|partecipanti)\b', maxLen: 200),
          FieldKey.decisions: _firstSentence(RegExp(r'\b(?:decided|agreed|approved|resolved|décidé|convenu|approuvé|acordó|beschlossen|deciso)\b', caseSensitive: false)),
        };
      case DocType.academic:
        return {
          FieldKey.title: _title,
          FieldKey.author: lbl(r'^(?:authors?|by|auteurs?|autores?|autoren|autori)\b', maxLen: 160),
          FieldKey.date: _firstDate,
          FieldKey.abstract: () {
            final m = RegExp(r'\babstract\b[\s:.\-—]*([^\n]{20,})', caseSensitive: false).firstMatch(all)?.group(1);
            if (m == null) return null;
            return m.length > 260 ? '${m.substring(0, 260).trimRight()}…' : m;
          }(),
          FieldKey.keywords: lbl(r'\b(?:keywords|key words|mots[- ]clés|palabras clave|schlüsselwörter|parole chiave)\b', maxLen: 200),
        };
      case DocType.legal:
        final vs = RegExp(r'([A-Z][^\n]{2,60}?)\s+(?:v\.|vs\.?|c/|contre|against|gegen|contro)\s+([A-Z][^\n,]{2,60})').firstMatch(_front);
        return {
          FieldKey.title: _title,
          FieldKey.court: RegExp(r'^[^\n]*\b(?:court|tribunal|cour|juzgado|gericht|tribunale)\b[^\n]{0,80}', caseSensitive: false, multiLine: true).firstMatch(_front)?.group(0)?.trim(),
          FieldKey.caseNumber: lbl(r'\b(?:case no|case number|docket|affaire n°|n° rg|rg n°|n° de rôle|expediente|aktenzeichen|numero di ruolo)\b'),
          FieldKey.parties: vs == null ? null : '${vs.group(1)!.trim()} · ${vs.group(2)!.trim()}',
          FieldKey.date: _firstDate,
        };
      case DocType.report || DocType.specification || DocType.generic:
        return {
          FieldKey.title: _title,
          FieldKey.author: lbl(r'^(?:authors?|prepared by|written by|by|auteurs?|rédigé par|préparé par|autor(?:es)?|elaborado por|verfasser|erstellt von|autori?|redatto da)\b', maxLen: 120),
          FieldKey.date: _firstDate,
        };
    }
  }

  /// Structured summary of this document. [keyPoints] are the most representative sentences, quoted.
  DocumentSummary summarize({int keyPoints = 5}) {
    final (type, _) = classify();
    final values = _extract(type);
    final fields = [for (final k in summaryFieldsFor[type]!) SummaryField(k, values[k], source: k == FieldKey.accountNumber ? null : locate(values[k]))];
    final ks = DocIndex(_passages).keySentences(k: keyPoints);
    return DocumentSummary(
      type: type,
      fields: fields,
      keyPoints: [for (final s in ks) KeyPoint(s.sentence.trim(), source: SourceRef(s.passage.doc, s.passage.page, quote: s.sentence))],
      generated: false,
      pageCount: pageCount,
    );
  }

  /// Direct, extracted answer for common factual questions ("what's the total?", "when is it due?").
  /// Returns null when the question isn't one of those or the fact isn't in the document.
  SummaryField? answerField(String question) {
    final q = question.toLowerCase();
    final map = <RegExp, List<FieldKey>>{
      RegExp(r'total|how much|amount|combien|montant|cuánto|importe|wie viel|betrag|quanto|importo|المبلغ|كم'): [FieldKey.total, FieldKey.closingBalance, FieldKey.payment],
      RegExp(r'due|deadline|pay by|échéance|quand.*payer|vencimiento|fällig|scadenza'): [FieldKey.dueDate],
      RegExp(r'invoice (?:no|number)|numéro de facture|número de factura|rechnungsnummer'): [FieldKey.invoiceNumber],
      RegExp(r'\btax\b|\bvat\b|\btva\b|\biva\b|mwst'): [FieldKey.tax],
      RegExp(r'parties|who (?:signed|are)|between whom|entre qui|partes|vertragsparteien'): [FieldKey.parties],
      RegExp(r'governing law|which law|droit applicable|ley aplicable'): [FieldKey.governingLaw],
      RegExp(r'terminat|résili|cancel|kündig'): [FieldKey.termination],
      RegExp(r'how long|duration|term\b|durée|duración|laufzeit|durata'): [FieldKey.term],
      RegExp(r'who (?:is|sent)|sender|expéditeur|remitente|absender'): [FieldKey.sender, FieldKey.name],
      RegExp(r'email|e-mail|courriel|correo'): [FieldKey.email],
      RegExp(r'phone|téléphone|teléfono|telefon'): [FieldKey.phone],
    };
    final (type, _) = classify();
    final values = _extract(type);
    for (final e in map.entries) {
      if (!e.key.hasMatch(q)) continue;
      for (final k in e.value) {
        final v = values[k];
        if (v != null) return SummaryField(k, v, source: locate(v));
      }
    }
    return null;
  }
}
