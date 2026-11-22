import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/design_system/design_system.dart';
import '../core/providers.dart';
import '../core/utilities/l10n_x.dart';
import '../core/pdf/sf_ops.dart' show DesignKind;
import '../core/ai/ai_service.dart' show AiTask;
import '../features/ai/ai_assistant_screen.dart';
import '../features/ai/study_screen.dart';
import '../features/ai/translate_screen.dart';
import '../features/settings/diagnostics_screen.dart';
import '../features/compare/compare_screen.dart';
import '../features/compression/compress_screen.dart';
import '../features/conversion/simple_tools.dart';
import '../features/conversion/web_office_screens.dart';
import '../features/files/files_screen.dart';
import '../features/forms/forms_screen.dart';
import '../features/image_to_pdf/image_to_pdf_screen.dart';
import '../features/merge/merge_screen.dart';
import '../features/ocr/ocr_screen.dart';
import '../features/ocr/receipt_screen.dart';
import '../features/pdf_tools/page_boxes_screens.dart';
import '../features/pdf_tools/pdf_tools_screens.dart';
import '../features/scan_review/scan_export_screen.dart';
import '../features/scan_review/scan_review_screen.dart';
import '../features/scanner/scan_session.dart';
import '../features/scanner/scanner_screen.dart';
import '../features/page_organizer/crop_screen.dart';
import '../features/page_organizer/organize_screen.dart';
import '../features/pdf_editor/editor_workspace.dart';
import '../features/pdf_editor/add_image_screen.dart';
import '../features/pdf_editor/whiteout_screen.dart';
import '../features/pdf_to_image/pdf_to_image_screen.dart';
import '../features/protection/protection_screens.dart';
import '../features/read_aloud/read_aloud_screen.dart';
import '../features/redaction/redact_screen.dart';
import '../features/sign/sign_screen.dart';
import '../features/split/split_screen.dart';
import '../features/tables/tables_screen.dart';
import '../features/watermark/design_screen.dart';
import '../features/watermark/header_footer_screen.dart';
import '../features/home/home_screen.dart';
import '../features/home/search_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/premium/premium_screen.dart';
import '../features/settings/info_screens.dart';
import '../features/settings/settings_screen.dart';
import '../features/tools/tools_screen.dart';
import '../features/viewer/pdf_viewer_screen.dart';
import '../features/cloud/cloud_browser_screen.dart';
import '../core/cloud/cloud_drives.dart';
import '../features/files/cloud_storage_screen.dart';
import '../features/templates/my_designs.dart';
import '../features/templates/template_screens.dart';
import '../features/settings/vault_screen.dart';
import '../features/sign/certificate_screens.dart';
import '../features/account/account_screens.dart';
import '../features/account/account_security_screen.dart';
import 'shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

String? _doc(GoRouterState s) => s.uri.queryParameters['doc'];
List<String> _docs(GoRouterState s) => [
  for (final id in (s.uri.queryParameters['docs'] ?? '').split(','))
    if (id.isNotEmpty) id,
];
String _q(GoRouterState s, String k) => s.uri.queryParameters[k] ?? '';

/// Root-navigator route (full screen, tab state preserved underneath).
///
/// Builds Flutter's own [MaterialPage]: go_router 18 looks for `material_ui`'s `MaterialApp`, not the
/// `flutter/material` one this app uses, so with a plain `builder` every screen became a `NoTransitionPage`
/// (0 ms, no page transition and no Hero flight).
GoRoute _flow(String path, Widget Function(GoRouterState s) build) => GoRoute(
  path: path,
  parentNavigatorKey: rootNavigatorKey,
  pageBuilder: (_, s) => MaterialPage<void>(key: s.pageKey, name: s.name ?? s.path, restorationId: s.pageKey.value, child: build(s)),
);

/// A document opened from another app before onboarding was done: the viewer route would be redirected to onboarding,
/// so it is opened when onboarding finishes (audit 2026-11-21: imported but never shown).
String? openAfterOnboarding;

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/home',
    redirect: (context, state) {
      final done = ref.read(settingsProvider).onboardingDone;
      if (!done && state.matchedLocation != '/onboarding') return '/onboarding';
      return null;
    },
    routes: [
      _flow('/onboarding', (_) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => PdfNovaShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/files', builder: (_, _) => const FilesScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/tools', builder: (_, _) => const ToolsScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (_, _) => const SettingsScreen(),
                routes: [
                  _flow('help', (_) => const HelpScreen()),
                  _flow('about', (_) => const AboutScreen()),
                  _flow('privacy', (_) => const PrivacyScreen()),
                ],
              ),
            ],
          ),
        ],
      ),
      _flow('/search', (_) => const SearchScreen()),
      GoRoute(
        path: '/premium',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, s) => MaterialPage(fullscreenDialog: true, key: s.pageKey, child: const PremiumScreen()),
      ),
      _flow(
        '/viewer',
        (s) => PdfViewerScreen(docId: _doc(s) ?? '', readingMode: s.uri.queryParameters['reading'] == '1', initialPage: int.tryParse(s.uri.queryParameters['page'] ?? ''), find: s.uri.queryParameters['find']),
      ),
      _flow('/image', (s) => _ImageViewer(docId: _doc(s) ?? '')),
      _flow('/merge', (s) => MergeScreen(initialDocId: _doc(s))),
      _flow(
        '/scanner',
        (s) => ScannerScreen(
          mode: scanModeFrom(_q(s, 'mode')),
          autoCapture: _q(s, 'auto') == '1',
          replacePageId: s.uri.queryParameters['replace'],
          fromReview: _q(s, 'fromReview') == '1',
          insertInto: s.uri.queryParameters['insertInto'],
          insertAt: int.tryParse(s.uri.queryParameters['at'] ?? '') ?? 0,
        ),
      ),
      _flow('/scan-review', (s) => const ScanReviewScreen()),
      _flow('/scan-export', (s) => const ScanExportScreen()),
      _flow('/ocr', (s) => OcrScreen(docId: _doc(s) ?? '', searchable: _q(s, 'searchable') == '1')),
      _flow('/receipt', (s) => ReceiptScreen(docId: _doc(s) ?? '')),
      _flow('/split', (s) => SplitScreen(docId: _doc(s) ?? '', extract: _q(s, 'mode') == 'extract')),
      _flow('/crop', (s) => CropScreen(docId: _doc(s) ?? '')),
      _flow('/organize', (s) => OrganizeScreen(docId: _doc(s) ?? '')),
      _flow('/image-to-pdf', (s) => const ImageToPdfScreen()),
      _flow('/pdf-to-image', (s) => PdfToImageScreen(docId: _doc(s) ?? '', png: _q(s, 'format') == 'png', currentPage: int.tryParse(_q(s, 'page')))),
      _flow('/pdf-to-text', (s) => PdfToTextScreen(docId: _doc(s) ?? '')),
      _flow('/text-to-pdf', (s) => const TextToPdfScreen()),
      _flow('/create', (s) => CreatePdfScreen(category: s.uri.queryParameters['category'])),
      _flow('/create/preview', (s) => TemplatePreviewScreen(id: _q(s, 'id'))),
      _flow('/create/edit', (s) => TemplateEditorScreen(id: _q(s, 'id'), designId: s.uri.queryParameters['design'])),
      _flow('/create/designs', (s) => MyDesignsScreen(pick: s.uri.queryParameters['pick'] == '1')),
      _flow('/cloud', (s) => const CloudStorageScreen()),
      _flow(
        '/cloud/browse',
        (s) => CloudBrowserScreen(
          drive: CloudDrive.values.firstWhere((d) => d.name == s.uri.queryParameters['drive'], orElse: () => CloudDrive.googleDrive),
          pickFolder: s.uri.queryParameters['pick'] == '1',
        ),
      ),
      _flow('/vault', (s) => const VaultScreen()),
      // Optional PDF NOVA account (docs/ACCOUNTS.md)
      _flow('/account/sign-in', (s) => const AccountAuthScreen(create: false)),
      _flow('/account/create', (s) => const AccountAuthScreen(create: true)),
      _flow('/account/security', (s) => const AccountSecurityScreen()),
      _flow('/certificates', (s) => const CertificatesScreen()),
      _flow('/cert-sign', (s) => CertSignScreen(docId: _doc(s) ?? '')),
      _flow('/compress', (s) => CompressScreen(docId: _doc(s) ?? '')),
      _flow('/protect', (s) => ProtectScreen(docId: _doc(s) ?? '')),
      _flow('/unlock', (s) => UnlockScreen(docId: _doc(s) ?? '')),
      _flow('/metadata', (s) => MetadataScreen(docId: _doc(s) ?? '')),
      _flow('/insert-pages', (s) => InsertPagesScreen(docId: _doc(s) ?? '')),
      _flow('/remove-blank', (s) => RemoveBlankPagesScreen(docId: _doc(s) ?? '')),
      _flow('/grayscale', (s) => RecolorScreen(docId: _doc(s) ?? '')),
      _flow('/resize-pages', (s) => ResizePagesScreen(docId: _doc(s) ?? '')),
      _flow('/extract-images', (s) => ExtractImagesScreen(docId: _doc(s) ?? '')),
      _flow('/toc', (s) => TocScreen(docId: _doc(s) ?? '')),
      _flow('/letterhead', (s) => LetterheadScreen(docId: _doc(s) ?? '')),
      _flow('/pdfa', (s) => PdfAScreen(docId: _doc(s) ?? '')),
      _flow('/find-replace', (s) => FindReplaceScreen(docId: _doc(s) ?? '')),
      _flow('/create-form', (s) => CreateFormScreen(docId: _doc(s) ?? '')),
      _flow('/add-links', (s) => AddLinksScreen(docId: _doc(s) ?? '')),
      _flow('/flatten', (s) => FlattenScreen(docId: _doc(s) ?? '')),
      _flow('/repair', (s) => RepairScreen(docId: _doc(s) ?? '')),
      _flow(
        '/editor',
        (s) => _q(s, 'tab') == 'image'
            ? AddImageScreen(docId: _doc(s) ?? '', pickOnOpen: _q(s, 'pick') != '0', imagePath: _q(s, 'image').isEmpty ? null : _q(s, 'image'))
            : EditorWorkspace(docId: _doc(s) ?? '', mode: EditorMode.editor, initialPage: (int.tryParse(_q(s, 'page')) ?? 1) - 1),
      ),
      _flow('/annotate', (s) => _q(s, 'tool') == 'whiteout' ? WhiteoutScreen(docId: _doc(s) ?? '') : EditorWorkspace(docId: _doc(s) ?? '', mode: EditorMode.annotate)),
      _flow('/sign', (s) => SignScreen(docId: _doc(s) ?? '')),
      _flow('/forms', (s) => FormsScreen(docId: _doc(s) ?? '')),
      _flow('/redact', (s) => RedactScreen(docId: _doc(s) ?? '')),
      _flow('/read-aloud', (s) => ReadAloudScreen(docId: _doc(s) ?? '', initialPage: (int.tryParse(_q(s, 'page')) ?? 1) - 1)),
      _flow('/ai/translate', (s) => TranslateScreen(docId: _doc(s))),
      _flow('/ai/study', (s) => StudyScreen(docId: _doc(s) ?? '', extraDocIds: _docs(s))),
      if (!kReleaseMode) _flow('/dev/diagnostics', (_) => const DiagnosticsScreen()),
      _flow('/ai/:task', (s) => AiAssistantScreen(docIds: [?_doc(s), ..._docs(s)], task: AiTask.values.asNameMap()[s.pathParameters['task']] ?? AiTask.ask, start: s.uri.queryParameters['start'])),
      _flow('/web-to-pdf', (s) => const WebToPdfScreen()),
      _flow('/convert', (s) => OfficeConvertScreen(fromPdf: _q(s, 'dir') == 'from_pdf', excelOnly: _q(s, 'kind') == 'excel', docId: _doc(s))),
      _flow('/compare', (s) => CompareScreen(initialDocId: _doc(s), otherDocId: _q(s, 'doc2'))),
      _flow('/tables', (s) => TablesScreen(docId: _doc(s) ?? '')),
      _flow(
        '/design',
        (s) => _q(s, 'type') == 'header_footer'
            ? HeaderFooterScreen(docId: _doc(s) ?? '')
            : DesignScreen(
                docId: _doc(s) ?? '',
                kind: switch (_q(s, 'type')) {
                  'page_numbers' => DesignKind.pageNumbers,
                  'stamp' => DesignKind.stamp,
                  _ => DesignKind.watermark,
                },
              ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: PdfNovaFlowHeader(title: context.l10n.appName),
      body: PdfNovaErrorState(title: context.l10n.errTitle, message: context.l10n.routeNotFound),
    ),
  );
});

class _ImageViewer extends ConsumerWidget {
  const _ImageViewer({required this.docId});
  final String docId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder(
      future: ref.read(documentRepositoryProvider).byId(docId),
      builder: (context, snap) {
        final d = snap.data;
        return Scaffold(
          backgroundColor: Colors.black,
          appBar: PdfNovaFlowHeader(title: d?.displayName ?? ''),
          body: d == null
              ? (snap.connectionState == ConnectionState.done ? _missing(context) : const SizedBox())
              : InteractiveViewer(maxScale: 8, child: Center(child: Image.file(File(d.path), errorBuilder: (ctx, _, _) => _missing(ctx)))),
        );
      },
    );
  }

  /// The image was deleted or can't be decoded: say so instead of a blank black screen.
  Widget _missing(BuildContext context) => PdfNovaErrorState(title: context.l10n.errTitle, message: context.l10n.errFileNotFound);
}
