import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/features/forms/autofill_profile.dart';

void main() {
  test('form field names map to profile entries in several languages', () {
    expect(autofillKeyFor('Applicant_Email'), 'email');
    expect(autofillKeyFor('Nom de famille'), 'lastName');
    expect(autofillKeyFor('first-name'), 'firstName');
    expect(autofillKeyFor('Name'), 'fullName');
    expect(autofillKeyFor('ZIP code'), 'postcode');
    expect(autofillKeyFor('Business name'), 'company');
    expect(autofillKeyFor('Street address'), 'address');
    expect(autofillKeyFor('Signature'), isNull);
    expect(isDateField('Date_signed'), isTrue);
    expect(isDateField('Update notes'), isFalse);
  });

  test('profile store round trip keeps only known, non-empty entries', () async {
    final dir = Directory.systemTemp.createTempSync('autofill');
    final store = AutofillProfileStore(root: dir);
    expect(await store.load(), isEmpty);
    await store.save({'email': 'a@b.co', 'phone': ' ', 'unknown': 'x'});
    expect(await store.load(), {'email': 'a@b.co'});
  });
}
