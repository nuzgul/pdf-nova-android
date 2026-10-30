// A cloud AI citation opens the viewer with its quote highlighted. On the phone the quote "Payment terms Pay within
// 30 days." spans two lines of the page, and the plain search found nothing ("Aucun résultat").
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/features/viewer/pdf_viewer_screen.dart';

void main() {
  test('a quote matches the page text across line breaks, extra spaces and case', () {
    final p = quotePattern('Payment terms Pay within 30 days.');
    for (final page in ['Payment terms\r\nPay within 30 days.', 'payment  terms\nPAY within 30 days.', 'Payment termsPay within 30 days.']) {
      expect(p.hasMatch(page), isTrue, reason: page);
    }
    expect(p.hasMatch('Payment terms: pay within 60 days.'), isFalse);
    expect(quotePattern('Fee (1.5%) applies').hasMatch('Fee (1.5%)\napplies'), isTrue, reason: 'regex characters are literal');
  });
}
