import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/pdf/redaction.dart';

void main() {
  test('card numbers must pass Luhn, phones need 9–15 digits', () {
    expect(piiValid(PiiKind.card, '4111 1111 1111 1111'), isTrue);
    expect(piiValid(PiiKind.card, '4111 1111 1111 1112'), isFalse);
    expect(piiValid(PiiKind.card, '1234 5678'), isFalse);
    expect(piiValid(PiiKind.phone, '+33 6 12 34 56 78'), isTrue);
    expect(piiValid(PiiKind.phone, '2024-01-15'), isFalse);
    expect(piiValid(PiiKind.email, 'a@b.co'), isTrue);
  });
}
