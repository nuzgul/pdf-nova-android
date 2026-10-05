import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/files/smart_category.dart';

void main() {
  test('file names decide first', () {
    expect(suggestCategory('Facture_2026-03.pdf'), 'invoices');
    expect(suggestCategory('scan passport front.pdf'), 'id_documents');
    expect(suggestCategory('Contrat de location.pdf'), 'contracts');
    expect(suggestCategory('عقد العمل.pdf'), 'contracts');
    expect(suggestCategory("Avis d'imposition 2025.pdf"), 'tax');
    expect(suggestCategory('Steuererklärung 2025.pdf'), 'tax');
    expect(suggestCategory('Facture TVA 19%.pdf'), 'invoices', reason: 'VAT on an invoice is not a tax paper');
  });

  test('body text needs more than one weak mention', () {
    expect(suggestCategory('scan_001.pdf', 'RECEIPT  Thank you for your purchase  Total 12.00'), 'receipts');
    expect(suggestCategory('scan_002.pdf', 'Meeting notes'), isNull, reason: 'single weak hit');
    expect(suggestCategory('document.pdf'), isNull);
  });

  test('keywords match whole words only', () {
    expect(suggestCategory('uniform.pdf'), isNull, reason: '"form" inside "uniform"');
    expect(suggestCategory('Application form.pdf'), 'forms');
  });
}
