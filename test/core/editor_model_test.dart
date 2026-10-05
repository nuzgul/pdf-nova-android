import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';

void main() {
  Matcher near(Offset o) => predicate<Offset>((p) => (p - o).distance < 1e-6, '≈ $o');

  group('geometry', () {
    test('resizing keeps the opposite handle fixed, also when rotated', () {
      const box = Rect.fromLTWH(100, 100, 80, 40);
      for (final deg in [0.0, 30.0, 90.0, 215.0]) {
        final anchor = handlePoint(box, deg, Handle.topLeft);
        final dragged = handlePoint(box, deg, Handle.bottomRight) + const Offset(25, 10);
        final nb = resizeFrame(box, deg, Handle.bottomRight, dragged);
        expect(handlePoint(nb, deg, Handle.topLeft), near(anchor), reason: '$deg°');
      }
    });

    test('edge handles stretch one dimension; corners keep aspect when asked', () {
      const box = Rect.fromLTWH(0, 0, 100, 50);
      final wider = resizeFrame(box, 0, Handle.right, const Offset(160, 999));
      expect(wider.width, 160);
      expect(wider.height, 50);
      final corner = resizeFrame(box, 0, Handle.bottomRight, const Offset(200, 60), keepAspect: true);
      expect(corner.width / corner.height, closeTo(2, 1e-9));
      final tiny = resizeFrame(box, 0, Handle.left, const Offset(500, 0), min: 8);
      expect(tiny.width, 8, reason: 'never inverts or collapses');
    });

    test('rotation handle angle snaps to 45° steps', () {
      const c = Offset(50, 50);
      expect(rotationFor(c, const Offset(50, 0)), 0); // straight up
      expect(rotationFor(c, const Offset(100, 50)), 90);
      expect(rotationFor(c, const Offset(52, 0)), 0, reason: 'within 4° snaps');
      expect(rotationFor(c, const Offset(80, 10)), closeTo(36.87, .01));
    });

    test('hit testing follows rotation and thin lines', () {
      final t = TextItem(page: 0, box: const Rect.fromLTWH(0, 0, 100, 10), text: 'x', rotation: 90);
      expect(itemContains(t, const Offset(50, 45), tolerance: 0), isTrue, reason: 'vertical after 90°');
      expect(itemContains(t, const Offset(95, 5), tolerance: 0), isFalse);
      final line = ShapeItem(page: 0, kind: ShapeKind.line, a: Offset.zero, b: const Offset(100, 100), width: 2);
      expect(itemContains(line, const Offset(50, 52), tolerance: 4), isTrue);
      expect(itemContains(line, const Offset(50, 90), tolerance: 4), isFalse);
    });

    test('shape outlines: closed shapes close, open ones do not; rotation moves points', () {
      for (final k in ShapeKind.values) {
        final s = ShapeItem(page: 0, kind: k, a: Offset.zero, b: const Offset(100, 60));
        final ops = shapeOutline(s);
        expect(ops.first.$1, PathVerb.move, reason: '$k');
        expect(ops.last.$1 == PathVerb.close, s.isClosed, reason: '$k');
        expect(s.fillArgb, isNull, reason: 'fill 0 = none');
      }
      final r = ShapeItem(page: 0, kind: ShapeKind.rect, a: Offset.zero, b: const Offset(100, 60), rotation: 90, fill: 0xFF112233, opacity: .5);
      expect(shapeOutline(r).first.$2.first, near(const Offset(80, -20)));
      expect(r.fillArgb, 0x80112233);
    });
  });

  group('history', () {
    test('a drag is one undo step, a no-op drag records nothing', () {
      final h = EditHistory();
      final t = TextItem(page: 0, box: const Rect.fromLTWH(0, 0, 50, 10), text: 'a');
      h.add(t);
      h.beginGesture();
      for (var i = 1; i <= 30; i++) {
        h.liveReplace(t.moved(Offset(i.toDouble(), 0)));
      }
      h.endGesture();
      expect((h.items.single as TextItem).box.left, 30);
      h.undo();
      expect((h.items.single as TextItem).box.left, 0, reason: 'whole drag undone at once');
      h.undo();
      expect(h.items, isEmpty);
      expect(h.canUndo, isFalse);
      h.redo();
      h.beginGesture();
      h.endGesture();
      expect(h.canRedo, isTrue, reason: 'empty gesture did not clear redo');
    });

    test('duplicate, reorder within the page, existing-text edits share the history', () {
      final h = EditHistory();
      final a = ShapeItem(page: 0, kind: ShapeKind.rect, a: Offset.zero, b: const Offset(10, 10));
      final other = WhiteoutItem(page: 1, box: const Rect.fromLTWH(0, 0, 5, 5));
      final b = ShapeItem(page: 0, kind: ShapeKind.ellipse, a: Offset.zero, b: const Offset(10, 10));
      h
        ..add(a)
        ..add(other)
        ..add(b);
      h.reorder(b.id, -1);
      expect([for (final i in h.items) i.id], [b.id, other.id, a.id], reason: 'swaps with the previous item on the same page');
      final copy = h.duplicate(a.id);
      expect(copy.id, isNot(a.id));
      expect(copy.bounds.topLeft, const Offset(12, 12));
      final edit = TextObjectEdit(page: 0, index: 3, original: const Rect.fromLTWH(0, 0, 20, 10), originalText: 'old', style: const SourceTextStyle());
      h.replace(edit.copy(text: () => 'new'));
      h.replace((h.items.last as TextObjectEdit).copy(delta: const Offset(5, 0)));
      expect(h.items.whereType<TextObjectEdit>().single.text, 'new');
      h.undo();
      expect(h.items.whereType<TextObjectEdit>().single.delta, Offset.zero);
      h.undo();
      expect(h.items.whereType<TextObjectEdit>(), isEmpty);
    });
  });

  group('text style preservation', () {
    test('font traits from base names, weight, angle and flags', () {
      FontTraits t(String n, {int w = -1, int a = 0, int f = 0}) => fontTraits(n, weight: w, italicAngle: a, flags: f);
      final times = t('ABCDEF+TimesNewRomanPS-BoldItalicMT');
      expect([times.family, times.bold, times.italic], ['serif', true, true]);
      final arial = t('Arial-BoldMT', f: 2); // bogus serif flag, name wins
      expect([arial.family, arial.bold, arial.italic], ['sans', true, false]);
      expect(t('CourierNewPSMT').family, 'mono');
      expect(t('Consolas').family, 'mono');
      expect(t('Georgia').family, 'serif');
      expect(t('Calibri', w: 700).bold, isTrue);
      expect(t('Unknown', a: -12).italic, isTrue);
      expect(t('', f: 2).family, 'serif', reason: 'flags used when the name says nothing');
      expect(t('Helvetica').family, 'sans');
    });

    test('affine view→page matches the point mapping for every page rotation', () {
      // Same formulas as PdfiumPage.fromView: rot 0 (x, H-y), 1 (y, x), 2 (W-x, y), 3 (W-y, H-x), plus origin.
      const w = 600.0, h = 800.0, o = Offset(10, 20);
      final maps = {
        0: (const Affine(1, 0, 0, -1, 10, 820), (Offset v) => o + Offset(v.dx, h - v.dy)),
        1: (const Affine(0, 1, 1, 0, 10, 20), (Offset v) => o + Offset(v.dy, v.dx)),
        2: (const Affine(-1, 0, 0, 1, 610, 20), (Offset v) => o + Offset(w - v.dx, v.dy)),
        3: (const Affine(0, -1, -1, 0, 610, 820), (Offset v) => o + Offset(w - v.dy, h - v.dx)),
      };
      for (final MapEntry(key: rot, value: (m, f)) in maps.entries) {
        for (final v in const [Offset(0, 0), Offset(123, 45), Offset(300, 700)]) {
          expect(m.apply(v), near(f(v)), reason: 'rotation $rot');
        }
      }
      // composition: rotate 90° about (10,10), then translate
      final r = Affine.rotationAbout(const Offset(10, 10), 90).then(const Affine(1, 0, 0, 1, 5, 0));
      expect(r.apply(const Offset(20, 10)), near(const Offset(15, 20)));
    });
  });
}
