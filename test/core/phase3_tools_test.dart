import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/ai/ai_models.dart';
import 'package:pdf_nova/core/ai/task_extractor.dart';
import 'package:pdf_nova/core/pdf/header_footer.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart';
import 'package:pdf_nova/features/ai/ai_assistant_screen.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

void main() {
  test('page numbers: Page N of total, dashed, Roman, edge distance', () {
    const s = DesignSpec(kind: DesignKind.pageNumbers, numberFormat: NumberFormatKind.pageNOfTotal, pageOfTotal: 'Page {page} of {total}', numberMargin: 40);
    final m = marksFor(s, 3, 12).single;
    expect(m.text, 'Page 3 of 12');
    expect(m.margin, 40);
    expect(marksFor(const DesignSpec(kind: DesignKind.pageNumbers, numberFormat: NumberFormatKind.dashed), 7, 9).single.text, '— 7 —');
    expect(marksFor(const DesignSpec(kind: DesignKind.pageNumbers, numberFormat: NumberFormatKind.roman), 14, 20).single.text, 'XIV');
    expect([toRoman(1), toRoman(4), toRoman(9), toRoman(1994), toRoman(0)], ['I', 'IV', 'IX', 'MCMXCIV', '0']);
  });

  test('header / footer divider sits just outside the text band', () {
    const band = Rect.fromLTWH(20, 10, 100, 30);
    expect(hfDividerLine(band, header: true), (const Offset(20, 43), const Offset(120, 43)));
    expect(hfDividerLine(band, header: false), (const Offset(20, 7), const Offset(120, 7)));
  });

  test('deadline dates in the six languages; relative periods have none', () {
    expect(parseDeadlineDate('no later than 2026-10-28'), DateTime(2026, 10, 28));
    expect(parseDeadlineDate('avant le 28/10/2026'), DateTime(2026, 10, 28));
    expect(parseDeadlineDate('due 10/28/2026'), DateTime(2026, 10, 28)); // only month-first is valid
    expect(parseDeadlineDate('October 28, 2026'), DateTime(2026, 10, 28));
    expect(parseDeadlineDate('3 juin 2026'), DateTime(2026, 6, 3));
    expect(parseDeadlineDate('15 März 2027'), DateTime(2027, 3, 15));
    expect(parseDeadlineDate('5 settembre 2026'), DateTime(2026, 9, 5));
    expect(parseDeadlineDate('within 10 business days'), isNull);
    expect(parseDeadlineDate(null), isNull);
  });

  test('tasks export: CSV with header and page, calendar events only for dated tasks', () {
    final l = lookupAppLocalizations(const Locale('en'));
    const tasks = [
      DocumentTask(task: 'Pay the deposit, in full', responsible: 'Tenant', deadline: '28/10/2026', amount: r'$240', source: SourceRef(0, 6)),
      DocumentTask(task: '=HYPERLINK("x")', deadline: 'within 10 days'),
    ];
    final csv = String.fromCharCodes(tasksAsCsv(l, tasks).skip(3));
    expect(csv.split('\r\n').first, 'Task,Responsible,Deadline,Amount,Source');
    expect(csv, contains('"Pay the deposit, in full",Tenant,28/10/2026,\$240,7'));
    expect(csv, contains('"\'=HYPERLINK(""x"")"')); // formula neutralised
    final ics = tasksAsIcs(l, [
      for (final t in tasks)
        if (parseDeadlineDate(t.deadline) != null) t,
    ], DateTime.utc(2026, 9, 27, 8));
    expect('BEGIN:VEVENT'.allMatches(ics).length, 1);
    expect(ics, contains('DTSTART;VALUE=DATE:20261028'));
    expect(ics, contains(r'SUMMARY:Pay the deposit\, in full'));
    expect(ics, endsWith('END:VCALENDAR'));
  });
}
