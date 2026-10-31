// Edit Text on Arabic drawn one object per glyph (Chrome / Skia "Save as PDF", 2026-10-31 store-screenshot QA): every
// letter was its own box — the sheet showed a lone "ل" or nothing, "2,520.00 د.إ" lost its unit. Fixture:
// tool/play/sample_docs.py's Arabic invoice printed by Chrome.
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart' show TextFit;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';

import 'e2e_helpers.dart';

const fixture = 'test/fixtures/arabic_invoice_chrome.pdf';

void main() {
  setUpAll(() => initEngines('edit_arabic_glyphs'));
  tearDownAll(disposeEngines);

  Future<List<TextUnit>> units(String path) async => editableTextUnits(await readTextObjects(path, 0), pageWidth: 595.28);

  test('glyph-by-glyph Arabic lines are one box each, in reading order, numbers kept left to right', () async {
    final texts = [for (final u in await units(fixture)) u.text.trim()];
    expect(texts, containsAll(['استوديو النخلة للتصميم', 'شارع الشيخ زايد 14، دبي', 'فاتورة', 'مجموعة الواحة التجارية، طريق الملك فهد 3، الرياض']));
    expect(texts, contains('2,520.00 د.إ'));
    expect(texts.where((t) => t.runes.length == 1 && RegExp('[\u0600-\u06FF]').hasMatch(t)), isEmpty, reason: 'no lone Arabic letters: $texts');
  });

  test('an edited Arabic line replaces every glyph of it and reads back whole', () async {
    final line = (await units(fixture)).firstWhere((u) => u.text.trim() == 'مجموعة الواحة التجارية، طريق الملك فهد 3، الرياض');
    expect(line.members, isNotEmpty);
    final out = save(
      'arabic_edited.pdf',
      await applyEdits(fixture, [
        TextObjectEdit(page: 0, index: line.index, members: line.members, original: line.viewRect, originalText: line.text, style: line.style, text: 'شركة النجمة، شارع العليا 9، الرياض', fit: TextFit.expand),
      ]),
    );
    // Read back through PDFium as any shaped Noto Naskh line is: yeh as Farsi yeh, the comma on the other side of the
    // digit (pdfium_edit.dart `_canon`); the drawn line is right.
    String canon(String t) => t.replaceAll('ی', 'ي').replaceAll(RegExp(r'[\s،]'), '');
    final after = [for (final u in await units(out)) u.text.trim()];
    expect(after.map(canon), contains(canon('شركة النجمة، شارع العليا 9، الرياض')));
    expect(after.where((t) => t.contains('الواحة')), isEmpty, reason: 'old glyphs gone');
    expect(after, contains('استوديو النخلة للتصميم'), reason: 'other lines untouched');
  });
}
