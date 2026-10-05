// OCR retest, round 6 (item 11), on a device/emulator with the real engines (ML Kit Latin, Tesseract ara+eng, PDFium):
// for each of the six languages a real text page (A4, 11 pt body, 17 pt title, Arimo / Noto Naskh) is rendered at
// 300 DPI and saved as an image-only scan PDF. Then, as the OCR tool does it:
// - OCR Text: the recognised text against the source text (word recall, character error rate), time per page;
// - Searchable PDF: text layer written, verified, the OUTPUT reopened with PDFium and Syncfusion: search finds the
//   words, the selection box of each found word sits on the word of the page, a selection over a word copies that
//   word, Select all + copy returns the page text;
// - Automatic language on the same page; the OCR cache: AI text extraction of the same scan reads nothing again.
// With --dart-define=PDFNOVA_API_BASE_URL=<backend>, Ask PDF on the English scan through the live backend (1 request).
// Results: printed as "[ocr-r6] …" lines and written to <cache>/qa/ocr_r6.json.
// Run: flutter test integration_test/ocr_accuracy_test.dart -d emulator-5554 --flavor prod
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/ai/ai_service.dart';
import 'package:pdf_nova/core/ai/ai_transports.dart';
import 'package:pdf_nova/core/ai/doc_index.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/ocr/searchable_pdf.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

typedef Sample = ({OcrLanguage lang, String title, List<String> paras});

const samples = <Sample>[
  (
    lang: OcrLanguage.en,
    title: 'Invoice 2027-118 from Harbour Print Ltd',
    paras: [
      'Thank you for your order of 14 January 2027. This invoice covers the printing of 2,500 brochures and the delivery to your Leeds office.',
      'The total amount due is GBP 3,184.50 including VAT. Payment is expected within thirty days by bank transfer to the account shown below.',
      'Please quote the invoice number with your payment. Questions about this invoice can be sent to our accounts team at any time during office hours.',
    ],
  ),
  (
    lang: OcrLanguage.fr,
    title: 'Compte rendu de la réunion du comité',
    paras: [
      'La réunion s’est tenue le mardi 9 février à Lyon, en présence de douze membres. Le président a ouvert la séance à dix heures précises.',
      'Le budget prévisionnel a été approuvé à l’unanimité. Les dépenses de communication seront réduites de quinze pour cent dès le mois prochain.',
      'Le secrétaire préparera une synthèse détaillée avant la prochaine séance, prévue fin mars. Aucune autre question n’a été soulevée.',
    ],
  ),
  (
    lang: OcrLanguage.ar,
    title: 'إشعار بتجديد عقد الصيانة',
    paras: [
      'نود إعلامكم بأن عقد الصيانة السنوي سينتهي في نهاية شهر مارس القادم، ونقترح تجديده لمدة عام كامل بنفس الشروط.',
      'تشمل الخدمة زيارة شهرية للفني وإصلاح الأعطال خلال يومين من تاريخ البلاغ، مع توفير قطع الغيار الأصلية.',
      'يرجى تأكيد موافقتكم كتابيا قبل نهاية الشهر الحالي حتى نتمكن من تحديد مواعيد الزيارات.',
    ],
  ),
  (
    lang: OcrLanguage.es,
    title: 'Contrato de alquiler de vivienda',
    paras: [
      'El arrendador cede al inquilino el uso de la vivienda situada en la calle Mayor número veinte, en Sevilla, por un periodo de doce meses.',
      'La renta mensual será de ochocientos cincuenta euros, pagadera durante los cinco primeros días de cada mes mediante transferencia bancaria.',
      'El inquilino se compromete a mantener la vivienda en buen estado y a comunicar cualquier avería en un plazo máximo de tres días.',
    ],
  ),
  (
    lang: OcrLanguage.de,
    title: 'Kündigung des Mietvertrags',
    paras: [
      'Hiermit kündige ich den Mietvertrag für die Wohnung in der Gartenstraße 12 in München fristgerecht zum Ende des übernächsten Monats.',
      'Bitte bestätigen Sie mir den Eingang dieses Schreibens und den genauen Termin für die Übergabe der Schlüssel schriftlich.',
      'Die Kaution in Höhe von zweitausend Euro überweisen Sie bitte nach der Wohnungsübergabe auf mein bekanntes Konto. Vielen Dank für die gute Zusammenarbeit.',
    ],
  ),
  (
    lang: OcrLanguage.it,
    title: 'Verbale della riunione di condominio',
    paras: [
      'L’assemblea si è riunita giovedì sera nella sala comune del palazzo. Erano presenti diciotto condòmini su un totale di ventiquattro.',
      'È stato approvato il rifacimento della facciata, con una spesa complessiva di quarantamila euro, ripartita secondo le tabelle millesimali.',
      'I lavori inizieranno a maggio e dureranno circa tre mesi. L’amministratore informerà tutti i proprietari sulle date esatte.',
    ],
  ),
];

late Directory tmp;
final results = <Map<String, Object?>>[];

// ignore: avoid_print
void log(String s) => print('[ocr-r6] $s');

Future<pw.Font> font(String asset) async => pw.Font.ttf(await rootBundle.load(asset));

/// The source: a real text PDF page in the sample's language.
Future<Uint8List> sourcePdf(Sample s) async {
  final arabic = s.lang == OcrLanguage.ar;
  final body = await font(arabic ? 'assets/fonts/NotoNaskhArabic-Regular.ttf' : 'assets/fonts/hf/Arimo-Regular.ttf');
  final bold = arabic ? body : await font('assets/fonts/hf/Arimo-Bold.ttf');
  final dir = arabic ? pw.TextDirection.rtl : pw.TextDirection.ltr;
  final doc = pw.Document()
    ..addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(64, 72, 64, 64),
        textDirection: dir,
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Text(
              s.title,
              textDirection: dir,
              style: pw.TextStyle(font: bold, fontSize: 17),
            ),
            pw.SizedBox(height: 18),
            for (final p in s.paras)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 12),
                child: pw.Text(
                  p,
                  textDirection: dir,
                  textAlign: arabic ? pw.TextAlign.right : pw.TextAlign.left,
                  style: pw.TextStyle(font: body, fontSize: 11, lineSpacing: 3),
                ),
              ),
          ],
        ),
      ),
    );
  return doc.save();
}

/// The scan: [src] rendered at 300 DPI, JPEG, one image per page, no text layer.
Future<Uint8List> scanOf(Uint8List src) async {
  final d = await PdfDocument.openData(src);
  try {
    final r = await renderPageBgra(d.pages.first, 300);
    final jpg = await encodeBgra(r.bgra, r.width, r.height, quality: 85);
    final out = pw.Document()
      ..addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Image(pw.MemoryImage(jpg), fit: pw.BoxFit.fill),
        ),
      );
    return await out.save();
  } finally {
    await d.dispose();
  }
}

final _punct = RegExp(r'''[.,;:!?¿¡()«»"“”‘’'،؛؟\-–—]''');
List<String> words(String s) => s.replaceAll(_punct, ' ').toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

/// Share of the source words found in [got] (multiset).
double wordRecall(String truth, String got) {
  final pool = <String, int>{};
  for (final w in words(got)) {
    pool[w] = (pool[w] ?? 0) + 1;
  }
  final t = words(truth);
  var hit = 0;
  for (final w in t) {
    if ((pool[w] ?? 0) > 0) {
      pool[w] = pool[w]! - 1;
      hit++;
    }
  }
  return t.isEmpty ? 0 : hit / t.length;
}

/// Character error rate: edit distance between the texts (whitespace collapsed) / source length.
double cer(String truth, String got) {
  String n(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();
  final a = n(truth).runes.toList(), b = n(got).runes.toList();
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      cur[j] = math.min(math.min(cur[j - 1] + 1, prev[j] + 1), prev[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1));
    }
    prev = cur;
  }
  return a.isEmpty ? 0 : prev[b.length] / a.length;
}

double iou(Rect a, Rect b) {
  final i = a.intersect(b);
  if (i.width <= 0 || i.height <= 0) return 0;
  final inter = i.width * i.height;
  return inter / (a.width * a.height + b.width * b.height - inter);
}

/// Box (view points) of [len] characters from [at] in [t].
Rect boxOf(PdfPageRawText t, PdfPage page, int at, int len) => [
  for (var i = at; i < at + len; i++)
    if (t.fullText[i].trim().isNotEmpty) t.charRects[i].toRect(page: page),
].reduce((a, b) => a.expandToInclude(b));

String pct(double v) => '${(v * 100).toStringAsFixed(1)} %';

Future<void> runSample(Sample s, OcrService service) async {
  final tag = s.lang.name;
  final truth = [s.title, ...s.paras].join('\n');
  final srcBytes = await sourcePdf(s);
  final scan = await File('${tmp.path}/scan_$tag.pdf').writeAsBytes(await scanOf(srcBytes));

  // OCR Text (the OCR tool: Balanced = 300 DPI, contrast clean-up on).
  final sw = Stopwatch()..start();
  final r = await ocrPdf(scan.path, service: service, language: s.lang, workDir: tmp, enhance: true);
  final ocrMs = sw.elapsedMilliseconds;
  expect(r.pages, hasLength(1), reason: '$tag: the scanned page was recognised');
  final text = r.pages.single.ocr.text;
  final recall = wordRecall(truth, text), err = cer(truth, text);
  log('$tag OCR text (${r.pages.single.ocr.engine}) ${(ocrMs / 1000).toStringAsFixed(1)} s/page, word recall ${pct(recall)}, CER ${pct(err)}\n$text');

  // Searchable PDF: written, verified, reopened.
  sw.reset();
  final out = await applyTextLayer(scan.path, r.pages);
  await verifySearchable(out, r.pages);
  final layerMs = sw.elapsedMilliseconds;
  await File('${tmp.path}/searchable_$tag.pdf').writeAsBytes(out);
  final outDoc = await PdfDocument.openData(out);
  final srcDoc = await PdfDocument.openData(srcBytes);
  final arabic = s.lang == OcrLanguage.ar;
  try {
    final page = outDoc.pages.first, srcPage = srcDoc.pages.first;
    final t = (await page.loadText())!, st = (await srcPage.loadText())!;
    final lower = t.fullText.toLowerCase();
    // Search: every distinct source word of 4+ letters, case-insensitive, like the viewer.
    final targets = {
      for (final w in words(truth))
        if (w.runes.length >= 4) w,
    }.toList();
    var found = 0, onWord = 0, boxed = 0, copied = 0, selected = 0;
    final ious = <double>[];
    var from = 0;
    for (final w in targets) {
      final at = lower.indexOf(w);
      if (at < 0) continue;
      found++;
      if (arabic) continue; // PDFium returns the source's shaped Arabic in its own forms: no word boxes to compare with
      // The same word on the source page: where it really is.
      final sAt = st.fullText.toLowerCase().indexOf(w, from) >= 0 ? st.fullText.toLowerCase().indexOf(w, from) : st.fullText.toLowerCase().indexOf(w);
      if (sAt < 0) continue;
      from = sAt;
      boxed++;
      final truthBox = boxOf(st, srcPage, sAt, w.length);
      final o = iou(boxOf(t, page, at, w.length), truthBox);
      ious.add(o);
      if (o >= .5) onWord++;
      // Drag-select over the word on the page: the characters under it, copied.
      final under = StringBuffer();
      for (var i = 0; i < t.charRects.length; i++) {
        if (truthBox.inflate(1).contains(t.charRects[i].toRect(page: page).center)) under.write(t.fullText[i]);
      }
      selected++;
      if (under.toString().replaceAll(RegExp(r'\s'), '').toLowerCase().contains(w)) copied++;
    }
    ious.sort();
    final copyAll = wordRecall(truth, t.fullText);
    final sfDoc = sf.PdfDocument(inputBytes: out);
    final sfText = sf.PdfTextExtractor(sfDoc).extractText();
    sfDoc.dispose();
    final sfRecall = wordRecall(truth, sfText);
    log(
      '$tag Searchable PDF (+${(layerMs / 1000).toStringAsFixed(1)} s): search ${pct(found / targets.length)} of ${targets.length} words; '
      '${arabic ? 'boxes n/a (Arabic)' : 'boxes on the word (IoU ≥ 0.5) ${pct(boxed == 0 ? 0 : onWord / boxed)}, median IoU ${ious.isEmpty ? '-' : ious[ious.length ~/ 2].toStringAsFixed(2)}, drag-select copies the word ${pct(selected == 0 ? 0 : copied / selected)}'}; '
      'Select all + copy recall ${pct(copyAll)}; Syncfusion recall ${pct(sfRecall)}',
    );
    // Automatic language on the same scan (a fresh service: no cache).
    sw.reset();
    final auto = await ocrPdf(scan.path, service: OcrService(), language: OcrLanguage.auto, workDir: tmp, enhance: true);
    final autoMs = sw.elapsedMilliseconds;
    final autoRecall = auto.pages.isEmpty ? 0.0 : wordRecall(truth, auto.pages.single.ocr.text);
    log(
      '$tag Automatic: ${auto.pages.firstOrNull?.ocr.engine} ${(autoMs / 1000).toStringAsFixed(1)} s, word recall ${pct(autoRecall)}; line confidence ${[for (final l in auto.pages.firstOrNull?.ocr.lines ?? const <OcrLine>[]) l.confidence?.toStringAsFixed(2)].join(' ')}',
    );
    // OCR cache: AI / Read Aloud text extraction of the same scan.
    final hitsBefore = service.cache.hits;
    sw.reset();
    final aiText = await pageTextsWithOcr(
      scan.path,
      ocr: (p, pages, {password, onProgress, isCancelled}) async => (await ocrPdf(p, service: service, language: s.lang, workDir: tmp, onlyPages: pages, skipPagesWithText: false)).pages,
    );
    final aiMs = sw.elapsedMilliseconds;
    expect(service.cache.hits, hitsBefore + 1, reason: '$tag: AI extraction reused the OCR reading');
    expect(aiText.single, text);
    log('$tag AI text extraction of the scan: $aiMs ms (cached reading, no recognition)');
    results.add({
      'lang': tag,
      'engine': r.pages.single.ocr.engine,
      'ocrSecondsPerPage': ocrMs / 1000,
      'layerSeconds': layerMs / 1000,
      'wordRecall': recall,
      'cer': err,
      'searchFound': found / targets.length,
      'searchWords': targets.length,
      'boxOnWord': arabic || boxed == 0 ? null : onWord / boxed,
      'medianIoU': ious.isEmpty ? null : ious[ious.length ~/ 2],
      'dragSelectCopies': arabic || selected == 0 ? null : copied / selected,
      'copyAllRecall': copyAll,
      'syncfusionRecall': sfRecall,
      'autoEngine': auto.pages.firstOrNull?.ocr.engine,
      'autoSeconds': autoMs / 1000,
      'autoRecall': autoRecall,
      'aiExtractionCachedMs': aiMs,
      'text': text,
    });
    // Gates: the output really is searchable and selectable, and recognition is usable.
    expect(found / targets.length, greaterThanOrEqualTo(arabic ? .6 : .85), reason: '$tag: words found by search');
    expect(copyAll, greaterThanOrEqualTo(arabic ? .6 : .85), reason: '$tag: Select all + copy');
    if (!arabic) expect(onWord / boxed, greaterThanOrEqualTo(.9), reason: '$tag: selection boxes on the words');
  } finally {
    await outDoc.dispose();
    await srcDoc.dispose();
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await pdfrxFlutterInitialize();
    tmp = await Directory('${(await getTemporaryDirectory()).path}/ocr_r6').create(recursive: true);
  });

  tearDownAll(() async {
    final qa = await Directory('${Directory.systemTemp.path}/qa').create(recursive: true);
    await File('${qa.path}/ocr_r6.json').writeAsString(const JsonEncoder.withIndent(' ').convert(results));
  });

  final service = OcrService();
  for (final s in samples) {
    testWidgets('OCR ${s.lang.name}: OCR Text + Searchable PDF reopened (search, select, copy), Automatic, cache', (t) async {
      await t.runAsync(() => runSample(s, service));
    }, timeout: const Timeout(Duration(minutes: 8)));
  }

  const api = String.fromEnvironment('PDFNOVA_API_BASE_URL');
  testWidgets('Ask PDF on the English scan (OCR text → live backend), page cited', (t) async {
    await t.runAsync(() async {
      final scan = File('${tmp.path}/scan_en.pdf');
      final texts = await pageTextsWithOcr(
        scan.path,
        ocr: (p, pages, {password, onProgress, isCancelled}) async => (await ocrPdf(p, service: service, language: OcrLanguage.en, workDir: tmp, onlyPages: pages, skipPagesWithText: false)).pages,
      );
      final a = await CloudAiProvider(BackendTransport(api)).askDocument(AiCorpus(['scan_en.pdf'], [texts]), 'What is the total amount due and how should it be paid?', locale: 'en');
      log('Ask PDF on the English scan: ${a.text} | pages ${a.citations.map((c) => c.page + 1).toList()}');
      expect(a.text.replaceAll(',', ''), contains('3184.50'));
      expect(a.citations.map((c) => c.page), contains(0));
    });
  }, skip: api.isEmpty);
}
