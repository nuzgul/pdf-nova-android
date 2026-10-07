import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/account_sync.dart';
import '../../core/auth/auth_service.dart';
import '../../core/config/app_config.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../account/account_screens.dart' show authErrorText;

/// "Your PDF NOVA": plan, remaining free operations and the optional account (docs/ACCOUNTS.md). Signed out it
/// offers Sign in / Create account / Continue without account; local tools never need an account.
Future<void> showProfileSheet(BuildContext context, WidgetRef ref) {
  return showPdfNovaSheet<void>(context, builder: (ctx) => const ProfileSheet());
}

class ProfileSheet extends ConsumerWidget {
  const ProfileSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.pc;
    final premium = ref.watch(isPremiumProvider);
    final credits = ref.watch(creditsProvider).value?.credits ?? AppConfig.freeCreditsOnInstall;
    final auth = ref.watch(authServiceProvider);
    void go(String route) {
      Navigator.pop(context);
      context.push(route);
    }

    final planCard = PdfNovaCard(
      child: Row(
        children: [
          const PdfNovaBrandMark(size: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(premium ? l.profilePlanPremium : l.profilePlanFree, style: PType.titleMd.copyWith(color: c.textPrimary)),
                    ),
                    if (premium) ...[const SizedBox(width: 8), const PdfNovaPremiumBadge()],
                  ],
                ),
                const SizedBox(height: 2),
                Text(premium ? l.settingsPremiumActive : l.profileCredits(credits), style: PType.bodySm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
    final upgrade = premium ? null : PdfNovaPrimaryButton(key: const Key('profile-upgrade'), label: l.settingsUpgrade, icon: Icons.workspace_premium_outlined, onPressed: () => go('/premium'));
    final privacy = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.verified_user_outlined, color: c.success, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(l.profileNoAccount, style: PType.bodyMd.copyWith(color: c.textSecondary)),
        ),
      ],
    );

    return switch (auth) {
      AuthSignedIn(:final user) => PdfNovaSheetBody(
        title: l.profileTitle,
        child: _SignedIn(user: user, premium: premium, go: go),
        secondary: PdfNovaSecondaryButton(label: l.commonClose, onPressed: () => Navigator.pop(context)),
      ),
      AuthConfigurationRequired() => PdfNovaSheetBody(
        title: l.profileTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            planCard,
            const SizedBox(height: PSpace.md),
            PdfNovaNoteCard(key: const Key('account-config-required'), icon: Icons.manage_accounts_outlined, title: l.accountConfigRequired, body: l.accountConfigRequiredBody),
            const SizedBox(height: PSpace.md),
            privacy,
          ],
        ),
        primary: upgrade,
        secondary: PdfNovaSecondaryButton(label: l.commonClose, onPressed: () => Navigator.pop(context)),
      ),
      _ => PdfNovaSheetBody(
        title: l.profileTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            planCard,
            if (upgrade != null) ...[const SizedBox(height: PSpace.sm), upgrade],
            const SizedBox(height: PSpace.md),
            Text(l.accountTitle, style: PType.titleMd.copyWith(color: c.textPrimary)),
            const SizedBox(height: 4),
            Text(l.accountOptionalBody, style: PType.bodyMd.copyWith(color: c.textSecondary)),
            if (auth case AuthError(:final kind)) ...[
              const SizedBox(height: PSpace.sm),
              Text(
                authErrorText(l, kind),
                key: const Key('account-error'),
                style: PType.bodyMd.copyWith(color: c.error),
              ),
            ],
            if (auth is AuthSigningIn) ...[
              const SizedBox(height: PSpace.md),
              Row(
                key: const Key('account-signing-in'),
                children: [
                  SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: c.brand)),
                  const SizedBox(width: 10),
                  Text(l.accountSigningIn, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                ],
              ),
            ],
          ],
        ),
        primary: PdfNovaPrimaryButton(key: const Key('account-sign-in'), label: l.accountSignIn, icon: Icons.login_rounded, onPressed: auth is AuthSigningIn ? null : () => go('/account/sign-in')),
        secondary: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PdfNovaSecondaryButton(key: const Key('account-create'), label: l.accountCreate, onPressed: auth is AuthSigningIn ? null : () => go('/account/create')),
            const SizedBox(height: PSpace.xs),
            TextButton(
              key: const Key('account-continue-without'),
              onPressed: () {
                ref.read(authServiceProvider.notifier).clearError();
                Navigator.pop(context);
              },
              child: Text(l.accountContinueWithout),
            ),
          ],
        ),
      ),
    };
  }
}

class _SignedIn extends ConsumerWidget {
  const _SignedIn({required this.user, required this.premium, required this.go});
  final AccountUser user;
  final bool premium;
  final void Function(String route) go;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.pc;
    final remote = ref.watch(accountSyncProvider);
    final localPro = ref.watch(entitlementProvider).value?.isPremium ?? false;
    final fromAccount = premium && !localPro && !AppConfig.qaPro && (remote.value?.serverPro ?? false);
    final name = user.displayName?.trim().isNotEmpty ?? false ? user.displayName!.trim() : (user.email ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PdfNovaCard(
          key: const Key('account-profile'),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: c.brandStrong, shape: BoxShape.circle),
                child: Text(user.initials, style: PType.titleMd.copyWith(color: c.brandOn)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PType.titleMd.copyWith(color: c.textPrimary),
                    ),
                    if (user.email != null && user.email != name)
                      Text(
                        user.email!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PType.bodySm.copyWith(color: c.textSecondary),
                      ),
                    if (user.hasPassword && !user.emailVerified)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            InkWell(
                              key: const Key('account-resend-verification'),
                              onTap: () async {
                                final auth = ref.read(authServiceProvider.notifier);
                                final wait = auth.resendVerificationWait;
                                if (wait > 0) return showPdfNovaSnack(context, l.accountResendWait(wait));
                                final err = await auth.resendVerification();
                                if (context.mounted) showPdfNovaSnack(context, err == null ? l.accountVerificationSent : authErrorText(l, err));
                              },
                              child: Text('${l.accountEmailUnverified} · ${l.accountResendVerification}', style: PType.bodySm.copyWith(color: c.warning)),
                            ),
                            InkWell(
                              key: const Key('account-refresh-verification'),
                              onTap: () async {
                                final ok = await ref.read(authServiceProvider.notifier).refreshVerification();
                                if (context.mounted) showPdfNovaSnack(context, ok ? l.accountNowVerified : l.accountStillUnverified);
                              },
                              child: Text(l.accountCheckVerification, style: PType.bodySm.copyWith(color: c.brand)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (remote.hasError) ...[
          const SizedBox(height: PSpace.sm),
          Text(
            l.accountServerUnreachable,
            key: const Key('account-server-unreachable'),
            style: PType.bodySm.copyWith(color: c.textSecondary),
          ),
        ],
        const SizedBox(height: PSpace.md),
        PdfNovaSettingsGroup(
          children: [
            PdfNovaSettingsTile(
              key: const Key('account-subscription'),
              icon: Icons.workspace_premium_outlined,
              title: l.accountSubscription,
              subtitle: fromAccount ? l.accountProFromAccount : null,
              value: premium ? l.accountPlanPro : l.accountPlanFree,
              trailing: Text(l.accountManage, style: PType.labelLg.copyWith(color: c.brand)),
              onTap: () => go('/premium'),
            ),
            PdfNovaSettingsTile(key: const Key('account-cloud'), icon: Icons.cloud_outlined, title: l.accountCloudDrives, onTap: () => go('/cloud')),
            PdfNovaSettingsTile(key: const Key('account-sync'), icon: Icons.sync_rounded, title: l.accountSync, subtitle: l.accountSyncBody, onTap: () => go('/vault')),
            PdfNovaSettingsTile(key: const Key('account-security'), icon: Icons.shield_outlined, title: l.accountSecurity, onTap: () => go('/account/security')),
            PdfNovaSettingsTile(
              key: const Key('account-sign-out'),
              icon: Icons.logout_rounded,
              iconColor: c.error,
              title: l.accountSignOut,
              onTap: () async {
                final err = await ref.read(authServiceProvider.notifier).signOut();
                if (context.mounted) showPdfNovaSnack(context, err == null ? l.accountSignedOut : authErrorText(l, err));
              },
            ),
          ],
        ),
      ],
    );
  }
}
