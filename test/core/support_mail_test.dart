import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/config/app_config.dart';
import 'package:pdf_nova/core/utilities/support_mail.dart';

void main() {
  test('support mail says it comes from the Android app', () {
    final m = supportMailContent('Support', version: '1.0.0 (12)', sdk: 35, device: 'Samsung SM-A155F', language: 'fr');
    expect(m.subject, '[PDF NOVA Android] Support');
    expect(m.body, contains('Sent from the PDF NOVA Android app'));
    expect(m.body, contains('App version: 1.0.0 (12)'));
    expect(m.body, contains('Android: API 35'));
    expect(m.body, contains('Device: Samsung SM-A155F'));
    expect(AppConfig.supportEmail, 'support@pdf-nova.com');
  });

  test('a reported AI answer goes in the body, above the footer (Google Play AI-content reporting)', () {
    final m = supportMailContent('AI answer report', version: '1.0.0 (2)', sdk: 36, device: 'Pixel', language: 'en', details: 'Reported AI answer:\nhello');
    expect(m.subject, '[PDF NOVA Android] AI answer report');
    expect(m.body.indexOf('Reported AI answer:\nhello'), lessThan(m.body.indexOf('Sent from the PDF NOVA Android app')));
  });
}
