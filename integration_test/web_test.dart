import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdf_nova/core/conversion/web_to_pdf.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdfrx/pdfrx.dart';

// Needs network on the device. Run: flutter test integration_test/web_test.dart -d <device>
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('web page to PDF keeps real text', (t) async {
    await pdfrxFlutterInitialize();
    final r = await webPageToPdf(parseWebUrl('example.com')!);
    expect(r.title, contains('Example'));
    final d = await PdfDocument.openData(r.pdf);
    expect(await pageText(d.pages.first), contains('Example Domain'));
    await d.dispose();
  });
}
