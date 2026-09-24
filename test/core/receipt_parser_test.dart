import 'package:flutter_test/flutter_test.dart';
import 'package:paperly/core/ocr/receipt_parser.dart';

void main() {
  test('English receipt', () {
    const t = '''
Element Architects
Studio 4B, 102 Metro Boulevard
Tel 555-0101
Invoice No: EA-2024-0891
Date 24/10/2024
Concept Elevation Blueprint 1,240.00
Structural Permit Filing 380.00
Subtotal 1,745.50
Tax (VAT 8.5%) 148.37
Total Paid \$1,893.87
''';
    final f = parseReceipt(t);
    expect(f.vendor, 'Element Architects');
    expect(f.date, '24/10/2024');
    expect(f.total, '1,893.87');
    expect(f.tax, '148.37');
    expect(f.currency, 'USD');
    expect(f.invoiceNumber, 'EA-2024-0891');
  });

  test('French invoice with comma decimals', () {
    const t = '''
Boulangerie Dupont
Facture n° F-2031
12 sept. 2026
Pain 2,40
Total HT 10,00
TVA 20% 2,00
Total TTC 12,00 €
''';
    final f = parseReceipt(t);
    expect(f.vendor, 'Boulangerie Dupont');
    expect(f.total, '12,00');
    expect(f.tax, '2,00');
    expect(f.currency, 'EUR');
    expect(f.invoiceNumber, 'F-2031');
    expect(parseAmount('1.234,56'), 1234.56);
    expect(parseAmount('1,234.56'), 1234.56);
  });

  test('fallback to largest amount and CSV escaping (formula injection)', () {
    final f = parseReceipt('Shop\nitem 3.00\nitem 4.50\n7.50');
    expect(f.total, '7.50');
    expect(csvEscape('=HYPERLINK("x")'), '"\'=HYPERLINK(""x"")"');
    expect(csvEscape('a,b'), '"a,b"');
    expect(ReceiptFields(vendor: 'A').toCsv(), 'vendor,date,total,tax,currency,invoice_number\nA,,,,,\n');
  });
}
