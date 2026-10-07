// My designs (round 8 #63, Pro): the user's own letterhead / background imported from a PDF, a picture or a Word
// document -> stored -> listed -> a template created on it (the editor's export path) -> written to disk ->
// reopened with PDFium: the design is behind the page, the template's text layer is there and sits in the design's
// blank band. Rename / delete. Free users never reach this (widget test: my_designs_test).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Locale, Rect;

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';
import 'package:pdf_nova/core/pdf/letterhead_gen.dart';
import 'package:pdf_nova/features/templates/my_designs.dart';
import 'package:pdf_nova/features/templates/template_catalog.dart';
import 'package:pdf_nova/features/templates/template_pdf.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

import 'e2e_helpers.dart';

/// A one-paragraph Word document (the minimal parts a .docx needs).
Uint8List _docx(String text) {
  final a = Archive();
  void add(String name, String xml) {
    final b = utf8.encode(xml);
    a.addFile(ArchiveFile(name, b.length, b));
  }

  add(
    '[Content_Types].xml',
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/></Types>',
  );
  add(
    '_rels/.rels',
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>',
  );
  add(
    'word/document.xml',
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body><w:p><w:r><w:rPr><w:sz w:val="40"/></w:rPr><w:t>$text</w:t></w:r></w:p><w:sectPr><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1000" w:right="1000" w:bottom="1000" w:left="1000"/></w:sectPr></w:body></w:document>',
  );
  return Uint8List.fromList(ZipEncoder().encode(a));
}

void main() {
  late MyDesignStore store;
  late Map<String, String> labels;

  setUpAll(() async {
    await initEngines('my_designs');
    labels = templateLabels(lookupAppLocalizations(const Locale('en')), const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']);
  });
  tearDownAll(disposeEngines);
  setUp(() async => store = MyDesignStore(root: await e2eDir.createTemp('store')));

  /// What the template editor exports for [design]: the category's Minimal template, text in the design's band.
  Future<Uint8List> createOn(MyDesign design, TemplateCategory c) async {
    final t = templateById('${c.name}.${TemplateStyle.minimal.name}')!;
    return onDesign(await renderTemplatePdf(t, templateSamples[c]!, labels, top: design.top, bottom: design.bottom), design);
  }

  test('PDF letterhead: import -> listed -> letter created on it -> reopened: design behind, text layer below the header; rename, delete', () async {
    final head = await generateLetterhead(LetterheadStyle.header, fontsFromFiles(), width: 595.28, height: 841.89, title: 'ACME Studio', subtitle: 'Avenue Habib Bourguiba, Tunis');
    final d = await store.import(File(save('acme.pdf', head)), 'ACME letterhead');
    expect((await store.list()).map((e) => e.name), ['ACME letterhead']);
    expect(d.top, greaterThan(60), reason: 'the header band is measured: text starts under it (${d.top})');
    expect(d.top, lessThan(160));

    final out = File(save('letter_on_acme.pdf', await createOn(d, TemplateCategory.letter))).readAsBytesSync();
    final text = (await texts(out)).join('\n');
    expect(text, allOf(contains('ACME Studio'), contains('Alex Morgan'), contains('Northwind Apps')), reason: 'design + editable fields, one text layer');
    final brand = (await wordRect(out, 'ACME'))!, sender = (await wordRect(out, 'Alex'))!;
    expect(sender.top, greaterThan(brand.bottom + 10), reason: 'the letter does not run over the letterhead: $brand / $sender');
    expect(await inkShare(out, Rect.fromLTWH(60, 1, 400, 4), color: 0x3525CD), greaterThan(.5), reason: 'the letterhead colour band is drawn');

    await store.rename(d, 'Office paper');
    expect((await store.list()).single.name, 'Office paper');
    await store.delete(d);
    expect(await store.list(), isEmpty);
    expect(File(d.path).existsSync(), isFalse);
  });

  test('picture letterhead (PNG band): a page of its own proportions; text starts under the band; picture in the output', () async {
    final d = await store.import(File(save('band.png', pngBytes(1200, 200, 0xFF1D4ED8))), 'Blue band');
    expect(d.top, inInclusiveRange(95, 130), reason: 'band = 595 x 99 pt, text 14 pt under it (${d.top})');
    final path = save('invoice_on_band.pdf', await createOn(d, TemplateCategory.invoice));
    final out = File(path).readAsBytesSync();
    expect(await inkShare(out, const Rect.fromLTWH(100, 20, 300, 40), color: 0x1D4ED8), greaterThan(.9));
    expect((await texts(out)).first.toLowerCase(), contains('invoice'));
    expect((await imageCounts(path)).first, greaterThanOrEqualTo(1));
  });

  test('Word template: converted on the phone, its text stays as the background; a full-page picture keeps the normal margins', () async {
    final d = await store.import(File(save('legal.docx', _docx('NOVA LEGAL PARTNERS'))), 'Legal');
    final out = await createOn(d, TemplateCategory.letter);
    final t = (await texts(out)).first;
    expect(t, allOf(contains('NOVA LEGAL PARTNERS'), contains('Alex Morgan')));
    expect((await wordRect(out, 'Alex'))!.top, greaterThan((await wordRect(out, 'NOVA'))!.bottom));

    final full = await store.import(File(save('photo.jpg', photoJpeg(w: 595, h: 842))), 'Photo');
    expect((full.top, full.bottom), (MyDesign.defaultTop, MyDesign.defaultBottom), reason: 'no blank band: the template keeps its margins');
  });

  test('not a design: unsupported type and protected / broken PDFs are refused, nothing stored', () async {
    await expectLater(store.import(File(save('notes.txt', utf8.encode('hello'))), 'x'), throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.unsupportedFile)));
    await expectLater(store.import(File(save('broken.pdf', utf8.encode('%PDF-1.7 nonsense'))), 'x'), throwsA(isA<PdfNovaFailure>()));
    expect(await store.list(), isEmpty);
  });
}
