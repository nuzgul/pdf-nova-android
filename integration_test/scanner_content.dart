// The text printed on the scanner benchmark pages (test/core/scanner_scenes_export_test.dart renders the same lines
// into test/fixtures/scanner/content_*.png): what a reader should be able to read on a scan of each poster. Used by
// the device tests to measure readability (OCR word recall of the processed page).

const _latin = [
  'Minutes of the quarterly planning meeting held on the fourteenth of March in the main conference room.',
  'Attendance was complete. The agenda covered the renewal of the maintenance contract, the migration of the archive to the new storage system, and the budget for the second half of the year.',
  'The committee agreed that the archive migration should start in May and finish before the summer break. Each department will name one person responsible for checking its own records after the move.',
  'Budget requests must reach the finance office by the end of April. Late requests will be considered only in the autumn round. The next meeting is scheduled for the first week of June.',
];

const contentTruth = <String, String>{
  'latin': 'Planning committee\nMinutes 14 March',
  'arabic':
      'لجنة التخطيط\n'
      'محضر اجتماع لجنة التخطيط الفصلي المنعقد يوم الرابع عشر من شهر مارس في قاعة الاجتماعات الرئيسية.\n'
      'كان الحضور كاملاً. تناول جدول الأعمال تجديد عقد الصيانة، ونقل الأرشيف إلى نظام التخزين الجديد، وميزانية النصف الثاني من السنة.\n'
      'اتفقت اللجنة على أن يبدأ نقل الأرشيف في شهر مايو وينتهي قبل العطلة الصيفية. تعين كل إدارة شخصاً مسؤولاً عن مراجعة سجلاتها بعد النقل.\n'
      'يجب أن تصل طلبات الميزانية إلى مكتب المالية قبل نهاية شهر أبريل. الاجتماع القادم مقرر في الأسبوع الأول من شهر يونيو.',
  'handwriting': 'Notes do not forget!',
  'coloured': 'Northwind Logistics\nDelivery note No. 2041-388\nPayment due within 30 days of delivery.\nRECEIVED',
  'form':
      'Application form\nFamily name\nGiven names\nDate of birth\nPlace of birth\nAddress\nPostal code / City\nTelephone\nE-mail\nOccupation\nEmployer\n'
      'Documents enclosed (tick all that apply):\nIdentity card\nBirth certificate\nProof of address\nTwo photographs\nPrevious permit\nFee receipt\nSignature of the applicant\nDate',
};

/// The full text of [content] (the Latin paragraphs are on the latin and coloured pages).
String truthOf(String content) => switch (content) {
  'latin' => '${contentTruth['latin']}\n${_latin.join('\n')}',
  'coloured' => '${contentTruth['coloured']}\n${_latin.join('\n')}',
  _ => contentTruth[content] ?? '',
};

final _punct = RegExp(r'''[.,;:!?()«»"“”‘’'،؛؟\-–—·/]''');
List<String> words(String s) => s.replaceAll(_punct, ' ').toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

/// Share of the words of [truth] found in [got] (as a multiset, any order).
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
