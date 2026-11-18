// Round 8 #68 perf budgets for the screens that react to every finger move or spoken word: what one event may
// rebuild and repaint. Measured headless with the framework's debug hooks (element rebuilds, render-object paints).
// Before this round (same gestures, same 412 x 900 phone):
// - Edit PDF, dragging a text box: each move rebuilt the whole editor (~480 elements: tool strip, header, panels) and
//   repainted ~210 render objects, the screen around the page included.
// - Annotate, drawing with the pen: each point repainted the whole screen (~90 render objects outside the page).
// - Sign, drawing on the pad: each point rebuilt ~78 elements (Undo / Clear / Use) and re-laid out and repainted the
//   whole screen (473 render objects).
// - Read Aloud: each spoken word rebuilt the whole screen (~700 elements) and repainted ~385 render objects (page
//   view).
// Round 10 (phone perf): drawing a shape in Edit PDF still rebuilt the page canvas (24 elements, the page view among
// them) and repainted the rendered page image at every move; focus on the new shape grew the canvas and pdfrx rendered
// the page again.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf_nova/features/pdf_editor/editor_workspace.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdf_nova/features/read_aloud/read_aloud_screen.dart';
import 'package:pdf_nova/features/sign/sign_screen.dart';
import 'package:pdf_nova/features/sign/signature_capture.dart';
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

Future<void> _idle(WidgetTester t, {int rounds = 30, bool Function()? until}) async {
  if (until != null) {
    await pumpUntil(t, until);
    return;
  }
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 60));
  }
}

void _log(String s) => print('perf: $s'); // ignore: avoid_print

bool _under(RenderObject o, RenderObject root) {
  for (RenderObject? a = o; a != null; a = a.parent) {
    if (identical(a, root)) return true;
  }
  return false;
}

bool _inside(Element e, Element root) {
  if (identical(e, root)) return true;
  var found = false;
  e.visitAncestorElements((a) => !(found = identical(a, root)));
  return found;
}

/// What one frame after [event] rebuilt and repainted: all of it, and how much of it lies outside [scope]
/// (an element; its render object for paints).
class _Frame {
  int rebuilds = 0, paints = 0, rebuildsOutside = 0, paintsOutside = 0, images = 0;
  @override
  String toString() => '$rebuilds rebuilds ($rebuildsOutside outside), $paints paints ($paintsOutside outside, $images images)';
}

Future<_Frame> _frame(WidgetTester t, Future<void> Function() event, {required Element Function() scope}) async {
  final f = _Frame();
  final root = scope();
  RenderObject boundary = root.renderObject!;
  // The scope's own layer: the nearest repaint boundary at or under its root.
  void find(RenderObject o) {
    if (o.isRepaintBoundary && !boundary.isRepaintBoundary) boundary = o;
    if (!boundary.isRepaintBoundary) o.visitChildren(find);
  }

  if (!boundary.isRepaintBoundary) find(boundary);
  debugOnRebuildDirtyWidget = (e, _) {
    f.rebuilds++;
    if (!_inside(e, root)) f.rebuildsOutside++;
  };
  debugProfilePaintsEnabled = true;
  debugOnProfilePaint = (o) {
    f.paints++;
    if (!_under(o, boundary)) f.paintsOutside++;
    if (o is RenderImage) f.images++; // the rendered page, in the editor
  };
  try {
    await event();
    await t.pump(const Duration(milliseconds: 16));
  } finally {
    debugOnRebuildDirtyWidget = null;
    debugOnProfilePaint = null;
    debugProfilePaintsEnabled = false;
  }
  return f;
}

void main() {
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  late List<int> pdf;
  setUpAll(() async {
    if (!pdfium.existsSync()) return;
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    await pdfrxInitialize();
    final doc = pw.Document();
    for (final s in ['Contract page one. It has a few sentences. Each sentence is read aloud. The end.', 'Contract page two.']) {
      doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text(s)));
    }
    pdf = await doc.save();
  });

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(seconds: 10));
  }

  Future<void> open(WidgetTester t, Widget Function(String id) screen, {Size size = const Size(412, 900)}) async {
    late String id;
    await pumpScreen(
      t,
      Builder(builder: (_) => screen(id)),
      size: size,
      seed: (db, repo) async => id = (await repo.saveBytes(pdf, 'contract.pdf', sourceType: SourceType.imported)).id,
    );
  }

  Element canvasElement(WidgetTester t) => t.element(find.byType(PageEditCanvas));
  PageEditCanvas canvas(WidgetTester t) => t.widget<PageEditCanvas>(find.byType(PageEditCanvas));

  testWidgets('Edit PDF: dragging a text box redraws the page canvas only; the editor hears about it once, at the end', (t) async {
    await open(t, (id) => EditorWorkspace(docId: id, mode: EditorMode.editor));
    await _idle(t, rounds: 80, until: () => find.byType(PageEditCanvas).evaluate().isNotEmpty && canvas(t).existingText.isNotEmpty);
    await t.tap(find.byTooltip('Add text'));
    await _idle(t, rounds: 8);
    await t.tapAt(t.getCenter(find.byType(PageEditCanvas)));
    await _idle(t, rounds: 10);
    await t.enterText(find.byType(TextField), 'Signed copy');
    await t.tap(find.text('Done'));
    await _idle(t, rounds: 10);
    TextItem text() => canvas(t).history.items.whereType<TextItem>().single;
    final before = text().box;
    final g = await t.startGesture(t.getCenter(find.descendant(of: find.byType(PageEditCanvas), matching: find.text('Signed copy'))));
    for (var i = 0; i < 6; i++) {
      await g.moveBy(const Offset(3, 2)); // past the touch slop: the drag has started
      await t.pump(const Duration(milliseconds: 16));
    }
    final frames = [for (var i = 0; i < 12; i++) await _frame(t, () => g.moveBy(const Offset(3, 2)), scope: () => canvasElement(t))];
    _log('Edit PDF drag, per move: ${frames[6]}');
    for (final f in frames) {
      expect(f.rebuildsOutside, 0, reason: 'the editor around the page is not rebuilt per move ($f)');
      expect(f.paintsOutside, 0, reason: 'nor repainted ($f)');
      expect(f.rebuilds, lessThan(120));
    }
    await g.up();
    await _idle(t, rounds: 4);
    expect(text().box.center.dx, greaterThan(before.center.dx), reason: 'the box moved');
    expect(text().box.center.dy, greaterThan(before.center.dy));
    expect(canvas(t).history.canUndo, isTrue, reason: 'one undo step for the drag');
    await close(t);
  }, skip: !pdfium.existsSync());

  testWidgets('Edit PDF: drawing a shape repaints its outline only, never the rendered page; focus on it does not render the page again (round 10, phone perf)', (t) async {
    await open(t, (id) => EditorWorkspace(docId: id, mode: EditorMode.editor));
    await _idle(t, rounds: 80, until: () => find.byType(PageEditCanvas).evaluate().isNotEmpty && canvas(t).existingText.isNotEmpty);
    await t.tap(find.byKey(const ValueKey('tool-tab-shape')));
    await _idle(t, rounds: 10);
    final page = find.descendant(of: find.byType(PageEditCanvas), matching: find.byType(RawImage));
    expect(page, findsOneWidget, reason: 'the page is rendered');
    final image = t.widget<RawImage>(page).image;
    final before = t.getSize(find.byType(PageEditCanvas));
    final g = await t.startGesture(t.getCenter(find.byType(PageEditCanvas)) - const Offset(100, 120));
    for (var i = 0; i < 40; i++) {
      await g.moveBy(const Offset(2, 2)); // past the touch slop; the pinch hint slides to its corner (450 ms): let that settle
      await t.pump(const Duration(milliseconds: 16));
    }
    final frames = [for (var i = 0; i < 12; i++) await _frame(t, () => g.moveBy(const Offset(5, 4)), scope: () => canvasElement(t))];
    _log('Edit PDF shape, per move: ${frames[6]}');
    for (final f in frames) {
      expect(f.images, 0, reason: 'a move never repaints the rendered page ($f)');
      expect(f.rebuilds, 0, reason: 'nor rebuilds anything ($f)');
      expect(f.paints, lessThanOrEqualTo(2), reason: 'the outline alone ($f)');
    }
    await g.up();
    await _idle(t, rounds: 12);
    expect(canvas(t).history.items.whereType<ShapeItem>(), hasLength(1), reason: 'the shape is kept');
    expect(t.getSize(find.byType(PageEditCanvas)).height, greaterThan(before.height + 100), reason: 'focus on the new shape: the editor chrome slid away, the page grew');
    expect(t.widget<RawImage>(page).image, same(image), reason: 'the page is not rendered again for the bigger canvas');
    await close(t);
  }, skip: !pdfium.existsSync());

  testWidgets('Annotate: a pen stroke redraws the page canvas only', (t) async {
    await open(t, (id) => EditorWorkspace(docId: id, mode: EditorMode.annotate));
    await _idle(t, rounds: 80, until: () => find.byTooltip('Pen').evaluate().isNotEmpty && find.byType(PageEditCanvas).evaluate().isNotEmpty);
    await t.tap(find.byTooltip('Pen'));
    await _idle(t, rounds: 6);
    final g = await t.startGesture(t.getCenter(find.byType(PageEditCanvas)) - const Offset(60, 0));
    for (var i = 0; i < 25; i++) {
      await g.moveBy(const Offset(4, 1)); // the first touch folds the hints away: let that settle
      await t.pump(const Duration(milliseconds: 16));
    }
    final frames = [for (var i = 0; i < 10; i++) await _frame(t, () => g.moveBy(const Offset(4, 1)), scope: () => canvasElement(t))];
    _log('Annotate pen, per point: ${frames[5]}');
    for (final f in frames) {
      expect(f.rebuildsOutside, 0, reason: '$f');
      expect(f.paintsOutside, 0, reason: 'the screen around the page is not repainted per point ($f)');
    }
    await g.up();
    await _idle(t, rounds: 4);
    expect(canvas(t).history.items.whereType<InkItem>(), hasLength(1), reason: 'the stroke is kept');
    await close(t);
  }, skip: !pdfium.existsSync());

  testWidgets('Sign: drawing on the pad repaints the ink only (no rebuild, no relayout of the screen)', (t) async {
    await open(t, (id) => SignScreen(docId: id));
    await _idle(t, rounds: 60, until: () => find.text('Draw').evaluate().isNotEmpty);
    await t.tap(find.text('Draw'));
    await _idle(t, rounds: 10);
    final pad = find.byType(SignaturePad);
    final g = await t.startGesture(t.getCenter(pad) - const Offset(60, 0));
    for (var i = 0; i < 20; i++) {
      await g.moveBy(const Offset(4, 1)); // Undo / Clear / Use light up after the first point: let that settle
      await t.pump(const Duration(milliseconds: 16));
    }
    final frames = [for (var i = 0; i < 10; i++) await _frame(t, () => g.moveBy(const Offset(4, 1)), scope: () => t.element(pad))];
    _log('Sign pad, per point: ${frames[5]}');
    for (final f in frames) {
      expect(f.rebuilds, 0, reason: 'nothing is rebuilt per point ($f)');
      expect(f.paintsOutside, 0, reason: '$f');
      expect(f.paints, lessThanOrEqualTo(2), reason: 'the ink alone ($f)');
    }
    await g.up();
    await t.pump();
    expect(t.widget<FilledButton>(find.widgetWithText(FilledButton, 'Place on page')).onPressed, isNotNull, reason: 'Use lights up');
    expect(t.widget<SignaturePad>(pad).controller.strokes.single.length, greaterThan(30), reason: 'every point drawn');
    await close(t);
  }, skip: !pdfium.existsSync());

  group('Read Aloud', () {
    const tts = MethodChannel('flutter_tts');
    final speaking = <Completer<void>>[];
    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(tts, (call) async {
        if (call.method == 'speak') {
          final c = Completer<void>();
          speaking.add(c); // a sentence is "spoken" until the test lets it end
          await c.future;
          return 1;
        }
        return switch (call.method) {
          'getVoices' => <Map<String, String>>[],
          'getLanguages' => ['en-US'],
          'isLanguageAvailable' => true,
          _ => 1,
        };
      });
    });
    tearDown(() {
      for (final c in speaking) {
        if (!c.isCompleted) c.complete();
      }
      speaking.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(tts, null);
    });

    // The engine reports each word it starts (offsets in the sentence being spoken).
    Future<void> word(int start, int end) => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
      'flutter_tts',
      const StandardMethodCodec().encodeMethodCall(MethodCall('speak.onProgress', {'text': '', 'start': start, 'end': end, 'word': ''})),
      (_) {},
    );

    for (final live in [false, true]) {
      testWidgets('each spoken word moves the highlight only (${live ? 'live text' : 'page'} view)', (t) async {
        await open(t, (id) => ReadAloudScreen(docId: id), size: const Size(412, 2600));
        await _idle(t, rounds: 80, until: () => find.byIcon(Icons.play_arrow_rounded).evaluate().isNotEmpty);
        await _idle(t, rounds: 10); // the page text is read
        if (live) {
          await t.tap(find.text('Live text view'));
          await _idle(t, rounds: 4);
        }
        await t.tap(find.byIcon(Icons.play_arrow_rounded));
        await _idle(t, rounds: 20, until: () => speaking.isNotEmpty);
        expect(speaking, hasLength(1), reason: 'reading the first sentence');
        await _idle(t, rounds: 12); // the view has scrolled to the sentence
        final view = find.byKey(const Key('read-view'));
        final frames = [
          for (final (s, e) in const [(0, 8), (9, 13), (14, 17), (18, 19)]) await _frame(t, () => word(s, e), scope: () => t.element(view)),
        ];
        _log('Read Aloud (${live ? 'live text' : 'page'}), per word: ${frames[2]}');
        for (final f in frames) {
          expect(f.rebuildsOutside, 0, reason: 'the screen is not rebuilt per word ($f)');
          // The page view repaints alone. In the live text the sentence's spans change, so its column is laid out
          // again (Flutter cannot know the height stays): about 80 render objects around it repaint, nothing rebuilds.
          expect(f.paintsOutside, live ? lessThan(120) : 0, reason: '$f');
          expect(f.rebuilds, lessThan(40));
        }
        if (live) {
          expect(find.textContaining('Contract page one', findRichText: true), findsWidgets);
          final span = (t.widget<RichText>(find.descendant(of: view, matching: find.byType(RichText)).first).text as TextSpan).toPlainText();
          expect(span, startsWith('Contract page one'), reason: 'the sentence being read, its word highlighted');
        } else {
          final marks = find.descendant(of: view, matching: find.byWidgetPredicate((w) => w is ColoredBox && w.color.toARGB32() == const Color(0xFFFDE047).withValues(alpha: .55).toARGB32()));
          expect(marks, findsWidgets, reason: 'the spoken word is highlighted on the page');
        }
        await close(t);
      }, skip: !pdfium.existsSync());
    }
  });
}
