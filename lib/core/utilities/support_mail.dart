import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../errors/error_log.dart';
import '../services/platform_bridge.dart';

/// Subject + footer that tell the support inbox the message comes from the Android app (English: for the team).
@visibleForTesting
({String subject, String body}) supportMailContent(String topic,
        {required String version, required int sdk, required String device, required String language, String? details}) =>
    (
      subject: '[PDF NOVA Android] $topic',
      body: '${details == null ? '' : '\n\n$details'}\n\n\n---\nSent from the PDF NOVA Android app\n'
          'App version: $version\nAndroid: API $sdk\nDevice: $device\nLanguage: $language\n',
    );

/// Opens the mail app to [AppConfig.supportEmail] with the subject and footer above; [details] (e.g. a reported AI
/// answer) goes in the body, where the user sees and can edit it before sending.
Future<void> mailSupport(BuildContext context, String topic, {String? details}) async {
  final language = Localizations.localeOf(context).toLanguageTag();
  final v = await PlatformBridge.instance.appVersion();
  final errors = await ErrorLog.recent();
  final m = supportMailContent(topic,
      version: v == null ? 'unknown' : '${v.name} (${v.code})',
      sdk: await PlatformBridge.instance.sdkInt(),
      device: v?.device ?? 'unknown',
      language: language,
      details: errors == null ? details : '${details ?? ''}\n\nRecent app errors (no document content):\n$errors'.trim());
  final q = 'subject=${Uri.encodeComponent(m.subject)}&body=${Uri.encodeComponent(m.body)}';
  await launchUrl(Uri.parse('mailto:${AppConfig.supportEmail}?$q'));
}
