// Edit PDF and Sign give the page as much room as they can (owner, round 8 #35 / #36 / #40 / #43 / #44), measured on
// the real screens with a 2-page A4 document at phone sizes. Page heights before this round (360 x 800 / 412 x 915):
// Edit Text 492 / 566, Sign vault 452 / 537, Sign draw 214 / 301.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf_nova/features/pdf_editor/editor_workspace.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdf_nova/features/sign/sign_screen.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

Future<void> idle(WidgetTester t, {int rounds = 30, bool Function()? until}) async {
  if (until != null) {
    await pumpUntil(t, until);
    return;
  }
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 60));
  }
}

PageEditCanvas canvasOf(WidgetTester t) => t.widget<PageEditCanvas>(find.byType(PageEditCanvas));

/// Height of the page as displayed (fitted into the canvas).
double pageHeight(WidgetTester t) {
  final box = t.getRect(find.byType(PageEditCanvas));
  final page = canvasOf(t).doc.pages[0];
  return math.min(box.height, box.width * page.height / page.width);
}

/// Screen point of a view-space point of the page (zoom 1: fitted and centred in the canvas).
Offset onScreen(WidgetTester t, Offset v) {
  final box = t.getRect(find.byType(PageEditCanvas));
  final page = canvasOf(t).doc.pages[0];
  final w = math.min(box.width, box.height * page.width / page.height), k = w / page.width;
  return box.topLeft + Offset((box.width - w) / 2, (box.height - w * page.height / page.width) / 2) + v * k;
}

Matrix4 handPose(WidgetTester t) => t
    .widget<Transform>(
      find
          .ancestor(
            of: find.descendant(of: find.byKey(const Key('editor-hint')), matching: find.byIcon(Icons.touch_app_outlined)),
            matching: find.byType(Transform),
          )
          .first,
    )
    .transform;

void main() {
  late List<int> pdf;
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    final doc = pw.Document();
    for (final s in ['Contract page one', 'Contract page two']) {
      doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text(s)));
    }
    pdf = await doc.save();
  });

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(seconds: 10));
  }

  Future<void> openEditor(WidgetTester t, {Size size = const Size(360, 800)}) async {
    late String id;
    await pumpScreen(
      t,
      Builder(
        builder: (_) => EditorWorkspace(docId: id, mode: EditorMode.editor),
      ),
      size: size,
      seed: (db, repo) async => id = (await repo.saveBytes(pdf, 'contract.pdf', sourceType: SourceType.imported)).id,
    );
    await idle(t, rounds: 80, until: () => find.byType(PageEditCanvas).evaluate().isNotEmpty && canvasOf(t).existingText.isNotEmpty);
    await idle(t, rounds: 5);
  }

  for (final reduce in [false, true]) {
    testWidgets('helper hand taps by itself, apart from the bar, then stops${reduce ? ' (reduced motion: still)' : ''}', (t) async {
      await t.pumpWidget(
        MaterialApp(
          theme: buildPdfNovaTheme(Brightness.light),
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduce),
            child: const Scaffold(
              body: EditorInfoBar(icon: Icons.touch_app_outlined, text: 'Tap', hint: true),
            ),
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 400)); // the bar has eased in
      final poses = <Matrix4>[];
      for (var i = 0; i < 4; i++) {
        await t.pump(const Duration(milliseconds: 120));
        poses.add(handPose(t));
      }
      expect(poses.toSet().length, reduce ? 1 : greaterThan(1));
      await t.pump(const Duration(seconds: 5));
      final still = handPose(t);
      await t.pump(const Duration(milliseconds: 300));
      expect(handPose(t), still, reason: 'a few taps, then still');
    });
  }

  testWidgets('Edit Text: compact helper; it folds into the corner at the first touch and the page takes its room', (t) async {
    await openEditor(t);
    expect(find.descendant(of: find.byKey(const Key('editor-hint')), matching: find.text('Tap outlined text to change it, or drag it to move.')), findsOneWidget);
    expect(pageHeight(t), greaterThan(500), reason: 'thinner margins around the page (492 before)');
    final top = t.getRect(find.byType(PageEditCanvas)).top;
    await t.tapAt(t.getCenter(find.byType(PageEditCanvas)) + const Offset(0, 120)); // blank paper
    await idle(t, rounds: 8);
    expect(find.byKey(const Key('editor-hint')), findsNothing);
    expect(find.byKey(const Key('editor-hint-chip')), findsOneWidget, reason: 'folded into its hand');
    expect(t.getRect(find.byType(PageEditCanvas)).top, lessThan(top - 20), reason: 'the line gave its room to the page');
    expect(t.getRect(find.byKey(const Key('editor-hint-chip'))).top, closeTo(t.getRect(find.byType(PageEditCanvas)).top - 2, 1), reason: 'floats over the page corner');

    await t.tap(find.byKey(const Key('editor-hint-chip')));
    await idle(t, rounds: 8);
    expect(find.byKey(const Key('editor-hint')), findsOneWidget, reason: 'a tap on the hand opens the text again');
    await close(t);
  });

  testWidgets('Edit Text inspector: no icon tile, title or paragraph; Delete is an icon beside the detected font', (t) async {
    await openEditor(t);
    final line = canvasOf(t).existingText.firstWhere((e) => e.text.trim() == 'Contract page one');
    await t.tapAt(onScreen(t, line.viewRect.center));
    await idle(t, rounds: 20, until: () => find.byKey(const Key('detectedFont')).evaluate().isNotEmpty);
    await t.pump(const Duration(seconds: 1));
    final sheet = find.byType(BottomSheet);
    expect(find.byKey(const Key('textInspector')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.byType(PdfNovaIconTile)), findsNothing);
    expect(
      find.descendant(of: sheet, matching: find.text('Edit text')),
      findsNothing,
      reason: 'no title',
    );
    expect(find.textContaining('replaces this one'), findsNothing, reason: 'no paragraph');
    expect(t.getSize(sheet).height, lessThan(400), reason: 'compact');
    expect((t.getCenter(find.byKey(const Key('deleteText'))).dy - t.getCenter(find.byKey(const Key('detectedFont'))).dy).abs(), lessThan(2), reason: 'one line');
    await t.tap(find.byKey(const Key('deleteText')));
    await idle(t, rounds: 10, until: () => find.byKey(const Key('textInspector')).evaluate().isEmpty);
    expect(canvasOf(t).history.items.whereType<TextObjectEdit>().single.deleted, isTrue);
    await close(t);
  });

  testWidgets('Add Text: the helper is the compact line over the page; placed text moves, resizes, turns and deletes with its controls', (t) async {
    await openEditor(t);
    await t.tap(find.byTooltip('Add text'));
    await pumpUntil(t, () => find.descendant(of: find.byKey(const Key('editor-hint')), matching: find.text('Tap the page where it should go.')).evaluate().isNotEmpty);
    await idle(t, rounds: 8);
    expect(find.descendant(of: find.byKey(const Key('editor-hint')), matching: find.text('Tap the page where it should go.')), findsOneWidget);
    expect(find.text('Tap the page where it should go.'), findsOneWidget, reason: 'not repeated in the panel under the page');

    await t.tapAt(t.getCenter(find.byType(PageEditCanvas)));
    await idle(t, rounds: 10);
    expect(
      find.descendant(of: find.byType(BottomSheet), matching: find.byType(PdfNovaIconTile)),
      findsNothing,
      reason: 'compact prompt',
    );
    await t.enterText(find.byType(TextField), 'Signed copy');
    await t.tap(find.text('Done'));
    await idle(t, rounds: 10);
    TextItem text() => canvasOf(t).history.items.whereType<TextItem>().single;
    for (final h in ['delete', 'resize', 'rotate']) {
      expect(find.byKey(Key('object-$h')), findsOneWidget, reason: h);
    }
    final before = text().box;
    await t.dragFrom(t.getCenter(find.descendant(of: find.byType(PageEditCanvas), matching: find.text('Signed copy'))), const Offset(-30, 20));
    await idle(t, rounds: 4);
    expect(text().box.center, isNot(before.center), reason: 'the body moves');
    final placed = text();
    await t.drag(find.byKey(const Key('object-resize')), const Offset(40, 10));
    await idle(t, rounds: 4);
    expect(text().size, greaterThan(placed.size), reason: 'resize corner: the font follows');
    final rotate = t.getCenter(find.byKey(const Key('object-rotate')));
    await t.dragFrom(rotate, const Offset(60, 40));
    await idle(t, rounds: 4);
    expect(text().rotation, isNot(0), reason: 'rotation stem');
    await t.tap(find.byKey(const Key('object-delete')));
    await idle(t, rounds: 6);
    expect(canvasOf(t).history.items.whereType<TextItem>(), isEmpty, reason: 'X deletes');
    await close(t);
  });

  for (final (size, vault, draw) in const [(Size(360, 800), 480.0, 300.0), (Size(412, 915), 560.0, 420.0)]) {
    testWidgets('Sign ${size.width.round()} dp: a slimmer panel makes the page bigger; the page navigation floats on its sides', (t) async {
      late String id;
      await pumpScreen(
        t,
        Builder(builder: (_) => SignScreen(docId: id)),
        size: size,
        seed: (db, repo) async => id = (await repo.saveBytes(pdf, 'contract.pdf', sourceType: SourceType.imported)).id,
      );
      await idle(t, rounds: 60, until: () => find.text('Draw').evaluate().isNotEmpty);
      await idle(t, rounds: 10);
      expect(pageHeight(t), greaterThan(vault), reason: 'vault tab');
      final nav = t.getRect(find.byKey(const ValueKey('page-nav-next')));
      expect(nav.bottom, lessThan(t.getRect(find.byType(PageEditCanvas)).bottom), reason: 'on the page, no row of its own (round 9 #3 / #4)');
      expect(find.byKey(const ValueKey('page-navigator')), findsNothing);
      await t.tap(find.text('Draw'));
      await idle(t, rounds: 10);
      expect(pageHeight(t), greaterThan(draw), reason: 'draw tab: shorter pad, one toggles row');
      for (final k in ['sign-pad', 'sign-save-vault', 'sign-add-date']) {
        expect(find.byKey(Key(k)), findsOneWidget, reason: k);
      }
      expect(find.text('Initials'), findsOneWidget);
      expect(t.takeException(), isNull);
      await close(t);
    });
  }

  group('real fonts', () {
    setUpAll(loadRealFonts); // Inter: the widths a phone draws (the test font's squares are about twice as wide)

    for (final locale in const [Locale('en'), Locale('de')]) {
      testWidgets('Sign Draw at 360 dp in ${locale.languageCode}: toggles and Place on page fit, the page keeps its room', (t) async {
        late String id;
        await pumpScreen(
          t,
          Builder(builder: (_) => SignScreen(docId: id)),
          locale: locale,
          seed: (db, repo) async => id = (await repo.saveBytes(pdf, 'contract.pdf', sourceType: SourceType.imported)).id,
        );
        final draw = find.text(lookupAppLocalizations(locale).signDrawTab);
        await idle(t, rounds: 60, until: () => draw.evaluate().isNotEmpty);
        await t.tap(draw);
        await idle(t, rounds: 10);
        final tops = {
          for (final k in ['sign-save-vault', 'sign-add-date']) t.getRect(find.byKey(Key(k))).top,
        };
        if (locale.languageCode == 'en') {
          expect(tops, hasLength(1), reason: 'Initials · Save to Vault · Add Date on one line');
          expect(pageHeight(t), greaterThan(400), reason: '214 with the old panel (test font)');
        } else {
          expect(pageHeight(t), greaterThan(350), reason: 'longer labels wrap to a second toggles line');
        }
        expect(t.takeException(), isNull, reason: 'no overflow: Place on page shrinks to fit beside the inks');
        await close(t);
      });
    }
  });
}
