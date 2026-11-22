import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../core/ads/monetization_coordinator.dart' show adsLog;
import '../core/analytics/analytics.dart';
import '../core/auth/account_sync.dart' show accountSyncProvider;
import '../core/auth/auth_service.dart' show AuthSignedIn, authServiceProvider;
import '../core/design_system/design_system.dart';
import '../core/files/temporary_file_manager.dart';
import '../core/billing/entitlement_service.dart' show Entitlement;
import '../core/files/document_repository.dart' show SourceType;
import '../core/providers.dart';
import '../core/services/platform_bridge.dart';
import '../core/services/play_store.dart';
import '../core/utilities/l10n_x.dart';
import '../features/files/document_actions.dart' show launchTool;
import '../features/files/incoming_files.dart';
import '../features/files/save_location.dart';
import '../features/tools/tool_registry.dart' show toolById;
import '../l10n/generated/app_localizations.dart';
import 'app_lock_gate.dart';
import 'router.dart';
import '../core/vault/vault_library.dart';

/// Settings-table flag: the notification permission was already asked for once (the default-on quick actions never ask twice).
const quickActionsAskedKey = 'quickActionsAsked';

/// Quick-actions notification tap: opens that tool from the root navigator as the Tools tab does (a document tool
/// asks for a document first).
Future<void> openQuickAction(WidgetRef ref, String id) async {
  final ctx = rootNavigatorKey.currentContext;
  if (ctx != null) await launchTool(ctx, ref, toolById(id));
}

/// Posts the quick-actions notification again on every start while the setting is on (so it comes back after its
/// close button or a force stop, in the current language) and removes it when the setting is off. It is on by default
/// (round 9 #25): after onboarding (not before, the first screens stay quiet) Android 13+ is asked for the notification
/// permission ONCE; a refusal is not asked again, Settings shows that it is blocked and opens the system settings.
/// Without the permission nothing is posted (QuickActions.kt checks it).
Future<void> syncQuickActions(WidgetRef ref) async {
  final s = ref.read(settingsProvider);
  if (!s.onboardingDone || rootNavigatorKey.currentContext == null) return;
  final bridge = PlatformBridge.instance;
  if (!s.quickActions) return bridge.setQuickActions(null);
  final repo = ref.read(settingsRepositoryProvider);
  if (await repo.readValue(quickActionsAskedKey) == null) {
    await repo.writeValue(quickActionsAskedKey, '1');
    await bridge.requestNotifications();
  }
  final ctx = rootNavigatorKey.currentContext;
  if (ctx != null && ctx.mounted && ref.read(settingsProvider).quickActions) await bridge.setQuickActions(ctx.l10n);
}

class PdfNovaApp extends ConsumerStatefulWidget {
  const PdfNovaApp({super.key});
  @override
  ConsumerState<PdfNovaApp> createState() => _PdfNovaAppState();
}

class _PdfNovaAppState extends ConsumerState<PdfNovaApp> with WidgetsBindingObserver {
  StreamSubscription<String>? _incoming;
  StreamSubscription<String>? _quickActionTaps;
  DateTime _lastTempSweep = DateTime.now(); // bootstrap just swept
  DateTime _lastEntitlementCheck = DateTime.fromMillisecondsSinceEpoch(0);

  /// Google Play is the source of truth: expiry turns Pro off (ads and limits return, documents stay).
  void _refreshEntitlement() {
    _lastEntitlementCheck = DateTime.now();
    final svc = ref.read(entitlementServiceProvider);
    unawaited(svc.start().then((_) => svc.refresh()).catchError((_) => false));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    ref.read(monetizationCoordinatorProvider).onLifecycle(state); // the 30 s session clock only runs in the foreground
    if (state == AppLifecycleState.paused) unawaited(_flushAnalytics());
    if (state != AppLifecycleState.resumed) return;
    ref.read(vaultSyncProvider).schedule(const Duration(seconds: 1)); // Vault Sync: other devices' changes
    // (E-mail verified in the browser while away: AuthService re-reads the user on resume itself.)
    // Pro may have been bought, renewed, cancelled or refunded while away (throttled).
    if (DateTime.now().difference(_lastEntitlementCheck) > const Duration(minutes: 10)) _refreshEntitlement();
    // Throttled background sweep of PDF NOVA-generated temp files older than 24 h (docs/TEMP_FILE_POLICY.md).
    if (ref.read(settingsProvider).autoPurgeTemp && DateTime.now().difference(_lastTempSweep) > const Duration(hours: 1)) {
      _lastTempSweep = DateTime.now();
      unawaited(ref.read(documentRepositoryProvider).clearTemporaryFiles(olderThan: TemporaryFileManager.retention).catchError((_) => 0));
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // The ad session clock (first interstitial after ~15 s of use, #65) starts with the app, not at the first ad
    // decision (a tool's Done right after the first export saw "active 0s").
    ref.read(monetizationCoordinatorProvider);
    // Anonymous usage counters: only while the build, the user's setting and the processing mode allow them.
    ref.listenManual(settingsProvider.select((s) => s.usageStats && !s.offlineMode), (_, on) => Analytics.enabled = Analytics.buildAllows && on, fireImmediately: true);
    Analytics.log(AnalyticsEvent.appOpen);
    _incoming = PlatformBridge.instance.incomingFiles.listen(_openIncoming);
    _quickActionTaps = PlatformBridge.instance.quickActionTaps.listen((id) => unawaited(openQuickAction(ref, id)));
    // The quick-actions notification speaks the app's language.
    ref.listenManual(settingsProvider.select((s) => s.localeCode), (_, _) => WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_syncQuickActions())));
    // The next cold start's system splash (and so the intro video's first frame) matches the chosen theme.
    ref.listenManual(settingsProvider.select((s) => s.themeMode), (_, m) => unawaited(PlatformBridge.instance.setSplashNightMode(m.index)), fireImmediately: true);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted && !_firstFrame) setState(() => _firstFrame = true);
      // The screens (and so the navigator) mount in the frame this schedules (round 23): opening a file or a tool
      // before then found no navigator and did nothing (audit 2026-11-21).
      await WidgetsBinding.instance.endOfFrame;
      // Not awaited: a cold-start "Open with" from a slow or stalled provider must not hold back ads, Pro, Vault Sync
      // and the update check (audit 2026-11-21).
      unawaited(() async {
        final initial = await PlatformBridge.instance.consumeInitialFile();
        if (initial != null) await _openIncoming(initial);
        final quickAction = await PlatformBridge.instance.consumeQuickAction();
        if (quickAction != null) unawaited(openQuickAction(ref, quickAction));
      }());
      unawaited(_syncQuickActions());
      // Consent + ads SDK after first frame so startup is never blocked; no ad is shown here.
      if (ref.read(settingsProvider).onboardingDone) _initAds();
      _refreshEntitlement();
      ref.read(vaultSyncProvider); // loads this device's vault (if set up) and starts syncing
      unawaited(migrateStorageFolder(ref).catchError((_) {})); // storage folder renamed → move saved files
      unawaited(checkForPlayUpdate(onDownloaded: _offerRestart));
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
      if (!done || was != false) return;
      // The quick actions are on by default (round 9 #25): once the consent form is done, never on top of it, the
      // notification permission is asked for the first time.
      unawaited(_initAds().catchError((_) {}).whenComplete(_syncQuickActions));
    });
  }

  bool _adsStarted = false;
  bool _introDone = false;

  /// The first frame shows only the intro (opaque, the splash colour); the screens mount in the next one, under it.
  /// Building, laying out and rasterising the home screen nobody can see yet cost the cold start ~100 ms (round 23).
  bool _firstFrame = false;

  /// UMP consent, then the Mobile Ads SDK, then preload (interstitial + rewarded) so a safe transition never
  /// waits on the network. Premium users never load the SDK.
  Future<void> _initAds() async {
    if (_adsStarted) return;
    _adsStarted = true;
    // Wait for the cached entitlement (it loads asynchronously), then ask the one Pro gate (Play, account, QA flavor):
    // a Pro user never sees the consent form or ads. Listened to meanwhile: a read alone leaves a provider nobody
    // listens to paused (Riverpod 3), and its future never completes (QA flows that override the Pro gate itself).
    final entitlement = ref.listenManual(entitlementProvider, (_, _) {});
    try {
      await ref.read(entitlementProvider.future).catchError((_) => Entitlement.free);
    } finally {
      entitlement.close();
    }
    // Pro can also come from the signed-in account (a server check, not cached): wait for it a little, so such a
    // user on a new device never sees the consent form or an ad first.
    if (ref.read(authServiceProvider) is AuthSignedIn) {
      final account = ref.listenManual(accountSyncProvider, (_, _) {});
      try {
        await ref.read(accountSyncProvider.future).timeout(const Duration(seconds: 5)).catchError((_) => null);
      } finally {
        account.close();
      }
    }
    if (ref.read(isPremiumProvider)) {
      _adsStarted = false;
      return;
    }
    adsLog('initializing consent + Mobile Ads SDK');
    unawaited(ref.read(consentServiceProvider).gatherAndInitialize().then((_) => ref.read(adProviderProvider).preload()).catchError((Object e) => adsLog('init failed: ${e.runtimeType}')));
  }

  /// "Open with PDF NOVA": import into the library (dedup by being a fresh copy) and open in the viewer. A Word / Excel /
  /// PowerPoint / text file (round 20) is converted on the phone first, behind a progress dialog; opening a file is
  /// reading, so no Free operation is used.
  Future<void> _openIncoming(String path) async {
    final ctx = rootNavigatorKey.currentContext;
    try {
      if (incomingFailure(path) case final f?) throw f;
      final repo = ref.read(documentRepositoryProvider);
      final name = p.basename(path);
      final doc = incomingConvertible.contains(p.extension(path).toLowerCase())
          ? await repo.saveBytes(await _converting(name, incomingToPdf(File(path))), '${p.basenameWithoutExtension(name)}.pdf', sourceType: SourceType.converted)
          : await repo.importFile(File(path));
      try {
        await File(path).delete(); // the library copy is authoritative now
      } on FileSystemException {
        // best effort; cache is purged later
      }
      if (!ref.read(settingsProvider).onboardingDone) {
        openAfterOnboarding = doc.id; // OnboardingScreen opens it when the user is through
        return;
      }
      ref.read(routerProvider).push('/viewer?doc=${doc.id}');
    } catch (e) {
      if (ctx != null && ctx.mounted) showPdfNovaSnack(ctx, failureMessage(ctx.l10n, e));
    }
  }

  /// [work] behind a "Converting…" dialog naming the file, that can't be dismissed (an Office file takes a few seconds).
  Future<T> _converting<T>(String name, Future<T> work) async {
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return work;
    final nav = Navigator.of(ctx, rootNavigator: true);
    var open = true;
    unawaited(
      showDialog<void>(
        context: ctx,
        barrierDismissible: false,
        useRootNavigator: true,
        builder: (d) => PopScope(
          canPop: false,
          child: AlertDialog(
            key: const Key('incomingConverting'),
            title: Text(d.l10n.convertConverting, style: PType.titleMd),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: PType.bodyMd),
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
            ),
          ),
        ),
      ).whenComplete(() => open = false),
    );
    try {
      return await work;
    } finally {
      if (open) nav.pop();
    }
  }

  Future<void> _syncQuickActions() => syncQuickActions(ref);

  /// A Play update finished downloading in the background: the user picks the moment to restart into it.
  void _offerRestart(Future<void> Function() install) {
    final ctx = rootNavigatorKey.currentContext;
    if (ctx != null && ctx.mounted) showPdfNovaSnack(ctx, ctx.l10n.updateReady, actionLabel: ctx.l10n.updateRestart, onAction: () => unawaited(install().catchError((_) {})));
  }

  Future<void> _flushAnalytics() async {
    final v = await PlatformBridge.instance.appVersion().catchError((_) => null);
    await Analytics.flush(version: v == null ? 'unknown' : '${v.name}+${v.code}');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _incoming?.cancel();
    _quickActionTaps?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Only what the app shell shows: any other setting (a learned hint, the reading paper, the TTS rate…) must not
    // rebuild the theme and with it every screen.
    final (accent, themeMode, background, localeCode) = ref.watch(settingsProvider.select((s) => (s.accent, s.themeMode, s.lightBackground, s.localeCode)));
    final (accentCustom, backgroundCustom) = ref.watch(settingsProvider.select((s) => (s.accentCustom, s.lightBackgroundCustom)));
    final customAccent = accentCustom == null ? null : Color(accentCustom);
    final lightOnly = themeMode == ThemeMode.light;
    return MaterialApp.router(
      onGenerateTitle: (ctx) => ctx.l10n.appName,
      debugShowCheckedModeBanner: false,
      // The background choice belongs to the explicit Light theme (Settings shows it only there).
      theme: buildPdfNovaTheme(
        Brightness.light,
        accent: accent,
        customAccent: customAccent,
        background: lightOnly ? background : LightBackground.standard,
        customBackground: lightOnly && backgroundCustom != null ? Color(backgroundCustom) : null,
      ),
      darkTheme: buildPdfNovaTheme(Brightness.dark, accent: accent, customAccent: customAccent),
      themeMode: themeMode,
      locale: localeCode == null ? null : Locale(localeCode),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      routerConfig: ref.watch(routerProvider),
      // The intro video plays once per cold start (this State lives as long as the engine), over the first screen.
      builder: (context, child) => Stack(
        children: [
          if (child != null && (_firstFrame || _introDone)) AppLockGate(child: child),
          if (!_introDone) PdfNovaVideoIntro(onDone: () => setState(() => _introDone = true)),
        ],
      ),
    );
  }
}
