import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design_system/design_system.dart';
import '../core/providers.dart';
import '../core/services/platform_bridge.dart';
import '../core/utilities/l10n_x.dart';
import '../l10n/generated/app_localizations.dart';
import 'router.dart';

class PaperlyApp extends ConsumerStatefulWidget {
  const PaperlyApp({super.key});
  @override
  ConsumerState<PaperlyApp> createState() => _PaperlyAppState();
}

class _PaperlyAppState extends ConsumerState<PaperlyApp> {
  StreamSubscription<String>? _incoming;

  @override
  void initState() {
    super.initState();
    _incoming = PlatformBridge.instance.incomingFiles.listen(_openIncoming);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final initial = await PlatformBridge.instance.consumeInitialFile();
      if (initial != null) await _openIncoming(initial);
      // Consent + ads SDK after first frame so startup is never blocked; no ad is shown here.
      if (ref.read(settingsProvider).onboardingDone && !ref.read(isPremiumProvider)) {
        unawaited(ref.read(consentServiceProvider).gatherAndInitialize().then((_) => ref.read(adProviderProvider).preload()).catchError((_) {}));
      }
      unawaited(ref.read(entitlementServiceProvider).start().catchError((_) {}));
    });
  }

  /// "Open with Paperly": import into the library (dedup by being a fresh copy) and open in the viewer.
  Future<void> _openIncoming(String path) async {
    final ctx = rootNavigatorKey.currentContext;
    try {
      final doc = await ref.read(documentRepositoryProvider).importFile(File(path));
      try {
        await File(path).delete(); // the library copy is authoritative now
      } on FileSystemException {
        // best effort; cache is purged later
      }
      ref.read(routerProvider).push('/viewer?doc=${doc.id}');
    } catch (e) {
      if (ctx != null && ctx.mounted) showPaperlySnack(ctx, failureMessage(ctx.l10n, e));
    }
  }

  @override
  void dispose() {
    _incoming?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp.router(
      onGenerateTitle: (ctx) => ctx.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: buildPaperlyTheme(Brightness.light),
      darkTheme: buildPaperlyTheme(Brightness.dark),
      themeMode: settings.themeMode,
      locale: settings.localeCode == null ? null : Locale(settings.localeCode!),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
