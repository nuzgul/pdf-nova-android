import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:go_router/go_router.dart';

import '../../core/auth/account_api.dart';
import '../../core/auth/auth_service.dart';
import '../../core/cloud/cloud_drives.dart';
import '../../core/design_system/design_system.dart';
import '../../core/utilities/l10n_x.dart';
import '../../core/vault/vault_library.dart';
import 'account_screens.dart';

/// Deletes the PDF NOVA account everywhere it lives: re-authentication, the server rows (entitlement, prefs and the
/// Vault Sync vaults the account owns), the Firebase user (which also revokes its refresh tokens); then this device's
/// account-bound secrets: the vault keys + session and every cloud-drive grant. Documents on the device are never
/// touched. [read] is `ref.read` (widget) or `container.read` (tests).
Future<AuthErrorKind?> deleteAccountEverywhere(T Function<T>(ProviderListenable<T> provider) read, {String? password}) async {
  final api = read(accountApiProvider);
  final err = await read(authServiceProvider.notifier).deleteAccount(password: password, beforeDelete: api.configured ? api.deleteServerData : null);
  if (err != null) return err;
  try {
    await read(vaultSyncProvider).turnOff(revoke: false); // its server rows are already gone
  } catch (_) {}
  final clients = read(cloudClientsProvider);
  for (final d in CloudDrive.values) {
    if (clients[d]?.configured ?? false) {
      try {
        await read(cloudLinksProvider.notifier).disconnect(d);
      } catch (_) {}
    }
  }
  return null;
}

class AccountSecurityScreen extends ConsumerWidget {
  const AccountSecurityScreen({super.key});

  void _snack(BuildContext context, String s) => showPdfNovaSnack(context, s);

  Future<void> _changePassword(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final cur = TextEditingController();
    final next = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.accountChangePassword),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.accountChangePasswordBody),
            TextField(
              key: const Key('account-current-password'),
              controller: cur,
              obscureText: true,
              decoration: InputDecoration(labelText: l.accountCurrentPassword),
            ),
            TextField(
              key: const Key('account-new-password'),
              controller: next,
              obscureText: true,
              decoration: InputDecoration(labelText: l.accountNewPassword, helperText: l.accountPasswordRule),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(MaterialLocalizations.of(c).cancelButtonLabel)),
          PdfNovaPrimaryButton(key: const Key('account-change-password-confirm'), expand: false, label: l.accountChangePassword, onPressed: () => Navigator.pop(c, true)),
        ],
      ),
    );
    // Not disposed here: the dialog still draws its fields while it animates out (they are garbage collected).
    final (current, wanted) = (cur.text, next.text);
    if (ok != true || !context.mounted) return;
    if (wanted.length < 8) return _snack(context, l.accountErrWeakPassword);
    final err = await ref.read(authServiceProvider.notifier).changePassword(currentPassword: current, newPassword: wanted);
    if (context.mounted) _snack(context, err == null ? l.accountPasswordChanged : authErrorText(l, err));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, AccountUser user) async {
    final l = context.l10n;
    final pw = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.accountDelete),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.accountDeleteBody),
            const SizedBox(height: 8),
            Text(l.accountDeleteLocal),
            const SizedBox(height: 8),
            if (user.hasPassword)
              TextField(
                key: const Key('account-delete-password'),
                controller: pw,
                obscureText: true,
                decoration: InputDecoration(labelText: l.accountCurrentPassword),
              )
            else
              Text(l.accountDeleteReauth),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(MaterialLocalizations.of(c).cancelButtonLabel)),
          PdfNovaPrimaryButton(key: const Key('account-delete-confirm'), expand: false, destructive: true, label: l.accountDelete, onPressed: () => Navigator.pop(c, true)),
        ],
      ),
    );
    final password = pw.text;
    if (ok != true || !context.mounted) return;
    final err = await deleteAccountEverywhere(ref.read, password: user.hasPassword ? password : null);
    if (!context.mounted) return;
    _snack(context, err == null ? l.accountDeleted : authErrorText(l, err));
    if (err == null) context.pop();
  }

  Future<void> _editName(BuildContext context, WidgetRef ref, AccountUser user) async {
    final l = context.l10n;
    final name = TextEditingController(text: user.displayName ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.accountEditName),
        content: TextField(
          key: const Key('account-name-field'),
          controller: name,
          autofocus: true,
          maxLength: 60,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: l.accountName),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(MaterialLocalizations.of(c).cancelButtonLabel)),
          PdfNovaPrimaryButton(key: const Key('account-name-save'), expand: false, label: l.commonSave, onPressed: () => Navigator.pop(c, true)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final err = await ref.read(authServiceProvider.notifier).updateDisplayName(name.text);
    if (context.mounted) _snack(context, err == null ? l.accountNameSaved : authErrorText(l, err));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(authServiceProvider);
    final user = state is AuthSignedIn ? state.user : null;
    return Scaffold(
      appBar: PdfNovaFlowHeader(title: l.accountSecurity),
      body: user == null
          ? Center(child: Text(l.accountSignInRequired))
          : ListView(
              padding: const EdgeInsets.all(PSpace.margin),
              children: [
                PdfNovaSettingsGroup(
                  children: [
                    PdfNovaSettingsTile(
                      key: const Key('account-edit-name'),
                      icon: Icons.badge_outlined,
                      title: l.accountEditName,
                      value: user.displayName ?? '',
                      onTap: () => _editName(context, ref, user),
                    ),
                    if (user.hasPassword) ...[
                      PdfNovaSettingsTile(
                        key: const Key('account-change-password'),
                        icon: Icons.password_rounded,
                        title: l.accountChangePassword,
                        subtitle: l.accountChangePasswordBody,
                        onTap: () => _changePassword(context, ref),
                      ),
                      PdfNovaSettingsTile(
                        key: const Key('account-send-reset'),
                        icon: Icons.mark_email_read_outlined,
                        title: l.accountSendReset,
                        onTap: () async {
                          final err = await ref.read(authServiceProvider.notifier).sendPasswordReset(user.email!);
                          if (context.mounted) _snack(context, err == null ? l.accountResetSent(user.email!) : authErrorText(l, err));
                        },
                      ),
                    ],
                    PdfNovaSettingsTile(
                      key: const Key('account-delete'),
                      icon: Icons.delete_forever_outlined,
                      iconColor: context.pc.error,
                      title: l.accountDelete,
                      onTap: () => _delete(context, ref, user),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
