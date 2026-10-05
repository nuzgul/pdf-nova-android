import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/config/app_config.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/files/output_folders.dart';
import '../../core/providers.dart';
import '../../core/services/platform_bridge.dart';
import '../../core/settings/app_settings.dart';
import '../../core/utilities/l10n_x.dart';

/// Where [publishSaved] put the visible copies: [shown] to tell the user ("Documents/PDF NOVA/PDF"); [dir] (and the
/// picked folder [tree], if any) to open that folder with [revealSaved].
typedef SavedLocation = ({String shown, String dir, String? tree});

/// Copies freshly saved documents into the user-visible storage, each into its subfolder (Scans, PDF, Word…).
/// Returns the folder they went to, or null when files stay in the app only.
/// The private library copy is always kept and stays authoritative.
Future<SavedLocation?> publishSaved(BuildContext context, WidgetRef ref, List<Document> docs) async {
  var s = ref.read(settingsProvider);
  if (docs.isEmpty || s.saveTarget == SaveTarget.appOnly) return null;
  final bridge = PlatformBridge.instance;
  if (needsFolderPick(s, await bridge.sdkInt())) {
    if (!context.mounted || !await askForSaveFolder(context, ref)) return null;
    s = ref.read(settingsProvider);
  }
  final tree = s.saveTarget == SaveTarget.folder ? s.saveFolderUri : null;
  if (s.saveTarget == SaveTarget.folder && (tree == null || !await bridge.folderAccess(tree))) {
    if (context.mounted) showPdfNovaSnack(context, context.l10n.saveFolderLost(s.saveFolderLabel ?? ''));
    return null;
  }
  SavedLocation? first;
  for (final d in docs) {
    final source = SourceType.values.where((t) => t.name == d.sourceType).firstOrNull ?? SourceType.imported;
    final dir = publishDir(s, outputFolderFor(d.displayName, source));
    final shown = await bridge.publish(d.path, d.displayName, d.mimeType, dir: dir, tree: tree);
    if (shown != null) first ??= (shown: p.posix.dirname(shown), dir: dir, tree: tree);
  }
  if (first != null && s.saveTarget == SaveTarget.documents && s.publishedFolder != AppConfig.storageFolderName) {
    await ref.read(settingsProvider.notifier).update((s) => s.copyWith(publishedFolder: AppConfig.storageFolderName));
  }
  return first;
}

/// "Show in folder": the phone's file manager, opened on the folder the result was saved to. When the phone has no
/// file manager that can open a folder, says where the file is instead.
Future<void> revealSaved(BuildContext context, SavedLocation at) async {
  final opened = await PlatformBridge.instance.revealFolder(shown: at.shown, dir: at.dir, tree: at.tree);
  if (!opened && context.mounted) showPdfNovaSnack(context, context.l10n.showInFolderManual(at.shown));
}

/// Android 9 and older (no permission-free Documents folder): asks once for a folder with the system picker.
/// "Not now" keeps files in the app; Settings → Default save location can change that later.
Future<bool> askForSaveFolder(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final pick = await showPdfNovaSheet<bool>(
    context,
    builder: (ctx) => PdfNovaSheetBody(
      icon: Icons.create_new_folder_outlined,
      title: l.saveFolderAskTitle,
      message: l.saveFolderAskBody(AppConfig.storageFolderName),
      primary: PdfNovaPrimaryButton(label: l.saveFolderChoose, icon: Icons.folder_open_rounded, onPressed: () => Navigator.pop(ctx, true)),
      secondary: PdfNovaSecondaryButton(label: l.saveFolderNotNow, onPressed: () => Navigator.pop(ctx, false)),
    ),
  );
  if (pick == true) return chooseSaveFolder(ref);
  await ref.read(settingsProvider.notifier).update((s) => s.copyWith(saveTarget: SaveTarget.appOnly));
  return false;
}

/// System folder picker → the default save location. False when cancelled.
Future<bool> chooseSaveFolder(WidgetRef ref) async {
  final picked = await PlatformBridge.instance.pickFolder();
  if (picked == null) return false;
  await ref.read(settingsProvider.notifier).update((s) => s.copyWith(saveTarget: SaveTarget.folder, saveFolderUri: () => picked.uri, saveFolderLabel: () => picked.label));
  return true;
}

/// On launch: when the storage folder name changed (rebranding), move what was saved under the old name.
Future<void> migrateStorageFolder(WidgetRef ref) async {
  final s = ref.read(settingsProvider);
  final old = s.publishedFolder;
  if (old == null || old == AppConfig.storageFolderName || s.saveTarget != SaveTarget.documents) return;
  await PlatformBridge.instance.migrateFolder(old, AppConfig.storageFolderName);
  await ref.read(settingsProvider.notifier).update((s) => s.copyWith(publishedFolder: AppConfig.storageFolderName));
}

/// Settings → Default save location: Documents/PDF NOVA (recommended), a folder the user picks, or app only.
Future<void> showSaveLocationSheet(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final s = ref.read(settingsProvider);
  final sdk = await PlatformBridge.instance.sdkInt();
  final oldAndroid = sdk > 0 && sdk < 29; // no Documents option without a picked folder
  if (!context.mounted) return;
  final choice = await showPdfNovaSheet<SaveTarget>(
    context,
    builder: (ctx) {
      final c = ctx.pc;
      Widget option(SaveTarget t, IconData icon, String title, String body) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: s.saveTarget == t ? c.brand : c.textSecondary),
        title: Text(title, style: PType.titleMd.copyWith(color: c.textPrimary)),
        subtitle: Text(body, style: PType.bodySm.copyWith(color: c.textSecondary)),
        trailing: s.saveTarget == t ? Icon(Icons.check_circle_rounded, color: c.brand) : null,
        selected: s.saveTarget == t,
        onTap: () => Navigator.pop(ctx, t),
      );
      return PdfNovaSheetBody(
        icon: Icons.folder_special_outlined,
        title: l.settingsSaveLocation,
        child: Column(
          children: [
            if (!oldAndroid) option(SaveTarget.documents, Icons.folder_rounded, 'Documents/${AppConfig.storageFolderName}', l.settingsSaveLocationDocumentsBody),
            option(
              SaveTarget.folder,
              Icons.drive_folder_upload_outlined,
              s.saveFolderUri != null ? l.settingsSaveLocationChange(s.saveFolderLabel ?? '') : l.settingsSaveLocationPick,
              l.settingsSaveLocationPickBody,
            ),
            option(SaveTarget.appOnly, Icons.phonelink_lock_outlined, l.settingsSaveLocationAppOnly, l.settingsSaveLocationAppOnlyBody),
          ],
        ),
      );
    },
  );
  if (choice == null) return;
  final ctl = ref.read(settingsProvider.notifier);
  switch (choice) {
    case SaveTarget.folder:
      await chooseSaveFolder(ref); // always opens the picker, so the folder can be changed
    case SaveTarget.documents || SaveTarget.appOnly:
      await ctl.update((s) => s.copyWith(saveTarget: choice));
  }
  final now = saveLocationLabel(ref.read(settingsProvider));
  if (context.mounted) showPdfNovaSnack(context, now == null ? l.settingsSaveLocationAppOnly : l.settingsSaveLocationNow(now));
}
