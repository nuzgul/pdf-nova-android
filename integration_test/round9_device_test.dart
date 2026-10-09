// Round 9 device QA (owner #35 / #38) inside the real app on the emulator: every page tool is opened through the
// router on a 2-page and a 1-page PDF and checked the way the owner listed it — no page-navigation row, side
// navigation on the page, the full-screen control in the canvas's top-right corner, "1 / 1" for one page, nothing to
// apply before a change, full screen gives the page the screen — then the functional flows that changed are run to a
// saved file that is reopened: Header & Footer (opens clean), Page Numbers (PDF NOVA numbering found and replaced),
// Redact (concise confirm, true removal), Watermark, Annotate, Whiteout.
// Screens: <code_cache>/qa/r9_*.png (_dark with --dart-define=QA_DARK=true). Every check is soft: a flow lists all
// its failed checks at its end.
// Run: flutter test integration_test/round9_device_test.dart -d emulator-5554 --flavor prod --no-uninstall
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OffsetLayer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/app/app.dart';
import 'package:pdf_nova/app/router.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart' show pageText, renderPageBgra;
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdf_nova/features/pdf_tools/box_editor.dart';
import 'package:pdf_nova/features/tools/document_canvas.dart';
import 'package:pdfrx/pdfrx.dart';

const _dark = bool.fromEnvironment('QA_DARK');

// ignore: avoid_print
void log(String s) => print('[r9] $s');

Future<void> settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 250; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await t.pump();
  }
}

Future<void> until(WidgetTester t, Finder f, {int seconds = 20}) async {
  for (var i = 0; i < seconds * 4 && f.evaluate().isEmpty; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await t.pump();
  }
}

Future<void> shot(WidgetTester t, String name) async {
  final view = t.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  final size = view.flutterView.physicalSize;
  await t.runAsync(() async {
    final image = await layer.toImage(Offset.zero & size);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = await Directory('${Directory.systemTemp.path}/qa').create(recursive: true);
    await File('${dir.path}/r9_$name${_dark ? '_dark' : ''}.png').writeAsBytes(png!.buffer.asUint8List());
    image.dispose();
  });
}

/// The real app over an in-memory library; Pro so no ad or credit gate stands between a flow and its file.
Future<({ProviderContainer container, DocumentRepository repo})> app(WidgetTester t) async {
  final db = PdfNovaDatabase(NativeDatabase.memory());
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      // English UI on any phone language: the flows find buttons by their English labels.
      initialSettingsProvider.overrideWithValue(AppSettings(onboardingDone: true, localeCode: 'en', themeMode: _dark ? ThemeMode.dark : ThemeMode.light)),
      isPremiumProvider.overrideWithValue(true),
    ],
  );
  await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
  await settle(t, 1500);
  return (container: container, repo: container.read(documentRepositoryProvider));
}

Future<Document> seed(WidgetTester t, DocumentRepository repo, List<int> bytes, String name) async => (await t.runAsync(() => repo.saveBytes(bytes, name, sourceType: SourceType.imported)))!;

/// A4 pages of text; "{n}" is the page number (keep it out of [lines] when numbers are what is checked).
Future<List<int>> textPdf(List<String> lines, {int pages = 1}) {
  final doc = pw.Document();
  for (var n = 1; n <= pages; n++) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            for (final l in lines)
              pw.Padding(padding: const pw.EdgeInsets.only(bottom: 18), child: pw.Text(l.replaceAll('{n}', '$n'), style: const pw.TextStyle(fontSize: 16))),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

Future<List<String>> pagesText(String path) async {
  final d = await PdfDocument.openFile(path);
  try {
    return [for (final p in d.pages) await pageText(p)];
  } finally {
    await d.dispose();
  }
}

/// Share of dark pixels (luma < 128) of the whole of page [index] at 36 dpi.
Future<double> inkShare(String path, int index) async {
  final d = await PdfDocument.openFile(path);
  try {
    final img = await renderPageBgra(d.pages[index], 36);
    var dark = 0;
    for (var o = 0; o < img.bgra.length; o += 4) {
      if (0.114 * img.bgra[o] + 0.587 * img.bgra[o + 1] + 0.299 * img.bgra[o + 2] < 128) dark++;
    }
    return dark / (img.bgra.length / 4);
  } finally {
    await d.dispose();
  }
}

/// Soft checks: a failed check is recorded and the flow goes on; the flow fails once at its end with the list.
class Soft {
  Soft(this.flow);
  final String flow;
  final failed = <String>[];

  bool check(bool ok, String what) {
    if (!ok) {
      failed.add(what);
      log('CHECK FAILED [$flow] $what');
    }
    return ok;
  }

  Future<bool> step(String name, Future<void> Function() body) async {
    try {
      await body();
      return true;
    } catch (e) {
      failed.add('$name: ${'$e'.split('\n').where((l) => l.trim().isNotEmpty).take(4).join(' ')}');
      log('STEP FAILED [$flow] $name: $e');
      return false;
    }
  }

  Future<void> finish(WidgetTester t) async {
    log('RESULT [$flow] ${failed.length} failed check(s)');
    await t.pumpWidget(const SizedBox());
    await settle(t, 1000);
    if (failed.isNotEmpty) fail(['$flow:', for (final f in failed) '  FAILED $f'].join('\n'));
  }
}

final _canvas = find.byType(DocumentCanvas);
Finder inCanvas(Finder f) => find.descendant(of: _canvas, matching: f);
final _primary = find.byType(PdfNovaPrimaryButton);

/// Taps the tool's primary action, confirms when asked, waits for the success screen; the newest library document.
Future<Document> runAndSave(WidgetTester t, ProviderContainer c, {Future<void> Function()? confirm, int seconds = 120}) async {
  await t.ensureVisible(_primary.first);
  await t.pump();
  await t.tap(_primary.first);
  await settle(t, 700);
  if (confirm != null) await confirm();
  await until(t, find.text('Done'), seconds: seconds);
  expect(find.text('Done'), findsWidgets, reason: 'the tool finished and saved');
  return (await t.runAsync(() => c.read(documentRepositoryProvider).watch().first))!.first;
}

Future<void> pop(WidgetTester t, ProviderContainer c) async {
  c.read(routerProvider).pop();
  await settle(t, 1000);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Every page tool the owner listed in #35 (+ OCR and the transform tools that show a page).
  const tools = <(String, String)>[
    ('edit', '/editor?'),
    ('annotate', '/annotate?'),
    ('whiteout', '/annotate?tool=whiteout&'),
    ('sign', '/sign?'),
    ('add_image', '/editor?tab=image&pick=0&'),
    ('redact', '/redact?'),
    ('crop', '/crop?'),
    ('add_link', '/add-links?'),
    ('create_form', '/create-form?'),
    ('watermark', '/design?type=watermark&'),
    ('page_numbers', '/design?type=page_numbers&'),
    ('stamps', '/design?type=stamp&'),
    ('header_footer', '/design?type=header_footer&'),
    ('letterhead', '/letterhead?'),
    ('grayscale', '/grayscale?'),
    ('resize', '/resize-pages?'),
    ('ocr', '/ocr?'),
  ];

  testWidgets('every page tool: canvas, side navigation, top-right full screen, 1 / 1, nothing to apply before a change', (t) async {
    final s = Soft('layout');
    final a = await app(t);
    final two = await seed(t, a.repo, (await t.runAsync(() => textPdf(['Quarterly report, page {n}', 'Body text for the layout check.'], pages: 2)))!, 'Report.pdf');
    final one = await seed(t, a.repo, (await t.runAsync(() => textPdf(['Single page memo', 'Body text.'])))!, 'Memo.pdf');
    final screen = t.view.physicalSize / t.view.devicePixelRatio;
    final router = a.container.read(routerProvider);
    for (final (name, route) in tools) {
      await s.step('$name 2 pages', () async {
        router.push('${route}doc=${two.id}');
        final next = inCanvas(find.byKey(const ValueKey('page-nav-next')));
        await until(t, next, seconds: 40);
        await settle(t, 1500);
        await shot(t, '${name}_2p');
        if (s.check(next.evaluate().length == 1, '$name: side navigation (next) on the canvas')) {
          final prev = inCanvas(find.byKey(const ValueKey('page-nav-prev')));
          s.check(prev.evaluate().length == 1, '$name: side navigation (prev) on the canvas');
          final r = t.getRect(_canvas.first);
          log('$name: canvas ${r.width.toStringAsFixed(0)} x ${r.height.toStringAsFixed(0)} dp = ${(r.height / screen.height * 100).toStringAsFixed(0)} % of the screen height');
          s.check((t.getCenter(next).dy - r.center.dy).abs() < 6, '$name: side navigation vertically centred');
          if (prev.evaluate().isNotEmpty) s.check(t.getCenter(prev).dx < r.center.dx && t.getCenter(next).dx > r.center.dx, '$name: prev left, next right');
          final focus = inCanvas(find.byKey(const Key('doc-focus')));
          if (s.check(focus.evaluate().length == 1, '$name: full-screen control on the canvas')) {
            final f = t.getRect(focus);
            s.check(f.top < r.top + 60 && f.right > r.right - 60, '$name: full-screen control top-right ($f in $r)');
          }
          s.check(inCanvas(find.text('1 / 2')).evaluate().isNotEmpty, '$name: counter 1 / 2');
          s.check(find.byKey(const ValueKey('page-navigator')).evaluate().isEmpty, '$name: no navigation row');
          s.check(find.textContaining('Page 1 of 2').evaluate().isEmpty, '$name: no "Page 1 of 2" text');
          final opensDirty = _primary.evaluate().isNotEmpty;
          // OCR runs a process on the opened file (no change to make): its Run action stays (round 9 report).
          s.check(name == 'ocr' || !opensDirty, '$name: nothing to apply on open');
          await t.tap(next);
          await settle(t, 1200);
          s.check(inCanvas(find.text('2 / 2')).evaluate().isNotEmpty, '$name: next page → 2 / 2');
          s.check(name == 'ocr' || _primary.evaluate().isEmpty, '$name: turning a page is no change');
          if (focus.evaluate().isNotEmpty) {
            await t.tap(focus);
            await settle(t, 1200);
            await shot(t, '${name}_full');
            s.check(find.byType(PdfNovaFlowHeader).evaluate().isEmpty, '$name: full screen hides the header');
            s.check(t.getRect(_canvas.first).height > screen.height * .8, '$name: full screen page ${t.getRect(_canvas.first).height.toStringAsFixed(0)} dp of ${screen.height.toStringAsFixed(0)}');
            final exit = inCanvas(find.byKey(const Key('doc-focus-exit')));
            if (s.check(exit.evaluate().isNotEmpty, '$name: exit control on the canvas')) {
              await t.tap(exit);
              await settle(t, 1000);
              s.check(find.byType(PdfNovaFlowHeader).evaluate().isNotEmpty, '$name: header back after exit');
            }
          }
        }
        await pop(t, a.container);
      });
      await s.step('$name 1 page', () async {
        router.push('${route}doc=${one.id}');
        await until(t, inCanvas(find.text('1 / 1')), seconds: 40);
        await settle(t, 1500);
        await shot(t, '${name}_1p');
        s.check(inCanvas(find.text('1 / 1')).evaluate().isNotEmpty, '$name: "1 / 1" on one page');
        s.check(find.byKey(const ValueKey('page-nav-next')).evaluate().isEmpty && find.byKey(const ValueKey('page-nav-prev')).evaluate().isEmpty, '$name: no side navigation on one page');
        s.check(inCanvas(find.byKey(const Key('doc-focus'))).evaluate().length == 1, '$name: full-screen control on one page');
        await pop(t, a.container);
      });
    }
    await s.finish(t);
  }, timeout: const Timeout(Duration(minutes: 30)));

  testWidgets('Header & Footer: opens clean (no auto footer, no Apply); a typed footer is applied to every page, reopened', (t) async {
    final s = Soft('header_footer');
    final a = await app(t);
    final doc = await seed(t, a.repo, (await t.runAsync(() => textPdf(['Chapter text', 'Body text of the handbook.'], pages: 3)))!, 'Handbook.pdf');
    a.container.read(routerProvider).push('/design?type=header_footer&doc=${doc.id}');
    await until(t, find.byKey(const Key('hf-zone-tabs')), seconds: 40);
    await settle(t, 2500);
    await shot(t, 'hf_open');
    s.check(_primary.evaluate().isEmpty, 'no Apply on open');
    final field = find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'Enter footer text');
    await s.step('type the footer', () async {
      await t.ensureVisible(field);
      await t.enterText(field, 'QA FOOTER R9');
      await settle(t, 1500);
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(t, 800);
    });
    s.check(_primary.evaluate().isNotEmpty, 'Apply appears after typing');
    await shot(t, 'hf_set');
    await s.step('apply + reopen', () async {
      final saved = await runAndSave(t, a.container);
      final pages = (await t.runAsync(() => pagesText(saved.path)))!;
      for (final (i, p) in pages.indexed) {
        log('hf: page ${i + 1} "${p.replaceAll('\n', ' | ')}"');
        s.check(p.contains('QA FOOTER R9'), 'footer on page ${i + 1}');
        s.check(!p.contains('Handbook'), 'nothing else inserted (no file name) on page ${i + 1}');
      }
    });
    await s.finish(t);
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('Page Numbers: numbered by PDF NOVA, reopened → found + preloaded, moved top right from 5, replaced (one number per page)', (t) async {
    final s = Soft('page_numbers');
    final a = await app(t);
    final doc = await seed(t, a.repo, (await t.runAsync(() => textPdf(['Chapter text', 'Body text without digits.'], pages: 3)))!, 'Numbers.pdf');
    final router = a.container.read(routerProvider);
    List<List<String>> numbers(List<String> pages) => [for (final p in pages) RegExp(r'\b\d+\b').allMatches(p).map((m) => m[0]!).toList()];
    Document? first;
    await s.step('number bottom left', () async {
      router.push('/design?type=page_numbers&doc=${doc.id}');
      await until(t, find.byKey(const ValueKey('pn-pos-BL')), seconds: 40);
      await settle(t, 2000);
      s.check(_primary.evaluate().isEmpty, 'no Apply on open');
      // Centred in the settings list (round 10): ensureVisible alone leaves the bottom row on the list's bottom edge,
      // under the floating "More options below" pill on the S24 FE (the tap hit the pill), and a drag after it flung
      // the tile past the list's top, under the page preview (the tap hit the page image).
      final bl = find.byKey(const ValueKey('pn-pos-BL'));
      await Scrollable.ensureVisible(t.element(bl), alignment: .5);
      await settle(t, 600);
      await t.tap(bl);
      await settle(t, 1000);
      s.check(find.text('Bottom left').evaluate().isNotEmpty, 'bottom left chosen');
      s.check(_primary.evaluate().isNotEmpty, 'placing the numbers shows Apply');
      first = await runAndSave(t, a.container);
      final n = numbers((await t.runAsync(() => pagesText(first!.path)))!);
      log('page numbers 1st: $n');
      s.check('$n' == '[[1], [2], [3]]', 'first numbering 1, 2, 3: $n');
      await t.tap(find.text('Done'));
      await settle(t, 1500);
      while (router.canPop()) {
        router.pop();
        await settle(t, 600);
      }
    });
    if (first == null) return s.finish(t);
    await s.step('reopen, replace', () async {
      router.push('/design?type=page_numbers&doc=${first!.id}');
      await until(t, find.byKey(const ValueKey('pn-existing')), seconds: 40);
      await settle(t, 2000);
      await shot(t, 'pn_existing');
      s.check(find.byKey(const ValueKey('pn-existing')).evaluate().isNotEmpty, 'PDF NOVA numbering recognised');
      s.check(_primary.evaluate().isEmpty, 'nothing to apply yet');
      // Centred too: on the phone the notice above pushes the grid down to the pill (round 10).
      await Scrollable.ensureVisible(t.element(find.byKey(const ValueKey('pn-pos-TR'))), alignment: .5);
      await settle(t, 600);
      await t.tap(find.byKey(const ValueKey('pn-pos-TR')));
      await settle(t, 800);
      s.check(find.text('Top right').evaluate().isNotEmpty, 'top right chosen');
      // "Start numbering from": + until it reads 5 (the value is preloaded from the stored settings).
      // The settings list builds lazily: scroll it until the stepper exists.
      final list = find.ancestor(of: find.byKey(const ValueKey('pn-pos-TR')), matching: find.byType(ListView)).first;
      for (var i = 0; i < 12 && find.byKey(const ValueKey('stepper-plus')).evaluate().isEmpty; i++) {
        await t.drag(list, const Offset(0, -150));
        await settle(t, 300);
      }
      final plus = find.byKey(const ValueKey('stepper-plus')).first;
      await t.ensureVisible(plus);
      await settle(t, 600);
      final row = find.ancestor(of: plus, matching: find.byType(Row)).first;
      for (var i = 0; i < 8 && find.descendant(of: row, matching: find.text('5')).evaluate().isEmpty; i++) {
        await t.tap(plus);
        await settle(t, 500);
      }
      s.check(find.descendant(of: row, matching: find.text('5')).evaluate().isNotEmpty, 'start number set to 5');
      final second = await runAndSave(t, a.container);
      final n = numbers((await t.runAsync(() => pagesText(second.path)))!);
      log('page numbers 2nd: $n');
      s.check('$n' == '[[5], [6], [7]]', 'replaced, one number per page from 5: $n');
    });
    await s.finish(t);
  }, timeout: const Timeout(Duration(minutes: 6)));

  testWidgets('Redact: no Apply before a mark; Apply asks once (concise modal); Cancel keeps; Apply Redaction removes for good', (t) async {
    final s = Soft('redact');
    final a = await app(t);
    final doc = await seed(t, a.repo, (await t.runAsync(() => textPdf(['IBAN TN59 0809 1234 5678 9012', 'Keep this line visible'], pages: 2)))!, 'Bank.pdf');
    a.container.read(routerProvider).push('/redact?doc=${doc.id}');
    await until(t, find.byType(PageBoxEditor), seconds: 40);
    await settle(t, 2000);
    s.check(_primary.evaluate().isEmpty, 'no Apply before a mark');
    await shot(t, 'redact_open');
    final r = t.getRect(find.byType(PageBoxEditor));
    // The page is fitted in the editor; the first line sits 48–68 pt from the top of an 842 pt page.
    final w = r.width / r.height > 595 / 842 ? r.height * 595 / 842 : r.width;
    final page = Rect.fromCenter(center: r.center, width: w, height: w * 842 / 595);
    await t.dragFrom(page.topLeft + Offset(w * .05, page.height * 52 / 842), Offset(w * .85, page.height * 14 / 842));
    await settle(t, 1000);
    s.check(_primary.evaluate().isNotEmpty, 'Apply after the first mark');
    await shot(t, 'redact_marked');
    await s.step('cancel keeps', () async {
      await t.tap(_primary.first);
      await settle(t, 1000);
      await shot(t, 'redact_confirm');
      s.check(find.textContaining('cannot be undone after saving').evaluate().isNotEmpty, 'concise message');
      await t.tap(find.text('Cancel').last);
      await settle(t, 800);
      s.check(_primary.evaluate().isNotEmpty, 'Cancel keeps the marks');
    });
    await s.step('apply + reopen', () async {
      final saved = await runAndSave(
        t,
        a.container,
        confirm: () async {
          await until(t, find.text('Apply Redaction'), seconds: 5);
          await t.tap(find.text('Apply Redaction').last);
          await settle(t, 500);
        },
      );
      final pages = (await t.runAsync(() => pagesText(saved.path)))!;
      final raw = (await t.runAsync(() => File(saved.path).readAsBytes()))!;
      log('redact: page 1 "${pages[0].replaceAll('\n', ' | ')}"');
      s.check(!pages[0].contains('TN59'), 'not extractable');
      s.check(!String.fromCharCodes(raw).contains('TN59'), 'not in the bytes');
      s.check(pages[1].contains('TN59'), 'an unmarked page keeps its text');
    });
    await s.finish(t);
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('Watermark, Annotate, Whiteout: a real change shows the action, the saved file is reopened and differs', (t) async {
    final s = Soft('changes');
    final a = await app(t);
    final router = a.container.read(routerProvider);
    final doc = await seed(t, a.repo, (await t.runAsync(() => textPdf(['Contract page {n}', 'Body text for the change check.'], pages: 2)))!, 'Contract.pdf');
    final base = (await t.runAsync(() => inkShare(doc.path, 0)))!;
    Future<void> home() async {
      if (find.text('Done').evaluate().isNotEmpty) {
        await t.tap(find.text('Done').first);
        await settle(t, 1500);
      }
      while (router.canPop()) {
        router.pop();
        await settle(t, 600);
      }
    }

    await s.step('watermark', () async {
      router.push('/design?type=watermark&doc=${doc.id}');
      await until(t, find.text('CONFIDENTIAL'), seconds: 40);
      await settle(t, 1500);
      s.check(_primary.evaluate().isEmpty, 'watermark: nothing to apply on open');
      await t.tap(find.text('CONFIDENTIAL').first);
      await settle(t, 1200);
      s.check(find.byKey(const Key('object-delete')).evaluate().isNotEmpty, 'watermark: object controls');
      await shot(t, 'watermark_placed');
      final saved = await runAndSave(t, a.container);
      final text = (await t.runAsync(() => pagesText(saved.path)))!.join(' ');
      s.check(text.contains('CONFIDENTIAL'), 'watermark in the saved file');
      await home();
    });

    Rect pageOf() {
      final box = t.getRect(find.byType(PageEditCanvas));
      const aspect = 595.28 / 841.89;
      final w = box.width / box.height > aspect ? box.height * aspect : box.width;
      return Rect.fromCenter(center: box.center, width: w, height: w / aspect);
    }

    Future<void> drag(Offset from, Offset by) async {
      final g = await t.startGesture(from);
      for (var i = 1; i <= 8; i++) {
        await g.moveTo(from + by * (i / 8));
        await t.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await settle(t, 800);
    }

    await s.step('annotate', () async {
      router.push('/annotate?doc=${doc.id}');
      await until(t, find.byType(PageEditCanvas), seconds: 40);
      await settle(t, 2000);
      s.check(_primary.evaluate().isEmpty, 'annotate: nothing to apply on open');
      s.check(find.byKey(const Key('palmToggle')).evaluate().isNotEmpty, 'annotate: palm rejection chip');
      await shot(t, 'annotate_open');
      await t.tap(find.byTooltip('Pen').first);
      await settle(t, 600);
      s.check(_primary.evaluate().isEmpty, 'annotate: picking the pen is no change');
      final p = pageOf();
      for (var k = 0; k < 4; k++) {
        await drag(p.center + Offset(-p.width * .3, -p.height * .1 + k * 14), Offset(p.width * .6, 0));
      }
      s.check(_primary.evaluate().isNotEmpty, 'annotate: a finger stroke (no stylus seen) draws and shows Save');
      await shot(t, 'annotate_drawn');
      final saved = await runAndSave(t, a.container);
      final ink = (await t.runAsync(() => inkShare(saved.path, 0)))!;
      log('annotate: ink $base → $ink');
      s.check(ink > base, 'annotate: the strokes are in the saved file');
      await home();
    });

    await s.step('whiteout', () async {
      router.push('/annotate?tool=whiteout&doc=${doc.id}');
      await until(t, find.byType(DocumentCanvas), seconds: 40);
      await settle(t, 2000);
      s.check(_primary.evaluate().isEmpty, 'whiteout: nothing to apply on open');
      final box = t.getRect(find.byType(DocumentCanvas).first);
      const aspect = 595.28 / 841.89;
      final w = box.width / box.height > aspect ? box.height * aspect : box.width;
      final p = Rect.fromCenter(center: box.center, width: w, height: w / aspect);
      // Over the first line (48–68 pt).
      await drag(p.topLeft + Offset(w * .05, p.height * 46 / 842), Offset(w * .8, p.height * 26 / 842));
      s.check(_primary.evaluate().isNotEmpty, 'whiteout: a mask shows Apply');
      await shot(t, 'whiteout_drawn');
      final saved = await runAndSave(t, a.container);
      final ink = (await t.runAsync(() => inkShare(saved.path, 0)))!;
      log('whiteout: ink $base → $ink');
      s.check(ink < base, 'whiteout: the line is covered in the saved file');
      await home();
    });
    await s.finish(t);
  }, timeout: const Timeout(Duration(minutes: 8)));
}
