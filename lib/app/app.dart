import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/ads/monetization_coordinator.dart' show adsLog;
import '../core/design_system/design_system.dart';
import '../core/files/temporary_file_manager.dart';
import '../core/providers.dart';
import '../core/services/platform_bridge.dart';
import '../core/utilities/l10n_x.dart';
import '../features/files/save_location.dart';
import '../l10n/generated/app_localizations.dart';
import 'router.dart';

class PaperlyApp extends ConsumerStatefulWidget {
  const PaperlyApp({super.key});
  @override
  ConsumerState<PaperlyApp> createState() => _PaperlyAppState();
}

class _PaperlyAppState extends ConsumerState<PaperlyApp> with WidgetsBindingObserver {
  StreamSubscription<String>? _incoming;
  DateTime _lastTempSweep = DateTime.now(); // bootstrap just swept
  DateTime _lastEntitlementCheck = DateTime.fromMillisecondsSinceEpoch(0);

  /// Google Play is the source of truth: expiry turns Pro off (ads and limits return, documents stay).
  void _refreshEntitlement() {
    _lastEntitlementCheck = DateTime.now();
    final svc = ref.read(entitlementServiceProvider);
    unawaited(svc.start().then((_) => svc.refresh()).catchError((_) {}));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    ref.read(monetizationCoordinatorProvider).onLifecycle(state); // the 30 s session clock only runs in the foreground
    if (state != AppLifecycleState.resumed) return;
    // Pro may have been bought, renewed, cancelled or refunded while away (throttled).
    if (DateTime.now().difference(_lastEntitlementCheck) > const Duration(minutes: 10)) _refreshEntitlement();
    // Throttled background sweep of Paperly-generated temp files older than 24 h (docs/TEMP_FILE_POLICY.md).
    if (ref.read(settingsProvider).autoPurgeTemp && DateTime.now().difference(_lastTempSweep) > const Duration(hours: 1)) {
      _lastTempSweep = DateTime.now();
      unawaited(ref.read(documentRepositoryProvider).clearTemporaryFiles(olderThan: TemporaryFileManager.retention).catchError((_) => 0));
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _incoming = PlatformBridge.instance.incomingFiles.listen(_openIncoming);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final initial = await PlatformBridge.instance.consumeInitialFile();
      if (initial != null) await _openIncoming(initial);
      // Consent + ads SDK after first frame so startup is never blocked; no ad is shown here.
      if (ref.read(settingsProvider).onboardingDone) _initAds();
      _refreshEntitlement();
      unawaited(migrateStorageFolder(ref).catchError((_) {})); // storage folder renamed → move saved files
    });
    // Pro ended (expired, refunded, cancelled): the Free experience comes back, ads included.
    ref.listenManual(isPremiumProvider, (was, now) {
      if (was == true && !now) {
        _adsStarted = false;
        if (ref.read(settingsProvider).onboardingDone) _initAds();
      }
    });
    // First run: onboarding finishes inside this session, so initialize ads then (previously they only started
    // on the *next* launch — docs/ADS_AUDIT.md root cause 3).
    ref.listenManual(settingsProvider.select((s) => s.onboardingDone), (was, done) {
      if (done && was == false) _initAds();
    });
  }

  bool _adsStarted = false;
  bool _introDone = false;

  /// UMP consent, then the Mobile Ads SDK, then preload (interstitial + rewarded) so a safe transition never
  /// waits on the network. Premium users never load the SDK.
  Future<void> _initAds() async {
    if (_adsStarted) return;
    _adsStarted = true;
    // Wait for the cached entitlement (it loads asynchronously): a Pro user never sees the consent form or ads.
    if (await ref.read(premiumProvider.future).catchError((_) => false)) {
      _adsStarted = false;
      return;
    }
    adsLog('initializing consent + Mobile Ads SDK');
    unawaited(ref.read(consentServiceProvider).gatherAndInitialize().then((_) => ref.read(adProviderProvider).preload()).catchError((Object e) => adsLog('init failed: ${e.runtimeType}')));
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
    WidgetsBinding.instance.removeObserver(this);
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
      localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      routerConfig: ref.watch(routerProvider),
      // The opening animation plays once per cold start, over the first screen while it loads.
      builder: (context, child) => Stack(
        children: [
          ?child,
          if (!_introDone) PaperlyIntro(onDone: () => setState(() => _introDone = true)),
        ],
      ),
    );
  }
}
