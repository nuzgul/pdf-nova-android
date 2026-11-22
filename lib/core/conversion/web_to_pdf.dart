import 'package:flutter/services.dart';

import '../errors/pdf_nova_failure.dart';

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

const _channel = MethodChannel('pdfnova/web');

/// The phone's own WebView loads the page (no PDF NOVA server involved) and Android's print pipeline
/// writes it as a PDF (A4 or Letter, portrait or landscape, [marginMils] thousandths of an inch) with real,
/// selectable text. [script] runs in the page before printing ([webCaptureScript]). Pages behind a login or paywall
/// render as the site serves them to a signed-out visitor: nothing is bypassed.
Future<({Uint8List pdf, String? title})> webPageToPdf(Uri url, {bool letter = false, bool landscape = false, int marginMils = 500, String? script}) async {
  try {
    final r = await _channel.invokeMapMethod<String, Object?>('toPdf', {'url': url.toString(), 'letter': letter, 'landscape': landscape, 'marginMils': marginMils, 'script': ?script});
    final pdf = r?['pdf'] as Uint8List?;
    if (pdf == null || pdf.length < 200) throw const PdfNovaFailure(FailureKind.conversionFailed, detail: 'empty');
    final title = (r?['title'] as String?)?.trim();
    return (pdf: pdf, title: title == null || title.isEmpty || title == url.toString() ? null : title);
  } on PlatformException catch (e) {
    throw PdfNovaFailure(e.code == 'timeout' || e.code == 'network' ? FailureKind.networkUnavailable : FailureKind.conversionFailed, detail: e.code);
  }
}

/// Page clean-up run before printing, or null when nothing is asked. [reader]: keep the main article (an
/// `<article>` or `<main>` when the page has one) and hide menus, sidebars, footers and ad frames. [hideBanners]:
/// hide cookie / consent banners and fixed overlays (they are only hidden in the copy, never accepted).
/// [expand]: open `<details>` blocks and collapsed sections. [light]: print in light colours.
String? webCaptureScript({bool reader = false, bool hideBanners = false, bool expand = false, bool light = false}) {
  if (!reader && !hideBanners && !expand && !light) return null;
  final css = <String>[
    if (reader) 'nav,aside,footer,header nav,[role=navigation],[role=complementary],[role=banner] nav,iframe,[class*=advert],[id^=ad-],[class*=sidebar],[class*=share]{display:none!important}',
    if (hideBanners) '[id*=cookie],[class*=cookie],[id*=consent],[class*=consent],[id*=gdpr],[class*=gdpr],[id*=onetrust],[class*=onetrust],[id*=didomi],[class*=didomi],[class*=paywall],[class*=modal-backdrop]{display:none!important}html,body{overflow:visible!important;position:static!important}',
    if (light) ':root{color-scheme:light!important}html,body{background:#fff!important;color:#111!important}',
  ].join();
  final js = StringBuffer('(function(){try{');
  if (css.isNotEmpty) js.write("var s=document.createElement('style');s.textContent=${_jsString(css)};document.head.appendChild(s);");
  if (hideBanners) {
    js.write(
      "document.querySelectorAll('body *').forEach(function(e){var c=getComputedStyle(e);if((c.position==='fixed'||c.position==='sticky')&&e.offsetHeight>window.innerHeight*0.3){e.style.display='none';}});",
    );
  }
  if (expand) js.write("document.querySelectorAll('details').forEach(function(d){d.open=true;});document.querySelectorAll('.collapse').forEach(function(e){e.classList.add('show');});");
  if (reader) {
    js.write("var m=document.querySelector('article')||document.querySelector('main');if(m&&m.innerText.length>400){document.body.innerHTML='';document.body.appendChild(m);}");
  }
  js.write('}catch(e){}})();');
  return js.toString();
}

String _jsString(String s) => "'${s.replaceAll(r'\', r'\\').replaceAll("'", r"\'")}'";
