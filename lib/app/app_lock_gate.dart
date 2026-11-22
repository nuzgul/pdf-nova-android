import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design_system/design_system.dart';
import '../core/providers.dart';
import '../core/security/app_lock.dart';
import '../core/services/platform_bridge.dart';
import '../core/utilities/l10n_x.dart';

final appLockAuthProvider = Provider<AppLockAuth>((ref) => DeviceLockAuth());
final lockSupportProvider = FutureProvider.autoDispose<LockSupport>((ref) => ref.watch(appLockAuthProvider).support());

/// Settings → Biometric app lock. While on, PDF NOVA asks for the device's fingerprint / face (or its screen lock)
/// when it opens and when the user comes back after [grace] away; in the meantime nothing of the app shows, not
/// even in the recent-apps thumbnail. Short trips out (the file picker, the camera, sharing) don't lock again.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child, this.grace = const Duration(seconds: 30)});
  final Widget child;
  final Duration grace;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> with WidgetsBindingObserver {
  late bool _locked = ref.read(settingsProvider).appLock;
  bool _covered = false; // in the background: hidden, not (yet) locked
  bool _asking = false;
  DateTime? _leftAt;
  final _away = Stopwatch(); // monotonic: setting the clock back can't shorten the time away

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual(settingsProvider.select((s) => s.appLock), (_, on) => PlatformBridge.instance.hideInRecents(on), fireImmediately: true);
    if (_locked) WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!ref.read(settingsProvider).appLock || _asking) return; // the system prompt itself pauses nothing we care about
    switch (state) {
      // Cover as soon as the app stops being in front: Android takes the recent-apps snapshot then, and Flutter
      // draws no more frames once the app is hidden.
      case AppLifecycleState.inactive:
        if (!_covered) setState(() => _covered = true);
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        if (_leftAt == null) {
          _leftAt = DateTime.now(); // only real time away counts towards the grace period
          _away..reset()..start();
        }
        if (!_covered) setState(() => _covered = true);
      case AppLifecycleState.resumed:
        // Only a real trip away counts (hidden / paused started both clocks). A mere inactive → resumed (notification
        // shade, permission dialog, the system prompt closing) must not read the previous trip's time and lock again.
        final left = _leftAt != null;
        final wall = left ? DateTime.now().difference(_leftAt!) : Duration.zero;
        final ticked = left ? _away.elapsed : Duration.zero;
        final away = wall > ticked ? wall : ticked; // the stopwatch stops in deep sleep, the wall clock doesn't
        _leftAt = null;
        _away
          ..stop()
          ..reset();
        final relock = wall.isNegative || away >= widget.grace;
        setState(() {
          _covered = false;
          if (relock) _locked = true;
        });
        // Ask by itself only when locking now; after a cancelled prompt the lock screen's Unlock button asks, so
        // closing the system prompt doesn't bring it straight back.
        if (relock) _unlock();
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _unlock() async {
    if (_asking || !mounted) return;
    _asking = true;
    final auth = ref.read(appLockAuthProvider), reason = context.l10n.appLockReason;
    // The phone's screen lock was removed after the app lock was turned on: the check can never pass, and every
    // document was out of reach with no explanation (audit 2026-11-21). Settings already shows the lock as off then,
    // and anyone could add a screen lock and pass, so letting the user in gives nothing away. Only on a clear answer:
    // when the platform can't say, the check is asked as before.
    final support = await auth.support().then<LockSupport?>((s) => s, onError: (Object _) => null);
    final noScreenLock = support == LockSupport.unavailable || support == LockSupport.notEnrolled;
    final ok = noScreenLock || await auth.authenticate(reason);
    _asking = false;
    if (ok && mounted) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    final hide = _locked || _covered;
    return Stack(
      children: [
        // Hidden means unreachable too: no tap or screen-reader focus gets through to the app underneath.
        IgnorePointer(
          ignoring: hide,
          child: TickerMode(
            enabled: !hide,
            child: ExcludeSemantics(excluding: hide, child: widget.child),
          ),
        ),
        if (hide) _LockScreen(locked: _locked, onUnlock: _unlock),
      ],
    );
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.locked, required this.onUnlock});
  final bool locked;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return Positioned.fill(
      child: Material(
        color: c.canvas,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(PSpace.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const PdfNovaLogo(height: 56),
                if (locked) ...[
                  const SizedBox(height: PSpace.lg),
                  Text(
                    l.appLockTitle,
                    textAlign: TextAlign.center,
                    style: PType.headlineMd.copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: PSpace.sm),
                  Text(
                    l.appLockBody,
                    textAlign: TextAlign.center,
                    style: PType.bodyMd.copyWith(color: c.textSecondary),
                  ),
                  const SizedBox(height: PSpace.lg),
                  PdfNovaPrimaryButton(label: l.appLockUnlock, icon: Icons.fingerprint_rounded, expand: false, onPressed: onUnlock),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
