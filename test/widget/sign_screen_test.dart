// Sign PDF (owner, round 8 #46–47): no standing Auto-save / Date options — compact Save to Vault / Add Date toggles
// while a signature is being made; Apply & save only once a signature is on the page. Dark theme: the ink is seen on
// the pad, the typed previews and the saved signatures (device QA round 8: the drawn ink vanished on the dark pad).
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/features/sign/sign_screen.dart';
import 'package:pdf_nova/features/sign/signature_capture.dart';
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

Future<void> _idle(WidgetTester t, {int rounds = 30, Finder? until}) async {
  if (until != null) {
    await pumpUntil(t, () => until.evaluate().isNotEmpty);
    return;
  }
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 60));
  }
}

void main() {
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
  });

  testWidgets('vault tab: no options and no Apply; Draw: Save to Vault and Add Date toggles', (t) async {
    final pdf = await (pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Contract')))).save();
    late String id;
    await pumpScreen(
      t,
      Builder(builder: (_) => SignScreen(docId: id)),
      size: const Size(412, 1600),
      seed: (db, repo) async => id = (await repo.saveBytes(pdf, 'contract.pdf', sourceType: SourceType.imported)).id,
    );
    await _idle(t, rounds: 60, until: find.text('Draw'));
    expect(find.textContaining('Auto-save'), findsNothing);
    expect(find.textContaining('Include date'), findsNothing);
    expect(find.byKey(const Key('sign-save-vault')), findsNothing, reason: 'vault tab: nothing is being made');
    expect(find.textContaining('Apply'), findsNothing, reason: 'no signature placed yet');

    await t.tap(find.text('Draw'));
    await pumpUntil(t, () => find.byKey(const Key('sign-save-vault')).evaluate().isNotEmpty);
    await _idle(t, rounds: 10);
    expect(find.byKey(const Key('sign-save-vault')), findsOneWidget);
    expect(find.byKey(const Key('sign-add-date')), findsOneWidget);
    await t.tap(find.byKey(const Key('sign-add-date')));
    await _idle(t, rounds: 4);
    expect(t.widget<PdfNovaFilterChip>(find.byKey(const Key('sign-add-date'))).selected, isTrue);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 10));
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('dark theme: the default near-black ink stands out on the pad, the typed previews and the saved signatures', (t) async {
    double contrast(Color a, Color b) {
      final (x, y) = (a.computeLuminance(), b.computeLuminance());
      return (math.max(x, y) + .05) / (math.min(x, y) + .05);
    }

    // The colour right behind [f]: the nearest ancestor that paints one.
    Color behind(Finder f) => t
        .widgetList<DecoratedBox>(find.ancestor(of: f, matching: find.byType(DecoratedBox)))
        .map((d) => d.decoration)
        .whereType<BoxDecoration>()
        .firstWhere((d) => d.color != null && d.color!.a > .9)
        .color!;

    final pdf = await (pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Contract')))).save();
    late String id;
    await pumpScreen(
      t,
      Builder(builder: (_) => Theme(data: buildPdfNovaTheme(Brightness.dark), child: SignScreen(docId: id))),
      size: const Size(412, 1600),
      seed: (db, repo) async {
        id = (await repo.saveBytes(pdf, 'contract.pdf', sourceType: SourceType.imported)).id;
        final png = File('${Directory.systemTemp.createTempSync('pdf_nova_sig').path}/sig.png');
        final sig = img.Image(width: 120, height: 40, numChannels: 4);
        img.drawLine(sig, x1: 6, y1: 30, x2: 114, y2: 8, color: img.ColorRgba8(0x17, 0x1B, 0x26, 255), thickness: 3);
        await png.writeAsBytes(img.encodePng(sig));
        await db.into(db.savedSignatures).insert(SavedSignaturesCompanion.insert(id: 's1', kind: 'signature', path: png.path, createdAt: DateTime.now()));
      },
    );
    await _idle(t, rounds: 60, until: find.text('Draw'));
    await _idle(t, rounds: 10);
    const ink = Color(0xFF171B26); // the first ink: what most people sign with
    final saved = find.byWidgetPredicate((w) => w is Image && w.image is FileImage);
    expect(saved, findsOneWidget, reason: 'the vault shows the saved signature');
    expect(contrast(ink, behind(saved)), greaterThan(3), reason: 'the saved signature is seen (behind it: ${behind(saved)})');

    await t.tap(find.text('Draw'));
    await _idle(t, rounds: 10);
    expect(t.widget<SignaturePad>(find.byType(SignaturePad)).color, ink);
    final pad = (t.widget<Container>(find.byKey(const Key('sign-pad'))).decoration! as BoxDecoration).color!;
    expect(contrast(ink, pad), greaterThan(3), reason: 'the drawn ink is seen on the pad ($pad)');
    // The near-black swatch keeps an edge on the dark panel once another ink is chosen.
    final swatch = find.byWidgetPredicate((w) => w is Container && w.decoration is BoxDecoration && (w.decoration! as BoxDecoration).color == ink && (w.decoration! as BoxDecoration).shape == BoxShape.circle);
    await t.tap(find.byWidgetPredicate((w) => w is Container && w.decoration is BoxDecoration && (w.decoration! as BoxDecoration).color == const Color(0xFF1D3FBB)));
    await _idle(t, rounds: 4);
    final edge = ((t.widget<Container>(swatch).decoration! as BoxDecoration).border! as Border).top.color;
    expect(edge.a, greaterThan(.5), reason: 'an unselected near-black swatch has a visible outline');
    expect(contrast(ink, edge), greaterThan(3));

    await t.tap(find.text('Type'));
    await _idle(t, rounds: 6);
    await t.enterText(find.byType(TextField).first, 'Alex Martin');
    await _idle(t, rounds: 4);
    // The previews are drawn in the chosen ink (the field shows the same words in the theme's text colour).
    final previews = find.byWidgetPredicate((w) => w is Text && w.data == 'Alex Martin' && w.style?.color == const Color(0xFF1D3FBB));
    expect(previews, findsWidgets);
    for (final e in previews.evaluate()) {
      final bg = behind(find.byElementPredicate((x) => x == e));
      expect(contrast(const Color(0xFF1D3FBB), bg), greaterThan(3), reason: 'the typed preview is seen ($bg)');
    }
    t.binding.focusManager.primaryFocus?.unfocus();
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 10));
  }, timeout: const Timeout(Duration(minutes: 2)));
}
