// Round 9 (owner #1–6, #16, #17, #34, #35) on the editor tools — Edit PDF, Annotate, Sign, Add Image, Whiteout — with
// real PDFs in host PDFium: the page sits in the shared DocumentCanvas (side page navigation ‹ 1 | 2 ›, "n / N" and the
// full-screen control in its top-right corner; no navigator row, no "Page x of y" line), the primary action stays
// hidden until a real change (turning a page, picking a tool or selecting is none; undo back to the start hides it
// again), full screen keeps the page, palm rejection is on by default and only takes effect after a stylus touch, and
// placed objects carry the one set of object controls (X, one resize corner, rotate where it turns, no stretch).
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/features/pdf_editor/add_image_screen.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf_nova/features/pdf_editor/editor_workspace.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdf_nova/features/pdf_editor/whiteout_screen.dart';
import 'package:pdf_nova/features/sign/sign_screen.dart';
import 'package:pdf_nova/features/tools/document_canvas.dart';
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

Future<Uint8List> _pdf(int pages) {
  final doc = pw.Document();
  for (var n = 1; n <= pages; n++) {
    doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Page $n of the contract')));
  }
  return doc.save();
}

const _size = Size(412, 915);

Future<void> _open(WidgetTester t, Widget Function(String id) screen, {int pages = 2}) async {
  final bytes = await t.runAsync(() => _pdf(pages));
  late String id;
  await pumpScreen(
    t,
    Builder(builder: (_) => screen(id)),
    size: _size,
    seed: (db, repo) async => id = (await repo.saveBytes(bytes!, 'contract.pdf', sourceType: SourceType.imported)).id,
  );
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await t.pump(const Duration(seconds: 2));
}

final _canvas = find.byType(DocumentCanvas);
Finder _inCanvas(Finder f) => find.descendant(of: _canvas, matching: f);
final _primary = find.byType(PdfNovaPrimaryButton);
List<EditItem> _items(WidgetTester t) => t.widget<PageEditCanvas>(find.byType(PageEditCanvas)).history.items;

/// The page as drawn on screen (fitted, zoom 1).
Rect _page(WidgetTester t) {
  final box = t.getRect(find.byType(PageEditCanvas));
  const aspect = 595.28 / 841.89; // A4
  final w = box.width / box.height > aspect ? box.height * aspect : box.width;
  return Rect.fromCenter(center: box.center, width: w, height: w / aspect);
}

/// Common checks of the page canvas on a 2-page document: side navigation, counter, full-screen control top-right,
/// no navigator row and no "Page x of y" text, nothing to apply; turning a page is no change.
Future<void> _canvasChecks(WidgetTester t) async {
  await _idle(t, rounds: 80, until: _inCanvas(find.byKey(const ValueKey('page-nav-next'))));
  final next = _inCanvas(find.byKey(const ValueKey('page-nav-next')));
  expect(next, findsOneWidget, reason: 'side navigation floats on the page canvas');
  expect(_inCanvas(find.byKey(const ValueKey('page-nav-prev'))), findsOneWidget);
  expect(find.byKey(const ValueKey('page-navigator')), findsNothing, reason: 'no navigator row');
  expect(find.textContaining('Page 1 of 2'), findsNothing, reason: 'no "Page x of y" line');
  expect(find.textContaining('contract.pdf •'), findsNothing, reason: 'no "document • page" subtitle');
  final r = t.getRect(_canvas);
  final focus = _inCanvas(find.byKey(const Key('doc-focus')));
  expect(focus, findsOneWidget, reason: 'full-screen control on the canvas');
  expect(t.getRect(focus).top, lessThan(r.top + 60));
  expect(t.getRect(focus).right, greaterThan(r.right - 60), reason: 'top-right corner');
  expect(_inCanvas(find.text('1 / 2')), findsOneWidget);
  expect((t.getCenter(next).dy - r.center.dy).abs(), lessThan(4), reason: 'vertically centred');
  // The pinch hint (#11) is taught on the page, inside the canvas.
  final hint = _inCanvas(find.byKey(const ValueKey('zoom-hint')));
  expect(hint, findsOneWidget);
  final h = t.getRect(hint);
  expect(r.contains(h.topLeft) && r.contains(h.bottomRight), isTrue, reason: 'the pinch hint fits the canvas: $h in $r');
  expect(_primary, findsNothing, reason: 'opening is not a change');
  await t.tap(next);
  await _idle(t, rounds: 8);
  expect(_inCanvas(find.text('2 / 2')), findsOneWidget);
  expect(_primary, findsNothing, reason: 'turning a page is not a change');
  await t.tap(_inCanvas(find.byKey(const ValueKey('page-nav-prev'))));
  await _idle(t, rounds: 8);
  expect(_inCanvas(find.text('1 / 2')), findsOneWidget);
}

/// Full screen: header and action bar gone, the page fills the screen, the exit control stays on the canvas.
Future<void> _fullScreen(WidgetTester t, {bool undo = false}) async {
  await t.tap(_inCanvas(find.byKey(const Key('doc-focus'))));
  await _idle(t, rounds: 8);
  expect(find.byType(PdfNovaFlowHeader), findsNothing, reason: 'header hidden');
  expect(_primary, findsNothing, reason: 'action bar hidden');
  expect(_inCanvas(find.byKey(const Key('doc-focus-exit'))), findsOneWidget, reason: 'exit stays on the canvas');
  expect(t.getRect(_canvas).height, greaterThan(_size.height * .8), reason: 'the page gets the screen');
  if (undo) expect(_inCanvas(find.byKey(const Key('focus-undo'))), findsOneWidget, reason: 'undo stays within reach');
  await t.tap(_inCanvas(find.byKey(const Key('doc-focus-exit'))));
  await pumpUntil(t, () => find.byType(PdfNovaFlowHeader).evaluate().isNotEmpty);
  await _idle(t, rounds: 8);
  expect(find.byType(PdfNovaFlowHeader), findsOneWidget);
}

Future<void> _dragOnPage(WidgetTester t, Offset from, Offset by, {PointerDeviceKind kind = PointerDeviceKind.touch}) async {
  final g = await t.startGesture(from, kind: kind);
  for (var i = 1; i <= 6; i++) {
    await g.moveTo(from + by * (i / 6));
    await t.pump(const Duration(milliseconds: 16));
  }
  await g.up();
  await _idle(t, rounds: 4);
}

void main() {
  late String photo;
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    final dir = Directory.systemTemp.createTempSync('r9_editor');
    photo = '${dir.path}${Platform.pathSeparator}photo.png';
    File(photo).writeAsBytesSync(img.encodePng(img.Image(width: 120, height: 80)..clear(img.ColorRgb8(30, 120, 200))));
  });

  testWidgets('Edit PDF: canvas navigation + full screen; tool / page changes are no change; a shape is, with X, resize and rotate; undo hides Save again', (t) async {
    await _open(t, (id) => EditorWorkspace(docId: id, mode: EditorMode.editor));
    await _canvasChecks(t);
    await t.tap(find.byTooltip('Shape'));
    await _idle(t, rounds: 4);
    expect(_primary, findsNothing, reason: 'picking a tool is not a change');
    await _fullScreen(t, undo: true);

    final page = _page(t);
    await _dragOnPage(t, page.center - const Offset(60, 40), const Offset(120, 80));
    expect(_items(t).whereType<ShapeItem>(), hasLength(1));
    // The shape is selected (focused editing): one set of object controls.
    for (final h in ['delete', 'resize', 'rotate']) {
      expect(find.byKey(Key('object-$h')), findsOneWidget, reason: h);
    }
    expect(find.byKey(const Key('object-stretch')), findsNothing, reason: 'no second resize handle');
    final before = _items(t).whereType<ShapeItem>().single;
    await t.drag(find.byKey(const Key('object-resize')), const Offset(30, 30));
    await _idle(t, rounds: 4);
    expect(_items(t).whereType<ShapeItem>().single.bounds.width, greaterThan(before.bounds.width), reason: 'resize corner');
    await t.dragFrom(t.getCenter(find.byKey(const Key('object-rotate'))), const Offset(60, 30));
    await _idle(t, rounds: 4);
    expect(_items(t).whereType<ShapeItem>().single.rotation, isNot(0), reason: 'rotate handle');
    await t.tap(find.byKey(const Key('focusDone')));
    await _idle(t, rounds: 8);
    expect(_primary, findsOneWidget, reason: 'a shape is a real change: Save slides in');

    // Undo back to the opened document: nothing to save any more.
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byTooltip('Undo').first);
      await _idle(t, rounds: 4);
    }
    await _idle(t, rounds: 6); // the action bar slides out
    expect(_items(t), isEmpty);
    expect(_primary, findsNothing, reason: 'undo to the original state: clean again');
    await _close(t);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('Annotate: canvas navigation + full screen; palm rejection ON by default, fingers draw until a stylus is seen', (t) async {
    await _open(t, (id) => EditorWorkspace(docId: id, mode: EditorMode.annotate));
    await _canvasChecks(t);
    // Default ON, shown by the green dot on the page.
    final palm = _inCanvas(find.byKey(const Key('palmToggle')));
    expect(palm, findsOneWidget, reason: 'the palm-rejection chip floats on the page');
    expect(t.widget<PalmStatusDot>(find.byType(PalmStatusDot)).on, isTrue, reason: 'ON by default');
    final dot = t.widget<Container>(find.descendant(of: find.byKey(const Key('palm-dot')), matching: find.byType(Container)));
    expect((dot.decoration! as BoxDecoration).color, PalmStatusDot.green);

    await t.tap(find.byTooltip('Pen').first);
    await _idle(t, rounds: 4);
    expect(_primary, findsNothing, reason: 'picking a tool is not a change');
    await _fullScreen(t, undo: true);

    final page = _page(t);
    await _dragOnPage(t, page.center - const Offset(50, 60), const Offset(100, 30));
    expect(_items(t).whereType<InkItem>(), hasLength(1), reason: 'no stylus seen yet: a finger still draws');
    expect(_primary, findsOneWidget, reason: 'the first stroke shows Save');

    await _dragOnPage(t, page.center - const Offset(50, 0), const Offset(100, 30), kind: PointerDeviceKind.stylus);
    expect(_items(t).whereType<InkItem>(), hasLength(2), reason: 'the stylus draws');
    await _dragOnPage(t, page.center + const Offset(-50, 60), const Offset(100, 30));
    expect(_items(t).whereType<InkItem>(), hasLength(2), reason: 'after a stylus touch, a finger no longer draws (palm)');

    // The switch still turns it off: fingers draw again.
    await t.tap(palm);
    await _idle(t, rounds: 4);
    expect(t.widget<PalmStatusDot>(find.byType(PalmStatusDot)).on, isFalse);
    await _dragOnPage(t, page.center + const Offset(-50, 90), const Offset(100, 30));
    expect(_items(t).whereType<InkItem>(), hasLength(3), reason: 'palm rejection off: the finger draws');
    expect(t.takeException(), isNull);
    await _close(t);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('Sign: canvas navigation + full screen; a placed signature shows Apply; it has X, resize and rotate, no stretch', (t) async {
    await _open(t, (id) => SignScreen(docId: id));
    await _canvasChecks(t);
    await t.tap(find.text('Draw'));
    await _idle(t, rounds: 10);
    expect(_primary, findsNothing, reason: 'switching tabs is not a change');
    await _fullScreen(t);
    final pad = t.getRect(find.byKey(const Key('sign-pad')));
    await t.dragFrom(pad.center - Offset(pad.width * .3, 0), Offset(pad.width * .6, -pad.height * .2));
    await _idle(t, rounds: 4);
    expect(_primary, findsNothing, reason: 'drawing on the pad does not change the document yet');
    await t.tap(find.text('Place on page'));
    await _idle(t, rounds: 20, until: _primary);
    expect(_items(t).whereType<ImageItem>(), hasLength(1));
    expect(_primary, findsOneWidget, reason: 'a placed signature shows Apply & save');
    for (final h in ['delete', 'resize', 'rotate']) {
      expect(find.byKey(Key('object-$h')), findsOneWidget, reason: h);
    }
    expect(find.byKey(const Key('object-stretch')), findsNothing, reason: 'one resize corner only');
    await t.tap(find.byKey(const Key('object-delete')));
    await _idle(t, rounds: 8);
    expect(_items(t), isEmpty);
    expect(_primary, findsNothing, reason: 'nothing placed any more');
    await _close(t);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('Add Image: canvas navigation + full screen; a placed picture shows Embed with X, resize, rotate, no stretch', (t) async {
    await _open(t, (id) => AddImageScreen(docId: id, pickOnOpen: false));
    await _canvasChecks(t);
    await _fullScreen(t);
    expect(find.byKey(const ValueKey('img-zoom')), findsOneWidget, reason: 'zoom floats on the page, no row under it');
    await _close(t);

    await _open(t, (id) => AddImageScreen(docId: id, imagePath: photo));
    await _idle(t, rounds: 60, until: _primary);
    expect(_items(t).whereType<ImageItem>(), hasLength(1));
    expect(_primary, findsOneWidget, reason: 'a placed picture is a change');
    for (final h in ['delete', 'resize', 'rotate']) {
      expect(find.byKey(Key('object-$h')), findsOneWidget, reason: h);
    }
    expect(find.byKey(const Key('object-stretch')), findsNothing, reason: 'one resize corner only');
    final before = _items(t).whereType<ImageItem>().single.box;
    await t.drag(find.byKey(const Key('object-resize')), const Offset(40, 0));
    await _idle(t, rounds: 4);
    final after = _items(t).whereType<ImageItem>().single.box;
    expect(after.width, greaterThan(before.width));
    expect(after.width / after.height, closeTo(before.width / before.height, .01), reason: 'the corner keeps the proportions');
    await _close(t);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('Whiteout: canvas navigation + full screen; a drawn mask shows Apply with X and resize; undo hides it again', (t) async {
    await _open(t, (id) => WhiteoutScreen(docId: id));
    await _canvasChecks(t);
    await _fullScreen(t, undo: true);
    final page = _page(t);
    await _dragOnPage(t, page.center - const Offset(60, 20), const Offset(120, 40));
    expect(_items(t).whereType<WhiteoutItem>(), hasLength(1));
    expect(_primary, findsOneWidget, reason: 'a mask is a change');
    expect(find.byKey(const Key('object-delete')), findsOneWidget);
    expect(find.byKey(const Key('object-resize')), findsOneWidget);
    expect(find.byKey(const Key('object-rotate')), findsNothing, reason: 'masks do not turn');
    // After the first touch the pinch hint is a faint hand under the corner controls (#12): it never covers them.
    final hand = t.getRect(find.byKey(const ValueKey('zoom-hint-dismiss'))).deflate(12);
    final corner = t.getRect(_inCanvas(find.byKey(const Key('doc-focus')))).deflate(5);
    expect(hand.overlaps(corner), isFalse, reason: 'hand $hand vs full-screen control $corner');
    expect(hand.top, greaterThanOrEqualTo(corner.bottom));
    await t.tap(find.byTooltip('Undo').first);
    await _idle(t, rounds: 8);
    expect(_items(t), isEmpty);
    expect(_primary, findsNothing, reason: 'undo to the original state');
    expect(find.byTooltip('Redo'), findsOneWidget, reason: 'redo stays reachable in the header');
    await _close(t);
  }, timeout: const Timeout(Duration(minutes: 2)));

  for (final (name, screen) in <(String, Widget Function(String))>[
    ('Edit PDF', (id) => EditorWorkspace(docId: id, mode: EditorMode.editor)),
    ('Annotate', (id) => EditorWorkspace(docId: id, mode: EditorMode.annotate)),
    ('Sign', (id) => SignScreen(docId: id)),
    ('Add Image', (id) => AddImageScreen(docId: id, pickOnOpen: false)),
    ('Whiteout', (id) => WhiteoutScreen(docId: id)),
  ]) {
    testWidgets('$name, one page: "1 / 1" and the full-screen control, no side navigation', (t) async {
      await _open(t, screen, pages: 1);
      await _idle(t, rounds: 80, until: _inCanvas(find.text('1 / 1')));
      expect(_inCanvas(find.text('1 / 1')), findsOneWidget);
      expect(_inCanvas(find.byKey(const Key('doc-focus'))), findsOneWidget);
      expect(find.byKey(const ValueKey('page-nav-prev')), findsNothing);
      expect(find.byKey(const ValueKey('page-nav-next')), findsNothing);
      expect(_primary, findsNothing);
      await _close(t);
    }, timeout: const Timeout(Duration(minutes: 2)));
  }

  testWidgets('palm dot: pulses 1.0 → 1.08 over ~1.2 s while on; still with reduced motion or when off', (t) async {
    Future<double> scaleAfter(bool on, bool reduced, Duration d) async {
      await t.pumpWidget(
        MaterialApp(
          theme: buildPdfNovaTheme(Brightness.light),
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: Center(child: PalmStatusDot(on: on)),
          ),
        ),
      );
      await t.pump(d);
      return t.widget<ScaleTransition>(find.byKey(const Key('palm-dot'))).scale.value;
    }

    expect(await scaleAfter(true, false, const Duration(milliseconds: 600)), allOf(greaterThan(1.02), lessThan(1.08)), reason: 'half way up');
    await t.pump(const Duration(milliseconds: 600));
    expect(t.widget<ScaleTransition>(find.byKey(const Key('palm-dot'))).scale.value, closeTo(1.08, .002), reason: 'the top of the pulse');
    await t.pump(const Duration(milliseconds: 1200));
    expect(t.widget<ScaleTransition>(find.byKey(const Key('palm-dot'))).scale.value, closeTo(1.0, .002), reason: 'and back: a 2.4 s loop');
    await t.pumpWidget(const SizedBox());
    expect(await scaleAfter(true, true, const Duration(milliseconds: 600)), 1.0, reason: 'reduced motion: still');
    await t.pumpWidget(const SizedBox());
    expect(await scaleAfter(false, false, const Duration(milliseconds: 600)), 1.0, reason: 'off: still');
    await t.pumpWidget(const SizedBox());
  });
}
