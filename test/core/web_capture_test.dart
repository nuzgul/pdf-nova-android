import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/conversion/web_to_pdf.dart';

void main() {
  test('capture script: nothing asked → no script; each option adds its own clean-up', () {
    expect(webCaptureScript(), isNull);
    final all = webCaptureScript(reader: true, hideBanners: true, expand: true, light: true)!;
    expect(all, startsWith('(function(){try{'));
    expect(all, contains("querySelector('article')"));
    expect(all, contains('cookie'));
    expect(all, contains("querySelectorAll('details')"));
    expect(all, contains('color-scheme:light'));
    expect(webCaptureScript(expand: true), isNot(contains('cookie')));
    // The CSS is passed as one quoted JS string: no raw quote may break out of it.
    expect(RegExp(r"textContent='[^']*'").hasMatch(all), isTrue);
  });

  test('URL parsing upgrades to https and rejects non-addresses', () {
    expect(parseWebUrl('example.com/a')?.toString(), 'https://example.com/a');
    expect(parseWebUrl('http://example.com')?.scheme, 'https');
    expect(parseWebUrl('not a url'), isNull);
  });
}
