import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cloud/cloud_drives.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cloud/cloud_browser_screen.dart';
import 'document_thumbnail.dart';

String cloudDriveSubtitle(AppLocalizations l, CloudDrive d) => switch (d) {
  CloudDrive.googleDrive => l.cloudSubGoogle,
  CloudDrive.dropbox => l.cloudSubDropbox,
  CloudDrive.oneDrive => l.cloudSubOneDrive,
  CloudDrive.sharePoint => l.cloudSubSharePoint,
};

/// The state line of a drive (SPEC 21).
String cloudPhaseLabel(AppLocalizations l, CloudLink link) => switch (link.phase) {
  CloudPhase.configurationRequired => l.cloudNotConfigured,
  CloudPhase.disconnected => l.cloudConnect,
  CloudPhase.connecting => l.cloudConnecting,
  CloudPhase.connected => l.cloudConnectedAs(link.account ?? ''),
  CloudPhase.syncing => l.cloudSyncing,
  CloudPhase.authExpired => l.cloudAuthExpired,
  CloudPhase.failed => l.cloudFailed,
  CloudPhase.offline => l.cloudOffline,
};

/// Cloud drives are Pro: free users are offered the upgrade. True when the user may go on.
Future<bool> ensureCloudPro(BuildContext context, WidgetRef ref) async {
  if (ref.read(isPremiumProvider)) return true;
  final l = context.l10n;
  final go = await showPdfNovaConfirm(context, title: l.cloudProTitle, message: l.cloudProBody, confirmLabel: l.tplUpgrade, cancelLabel: l.aiConsentNotNow, icon: Icons.workspace_premium_outlined);
  if (go && context.mounted) await context.push('/premium');
  return false;
}

/// One connected drive (asks when several are). None → offers Cloud storage to connect one.
Future<CloudDrive?> pickConnectedDrive(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final links = ref.read(cloudLinksProvider);
  final connected = [
    for (final d in CloudDrive.values)
      if (links[d]!.isConnected) d,
  ];
  if (connected.isEmpty) {
    showPdfNovaSnack(context, l.cloudNoDrives, actionLabel: l.cloudManage, onAction: () => context.push('/cloud'));
    return null;
  }
  if (connected.length == 1) return connected.single;
  return showPdfNovaSheet<CloudDrive>(
    context,
    builder: (ctx) => PdfNovaSheetBody(
      icon: Icons.cloud_outlined,
      title: l.cloudPickDrive,
      child: Column(
        children: [
          for (final d in connected)
            ListTile(
              minTileHeight: 56,
              leading: PdfNovaIconTile(icon: d.icon, color: d.color, size: 36),
              title: Text(d.label),
              subtitle: Text(links[d]!.account ?? ''),
              onTap: () => Navigator.pop(ctx, d),
            ),
        ],
      ),
    ),
  );
}

/// Tapping a drive does what its state offers: connect / reconnect / retry, browse when connected, or explain that
/// this build has no client ID for it. Free users are offered Pro. No account is ever faked.
Future<void> openCloudDrive(BuildContext context, WidgetRef ref, CloudDrive d) async {
  final l = context.l10n;
  if (!await ensureCloudPro(context, ref) || !context.mounted) return;
  final link = ref.read(cloudLinksProvider)[d]!;
  switch (link.phase) {
    case CloudPhase.configurationRequired:
      await showPdfNovaConfirm(context, title: '${d.label} · ${l.cloudNotConfigured}', message: l.cloudNotConfiguredBody(d.label), confirmLabel: l.commonClose, icon: d.icon);
    case CloudPhase.connecting:
      return;
    case CloudPhase.connected || CloudPhase.syncing:
      await context.push('/cloud/browse?drive=${d.name}');
    case CloudPhase.offline when link.account != null:
      await context.push('/cloud/browse?drive=${d.name}');
    case CloudPhase.disconnected || CloudPhase.authExpired || CloudPhase.failed || CloudPhase.offline:
      await connectCloudDrive(context, ref, d);
  }
}

Future<void> connectCloudDrive(BuildContext context, WidgetRef ref, CloudDrive d) async {
  final l = context.l10n;
  try {
    final account = await ref.read(cloudLinksProvider.notifier).connect(d);
    if (context.mounted) showPdfNovaSnack(context, l.cloudConnected(d.label, account));
  } catch (e) {
    if (context.mounted && !(e is CloudException && e.kind == CloudErrorKind.cancelled)) showPdfNovaSnack(context, cloudErrorMessage(l, e));
  }
}

Future<void> disconnectCloudDrive(BuildContext context, WidgetRef ref, CloudDrive d) async {
  final l = context.l10n;
  final ok = await showPdfNovaConfirm(context, title: l.cloudDisconnectTitle(d.label), message: l.cloudDisconnectBody, confirmLabel: l.cloudDisconnect, destructive: true, icon: d.icon);
  if (!ok) return;
  await ref.read(cloudLinksProvider.notifier).disconnect(d);
  if (context.mounted) showPdfNovaSnack(context, l.cloudDisconnected(d.label));
}

/// Cloud storage → Upload a file: a library document, then the drive folder.
Future<void> uploadLibraryFile(BuildContext context, WidgetRef ref, CloudDrive d) async {
  final l = context.l10n;
  final docs = (await ref.read(documentRepositoryProvider).watch().first).take(50).toList();
  if (!context.mounted) return;
  final doc = await showPdfNovaSheet<Document>(
    context,
    builder: (ctx) => PdfNovaSheetBody(
      icon: Icons.cloud_upload_outlined,
      title: l.cloudUploadFromLibrary,
      child: Column(
        children: [
          if (docs.isEmpty) Padding(padding: const EdgeInsets.all(PSpace.md), child: Text(l.filesEmptyTitle)),
          for (final doc in docs)
            ListTile(
              minTileHeight: 56,
              leading: SizedBox(
                width: 36,
                height: 44,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: DocumentThumbnail(doc: doc),
                ),
              ),
              title: Text(doc.displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(formatBytes(doc.sizeBytes)),
              onTap: () => Navigator.pop(ctx, doc),
            ),
        ],
      ),
    ),
  );
  if (doc != null && context.mounted) await saveToCloudDrive(context, ref, doc, drive: d);
}

Color _phaseColor(PdfNovaColors c, CloudPhase p) => switch (p) {
  CloudPhase.connected || CloudPhase.syncing => c.success,
  CloudPhase.authExpired || CloudPhase.failed => c.error,
  CloudPhase.configurationRequired || CloudPhase.offline => c.warning,
  CloudPhase.disconnected || CloudPhase.connecting => c.textTertiary,
};

/// Files → Cloud drives: the four drives as compact cards (PRO pill for free users, the real state for Pro users).
class CloudDrivesSection extends ConsumerWidget {
  const CloudDrivesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final premium = ref.watch(isPremiumProvider);
    final links = ref.watch(cloudLinksProvider);
    return LayoutBuilder(
      builder: (context, box) {
        final cols = box.maxWidth >= 560 ? 4 : 2;
        final w = (box.maxWidth - (cols - 1) * PSpace.gutterSm) / cols;
        return Wrap(
          spacing: PSpace.gutterSm,
          runSpacing: PSpace.gutterSm,
          children: [
            for (final d in CloudDrive.values)
              SizedBox(
                width: w,
                child: _DriveCard(drive: d, status: !premium ? null : cloudPhaseLabel(l, links[d]!), showPro: !premium, onTap: () => openCloudDrive(context, ref, d)),
              ),
          ],
        );
      },
    );
  }
}

class _DriveCard extends StatelessWidget {
  const _DriveCard({required this.drive, required this.status, required this.showPro, required this.onTap});
  final CloudDrive drive;
  final String? status;
  final bool showPro;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return Semantics(
      button: true,
      label: [drive.label, cloudDriveSubtitle(l, drive), if (showPro) 'PRO', ?status].join(', '),
      excludeSemantics: true,
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(PRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(PRadius.card),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(color: drive.color.withValues(alpha: .12), borderRadius: BorderRadius.circular(PRadius.input)),
                      child: Icon(drive.icon, color: drive.color, size: 22),
                    ),
                    const Spacer(),
                    if (showPro) const PdfNovaTierPill(pro: true, label: 'PRO'),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  drive.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PType.labelLg.copyWith(fontWeight: FontWeight.w700, color: c.textPrimary),
                ),
                Text(
                  status ?? cloudDriveSubtitle(l, drive),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: PType.labelSm.copyWith(color: c.textTertiary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Stitch "Cloud Storage": what drives do, each provider with its real state and actions, the Pro offer for free users.
class CloudStorageScreen extends ConsumerWidget {
  const CloudStorageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.pc;
    final premium = ref.watch(isPremiumProvider);
    final links = ref.watch(cloudLinksProvider);
    return Scaffold(
      appBar: PdfNovaFlowHeader(title: l.cloudTitle),
      body: ListView(
        padding: const EdgeInsets.all(PSpace.margin),
        children: [
          Container(
            padding: const EdgeInsets.all(PSpace.md),
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.brandStrong, c.brandDeep]),
              borderRadius: BorderRadius.circular(PRadius.card),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PdfNovaTierPill(pro: true, label: 'PRO'),
                const SizedBox(height: 10),
                Text(l.cloudHeroTitle, style: PType.headlineSm.copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Text(l.cloudHeroBody, style: PType.bodyMd.copyWith(color: Colors.white.withValues(alpha: .9))),
              ],
            ),
          ),
          PdfNovaCapsLabel(l.cloudProviders),
          for (final d in CloudDrive.values) ...[
            if (premium)
              _DriveTile(drive: d, link: links[d]!)
            else
              PdfNovaChoiceCard(
                title: d.label,
                subtitle: cloudDriveSubtitle(l, d),
                icon: d.icon,
                selected: false,
                trailingIcon: Icons.workspace_premium_outlined,
                onTap: () => openCloudDrive(context, ref, d),
              ),
            const SizedBox(height: PSpace.sm),
          ],
          const SizedBox(height: PSpace.sm),
          PdfNovaNoteCard(icon: Icons.phonelink_lock_outlined, title: l.cloudLocalFirst, body: l.cloudLocalFirstBody, tone: TagTone.success),
          if (!premium) ...[const SizedBox(height: PSpace.lg), PdfNovaPrimaryButton(label: l.tplUpgrade, icon: Icons.workspace_premium_outlined, onPressed: () => context.push('/premium'))],
        ],
      ),
    );
  }
}

/// A Pro user's drive: state line (Connect / Connecting… / Connected · account / Syncing… / Authentication expired /
/// Connection failed / Offline / Configuration required) and the actions that state allows.
class _DriveTile extends ConsumerWidget {
  const _DriveTile({required this.drive, required this.link});
  final CloudDrive drive;
  final CloudLink link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.pc;
    final busy = link.phase == CloudPhase.connecting || link.phase == CloudPhase.syncing;
    Widget action(String label, IconData icon, VoidCallback? onTap, {Key? key, bool primary = false}) => primary
        ? FilledButton.icon(key: key, onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label))
        : OutlinedButton.icon(key: key, onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label));
    final actions = <Widget>[
      ...switch (link.phase) {
        CloudPhase.configurationRequired => [action(l.cloudLearnMore, Icons.info_outline_rounded, () => openCloudDrive(context, ref, drive))],
        CloudPhase.disconnected => [action(l.cloudConnect, Icons.link_rounded, () => connectCloudDrive(context, ref, drive), key: Key('cloudConnect_${drive.name}'), primary: true)],
        CloudPhase.connecting => const <Widget>[],
        CloudPhase.authExpired => [action(l.cloudReconnect, Icons.refresh_rounded, () => connectCloudDrive(context, ref, drive), key: Key('cloudReconnect_${drive.name}'), primary: true)],
        CloudPhase.failed || CloudPhase.offline when link.account == null => [
          action(l.commonRetry, Icons.refresh_rounded, () => connectCloudDrive(context, ref, drive), key: Key('cloudRetry_${drive.name}'), primary: true),
        ],
        CloudPhase.connected || CloudPhase.syncing || CloudPhase.failed || CloudPhase.offline => [
          action(l.cloudBrowse, Icons.folder_open_rounded, busy ? null : () => context.push('/cloud/browse?drive=${drive.name}'), key: Key('cloudBrowse_${drive.name}'), primary: true),
          action(l.cloudUploadFromLibrary, Icons.cloud_upload_outlined, busy ? null : () => uploadLibraryFile(context, ref, drive)),
        ],
      },
      if (link.account != null || link.phase == CloudPhase.authExpired)
        action(l.cloudDisconnect, Icons.link_off_rounded, busy ? null : () => disconnectCloudDrive(context, ref, drive), key: Key('cloudDisconnect_${drive.name}')),
    ];
    final status = link.phase == CloudPhase.disconnected ? cloudDriveSubtitle(l, drive) : cloudPhaseLabel(l, link);
    return Container(
      key: Key('cloudDrive_${drive.name}'),
      padding: const EdgeInsets.all(12),
      decoration: PdfNovaSurface.of(c),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PdfNovaIconTile(icon: drive.icon, color: drive.color, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(drive.label, style: PType.titleMd.copyWith(color: c.textPrimary)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (busy)
                          const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2))
                        else
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(color: _phaseColor(c, link.phase), shape: BoxShape.circle),
                          ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            status,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: PType.labelMd.copyWith(color: c.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (actions.isNotEmpty) ...[const SizedBox(height: 10), Wrap(spacing: 8, runSpacing: 8, children: actions)],
        ],
      ),
    );
  }
}
