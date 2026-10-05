// Generates QA sample PDFs (text-searchable, multi-page) into test_assets/.
// Usage: dart run tool/gen_samples.dart
import 'dart:io';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

Future<void> main() async {
  final out = Directory('test_assets')..createSync(recursive: true);
  for (final pages in [10, 100, 500]) {
    final doc = pw.Document(title: 'PDF NOVA sample $pages', author: 'PDF NOVA QA', subject: 'Sample', keywords: 'qa,sample', creator: 'gen_samples');
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (_) => [
          for (var i = 1; i <= pages; i++) ...[
            pw.Header(level: 1, text: 'Section $i — Quarterly Report'),
            pw.Paragraph(
              text:
                  'Operating cash flow grew by ${i % 40 + 3}.${i % 9}% quarter-over-quarter. Invoice number INV-${1000 + i}. '
                  'Termination conditions are described in clause $i. The total amount due is \$${(i * 137.5).toStringAsFixed(2)}.',
            ),
            pw.TableHelper.fromTextArray(
              data: [
                ['Metric', 'Q1', 'Q2', 'Q3'],
                ['Revenue', '${i}1.2M', '${i}4.8M', '${i}6.0M'],
                ['Margin', '20.3%', '23.4%', '24.1%'],
              ],
            ),
            pw.NewPage(),
          ],
        ],
      ),
    );
    final f = File('${out.path}/sample_${pages}p.pdf');
    await f.writeAsBytes(await doc.save());
    stdout.writeln('${f.path} ${f.lengthSync()} bytes');
  }
}
