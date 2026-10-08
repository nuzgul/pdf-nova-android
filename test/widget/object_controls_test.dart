// Round 8 #6/#7 — one direct-manipulation model for every placed object. Every selected object (added text, stamp,
// picture, signature, shape, line / arrow, pen ink, whiteout, note, text markup; redaction / link / form boxes) shows
// the same ObjectControls: X on the top-right corner, one resize corner on the bottom-right (no stretch handle since
// round 9 #16), rotate where the object turns, the two ends of a line. The handles keep one screen size at every zoom (48 dp targets)
// and the same gestures land on the same page coordinates at zoom 1x, 2.5x and after the canvas turns to landscape
// while zoomed; the saved files are reopened with PDFium: the text, the picture and the redaction box are where they
// were put. The Stamps tool's hand-placed stamp has the same resize corner and tilt stem. Host PDFium.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart' show PdfiumEditor, pdfiumRead;
import 'package:pdf_nova/core/pdf/redaction.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart' show DesignKind;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdf_nova/features/pdf_tools/box_editor.dart';
import 'package:pdf_nova/features/watermark/design_screen.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:pdfrx/pdfrx.dart';

import '../e2e/e2e_helpers.dart' show render;
import 'screen_harness.dart';

final _a4 = Size(PdfPageFormat.a4.width, PdfPageFormat.a4.height);

List<Rect> _pictures(PdfiumEditor e) => e.withPage(0, (p) => [for (final i in p.placedImages()) i.box]);

List<({String text, Offset origin, double angle, double size})> _texts(PdfiumEditor e) => e.withPage(
  0,
  (p) => [for (final o in p.textObjects()) (text: o.text, origin: p.toView(o.style.baselineX, o.style.baselineY), angle: math.atan2(-o.style.b, o.style.a) * 180 / math.pi, size: o.effectiveSize)],
);

Widget _app(Widget child) => MaterialApp(
  theme: buildPdfNovaTheme(Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: Align(alignment: Alignment.topLeft, child: child),
  ),
);

Matcher _near(Rect r, [double tol = .01]) =>
    predicate<Rect>((x) => (x.left - r.left).abs() <= tol && (x.top - r.top).abs() <= tol && (x.right - r.right).abs() <= tol && (x.bottom - r.bottom).abs() <= tol, 'within $tol of $r');

void main() {
  late PdfDocument doc;
  late String src, photo;
  late Directory tmp;

  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    tmp = Directory.systemTemp.createTempSync('pdf_nova_objects');
    final bytes = await (pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Body')))).save();
    src = '${tmp.path}/page.pdf';
    File(src).writeAsBytesSync(bytes);
    photo = '${tmp.path}/photo.png';
    File(photo).writeAsBytesSync(img.encodePng(img.Image(width: 60, height: 40)..clear(img.ColorRgb8(37, 99, 235))));
    doc = await PdfDocument.openData(Uint8List.fromList(bytes));
  });
  tearDownAll(() async {
    await doc.dispose();
    try {
      tmp.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('Edit PDF canvas (text, stamp, picture, signature, shapes, ink, whiteout, note, markup)', () {
    late EditHistory history;
    late TransformationController view;
    String? selected;
    var size = const Size(360, 600);

    Widget canvas() => _app(
      SizedBox.fromSize(
        size: size,
        child: StatefulBuilder(
          builder: (context, setState) => PageEditCanvas(
            doc: doc,
            pageIndex: 0,
            history: history,
            onChanged: () => setState(() {}),
            tool: CanvasTool.select,
            style: const ToolStyle(),
            selectedId: selected,
            onSelect: (id) => setState(() => selected = id),
            viewport: view,
          ),
        ),
      ),
    );

    setUp(() {
      history = EditHistory();
      view = TransformationController();
      selected = null;
      size = const Size(360, 600);
    });

    // The page is fitted in the canvas (k px per point, centred), then zoomed / panned by the viewport.
    ({Offset origin, double k}) fit(WidgetTester t) {
      final box = t.getSize(find.byType(PageEditCanvas));
      final w = math.min(box.width, box.height * _a4.width / _a4.height);
      return (origin: Offset((box.width - w) / 2, (box.height - w * _a4.height / _a4.width) / 2), k: w / _a4.width);
    }

    Offset at(WidgetTester t, Offset v) {
      final f = fit(t);
      return t.getTopLeft(find.byType(PageEditCanvas)) + MatrixUtils.transformPoint(view.value, f.origin + v * f.k);
    }

    /// Zoom [s] with page point [v] in the middle of the canvas (kept inside the page area, like a pinch).
    void zoomOn(WidgetTester t, Offset v, double s) {
      final f = fit(t), box = t.getSize(find.byType(PageEditCanvas));
      final tr = box.center(Offset.zero) - (f.origin + v * f.k) * s;
      view.value = Matrix4.diagonal3Values(s, s, 1)..setTranslationRaw(tr.dx.clamp(box.width * (1 - s), 0.0), tr.dy.clamp(box.height * (1 - s), 0.0), 0);
    }

    T now<T extends EditItem>(String id) => history.items.firstWhere((i) => i.id == id) as T;

    testWidgets('every object type shows its handles; one screen size and 48 dp targets at 1x and 2.5x', (t) async {
      final items = <EditItem, Set<String>>{
        TextItem(page: 0, box: const Rect.fromLTWH(100, 200, 120, 24), text: 'Text', size: 16): {'delete', 'resize', 'rotate'},
        TextItem(page: 0, box: const Rect.fromLTWH(100, 200, 140, 40), text: 'APPROVED', size: 20, bold: true, border: true): {'delete', 'resize', 'rotate'},
        ImageItem(page: 0, box: const Rect.fromLTWH(100, 200, 120, 80), path: photo): {'delete', 'resize', 'rotate'}, // one resize corner (round 9 #16)
        ImageItem(page: 0, box: const Rect.fromLTWH(100, 200, 150, 50), path: photo, isSignature: true): {'delete', 'resize', 'rotate'},
        ShapeItem(page: 0, kind: ShapeKind.rect, a: const Offset(100, 200), b: const Offset(220, 280)): {'delete', 'resize', 'rotate'},
        ShapeItem(page: 0, kind: ShapeKind.ellipse, a: const Offset(100, 200), b: const Offset(220, 280)): {'delete', 'resize', 'rotate'},
        ShapeItem(page: 0, kind: ShapeKind.line, a: const Offset(100, 200), b: const Offset(220, 280)): {'delete', 'endA', 'endB'},
        ShapeItem(page: 0, kind: ShapeKind.arrow, a: const Offset(100, 200), b: const Offset(220, 280)): {'delete', 'endA', 'endB'},
        InkItem(
          page: 0,
          strokes: const [
            [Offset(100, 200), Offset(160, 260), Offset(220, 230)],
          ],
        ): {
          'delete',
          'resize',
        },
        WhiteoutItem(page: 0, box: const Rect.fromLTWH(100, 200, 120, 40)): {'delete', 'resize'},
        NoteItem(page: 0, at: const Offset(150, 220), text: 'Note'): {'delete'},
        MarkupItem(page: 0, kind: MarkupKind.highlight, viewRects: const [Rect.fromLTWH(100, 200, 120, 14)], pageRects: const [Rect.fromLTWH(100, 628, 120, 14)]): {'delete'},
      };
      const all = {'delete', 'resize', 'rotate', 'stretch', 'endA', 'endB'};
      for (final MapEntry(key: item, value: handles) in items.entries) {
        history = EditHistory()..add(item);
        selected = item.id;
        for (final zoom in [1.0, 2.5]) {
          view.value = Matrix4.identity();
          await t.pumpWidget(canvas());
          if (zoom > 1) {
            zoomOn(t, item.bounds.center, zoom);
            await t.pump();
          }
          for (final h in all) {
            expect(find.byKey(Key('object-$h')), handles.contains(h) ? findsOneWidget : findsNothing, reason: '${item.runtimeType} $h at ${zoom}x');
          }
          expect(t.getSize(find.byKey(const Key('object-delete'))), const Size(48, 48), reason: 'touch target at ${zoom}x');
          // The delete target sits at the same screen offset from the object's corner at every zoom (no scaling).
          if (item is! ShapeItem || !item.isSegment) {
            final corner = at(t, item.bounds.topRight);
            expect((t.getCenter(find.byKey(const Key('object-delete'))) - corner - const Offset(12, -12)).distance, lessThan(.01));
          }
        }
        // The X deletes it.
        await t.tap(find.byTooltip('Delete'));
        await t.pump();
        expect(history.items, isEmpty, reason: '${item.runtimeType} deleted');
        expect(selected, isNull);
      }

      // A line's ends follow the finger at 2.5x.
      final line = ShapeItem(page: 0, kind: ShapeKind.line, a: const Offset(100, 200), b: const Offset(220, 280));
      history = EditHistory()..add(line);
      selected = line.id;
      await t.pumpWidget(canvas());
      zoomOn(t, line.bounds.center, 2.5);
      await t.pump();
      await t.dragFrom(at(t, line.b), at(t, const Offset(240, 300)) - at(t, line.b));
      await t.pump();
      expect((now<ShapeItem>(line.id).b - const Offset(240, 300)).distance, lessThan(.01));
      expect(now<ShapeItem>(line.id).a, line.a);
    });

    testWidgets('two fingers on a selected object zoom the page, they never drag the object (device QA, round 8)', (t) async {
      // Found on the emulator: pinching out with both fingers on a zoomed-in text moved it by one finger's travel.
      final text = TextItem(page: 0, box: const Rect.fromLTWH(100, 300, 200, 40), text: 'Pinch on me', size: 24);
      history.add(text);
      selected = text.id;
      await t.pumpWidget(canvas());
      zoomOn(t, text.box.center, 3);
      await t.pump();
      final c = at(t, text.box.center);
      expect(at(t, text.box.centerLeft).dx, lessThan(c.dx - 60), reason: 'both fingers land on the object');
      for (final (from, to) in [(60.0, 30.0), (30.0, 60.0)]) {
        final s0 = view.value.getMaxScaleOnAxis();
        final a = await t.startGesture(c - Offset(from, 0), pointer: 11);
        final b = await t.startGesture(c + Offset(from, 0), pointer: 12);
        for (var i = 1; i <= 10; i++) {
          final d = from + (to - from) * i / 10;
          await a.moveTo(c - Offset(d, 0));
          await b.moveTo(c + Offset(d, 0));
          await t.pump(const Duration(milliseconds: 16));
        }
        await a.up();
        await b.up();
        await t.pump();
        expect(now<TextItem>(text.id).box, _near(text.box), reason: 'the object stays where it was ($from -> $to px)');
        // (The recognizer takes its first span after the slop, so a short synthetic pinch zooms less than its fingers.)
        expect(view.value.getMaxScaleOnAxis(), to < from ? lessThan(s0 * .9) : greaterThan(s0 * 1.1), reason: 'the page zoomed with the fingers');
      }
      expect(history.items, hasLength(1));
    });

    testWidgets('a small object moves from its middle; a tap inside it never deletes it', (t) async {
      final small = TextItem(page: 0, box: const Rect.fromLTWH(300, 300, 30, 20), text: 'OK', size: 14);
      history.add(small);
      selected = small.id;
      await t.pumpWidget(canvas()); // 30 x 20 pt = 18 x 12 px: the corner targets overlap the whole box
      await t.dragFrom(at(t, small.box.center), at(t, small.box.center + const Offset(60, 40)) - at(t, small.box.center));
      await t.pump();
      expect(now<TextItem>(small.id).box, _near(small.box.shift(const Offset(60, 40))), reason: 'moved, not resized');
      await t.tapAt(at(t, now<TextItem>(small.id).box.center + const Offset(8, -4)));
      await t.pump();
      expect(history.items, hasLength(1), reason: 'not deleted');
    });

    /// Text: tap selects, the body moves, the corner resizes (the font follows), the stem rotates. Picture: corner
    /// resize keeps its proportions, the body moves. Whiteout: the X deletes it. Every step through the screen.
    Future<({TextItem text, ImageItem pic})> manipulate(WidgetTester t, double zoom, {bool turn = false}) async {
      final text = TextItem(page: 0, box: const Rect.fromLTWH(100, 200, 120, 24), text: 'Moved', size: 16);
      final pic = ImageItem(page: 0, box: const Rect.fromLTWH(300, 420, 120, 80), path: photo);
      final mask = WhiteoutItem(page: 0, box: const Rect.fromLTWH(80, 600, 100, 40));
      history
        ..add(text)
        ..add(pic)
        ..add(mask);
      await t.pumpWidget(canvas());
      if (turn) {
        // Zoomed in, then the phone turns: the canvas becomes landscape (another fit, same viewport).
        zoomOn(t, text.box.center, zoom);
        await t.pump();
        size = const Size(600, 360);
        await t.pumpWidget(canvas());
      }
      Future<void> look(Offset v) async {
        if (zoom == 1) return;
        zoomOn(t, v, zoom);
        await t.pump();
      }

      Future<void> drag(Offset from, Offset to) async {
        await t.dragFrom(at(t, from), at(t, to) - at(t, from));
        await t.pump();
      }

      await look(text.box.center);
      await t.tapAt(at(t, text.box.center));
      await t.pump();
      expect(selected, text.id);
      await drag(text.box.center, text.box.center + const Offset(40, 30));
      var tx = now<TextItem>(text.id);
      await look(tx.box.center);
      await drag(tx.box.bottomRight, tx.box.bottomRight + const Offset(60, 12));
      tx = now<TextItem>(text.id);
      await look(tx.box.center);
      final stem = at(t, Offset(tx.box.center.dx, tx.box.top)) - const Offset(0, 28); // 28 dp above the top edge at any zoom
      await t.dragFrom(stem, at(t, tx.box.center + const Offset(100, 0)) - stem);
      await t.pump();

      await look(pic.box.center);
      await t.tapAt(at(t, pic.box.center));
      await t.pump();
      expect(selected, pic.id);
      await drag(pic.box.bottomRight, pic.box.bottomRight + const Offset(60, 0));
      final pc = now<ImageItem>(pic.id);
      await look(pc.box.center);
      await drag(pc.box.center, pc.box.center + const Offset(-50, 20));

      await look(mask.box.center);
      await t.tapAt(at(t, mask.box.center));
      await t.pump();
      expect(selected, mask.id);
      await t.tapAt(at(t, mask.box.topRight));
      await t.pump();
      expect(history.items.where((i) => i.id == mask.id), isEmpty, reason: 'the X deleted the mask');
      expect(selected, isNull);
      return (text: now<TextItem>(text.id), pic: now<ImageItem>(pic.id));
    }

    for (final (zoom, turn) in [(1.0, false), (2.5, false), (2.5, true)]) {
      testWidgets('move / resize / rotate / delete at ${zoom}x${turn ? ', turned to landscape' : ''}: same page coordinates, reopened', (t) async {
        final r = await manipulate(t, zoom, turn: turn);
        expect(r.text.box, _near(const Rect.fromLTRB(140, 230, 320, 266)));
        expect(r.text.size, closeTo(24, .01), reason: 'the font follows a corner resize');
        expect(r.text.rotation, 90);
        expect(r.pic.box, _near(const Rect.fromLTRB(250, 440, 430, 560)), reason: '180 x 120: proportions kept, then moved');

        final out = '${tmp.path}/objects_${zoom}_$turn.pdf';
        final (texts, pictures) = (await t.runAsync(() async {
          File(out).writeAsBytesSync(await applyEdits(src, history.items));
          return (await pdfiumRead(out, _texts), await pdfiumRead(out, _pictures));
        }))!;
        final moved = texts.firstWhere((x) => x.text.contains('Moved'));
        expect(moved.angle, closeTo(90, .5), reason: 'turned a quarter clockwise');
        expect(moved.size, closeTo(24, .3));
        final origin = rotateAround(const Offset(140, 230 + 24 * .9), const Offset(230, 248), 90); // first baseline, turned
        expect((moved.origin - origin).distance, lessThan(1), reason: '${moved.origin} vs $origin');
        expect(pictures.single, _near(const Rect.fromLTRB(250, 440, 430, 560), 1));
      });
    }
  });

  group('redaction / link / form boxes (PageBoxEditor)', () {
    final k = 360 / _a4.width; // the page fills the 360 px wide editor

    Future<Rect> manipulate(WidgetTester t, {required bool zoomed}) async {
      final marks = <String, Rect>{};
      String? sel;
      var n = 0;
      await t.pumpWidget(
        _app(
          SizedBox(
            width: 360,
            height: 360 * _a4.height / _a4.width,
            child: StatefulBuilder(
              builder: (c, set) => PageBoxEditor(
                pageSize: _a4,
                page: const ColoredBox(color: Colors.white),
                previewDraw: true,
                minSize: 4,
                boxes: [for (final e in marks.entries) EditableBox(e.key, e.value, preview: true)],
                selectedId: sel,
                onSelect: (id) => set(() => sel = id),
                onCreate: (r) => set(() => marks[sel = 'm${n++}'] = r),
                onUpdate: (id, r) => set(() => marks[id] = r),
                onDelete: (id) => set(() {
                  marks.remove(id);
                  sel = null;
                }),
              ),
            ),
          ),
        ),
      );
      final editor = find.byType(PageBoxEditor);
      Matrix4 zoom() =>
          t.widgetList<Transform>(find.descendant(of: editor, matching: find.byType(Transform))).map((w) => w.transform).firstWhere((m) => m.getMaxScaleOnAxis() > 1.01, orElse: Matrix4.identity);
      Offset at(Offset v) => t.getTopLeft(editor) + MatrixUtils.transformPoint(zoom(), v * k);
      Future<void> drag(Offset from, Offset to) async {
        await t.dragFrom(at(from), at(to) - at(from));
        await t.pump();
      }

      if (zoomed) {
        // Two fingers pinch the page to about 2.5x around (240, 330).
        final c = at(const Offset(240, 330));
        final a = await t.startGesture(c - const Offset(30, 0), pointer: 7), b = await t.startGesture(c + const Offset(30, 0), pointer: 8);
        await t.pump();
        for (var i = 1; i <= 9; i++) {
          await a.moveTo(c - Offset(30 + i * 5.0, 0));
          await b.moveTo(c + Offset(30 + i * 5.0, 0));
          await t.pump();
        }
        await a.up();
        await b.up();
        await t.pump();
        expect(zoom().getMaxScaleOnAxis(), closeTo(2.5, .2));
      }

      await drag(const Offset(200, 300), const Offset(280, 340)); // draw
      expect(marks.values.single, _near(const Rect.fromLTRB(200, 300, 280, 340)));
      for (final h in ['delete', 'resize']) {
        expect(find.byKey(Key('object-$h')), findsOneWidget);
      }
      expect(find.byKey(const Key('object-rotate')), findsNothing, reason: 'boxes do not turn');
      expect(t.getSize(find.byKey(const Key('object-resize'))), const Size(48, 48));
      await drag(const Offset(240, 320), const Offset(270, 340)); // move from the middle
      await drag(const Offset(310, 360), const Offset(330, 375)); // resize from the bottom-right corner
      final kept = marks.values.single;

      await drag(const Offset(150, 420), const Offset(190, 450)); // a second box, deleted with its X
      expect(marks, hasLength(2));
      await t.tapAt(at(marks.values.last.topRight));
      await t.pump();
      expect(marks.values.single, kept);
      return kept;
    }

    for (final zoomed in [false, true]) {
      testWidgets('draw / move / resize / delete a redaction box at ${zoomed ? '2.5x' : '1x'}: the redacted file has it there', (t) async {
        final rect = await manipulate(t, zoomed: zoomed);
        expect(rect, _near(const Rect.fromLTRB(230, 320, 330, 375), .01));
        final px = (await t.runAsync(
          () async => render(
            await redactPdf(src, {
              0: [rect],
            }, dpi: 144),
            dpi: 72,
          ),
        ))!;
        // Bounds of the black box (the page's own text sits above y = 150).
        var l = px.width, top = px.height, r = -1, b = -1;
        for (var y = 150; y < px.height; y++) {
          for (var x = 0; x < px.width; x++) {
            final o = (y * px.width + x) * 4;
            if (px.bgra[o] < 70 && px.bgra[o + 1] < 70 && px.bgra[o + 2] < 70) {
              l = math.min(l, x);
              r = math.max(r, x + 1);
              top = math.min(top, y);
              b = math.max(b, y + 1);
            }
          }
        }
        expect(Rect.fromLTRB(l.toDouble(), top.toDouble(), r.toDouble(), b.toDouble()), _near(rect, 1.5));
      });
    }
  });

  testWidgets('Stamps tool: the placed stamp has delete, the resize corner and the tilt stem, one size when zoomed', (t) async {
    await loadRealFonts(); // real text widths: the controls' frame is measured like the preview lays the stamp out
    late String id;
    await pumpScreen(
      t,
      Builder(
        builder: (_) => DesignScreen(docId: id, kind: DesignKind.stamp),
      ),
      size: const Size(412, 915),
      seed: (db, repo) async => id = (await repo.saveBytes(File(src).readAsBytesSync(), 'page.pdf', sourceType: SourceType.imported)).id,
    );
    final resize = find.byKey(const Key('object-resize'));
    // The tool opens with nothing on the page (round 9 #6): a stamp tile places one.
    final tile = find.bySemanticsLabel('APPROVED');
    for (var i = 0; i < 80 && tile.evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await t.pump(const Duration(milliseconds: 60));
    }
    await t.ensureVisible(tile);
    await t.pump();
    await t.tap(tile);
    await t.pump();
    expect(resize, findsOneWidget);
    expect(find.byKey(const Key('object-rotate')), findsOneWidget);
    expect(find.byKey(const Key('object-delete')), findsOneWidget, reason: 'delete X like every placed object (round 9 #16)');
    final label = find.descendant(of: find.byKey(const ValueKey('page-preview')), matching: find.textContaining('APPROVED'));
    final stamp = find.ancestor(of: label, matching: find.byType(Container)).first;
    double size() => t.widget<Text>(label).style!.fontSize!;

    /// The resize target sits 12 dp out from the drawn stamp's bottom-right corner along the stamp's own axes (tilted).
    void onCorner(String why) {
      final m = t.widget<Transform>(find.ancestor(of: stamp, matching: find.byType(Transform)).first).transform.storage; // the tilt
      final ux = Offset(m[0], m[1]), uy = Offset(-m[1], m[0]);
      final want = t.getBottomRight(stamp) + (ux + uy) * 12;
      expect((t.getCenter(resize) - want).distance, lessThan(2), reason: why);
      expect(t.getSize(resize), const Size(48, 48), reason: why);
    }

    onCorner('at 1x');
    final before = size();
    await t.dragFrom(t.getCenter(resize), const Offset(40, 30));
    await t.pump();
    expect(size(), greaterThan(before * 1.2), reason: 'the corner scales the stamp');

    await t.dragFrom(t.getCenter(find.byKey(const Key('object-rotate'))), const Offset(160, 90));
    await t.pump();
    final tilt = t.widget<Transform>(find.ancestor(of: stamp, matching: find.byType(Transform)).first).transform.storage[1];
    expect(tilt, closeTo(math.sin(30 * math.pi / 180), .01), reason: 'the stem tilts it, clamped to the 30 degree hand-tilt range');

    // Two fingers zoom the preview (the first one also places the stamp, as before): the controls keep their size.
    final c = t.getCenter(stamp);
    final f1 = await t.startGesture(c, pointer: 7), f2 = await t.startGesture(c + const Offset(40, 0), pointer: 8);
    await t.pump();
    for (var i = 1; i <= 8; i++) {
      await f1.moveTo(c - Offset(i * 8.0, 0));
      await f2.moveTo(c + Offset(40 + i * 8.0, 0));
      await t.pump();
    }
    await f1.up();
    await f2.up();
    await t.pump();
    expect(t.getSize(stamp).width, greaterThan(0));
    onCorner('zoomed');
    await closeScreen(t);
  });
}
