// Round 8 #67: the Android surface stays minimal. Reads the source manifests and the backup rules (the merged
// manifest adds only plugin components, checked in docs/SECURITY.md).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

const _a = 'http://schemas.android.com/apk/res/android';

XmlDocument _read(String path) => XmlDocument.parse(File(path).readAsStringSync());
String? _attr(XmlElement e, String name) => e.getAttribute(name, namespaceUri: _a);

void main() {
  final manifest = _read('android/app/src/main/AndroidManifest.xml');
  final app = manifest.findAllElements('application').single;

  test('no backup, no cleartext in the main manifest; only the debug overlay allows http', () {
    expect(_attr(app, 'allowBackup'), 'false');
    expect(_attr(app, 'fullBackupContent'), 'false');
    expect(_attr(app, 'dataExtractionRules'), '@xml/data_extraction_rules');
    expect(_attr(app, 'usesCleartextTraffic'), 'false');
    expect(File('android/app/src/profile/AndroidManifest.xml').readAsStringSync(), isNot(contains('usesCleartextTraffic')));
  });

  test('cloud backup and device transfer exclude every app data domain, device-protected ones included', () {
    final rules = _read('android/app/src/main/res/xml/data_extraction_rules.xml');
    const domains = {'root', 'file', 'database', 'sharedpref', 'external', 'device_root', 'device_file', 'device_database', 'device_sharedpref'};
    for (final section in ['cloud-backup', 'device-transfer']) {
      final s = rules.findAllElements(section).single;
      expect(s.findElements('include'), isEmpty, reason: section);
      expect(s.findElements('exclude').map((e) => e.getAttribute('domain')).toSet(), domains, reason: section);
      expect(s.findElements('exclude').where((e) => e.getAttribute('path') != null), isEmpty, reason: '$section: whole domains');
    }
  });

  test('only the launcher activity (and the Facebook login return) is exported; it opens content:// PDFs / Office / text only and has its own task', () {
    // tools:node="remove" takes a library's component OUT of the merged manifest (the Facebook SDK's init provider).
    bool removed(XmlElement e) => e.getAttribute('node', namespaceUri: 'http://schemas.android.com/tools') == 'remove';
    final components = app.childElements.where((e) => const {'activity', 'activity-alias', 'service', 'receiver', 'provider'}.contains(e.localName) && !removed(e));
    for (final c in components) {
      expect(_attr(c, 'exported'), isNotNull, reason: '${_attr(c, 'name')} must say whether it is exported');
    }
    expect(components.where((c) => _attr(c, 'exported') == 'true').map((c) => _attr(c, 'name')), ['.MainActivity', 'com.facebook.CustomTabActivity']);
    expect(app.findElements('provider').where((e) => !removed(e)), isEmpty, reason: 'PDF NOVA declares no FileProvider of its own');
    // Continue with Facebook (round 12): the browser login comes back through VIEW on the app's own fb<app id> scheme
    // (a dead scheme when no id is built in) — no host, no web link, nothing else.
    final fb = components.singleWhere((c) => _attr(c, 'name') == 'com.facebook.CustomTabActivity').findElements('intent-filter').single;
    expect(fb.findElements('action').map((e) => _attr(e, 'name')), ['android.intent.action.VIEW']);
    expect(fb.findElements('data').map((d) => _attr(d, 'scheme')), [r'${facebookScheme}']);
    expect(fb.findElements('data').map((d) => _attr(d, 'host')).whereType<String>(), isEmpty);

    final main = components.singleWhere((c) => _attr(c, 'name') == '.MainActivity');
    expect(_attr(main, 'taskAffinity'), '', reason: 'no task hijacking (StrandHogg)');
    for (final filter in main.findElements('intent-filter')) {
      final actions = filter.findElements('action').map((e) => _attr(e, 'name')).toList();
      final data = filter.findElements('data').toList();
      if (actions.contains('android.intent.action.MAIN')) continue;
      expect(actions, anyOf(equals(['android.intent.action.VIEW']), equals(['android.intent.action.SEND'])));
      // Round 20: Word / Excel / PowerPoint (and text, "Open with" only) are converted to a PDF on the phone.
      const office = {
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        'application/vnd.openxmlformats-officedocument.presentationml.presentation',
      };
      final allowed = {'application/pdf', ...office, if (actions.first == 'android.intent.action.VIEW') 'text/plain'};
      final mimes = data.map((d) => _attr(d, 'mimeType')).whereType<String>();
      expect(mimes, isNotEmpty);
      expect(mimes.where((m) => !allowed.contains(m)), isEmpty, reason: 'no wildcard or other types');
      expect(data.map((d) => _attr(d, 'host')).whereType<String>(), isEmpty, reason: 'no web deep links');
      final schemes = data.map((d) => _attr(d, 'scheme')).whereType<String>().toList();
      expect(schemes, actions.first == 'android.intent.action.VIEW' ? ['content'] : isEmpty, reason: 'no file:// or http(s)://');
    }
  });

  test('an opened or shared PDF is never a route: Flutter deep linking is off on the launcher activity', () {
    // On by default since Flutter 3.27: the VIEW intent's content:// URI also went to go_router, matched no route
    // and its error page ("Something went wrong") covered the viewer PlatformBridge had opened.
    final main = app.findElements('activity').singleWhere((c) => _attr(c, 'name') == '.MainActivity');
    final flag = main.findElements('meta-data').where((m) => _attr(m, 'name') == 'flutter_deeplinking_enabled');
    expect(flag.map((m) => _attr(m, 'value')), ['false']);
  });

  test('incoming files: the native side copies content:// streams of other apps only', () {
    final kt = File('android/app/src/main/kotlin/com/pdfnova/app/MainActivity.kt').readAsStringSync();
    expect(kt, contains('uri.scheme != "content" || isOwnProvider(uri)'));
    // A user-qualified authority ("0@<own provider>") resolves through the part after '@' (audit 2026-11-21).
    expect(kt, contains("resolveContentProvider((uri.authority ?: return true).substringAfterLast('@'), 0)?.packageName == packageName"));
  });
}
