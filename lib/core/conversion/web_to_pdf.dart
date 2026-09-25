import 'package:flutter/services.dart';

import '../errors/paperly_failure.dart';

/// Normalises user input to an https URL, or null when it isn't a web address. `http://` is upgraded: the app
/// forbids cleartext traffic, and nearly every site serves HTTPS.
Uri? parseWebUrl(String input) {
  var s = input.trim();
  if (s.isEmpty || s.contains(' ')) return null;
  if (!s.contains('://')) s = 'https://$s';
  final u = Uri.tryParse(s);
  if (u == null || !(u.isScheme('https') || u.isScheme('http')) || u.host.isEmpty || !u.host.contains('.')) return null;
  return u.isScheme('http') ? u.replace(scheme: 'https') : u;
}

const _channel = MethodChannel('paperly/web');

/// The phone's own WebView loads the page (no Paperly server involved) and Android's print pipeline
/// writes it as an A4 PDF with real, selectable text. Pages behind a login may render incompletely.
Future<({Uint8List pdf, String? title})> webPageToPdf(Uri url) async {
  try {
    final r = await _channel.invokeMapMethod<String, Object?>('toPdf', {'url': url.toString()});
    final pdf = r?['pdf'] as Uint8List?;
    if (pdf == null || pdf.length < 200) throw const PaperlyFailure(FailureKind.conversionFailed, detail: 'empty');
    final title = (r?['title'] as String?)?.trim();
    return (pdf: pdf, title: title == null || title.isEmpty || title == url.toString() ? null : title);
  } on PlatformException catch (e) {
    throw PaperlyFailure(e.code == 'timeout' ? FailureKind.networkUnavailable : FailureKind.conversionFailed, detail: e.code);
  }
}
