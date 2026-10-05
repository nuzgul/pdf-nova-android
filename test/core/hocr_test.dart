import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';

const _hocr = '''
<div class='ocr_page' id='page_1' title='image "x.png"; bbox 0 0 1000 1400'>
 <div class='ocr_carea' id='block_1_1' title="bbox 100 100 900 300">
  <p class='ocr_par' id='par_1_1' dir='rtl' title="bbox 100 100 900 300">
   <span class='ocr_line' id='line_1_1' title="bbox 100 100 900 150; baseline 0 -5; x_size 40">
    <span class='ocrx_word' id='word_1_1' title='bbox 700 100 900 150; x_wconf 91'>مرحبا</span>
    <span class='ocrx_word' id='word_1_2' title='bbox 400 100 650 150; x_wconf 88'>بالعالم</span>
   </span>
   <span class='ocr_line' id='line_1_2' title="bbox 100 200 900 250; baseline 0 -5; x_size 40">
    <span class='ocrx_word' id='word_1_3' title='bbox 100 200 300 250; x_wconf 95'><strong>Total</strong></span>
    <span class='ocrx_word' id='word_1_4' title='bbox 320 200 500 250; x_wconf 95'>&amp;&lt;42&gt;</span>
   </span>
  </p>
 </div>
</div>''';

void main() {
  test('parses lines, words, boxes and entities from hOCR', () {
    final lines = parseHocr(_hocr);
    expect(lines.length, 2);
    expect(lines[0].words.map((w) => w.text), ['مرحبا', 'بالعالم']);
    expect(lines[0].rtl, isTrue);
    expect(lines[0].words.first.box.left, 700);
    expect(lines[1].text, 'Total &<42>');
    expect(lines[1].rtl, isFalse);
    expect(lines[1].box.bottom, 250);
    expect(lines[0].confidence, closeTo(.895, 1e-9), reason: 'mean x_wconf of the line, 0..1');
    expect(lines[1].confidence, closeTo(.95, 1e-9));
  });

  test('page helpers', () {
    final page = OcrPage(parseHocr(_hocr), engine: 'tesseract', language: 'ar');
    expect(page.isEmpty, isFalse);
    expect(page.text.split('\n').length, 2);
    expect(ocrLanguageFromSetting('ar'), OcrLanguage.ar);
    expect(ocrLanguageFromSetting('xx'), OcrLanguage.auto);
  });
}
