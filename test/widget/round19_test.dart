// Round 19 (owner 2026-10-15): the viewer's main action is Edit PDF (Annotate under More), Restore Purchases only for a
// signed-in account (live with the auth state), Night reading under Keep screen awake, legal pages in the app's language.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/auth/auth_service.dart';
import 'package:pdf_nova/core/conversion/conversion_provider.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/utilities/legal_links.dart';
import 'package:pdf_nova/features/conversion/web_office_screens.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';
import 'package:pdf_nova/features/viewer/pdf_viewer_screen.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

class _Auth extends AuthService {
  _Auth(this.initial);
  final AuthState initial;
  @override
  AuthState build() => initial;
  void set(AuthState s) => state = s;
}

Future<void> waitFor(WidgetTester t, bool Function() done, {int tries = 100}) async {
  for (var i = 0; i < tries && !done(); i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  test('Office → PDF on device: the note describes a PDF, not the PDF → Word output (Xiaomi QA 2026-10-19)', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(OfficeConvertScreen.fidelityNote(l, Fidelity.layout, DocFormat.pdf), l.convertFidelityLayoutPdf);
    expect(OfficeConvertScreen.fidelityNote(l, Fidelity.layout, DocFormat.docx), l.convertFidelityLayoutDocx);
  });

  group('legal pages follow the app language', () {
    test('every app language maps to the site\'s real route; English and unknown codes open the unprefixed page', () {
      for (final page in LegalPage.values) {
        final path = page == LegalPage.privacy ? 'privacy' : 'terms';
        expect(legalUrl(page, 'en').toString(), 'https://pdf-nova.com/$path');
        for (final lang in ['fr', 'ar', 'es', 'de', 'it']) {
          expect(legalUrl(page, lang).toString(), 'https://pdf-nova.com/$lang/$path');
        }
        expect(legalUrl(page, 'pt').toString(), 'https://pdf-nova.com/$path', reason: 'no /pt route on the site: English, never a 404');
      }
    });

    testWidgets('the app locale wins over the device locale', (t) async {
      t.platformDispatcher.localeTestValue = const Locale('fr');
      addTearDown(t.platformDispatcher.clearLocaleTestValue);
      late Uri url;
      await pumpScreen(t, Builder(builder: (c) => Text((url = legalUrl(LegalPage.privacy, Localizations.localeOf(c).languageCode)).toString())), locale: const Locale('ar'));
      expect(url.toString(), 'https://pdf-nova.com/ar/privacy');
      await closeScreen(t);
    });
  });

  testWidgets('Restore Purchases: hidden for guests, appears on sign-in and goes on sign-out without a restart', (t) async {
    final auth = _Auth(const AuthSignedOut());
    await pumpScreen(t, const SettingsScreen(), size: const Size(412, 5000), overrides: [authServiceProvider.overrideWith(() => auth)]);
    expect(find.byKey(const Key('restorePurchasesRow')), findsNothing);
    expect(find.text('Restore Purchases'), findsNothing);
    auth.set(const AuthSignedIn(AccountUser(uid: 'u1', email: 'a@b.c')));
    await t.pump();
    expect(find.byKey(const Key('restorePurchasesRow')), findsOneWidget);
    auth.set(const AuthSignedOut());
    await t.pump();
    expect(find.byKey(const Key('restorePurchasesRow')), findsNothing);
    await closeScreen(t);
  });

  testWidgets('Documents & Viewer: Night reading sits right under Keep screen awake', (t) async {
    await pumpScreen(t, const SettingsScreen(), size: const Size(412, 5000));
    // Titles that wrap are broken after their first two words, so match on those.
    double y(String s) => t.getTopLeft(find.textContaining(s)).dy;
    expect(y('Default viewer'), lessThan(y('Keep screen')));
    expect(y('Keep screen'), lessThan(y('Night reading')));
    expect(y('Night reading'), lessThan(y('PDF compression')));
    expect(y('Default Page'), lessThan(y('Night reading')), reason: 'Appearance no longer holds Night reading');
    await closeScreen(t);
  });

  group('viewer', () {
    setUpAll(() async {
      Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
      await pdfrxInitialize();
    });

    for (final (lang, label) in [('en', 'Edit PDF'), ('fr', 'Modifier'), ('ar', 'تعديل'), ('de', 'Bearbeiten')]) {
      testWidgets('$lang: the main red action is Edit PDF; Annotate is under More', (t) async {
        await loadRealFonts();
        final doc = pw.Document()..addPage(pw.Page(build: (_) => pw.Text('Hello')));
        final bytes = await doc.save();
        late String id;
        await pumpScreen(
          t,
          Builder(builder: (_) => PdfViewerScreen(docId: id)),
          size: const Size(360, 780),
          locale: Locale(lang),
          seed: (db, repo) async => id = (await repo.saveBytes(bytes, 'One.pdf', sourceType: SourceType.imported)).id,
        );
        await waitFor(t, () => find.byKey(const Key('viewerEditPdf')).evaluate().isNotEmpty);
        expect(find.descendant(of: find.byKey(const Key('viewerEditPdf')), matching: find.text(label)), findsOneWidget);
        if (lang == 'en') {
          expect(find.text('Annotate'), findsNothing, reason: 'no longer in the dock');
          await t.tap(find.byTooltip('More options'));
          await t.pump(const Duration(milliseconds: 400));
          expect(find.text('Annotate'), findsOneWidget);
        }
        await closeScreen(t);
      });
    }

    // Phone test 2026-10-19 (Xiaomi 393 dp, font scale 1.1, French): "Demander à l'IA" → "Dem…", "Partager" → "Part…".
    for (final lang in ['fr', 'de', 'es', 'it', 'ar', 'en']) {
      testWidgets('$lang, font scale 1.1 on a 393 dp phone: every dock label shows whole', (t) async {
        await loadRealFonts();
        final doc = pw.Document()..addPage(pw.Page(build: (_) => pw.Text('Hello')));
        final bytes = await doc.save();
        late String id;
        await pumpScreen(
          t,
          Builder(builder: (_) => PdfViewerScreen(docId: id)),
          size: const Size(393, 873),
          textScale: 1.1,
          locale: Locale(lang),
          seed: (db, repo) async => id = (await repo.saveBytes(bytes, 'One.pdf', sourceType: SourceType.imported)).id,
        );
        await waitFor(t, () => find.byKey(const Key('viewerEditPdf')).evaluate().isNotEmpty);
        final l = lookupAppLocalizations(Locale(lang));
        for (final label in [l.viewerPages, l.qaSign, l.viewerDockAi, l.commonShare]) {
          final p = t.renderObject<RenderParagraph>(find.text(label).last);
          expect(p.didExceedMaxLines, isFalse, reason: '"$label" truncated');
        }
        await closeScreen(t);
      });
    }
  });
}
