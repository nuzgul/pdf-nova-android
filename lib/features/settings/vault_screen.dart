import 'package:barcode/barcode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/app_lock_gate.dart';
import '../../core/auth/auth_service.dart';
import '../../core/design_system/design_system.dart';
import '../../core/security/app_lock.dart';
import '../../core/services/platform_bridge.dart';
import '../../core/utilities/l10n_x.dart';
import '../../core/vault/vault_api.dart';
import '../../core/vault/vault_library.dart';
import '../../core/vault/vault_sync.dart';
import '../../l10n/generated/app_localizations.dart';

/// The vault's state in one or two words (Settings row, status card).
String vaultPhaseLabel(AppLocalizations l, VaultPhase p) => switch (p) {
  VaultPhase.off => l.vaultOff,
  VaultPhase.idle => l.vaultUpToDate,
  VaultPhase.syncing => l.vaultSyncing,
  VaultPhase.offline => l.vaultOffline,
  VaultPhase.error => l.vaultFailed,
  VaultPhase.removed => l.vaultRemoved,
  VaultPhase.signedOut => l.vaultSignedOut,
};

/// PDF NOVA Vault Sync: set up (create a vault or connect with a vault code), live status with progress and
/// retry, devices (remove one), the vault code, and leaving / deleting the vault. Nothing here claims "synced"
/// unless the last run really finished.
class VaultScreen extends ConsumerStatefulWidget {
  const VaultScreen({super.key});
  @override
  ConsumerState<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends ConsumerState<VaultScreen> {
  late final VaultSync _vault = ref.read(vaultSyncProvider);
  final _name = TextEditingController(); // filled in didChangeDependencies (needs the locale)
  final _code = TextEditingController();
  bool _joining = false;
  bool _busy = false;
  String? _codeError;
  Future<List<VaultDevice>>? _devices;
  Future<({int bytes, int maxBytes, int items})>? _usage;

  @override
  void initState() {
    super.initState();
    _vault.status.addListener(_changed);
    if (_vault.configured) _reload();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_name.text.isEmpty) _name.text = _vault.deviceName ?? context.l10n.vaultDeviceNameDefault;
  }

  @override
  void dispose() {
    _vault.status.removeListener(_changed);
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  VaultPhase? _lastPhase;
  void _changed() {
    if (!mounted) return;
    final phase = _vault.status.value.phase;
    // A finished run: refresh the devices and the usage shown.
    if (_lastPhase == VaultPhase.syncing && phase != VaultPhase.syncing && _vault.configured) _reload();
    _lastPhase = phase;
    setState(() {});
  }

  void _reload() {
    if (_vault.status.value.phase == VaultPhase.removed || _vault.status.value.phase == VaultPhase.signedOut) return;
    setState(() {
      _devices = _vault.devices();
      _usage = _vault.usage();
    });
  }

  String _deviceName() => _name.text.trim().isEmpty ? context.l10n.vaultDeviceNameDefault : _name.text.trim();

  Future<void> _run(Future<void> Function() f) async {
    setState(() => _busy = true);
    try {
      await f();
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, _errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _errorText(Object? e) {
    final l = context.l10n;
    if (e is VaultHttpError && e.full) return l.vaultErrorFull;
    if (e is VaultHttpError && e.wrongAccount) return l.vaultWrongAccount;
    if (e is VaultHttpError && e.vaultLimit) return l.vaultLimitReached;
    if (e is VaultHttpError && e.accountRequired) return l.vaultSignInTitle;
    if (e is VaultHttpError && (e.wrongCode || e.notFound)) return l.vaultCodeWrong;
    if (e is FormatException) return l.vaultCodeInvalid;
    return l.errNetworkUnavailable;
  }

  Future<void> _create() => _run(() async {
    final code = await _vault.create(_deviceName());
    if (!mounted) return;
    await _showCode(code, firstTime: true);
    _vault.sync().ignore();
    _reload();
  });

  Future<void> _join() async {
    setState(() => _codeError = null);
    try {
      setState(() => _busy = true);
      await _vault.join(_code.text, _deviceName());
      _vault.sync().ignore();
      _reload();
    } catch (e) {
      if (mounted) setState(() => _codeError = _errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The code is shown only after the device's own lock (when there is one): it opens the vault.
  Future<void> _revealCode() async {
    final auth = ref.read(appLockAuthProvider);
    // A platform error is not "no screen lock": the check is asked (fails closed; it showed the code before).
    final support = await auth.support().then<LockSupport>((s) => s, onError: (Object _) => LockSupport.deviceCredential);
    if (!mounted) return;
    if ((support == LockSupport.biometrics || support == LockSupport.deviceCredential) && !await auth.authenticate(context.l10n.vaultShowCode)) return;
    final code = _vault.vaultCode;
    if (code != null && mounted) await _showCode(code);
  }

  Future<void> _showCode(String code, {bool firstTime = false}) async {
    var saved = !firstTime;
    await showPdfNovaSheet<void>(
      context,
      dismissible: !firstTime, // the code must be kept before the sheet goes (audit 2026-11-21: a swipe skipped it)
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          final l = ctx.l10n;
          final c = ctx.pc;
          return PopScope(
            canPop: saved,
            child: PdfNovaSheetBody(
              icon: Icons.key_rounded,
              title: l.vaultCodeTitle,
              message: l.vaultCodeBody,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
                    child: SelectableText(
                      code,
                      key: const Key('vaultCode'),
                      textAlign: TextAlign.center,
                      style: PType.titleSm.copyWith(fontFamily: 'monospace', letterSpacing: 1.2, color: c.textPrimary, height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(child: _Qr(code)),
                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: () async {
                      await PlatformBridge.instance.copySensitive(code);
                      if (ctx.mounted) showPdfNovaSnack(ctx, l.commonCopied);
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: Text(l.vaultCopyCode),
                  ),
                  if (firstTime)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: saved,
                      onChanged: (v) => set(() => saved = v ?? false),
                      title: Text(l.vaultCodeSaved),
                    ),
                ],
              ),
              primary: PdfNovaPrimaryButton(label: l.commonDone, onPressed: saved ? () => Navigator.pop(ctx) : null),
            ),
          );
        },
      ),
    );
  }

  Future<void> _removeDevice(VaultDevice d) async {
    final l = context.l10n;
    if (!await showPdfNovaConfirm(context, title: l.vaultRemoveDevice, message: l.vaultRemoveDeviceBody(d.name), confirmLabel: l.vaultRemoveDevice, destructive: true)) return;
    await _run(() async {
      await _vault.revoke(d.id);
      _reload();
    });
  }

  Future<void> _turnOff() async {
    final l = context.l10n;
    if (!await showPdfNovaConfirm(context, title: l.vaultTurnOff, message: l.vaultTurnOffBody, confirmLabel: l.vaultTurnOff, destructive: true)) return;
    await _run(_vault.turnOff);
  }

  Future<void> _destroy() async {
    final l = context.l10n;
    if (!await showPdfNovaConfirm(context, title: l.vaultDelete, message: l.vaultDeleteBody, confirmLabel: l.commonDelete, destructive: true)) return;
    await _run(_vault.destroy);
  }

  String _when(DateTime t) {
    final now = DateTime.now();
    final tag = Localizations.localeOf(context).toLanguageTag();
    final time = DateFormat.Hm(tag).format(t);
    return t.year == now.year && t.month == now.month && t.day == now.day ? time : '${DateFormat.MMMd(tag).format(t)}, $time';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final st = _vault.status.value;
    final auth = ref.watch(authServiceProvider);
    // Signed in again: the devices / usage can be read now.
    ref.listen(authServiceProvider, (prev, next) {
      if (next is AuthSignedIn && prev is! AuthSignedIn && _vault.configured) _reload();
    });
    final needsSignIn = _vault.needsAccount && auth is! AuthSignedIn;
    return Scaffold(
      appBar: PdfNovaFlowHeader(title: l.vaultTitle),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 40),
        children: [
          _statusCard(context, st, needsSignIn: needsSignIn),
          const SizedBox(height: 12),
          if (!_vault.available)
            PdfNovaNoteCard(title: l.vaultTitle, body: l.vaultNotAvailable, icon: Icons.cloud_off_outlined, tone: TagTone.warning)
          else if (needsSignIn)
            ..._signIn(context, auth)
          else if (_vault.paused && !_vault.configured)
            PdfNovaNoteCard(key: const Key('vaultOfflineMode'), title: l.vaultOffline, body: l.vaultPausedOffline, icon: Icons.wifi_off_rounded, tone: TagTone.warning)
          else if (!_vault.configured || st.phase == VaultPhase.removed)
            ..._setup(context, st)
          else
            ..._manage(context, st),
          const SizedBox(height: 16),
          StitchSectionLabel(l.infoWhat),
          StitchCard(
            children: [
              for (final (icon, t) in [
                (Icons.devices_rounded, l.vaultWhat1),
                (Icons.lock_outline_rounded, l.vaultWhat2),
                (Icons.key_rounded, l.vaultWhat3),
                (Icons.call_split_rounded, l.vaultConflictNote),
              ])
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, size: 20, color: c.brandInk),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(t, style: PType.bodySm.copyWith(color: c.textPrimary)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Vault Sync runs on the PDF NOVA account: signed out (or accounts not set up in this build) it offers sign-in
  /// only; a vault already set up here can still be turned off on this device (its documents stay).
  List<Widget> _signIn(BuildContext context, AuthState auth) {
    final l = context.l10n;
    return [
      if (auth is AuthConfigurationRequired)
        PdfNovaNoteCard(key: const Key('vaultAccountConfig'), icon: Icons.manage_accounts_outlined, title: l.accountConfigRequired, body: l.accountConfigRequiredBody)
      else ...[
        PdfNovaNoteCard(key: const Key('vaultSignIn'), icon: Icons.account_circle_outlined, title: l.vaultSignInTitle, body: l.vaultSignInBody),
        const SizedBox(height: 8),
        PdfNovaPrimaryButton(key: const Key('vaultSignInButton'), label: l.accountSignIn, icon: Icons.login_rounded, onPressed: () => context.push('/account/sign-in')),
      ],
      if (_vault.configured) ...[
        const SizedBox(height: 12),
        StitchCard(
          children: [StitchRow(icon: Icons.logout_rounded, title: l.vaultTurnOff, subtitle: l.vaultTurnOffBody, onTap: _busy ? null : _turnOff)],
        ),
      ],
    ];
  }

  Widget _statusCard(BuildContext context, VaultStatus st, {required bool needsSignIn}) {
    final l = context.l10n;
    final c = context.pc;
    final (icon, color, title) = switch (st.phase) {
      VaultPhase.off => (Icons.cloud_off_outlined, c.textSecondary, l.vaultOff),
      VaultPhase.idle => (Icons.cloud_done_outlined, c.successOn, l.vaultUpToDate),
      VaultPhase.syncing => (Icons.cloud_sync_outlined, c.brandStrong, l.vaultSyncing),
      VaultPhase.offline => (Icons.wifi_off_rounded, c.warningOn, l.vaultOffline),
      VaultPhase.error => (Icons.error_outline_rounded, c.error, l.vaultFailed),
      VaultPhase.removed => (Icons.no_accounts_outlined, c.error, l.vaultRemoved),
      VaultPhase.signedOut => (Icons.account_circle_outlined, c.warningOn, l.vaultSignedOut),
    };
    final lines = <String>[
      if (st.phase == VaultPhase.syncing && st.totalBytes > 0) l.vaultProgress(formatBytes(st.doneBytes), formatBytes(st.totalBytes)),
      if (st.phase == VaultPhase.syncing && st.current != null) st.current!,
      if (st.enabled && st.phase != VaultPhase.syncing) st.lastSync == null ? l.vaultNever : l.vaultLastSync(_when(st.lastSync!)),
      if (st.phase == VaultPhase.offline && _vault.paused) l.vaultPausedOffline,
      if (st.pending > 0 && st.phase != VaultPhase.syncing) l.vaultPending(st.pending),
      if (st.conflicts > 0) l.vaultConflicts(st.conflicts),
      if (st.skipped > 0) l.vaultSkipped(st.skipped),
      if (st.phase == VaultPhase.error) _errorText(st.error),
      if (st.phase == VaultPhase.removed) l.vaultRemovedBody,
    ];
    return Container(
      key: const Key('vaultStatus'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(PRadius.card)),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.vaultTitle, style: PType.labelMd.copyWith(color: c.textSecondary)),
                    Text(title, style: PType.titleMd.copyWith(color: c.textPrimary)),
                  ],
                ),
              ),
              if (_vault.configured && st.phase != VaultPhase.removed && !needsSignIn)
                StitchSmallButton(
                  key: const Key('vaultSyncNow'),
                  label: st.phase == VaultPhase.error || st.phase == VaultPhase.offline ? l.commonRetry : l.vaultSyncNow,
                  icon: Icons.sync_rounded,
                  onPressed: st.phase == VaultPhase.syncing ? null : () => _vault.sync().ignore(),
                ),
            ],
          ),
          if (st.phase == VaultPhase.syncing) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(value: st.totalBytes > 0 ? (st.doneBytes / st.totalBytes).clamp(0.0, 1.0) : null, minHeight: 5),
            ),
          ],
          for (final t in lines)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(t, style: PType.bodySm.copyWith(color: c.textSecondary)),
            ),
        ],
      ),
    );
  }

  List<Widget> _setup(BuildContext context, VaultStatus st) {
    final l = context.l10n;
    return [
      if (st.phase == VaultPhase.removed) ...[
        PdfNovaPrimaryButton(label: l.vaultSetUpAgain, icon: Icons.restart_alt_rounded, onPressed: _busy ? null : () => _run(() => _vault.turnOff(revoke: false))),
      ] else ...[
        StitchField(
          label: l.vaultDeviceName,
          child: TextField(controller: _name, textInputAction: TextInputAction.done, maxLength: 40),
        ),
        const SizedBox(height: 8),
        if (!_joining) ...[
          PdfNovaPrimaryButton(key: const Key('vaultCreate'), label: l.vaultCreate, icon: Icons.add_moderator_outlined, loading: _busy, onPressed: _busy ? null : _create),
          const SizedBox(height: 8),
          PdfNovaSecondaryButton(key: const Key('vaultJoin'), label: l.vaultConnect, icon: Icons.link_rounded, onPressed: _busy ? null : () => setState(() => _joining = true)),
        ] else ...[
          StitchField(
            label: l.vaultCodeLabel,
            child: TextField(
              key: const Key('vaultCodeField'),
              controller: _code,
              minLines: 2,
              maxLines: 4,
              autocorrect: false,
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(fontFamily: 'monospace'),
              decoration: InputDecoration(hintText: l.vaultCodeHint, errorText: _codeError, errorMaxLines: 3),
            ),
          ),
          const SizedBox(height: 8),
          PdfNovaPrimaryButton(key: const Key('vaultConnect'), label: l.vaultConnectAction, icon: Icons.link_rounded, loading: _busy, onPressed: _busy ? null : _join),
          const SizedBox(height: 8),
          PdfNovaSecondaryButton(label: l.commonCancel, onPressed: () => setState(() => _joining = false)),
        ],
      ],
    ];
  }

  List<Widget> _manage(BuildContext context, VaultStatus st) {
    final l = context.l10n;
    final c = context.pc;
    return [
      FutureBuilder(
        future: _usage,
        builder: (context, snap) {
          final u = snap.data;
          if (u == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.vaultUsage(u.items, formatBytes(u.bytes), formatBytes(u.maxBytes)), style: PType.labelMd.copyWith(color: c.textSecondary)),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(value: u.maxBytes == 0 ? 0 : u.bytes / u.maxBytes, minHeight: 4, backgroundColor: c.surfaceContainer),
                ),
              ],
            ),
          );
        },
      ),
      StitchSectionLabel(l.vaultDevices),
      FutureBuilder(
        future: _devices,
        builder: (context, snap) {
          if (snap.hasError) return Text(_errorText(snap.error), style: PType.bodySm.copyWith(color: c.textSecondary));
          final list = snap.data;
          if (list == null) return const Padding(padding: EdgeInsets.all(12), child: LinearProgressIndicator());
          return StitchCard(
            children: [
              for (final d in list)
                StitchRow(
                  icon: d.current ? Icons.smartphone_rounded : Icons.devices_other_rounded,
                  title: d.name,
                  badge: d.current ? StitchBadge(l.vaultThisDevice, tone: StitchBadgeTone.brand) : null,
                  subtitle: l.vaultLastSeen(_when(d.lastSeen)),
                  trailing: d.current
                      ? null
                      : IconButton(
                          tooltip: l.vaultRemoveDevice,
                          icon: Icon(Icons.person_remove_outlined, color: c.error),
                          onPressed: () => _removeDevice(d),
                        ),
                ),
            ],
          );
        },
      ),
      const SizedBox(height: 12),
      StitchCard(
        children: [
          StitchRow(icon: Icons.key_rounded, title: l.vaultShowCode, trailing: const StitchValue(''), onTap: _revealCode),
          StitchRow(icon: Icons.logout_rounded, title: l.vaultTurnOff, subtitle: l.vaultTurnOffBody, onTap: _busy ? null : _turnOff),
          StitchRow(icon: Icons.delete_forever_outlined, iconColor: c.error, title: l.vaultDelete, subtitle: l.vaultDeleteBody, onTap: _busy ? null : _destroy),
        ],
      ),
    ];
  }
}

/// The vault code as a QR code (scan it with the camera app / Google Lens on the other device, then paste).
class _Qr extends StatelessWidget {
  const _Qr(this.data);
  final String data;

  @override
  Widget build(BuildContext context) => Container(
    color: Colors.white,
    padding: const EdgeInsets.all(8),
    child: CustomPaint(size: const Size.square(168), painter: _QrPainter(data)),
  );
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data);
  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    for (final e in Barcode.qrCode().make(data, width: size.width, height: size.height)) {
      if (e is BarcodeBar && e.black) canvas.drawRect(Rect.fromLTWH(e.left, e.top, e.width, e.height), paint);
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.data != data;
}
