import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';

/// PDF NOVA web pages the app opens.
enum LegalPage {
  privacy(AppConfig.privacyPolicyUrl),
  terms(AppConfig.termsUrl);

  const LegalPage(this.url);
  final String url; // the English page
}

/// The website's languages besides English. The site serves English at `/page` and these at `/lang/page`
/// (checked on pdf-nova.com 2026-10-15: /fr|ar|es|de|it/privacy and /terms answer 200 with that `lang` and Arabic
/// `dir="rtl"`; `/en/page` redirects to `/page`; an unknown prefix is a 404). Any other code opens English.
const websiteLanguages = {'fr', 'ar', 'es', 'de', 'it'};

/// [page] in the app's language [languageCode] (never the device's: callers pass the app's resolved locale).
Uri legalUrl(LegalPage page, String languageCode) {
  final u = Uri.parse(page.url);
  return websiteLanguages.contains(languageCode) ? u.replace(pathSegments: [languageCode, ...u.pathSegments]) : u;
}

/// Opens [page] in the browser, in the language PDF NOVA is shown in.
Future<bool> openLegalPage(BuildContext context, LegalPage page) => launchUrl(legalUrl(page, Localizations.localeOf(context).languageCode), mode: LaunchMode.externalApplication);
