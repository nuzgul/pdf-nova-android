import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../services/platform_bridge.dart';

/// Subject + footer that tell the support inbox the message comes from the Android app (English: for the team).
@visibleForTesting
({String subject, String body}) supportMailContent(String topic,
        {required String version, required int sdk, required String device, required String language}) =>
    (
      subject: '[PDF NOVA Android] $topic',
      body: '\n\n\n---\nSent from the PDF NOVA Android app\n'
          'App version: $version\nAndroid: API $sdk\nDevice: $device\nLanguage: $language\n',
    );

/// Opens the mail app to [AppConfig.supportEmail] with the subject and footer above.
Future<void> mailSupport(BuildContext context, String topic) async {
  final language = Localizations.localeOf(context).toLanguageTag();
  final v = await PlatformBridge.instance.appVersion();
  final m = supportMailContent(topic,
      version: v == null ? 'unknown' : '${v.name} (${v.code})',
      sdk: await PlatformBridge.instance.sdkInt(),
      device: v?.device ?? 'unknown',
      language: language);
  final q = 'subject=${Uri.encodeComponent(m.subject)}&body=${Uri.encodeComponent(m.body)}';
  await launchUrl(Uri.parse('mailto:${AppConfig.supportEmail}?$q'));
}
