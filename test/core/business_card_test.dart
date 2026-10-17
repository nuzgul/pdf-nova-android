import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/scanner/business_card.dart';
import 'package:pdf_nova/core/services/platform_bridge.dart';

void main() {
  test('reads the usual card fields', () {
    final c = parseBusinessCard('''
Sarah Ben Ali
Marketing Director
Nimbus Labs SARL
12 Rue de Marseille, 1002 Tunis
Tel: +216 71 234 567
Mob. +216 98 765 432
Fax: +216 71 234 568
sarah.benali@nimbuslabs.tn
www.nimbuslabs.tn
''');
    expect(c.name, 'Sarah Ben Ali');
    expect(c.title, 'Marketing Director');
    expect(c.company, 'Nimbus Labs SARL');
    expect(c.address, contains('Rue de Marseille'));
    expect(c.phones, ['+216 71 234 567', '+216 98 765 432'], reason: 'fax excluded');
    expect(c.emails, ['sarah.benali@nimbuslabs.tn']);
    expect(c.websites, ['www.nimbuslabs.tn']);
  });

  test('missing fields stay empty — nothing is invented', () {
    final c = parseBusinessCard('JOHN SMITH\njohn@example.com');
    expect(c.name, 'JOHN SMITH');
    expect(c.title, isNull);
    expect(c.company, isNull);
    expect(c.address, isNull);
    expect(c.phones, isEmpty);
    expect(c.websites, isEmpty, reason: 'the email domain is not a website');
    expect(parseBusinessCard('   ').isEmpty, isTrue);
  });

  test('vCard is valid and escapes separators', () {
    final v = const ContactCard(name: 'Ana María López', company: 'Foo, Bar; Baz', phones: ['+34 600 000 000'], emails: ['ana@foo.es']).toVCard();
    expect(v, startsWith('BEGIN:VCARD\r\nVERSION:3.0'));
    expect(v, contains('N:López;Ana María;;;'));
    expect(v, contains(r'ORG:Foo\, Bar\; Baz'));
    expect(v, contains('TEL;TYPE=VOICE:+34 600 000 000'));
    expect(v, endsWith('END:VCARD'));
  });

  test('"Add to contacts" fields: only what was read, at most 3 phones / e-mails', () {
    final f = const ContactCard(name: 'Ana', phones: ['1', '2', '3', '4'], emails: ['a@b.c']).toContactFields();
    expect(f, {'name': 'Ana', 'phones': ['1', '2', '3'], 'emails': ['a@b.c']});
  });

  test('"Add to contacts" hands the fields to Android; no contacts app = false', () async {
    final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    PlatformBridge.debugAndroid = true;
    addTearDown(() => PlatformBridge.debugAndroid = null);
    const ch = MethodChannel('pdfnova/intent');
    Object? sent;
    var answer = true;
    messenger.setMockMethodCallHandler(ch, (call) async {
      if (call.method == 'addContact') sent = call.arguments;
      return answer;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(ch, null));
    final fields = const ContactCard(name: 'Ana', emails: ['a@b.c']).toContactFields();
    expect(await PlatformBridge.instance.addContact(fields), isTrue);
    expect(sent, {'name': 'Ana', 'emails': ['a@b.c']});
    answer = false;
    expect(await PlatformBridge.instance.addContact(fields), isFalse);
  });
}
