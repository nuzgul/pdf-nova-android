import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/conversion/office_render.dart' show visualRtlWord;
import 'package:pdf_nova/features/conversion/simple_tools.dart' show bidiPara;

void main() {
  // Text → PDF used to flip every line holding any Arabic to right-to-left, so "Line 1: café, العربية" was drawn
  // with the Arabic word at the start of the line (S24 phone pass, 2026-11-05).
  test('a Latin-first line stays left-to-right with its Arabic shaped in place', () {
    final (text, dir) = bidiPara('Line 1: café, العربية');
    expect(dir, pw.TextDirection.ltr);
    expect(text, 'Line 1: café, ${visualRtlWord('العربية')}');
  });

  test('a run of Arabic words reads right-to-left; its outer punctuation stays outside, inner moves with the words', () {
    expect(bidiPara('Hi مرحبا بك.').$1, 'Hi ${visualRtlWord('بك')} ${visualRtlWord('مرحبا')}.');
    expect(bidiPara('ok (مرحبا، بك)').$1, 'ok (${visualRtlWord('بك')} ${visualRtlWord('مرحبا،')})');
  });

  test('Arabic-first and Arabic-free lines are left to the pdf package', () {
    expect(bidiPara('مرحبا world'), ('مرحبا world', pw.TextDirection.rtl));
    expect(bidiPara('12 مرحبا'), ('12 مرحبا', pw.TextDirection.rtl));
    expect(bidiPara('plain'), ('plain', pw.TextDirection.ltr));
  });
}
