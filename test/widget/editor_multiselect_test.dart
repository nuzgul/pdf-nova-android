// Edit PDF → multi-select on the real editor screen: a long press adds objects to the selection, dragging one moves
// them all (one undo step), Delete removes them all (one undo step), Undo brings them back; the selection bar says how
// many are selected. The saved PDF (applyEdits, what Save runs) has them at their new places. Host PDFium.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf_nova/features/pdf_editor/editor_workspace.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

Future<void> waitFor(WidgetTester t, bool Function() done) => pumpUntil(t, done, step: const Duration(milliseconds: 100));

void main() {
  late Uint8List a4;
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    a4 = await (pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Body')))).save();
  });

  /// Screen position of view point [v] on the canvas (the page is fitted in it, no zoom).
  Offset onScreen(WidgetTester t, Offset v) {
    final box = t.getRect(find.byType(PageEditCanvas));
    final w = math.min(box.width, box.height * PdfPageFormat.a4.width / PdfPageFormat.a4.height), k = w / PdfPageFormat.a4.width;
    return box.topLeft + Offset((box.width - w) / 2, (box.height - w * PdfPageFormat.a4.height / PdfPageFormat.a4.width) / 2) + v * k;
  }

  testWidgets('long press selects several objects; they move and are deleted together; undo restores; saved where moved', (t) async {
    late String id, path;
    await pumpScreen(
      t,
      Builder(
        builder: (_) => EditorWorkspace(docId: id, mode: EditorMode.editor),
      ),
      seed: (db, repo) async {
        final d = await repo.saveBytes(a4, 'plan.pdf', sourceType: SourceType.imported);
        id = d.id;
        path = d.path;
      },
    );
    await waitFor(t, () => find.byType(PageEditCanvas).evaluate().isNotEmpty);
    PageEditCanvas canvas() => t.widget<PageEditCanvas>(find.byType(PageEditCanvas));
    final a = ShapeItem(page: 0, kind: ShapeKind.rect, a: const Offset(100, 300), b: const Offset(200, 380), fill: 0xFF2563EB);
    final b = ShapeItem(page: 0, kind: ShapeKind.ellipse, a: const Offset(300, 300), b: const Offset(400, 380), fill: 0xFFDC2626);
    final c = ShapeItem(page: 0, kind: ShapeKind.rect, a: const Offset(100, 600), b: const Offset(200, 680), fill: 0xFF0E9F6E);
    canvas().history
      ..add(a)
      ..add(b)
      ..add(c);
    canvas().onChanged();
    await t.pump();

    // Long press A, then B: two selected; C untouched.
    await t.longPressAt(onScreen(t, a.bounds.center));
    await t.pump();
    expect(canvas().selectedId, a.id);
    expect(find.byKey(const Key('focusBar')), findsOneWidget, reason: 'one shape: edited in focus as before');
    // Reduced motion (the harness): the focus zoom on A is already complete, B is off screen; the user pinches back out.
    canvas().viewport!.value = Matrix4.identity();
    await t.pump();
    await t.longPressAt(onScreen(t, b.bounds.center));
    await t.pump();
    expect(canvas().group, {b.id});
    await t.pump(const Duration(milliseconds: 400)); // the focus zoom goes back out
    expect(find.text('2 selected'), findsOneWidget);
    expect(find.byKey(const Key('focusBar')), findsNothing, reason: 'several objects: no focus mode, the whole page is shown');
    expect(find.byKey(ValueKey('group-${b.id}')), findsOneWidget, reason: 'the second object is outlined');
    expect(find.byTooltip('Duplicate'), findsNothing, reason: 'group: move and delete only');

    // Drag B (not the primary): both move by the same amount, C stays; one undo step.
    await t.dragFrom(onScreen(t, b.bounds.center), const Offset(0, 60));
    await t.pump();
    ShapeItem now(ShapeItem s) => canvas().history.items.whereType<ShapeItem>().firstWhere((x) => x.id == s.id);
    final dy = now(a).a.dy - a.a.dy;
    expect(dy, greaterThan(40));
    expect(now(b).a.dy - b.a.dy, closeTo(dy, .01));
    expect(now(c).a, c.a);

    // The saved PDF has them at the new places.
    final moved = (await t.runAsync(() async {
      final out = '${Directory.systemTemp.path}/multi_${DateTime.now().microsecondsSinceEpoch}.pdf';
      File(out).writeAsBytesSync(await applyEdits(path, canvas().history.items));
      final doc = await PdfDocument.openFile(out);
      try {
        final page = doc.pages[0];
        final image = (await page.render(fullWidth: page.width, fullHeight: page.height, backgroundColor: 0xffffffff))!;
        final px = image.pixels;
        int blueAt(Offset p) => px[((p.dy.round()) * image.width + p.dx.round()) * 4]; // B channel
        final r = (blueAt(a.bounds.center + Offset(0, dy)), blueAt(a.bounds.center + const Offset(0, -25)));
        image.dispose();
        return r;
      } finally {
        await doc.dispose();
        File(out).deleteSync();
      }
    }))!;
    expect(moved.$1, greaterThan(200), reason: 'blue square at its new place');
    expect(moved.$2, greaterThan(200), reason: 'white where it was (B high on white too)');

    // Delete: both gone in one step; C stays. Undo brings both back.
    await t.tap(find.byTooltip('Delete'));
    await t.pump();
    expect(canvas().history.items.map((x) => x.id), [c.id]);
    expect(canvas().selectedId, isNull);
    await t.tap(find.byTooltip('Undo').first);
    await t.pump();
    expect(canvas().history.items.map((x) => x.id).toSet(), {a.id, b.id, c.id});
    await t.tap(find.byTooltip('Undo').first);
    await t.pump();
    expect(now(a).a, a.a, reason: 'the group move was one undo step');
    expect(now(b).a, b.a);

    // A plain tap selects one object again and ends the multi-selection.
    await t.tapAt(onScreen(t, c.bounds.center));
    await t.pump();
    expect(canvas().selectedId, c.id);
    expect(canvas().group, isEmpty);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(seconds: 6));
  }, timeout: const Timeout(Duration(minutes: 2)));
}
