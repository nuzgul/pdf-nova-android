import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/ai/ai_models.dart';
import 'package:pdf_nova/core/ai/doc_index.dart';
import 'package:pdf_nova/core/ai/document_analyzer.dart';
import 'package:pdf_nova/core/ai/task_extractor.dart';

AiCorpus corpus(List<String> pages, {String name = 'doc.pdf'}) => AiCorpus([name], [pages]);
String? field(DocumentSummary s, FieldKey k) => s.fields.firstWhere((f) => f.key == k).value;
int? fieldPage(DocumentSummary s, FieldKey k) => s.fields.firstWhere((f) => f.key == k).source?.page;

const invoice = [
  '''Nimbus Labs SARL
12 Rue de Marseille, Tunis
INVOICE
Invoice No: INV-2026-0142
Invoice date: 03/09/2026
Bill to:
Acme Trading Ltd
Description Qty Price
Consulting services 10 150.00''',
  '''Subtotal 1,500.00
VAT 19% 285.00
Total due 1,785.00 EUR
Due date: 03/10/2026
Payment terms: Net 30. Please pay by bank transfer.''',
];

const contract = [
  '''SERVICE AGREEMENT
This Service Agreement is made between Nimbus Labs SARL (the "Provider") and Acme Trading Ltd (the "Client").
Effective date: 1 October 2026
The Provider shall deliver the monthly report no later than the 5th day of each month.
The Client shall pay a fee of 2,000.00 EUR within 30 days of each invoice.''',
  '''This Agreement is entered into for a period of 12 months and renews automatically.
Either party may terminate this Agreement with 60 days' written notice.
This Agreement shall be governed by the laws of Tunisia.
The headings shall not affect interpretation.''',
];

void main() {
  group('classification', () {
    test('recognises the common document types', () {
      expect(DocumentAnalyzer(corpus(invoice)).classify().$1, DocType.invoice);
      expect(DocumentAnalyzer(corpus(contract)).classify().$1, DocType.contract);
      expect(
        DocumentAnalyzer(corpus(['Curriculum Vitae\nJane Doe\nWork experience\nSenior Engineer, Foo Inc (2020–2026)\nEducation\nMSc Computer Science\nSkills\nDart, Flutter, SQL'])).classify().$1,
        DocType.cv,
      );
      expect(
        DocumentAnalyzer(
          corpus([
            'Madame, Monsieur,\nObjet : Résiliation de mon abonnement\nJe vous prie de bien vouloir résilier mon abonnement.\nVeuillez agréer mes salutations distinguées.\nCordialement,\nAmine Trabelsi',
          ]),
        ).classify().$1,
        DocType.letter,
      );
      expect(
        DocumentAnalyzer(
          corpus([
            'Meeting minutes – Product sync\nAttendees: Sarah, Omar, Lina\nAgenda\n1. Release\nDecisions\nWe agreed to ship on Friday.\nAction items:\nOmar to update the changelog\nLina to prepare the demo by Thursday',
          ]),
        ).classify().$1,
        DocType.meetingNotes,
      );
      expect(
        DocumentAnalyzer(corpus(['Bank statement\nAccount holder: Jane Doe\nIBAN: TN59 1000 6035 1835 9847 8831\nOpening balance 1,200.00 TND\nClosing balance 950.50 TND'])).classify().$1,
        DocType.bankStatement,
      );
      expect(DocumentAnalyzer(corpus(['Holiday photos from the trip.', 'We visited the lake and the mountains.'])).classify().$1, DocType.generic);
    });
  });

  group('invoice summary', () {
    test('fields with their pages; nothing invented', () {
      final s = DocumentAnalyzer(corpus(invoice)).summarize();
      expect(s.type, DocType.invoice);
      expect(s.generated, isFalse);
      expect(field(s, FieldKey.invoiceNumber), 'INV-2026-0142');
      expect(fieldPage(s, FieldKey.invoiceNumber), 0);
      expect(field(s, FieldKey.buyer), 'Acme Trading Ltd');
      expect(field(s, FieldKey.issueDate), '03/09/2026');
      expect(field(s, FieldKey.dueDate), '03/10/2026');
      expect(fieldPage(s, FieldKey.dueDate), 1);
      expect(field(s, FieldKey.total), '1,785.00');
      expect(field(s, FieldKey.tax), '285.00');
      expect(field(s, FieldKey.currency), 'EUR');
      expect(field(s, FieldKey.paymentTerms), startsWith('Net 30'));
      expect(s.pageCount, 2);
    });

    test('direct answers to factual questions', () {
      final a = DocumentAnalyzer(corpus(invoice));
      expect(a.answerField('What is the total amount?')!.value, '1,785.00');
      expect(a.answerField('When is it due?')!.value, '03/10/2026');
      expect(a.answerField('Who wrote the poem?'), isNull);
    });
  });

  group('contract summary', () {
    test('parties, dates, term, termination, law', () {
      final s = DocumentAnalyzer(corpus(contract)).summarize();
      expect(s.type, DocType.contract);
      expect(field(s, FieldKey.parties), 'Nimbus Labs SARL · Acme Trading Ltd');
      expect(field(s, FieldKey.effectiveDate), '1 October 2026');
      expect(field(s, FieldKey.term), contains('12 months'));
      expect(field(s, FieldKey.termination), contains('60 days'));
      expect(fieldPage(s, FieldKey.termination), 1);
      expect(field(s, FieldKey.governingLaw), 'Tunisia');
    });
  });

  test('bank statement masks the account number', () {
    final s = DocumentAnalyzer(corpus(['Bank statement\nAccount holder: Jane Doe\nIBAN: TN59 1000 6035 1835 9847 8831\nOpening balance 1,200.00 TND\nClosing balance 950.50 TND'])).summarize();
    expect(field(s, FieldKey.accountNumber), '•••• 8831');
    expect(fieldPage(s, FieldKey.accountNumber), isNull, reason: 'no link that would reveal the number');
    expect(field(s, FieldKey.closingBalance), '950.50 TND');
  });

  test('missing facts stay empty', () {
    final s = DocumentAnalyzer(corpus(['INVOICE\nThank you for your business.'])).summarize();
    expect(field(s, FieldKey.dueDate), isNull);
    expect(field(s, FieldKey.buyer), isNull);
  });

  group('tasks & deadlines', () {
    test('contract obligations with responsible party, deadline, amount and page', () {
      final tasks = extractTasks(corpus(contract));
      final report = tasks.firstWhere((t) => t.task.contains('monthly report'));
      expect(report.responsible, 'Provider');
      expect(report.deadline, contains('no later than'));
      expect(report.source!.page, 0);
      final pay = tasks.firstWhere((t) => t.task.contains('fee'));
      expect(pay.responsible, 'Client');
      expect(pay.amount, '2,000.00 EUR');
      expect(pay.deadline, 'within 30 days of each invoice');
      expect(tasks.any((t) => t.task.contains('governed by')), isFalse, reason: 'boilerplate is not a task');
      expect(tasks.any((t) => t.task.contains('headings')), isFalse);
    });

    test('meeting action items without cue words', () {
      final tasks = extractTasks(corpus(['Meeting minutes\nAction items:\nOmar to update the changelog\nLina to prepare the demo by Thursday\n\nNext meeting: 12/10/2026']));
      expect(tasks.map((t) => t.task), containsAll(['Omar to update the changelog', 'Lina to prepare the demo by Thursday']));
      expect(tasks.firstWhere((t) => t.task.startsWith('Lina')).responsible, 'Lina');
      expect(tasks.firstWhere((t) => t.task.startsWith('Lina')).deadline, 'by Thursday');
    });

    test('French request with a deadline', () {
      final tasks = extractTasks(corpus(['Veuillez nous retourner le contrat signé avant le 15 novembre 2026.']));
      expect(tasks.single.deadline, isNotNull);
    });

    test('no tasks → empty list (the UI shows the explicit empty message)', () {
      expect(extractTasks(corpus(['A short story about a cat who liked the sun.'])), isEmpty);
    });
  });
}
