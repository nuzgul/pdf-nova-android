// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';

import 'e2e_helpers.dart';

void main() {
  setUpAll(() => initEngines('r11_probe'));
  tearDownAll(disposeEngines);
  test('probe: which Arabic code points the loaded Noto Naskh can set (advance > 0 and not the default width)', () async {
    const src = 'test_assets/conversion/pptx_agenda.ref.pdf';
    final units = editableTextUnits(await readTextObjects(src, 0), pageWidth: 960);
    final u = units.firstWhere((u) => u.style.source!.subset && RegExp('[؀-ۿ]').hasMatch(u.text));
    final codes = [0x648, 0xFEED, 0xFEEE, 0x644, 0xFEDD, 0xFEDE, 0x62C, 0xFE9D, 0xFE9F, 0x62F, 0xFEA9, 0xFEAA, 0x631, 0xFEAD, 0xFEAE, 0x629, 0xFE93, 0xFE94, 0x639, 0xFEC9, 0xFECA, 0xFEFB, 0x20, 0x41, 0x4E00];
    final widths = await pdfiumRead(src, fonts: PdfFontPack.cached, (e) => [for (final c in codes) e.naskhAdvance(c, 100)]);
    for (final (i, c) in codes.indexed) {
      print('  U+${c.toRadixString(16).toUpperCase().padLeft(4, '0')} advance ${widths[i].toStringAsFixed(1)}');
    }
    final index = u.index;
    for (final t in ['جدول', 'و', 'ل', 'ول', 'دو']) {
      final r = await pdfiumEditResult(src, fonts: PdfFontPack.cached, (e) => e.withPage(0, (p) => p.editText(index, t)));
      final text = (await texts(r.pdf))[0];
      final line = text.split('\n').where((l) => RegExp('[؀-ۿ]').hasMatch(l)).join(' | ');
      print('"$t" -> ${r.result.resolution.label} ; arabic lines: $line');
    }
  });
}
