// Round 8 accessibility audit (#69): the screens reworked this round, with a real 2-page PDF open, meet Android's
// 48 dp tap-target guideline, every tappable control has a screen-reader label, and every enabled control announced
// as a button really reacts to a screen reader's double tap (a Semantics(excludeSemantics) wrapper used to drop
// the InkWell's tap action, leaving a "button" that did nothing).
import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart' show DesignKind;
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/files/files_screen.dart';
import 'package:pdf_nova/features/forms/forms_screen.dart';
import 'package:pdf_nova/features/home/home_screen.dart';
import 'package:pdf_nova/features/page_organizer/crop_screen.dart';
import 'package:pdf_nova/features/page_organizer/organize_screen.dart';
import 'package:pdf_nova/features/pdf_editor/add_image_screen.dart';
import 'package:pdf_nova/features/pdf_editor/editor_workspace.dart';
import 'package:pdf_nova/features/pdf_editor/whiteout_screen.dart';
import 'package:pdf_nova/features/pdf_tools/page_boxes_screens.dart';
import 'package:pdf_nova/features/pdf_tools/pdf_tools_screens.dart';
import 'package:pdf_nova/features/redaction/redact_screen.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';
import 'package:pdf_nova/features/sign/sign_screen.dart';
import 'package:pdf_nova/features/tools/tools_screen.dart';
import 'package:pdf_nova/features/watermark/design_screen.dart';
import 'package:pdf_nova/features/watermark/header_footer_screen.dart';
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

/// Every enabled node flagged as a button that has no tap action (a screen reader announces it, double tap does
/// nothing).
List<String> deadButtons(WidgetTester t) {
  final out = <String>[];
  void visit(SemanticsNode n) {
    final d = n.getSemanticsData();
    final enabled = d.flagsCollection.isEnabled != Tristate.isFalse;
    if (d.flagsCollection.isButton && enabled && !n.isInvisible && !d.hasAction(SemanticsAction.tap)) out.add('"${d.label}" ${n.rect}');
    n.visitChildren((c) {
      visit(c);
      return true;
    });
  }

  visit(t.renderObject(find.byType(MaterialApp)).owner!.semanticsOwner!.rootSemanticsNode!);
  return out;
}

void main() {
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  late List<int> pdf;
  setUpAll(() async {
    await loadRealFonts();
    if (!pdfium.existsSync()) return;
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    await pdfrxInitialize();
    final doc = pw.Document();
    for (final s in ['Page one', 'Page two']) {
      doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text(s)));
    }
    pdf = await doc.save();
  });

  final tools = <String, Widget Function(String id)>{
    'Edit PDF': (id) => EditorWorkspace(docId: id, mode: EditorMode.editor),
    'Annotate': (id) => EditorWorkspace(docId: id, mode: EditorMode.annotate),
    'Sign': (id) => SignScreen(docId: id),
    'Redact': (id) => RedactScreen(docId: id),
    'Watermark': (id) => DesignScreen(docId: id, kind: DesignKind.watermark),
    'Page Numbers': (id) => DesignScreen(docId: id, kind: DesignKind.pageNumbers),
    'Stamps': (id) => DesignScreen(docId: id, kind: DesignKind.stamp),
    'Header & Footer': (id) => HeaderFooterScreen(docId: id),
    'Letterhead': (id) => LetterheadScreen(docId: id),
    'Grayscale': (id) => RecolorScreen(docId: id),
    'Resize': (id) => ResizePagesScreen(docId: id),
    'Crop': (id) => CropScreen(docId: id),
    'Whiteout': (id) => WhiteoutScreen(docId: id),
    'Add Image': (id) => AddImageScreen(docId: id, pickOnOpen: false),
    'Add Link': (id) => AddLinksScreen(docId: id),
    'Create form': (id) => CreateFormScreen(docId: id),
    'Fill forms': (id) => FormsScreen(docId: id),
    'Organize': (id) => OrganizeScreen(docId: id),
  };
  for (final MapEntry(key: name, value: build) in tools.entries) {
    testWidgets('$name: 48 dp targets, labelled controls, every button answers a screen-reader tap', (t) async {
      final semantics = t.ensureSemantics();
      late String id;
      await pumpScreen(t, Builder(builder: (_) => build(id)), seed: (db, repo) async => id = (await repo.saveBytes(pdf, 'contract.pdf', sourceType: SourceType.imported)).id);
      for (var i = 0; i < 30; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await t.pump(const Duration(milliseconds: 60));
      }
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      expect(deadButtons(t), isEmpty);
      semantics.dispose();
      await t.pumpWidget(const SizedBox());
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await t.pump(const Duration(seconds: 10));
    }, skip: !pdfium.existsSync());
  }

  testWidgets('a smaller icon circle or segment pill still answers in its whole 48 dp target, and to a screen reader', (t) async {
    final semantics = t.ensureSemantics();
    var icon = 0;
    final segments = <int>[];
    await t.pumpWidget(
      MaterialApp(
        theme: buildPdfNovaTheme(Brightness.light),
        home: Scaffold(
          body: Column(
            children: [
              PdfNovaIconButton(icon: Icons.add, tooltip: 'Plus', size: 32, onPressed: () => icon++),
              PdfNovaSegmented<int>(value: 0, onChanged: segments.add, segments: const [(value: 0, label: 'One', icon: null), (value: 1, label: 'Two', icon: null)]),
            ],
          ),
        ),
      ),
    );
    final plus = t.getRect(find.bySemanticsLabel('Plus'));
    expect(plus.size, const Size(48, 48));
    await t.tapAt(plus.topLeft + const Offset(3, 3)); // outside the 32 dp circle
    expect(icon, 1, reason: 'the ring around the circle is part of the target');
    final two = t.getRect(find.bySemanticsLabel('Two'));
    expect(two.height, greaterThanOrEqualTo(48), reason: 'segment target 48 dp, pill drawn 40');
    await t.tapAt(Offset(two.center.dx, two.top + 2)); // above the drawn pill
    expect(segments, [1]);
    for (final n in ['Plus', 'Two']) {
      final node = t.getSemantics(find.bySemanticsLabel(n));
      node.owner!.performAction(node.id, SemanticsAction.tap);
    }
    expect(icon, 2, reason: 'a screen-reader double tap reaches the icon button');
    expect(segments, [1, 1], reason: 'and the segment');
    semantics.dispose();
  });

  // The main tabs: buttons drawn by PDF NOVA's own widgets (dock, cards, tiles, chips, segmented bars).
  final tabs = <String, Widget Function()>{
    'Home': () => const HomeScreen(),
    'Files': () => const FilesScreen(),
    'Tools': () => const ToolsScreen(),
    'Settings': () => const SettingsScreen(),
  };
  for (final MapEntry(key: name, value: build) in tabs.entries) {
    testWidgets('$name: every button answers a screen-reader tap', (t) async {
      final semantics = t.ensureSemantics();
      await pumpScreen(t, build(), size: const Size(360, 2400));
      expect(deadButtons(t), isEmpty);
      semantics.dispose();
      await closeScreen(t);
    });
    // Round 23 audit: the main tabs in both themes — 48 dp targets and labelled controls (the theme selector and the
    // list / grid toggles were 36–44 dp). Text contrast is checked on the colour tokens (design_tokens_contrast_test):
    // `textContrastGuideline` samples pixels and misreads antialiased small text and icon placeholders here.
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('$name (${mode.name}): 48 dp targets, labelled controls', (t) async {
        final semantics = t.ensureSemantics();
        await pumpScreen(t, build(), size: const Size(360, 2400), settings: AppSettings(onboardingDone: true, themeMode: mode));
        await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
        await closeScreen(t);
      });
    }
  }
}
