// Responsive text audit: the main screens in the six languages, on a small, a standard and a large phone, at the
// default and larger system text sizes. Fails on any word broken across two lines ("Unlimite|d") and on any
// layout overflow. Round 8 (#70): the page tools reworked this round too, with a real 2-page PDF open, from
// 320 dp to 412 dp and from 100 % to 160 % text.
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show DiagnosticsTreeStyle;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/billing/entitlement_service.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart' show DesignKind;
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/features/compare/compare_screen.dart';
import 'package:pdf_nova/features/conversion/web_office_screens.dart';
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
import 'package:pdf_nova/features/premium/premium_screen.dart';
import 'package:pdf_nova/features/protection/protection_screens.dart';
import 'package:pdf_nova/features/redaction/redact_screen.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';
import 'package:pdf_nova/features/sign/sign_screen.dart';
import 'package:pdf_nova/features/tools/tools_screen.dart';
import 'package:pdf_nova/features/watermark/design_screen.dart';
import 'package:pdf_nova/features/watermark/header_footer_screen.dart';
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

class _NoPlay implements InAppPurchase {
  @override
  Future<bool> isAvailable() async => false;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _locales = ['en', 'fr', 'ar', 'es', 'de', 'it'];
const _phones = <(String, Size, double)>[
  ('small 320dp', Size(320, 640), 1.0),
  ('small 320dp, text 130%', Size(320, 640), 1.3),
  ('standard 360dp', Size(360, 780), 1.0),
  ('standard 360dp, text 130%', Size(360, 780), 1.3),
  ('standard 360dp, text 160%', Size(360, 780), 1.6),
  ('large 412dp', Size(412, 915), 1.0),
];

void main() {
  setUpAll(loadRealFonts);
  final screens = <String, Widget Function()>{
    'Home': () => const HomeScreen(),
    'Files': () => const FilesScreen(),
    'Tools': () => const ToolsScreen(),
    'Settings': () => const SettingsScreen(),
    'Premium': () => const PremiumScreen(),
    // Phase 1 tool screens that render without opening a PDF.
    'Protect': () => const ProtectScreen(docId: 'd1'),
    'Web to PDF': () => const WebToPdfScreen(),
    'Convert': () => const OfficeConvertScreen(),
    'Compare': () => const CompareScreen(),
  };
  const tall = {'Premium', 'Settings', 'Protect', 'Web to PDF'};
  for (final MapEntry(key: name, value: build) in screens.entries) {
    testWidgets('$name: no word broken across lines, no overflow, in every language and size', (t) async {
      final problems = <String>[];
      for (final loc in _locales) {
        for (final (phone, size, scale) in _phones) {
          await pumpScreen(
            t,
            build(),
            size: Size(size.width, tall.contains(name) ? 3200 : size.height),
            seed: name != 'Protect'
                ? null
                : (db, _) => db
                      .into(db.documents)
                      .insert(
                        DocumentsCompanion.insert(
                          id: 'd1',
                          path: 'contract.pdf',
                          displayName: 'Executive_Partnership_Agreement_2026_final.pdf',
                          pageCount: const Value(32),
                          sizeBytes: const Value(8800000),
                          createdAt: DateTime(2026),
                          modifiedAt: DateTime(2026),
                        ),
                      ),
            textScale: scale,
            locale: Locale(loc),
            overrides: [
              if (name == 'Premium') ...[
                entitlementServiceProvider.overrideWith((ref) => EntitlementService(ref.watch(databaseProvider), iap: _NoPlay())),
                entitlementProvider.overrideWith((ref) => Stream.value(Entitlement.free)),
                premiumProductsProvider.overrideWith((ref) async => const <ProductDetails>[]),
              ],
            ],
          );
          final error = t.takeException();
          if (error != null) problems.add('[$loc, $phone] ${error.toString().split('\n').first}');
          for (final b in midWordBreaks(t)) {
            problems.add('[$loc, $phone] $b');
          }
          await closeScreen(t);
        }
      }
      expect(problems, isEmpty, reason: problems.take(40).join('\n'));
    });
  }

  // Round 8 page tools (#70), with a document open. Settings start under the page, so the whole screen is laid out
  // as the phone shows it (no extra height); text further down is checked when it is built.
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  late List<int> pdf;
  setUpAll(() async {
    if (!pdfium.existsSync()) return;
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    await pdfrxInitialize();
    final doc = pw.Document();
    for (final s in ['Page one', 'Page two']) {
      doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text(s)));
    }
    pdf = await doc.save();
  });
  const pagePhones = <(String, Size, double)>[
    ('small 320dp', Size(320, 640), 1.0),
    ('small 320dp, text 130%', Size(320, 640), 1.3),
    ('standard 360dp, text 160%', Size(360, 780), 1.6),
    ('large 412dp', Size(412, 915), 1.0),
  ];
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
    'Excel to PDF': (_) => const OfficeConvertScreen(excelOnly: true),
    'PDF to Office': (_) => const OfficeConvertScreen(fromPdf: true),
  };
  for (final MapEntry(key: name, value: build) in tools.entries) {
    testWidgets('$name (round 8): no word broken across lines, no overflow, in every language and size', (t) async {
      final problems = <String>{};
      // Each layout error once, with the widget that caused it.
      var at = '';
      final original = FlutterError.onError;
      FlutterError.onError = (d) {
        final where = d.toDiagnosticsNode(style: DiagnosticsTreeStyle.error).toStringDeep().split('\n').where((x) => x.contains('file:///') && x.contains('/lib/')).map((x) => x.substring(x.indexOf('/lib/') + 1));
        problems.add('[$at] ${d.exceptionAsString().split('\n').first} ${where.take(1).join()}');
      };
      addTearDown(() => FlutterError.onError = original);
      for (final loc in _locales) {
        for (final (phone, size, scale) in pagePhones) {
          at = '$loc, $phone';
          late String id;
          await pumpScreen(
            t,
            Builder(builder: (_) => build(id)),
            size: size,
            textScale: scale,
            locale: Locale(loc),
            seed: (db, repo) async => id = (await repo.saveBytes(pdf, 'contract.pdf', sourceType: SourceType.imported)).id,
          );
          for (var i = 0; i < 12; i++) {
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
            await t.pump(const Duration(milliseconds: 40));
          }
          for (final b in midWordBreaks(t)) {
            problems.add('[$loc, $phone] $b');
          }
          await t.pumpWidget(const SizedBox());
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
          await t.pump(const Duration(seconds: 10));
        }
      }
      FlutterError.onError = original;
      expect(problems, isEmpty, reason: problems.take(60).join('\n'));
    }, skip: !pdfium.existsSync());
  }
}
