import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_service.dart';
import '../../core/design_system/design_system.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import 'brand_marks.dart';

String authErrorText(AppLocalizations l, AuthErrorKind k) => switch (k) {
  AuthErrorKind.wrongPassword => l.accountErrWrongPassword,
  AuthErrorKind.emailInUse => l.accountErrEmailInUse,
  AuthErrorKind.weakPassword => l.accountErrWeakPassword,
  AuthErrorKind.invalidEmail => l.accountErrInvalidEmail,
  AuthErrorKind.network => l.accountErrNetwork,
  AuthErrorKind.cancelled => l.accountErrCancelled,
  AuthErrorKind.expired => l.accountErrExpired,
  AuthErrorKind.notEnabled => l.accountErrNotEnabled,
  AuthErrorKind.differentProvider => l.accountErrDifferentProvider,
  AuthErrorKind.tooManyRequests => l.accountErrTooMany,
  AuthErrorKind.configurationRequired => l.accountConfigRequired,
  AuthErrorKind.unknown => l.accountErrUnknown,
};

final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Sign in (create == false) or create an account (create == true).
class AccountAuthScreen extends ConsumerStatefulWidget {
  const AccountAuthScreen({super.key, required this.create});
  final bool create;

  @override
  ConsumerState<AccountAuthScreen> createState() => _AccountAuthScreenState();
}

class _AccountAuthScreenState extends ConsumerState<AccountAuthScreen> {
  bool _emailOpen = false;
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _obscure = true;
  AuthErrorKind? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _done(AuthErrorKind? err, {String? success}) async {
    if (!mounted) return;
    setState(() => _error = err);
    if (err != null) return;
    if (success != null) showPdfNovaSnack(context, success);
    context.pop();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final auth = ref.read(authServiceProvider.notifier);
    final l = context.l10n;
    if (widget.create) {
      await _done(
        await auth.createAccount(email: _email.text, password: _password.text, displayName: _name.text),
        success: l.accountCreated,
      );
    } else {
      await _done(await auth.signIn(email: _email.text, password: _password.text));
    }
  }

  Future<void> _forgot() async {
    final l = context.l10n;
    final email = _email.text.trim();
    if (!_emailRe.hasMatch(email)) {
      setState(() => _error = AuthErrorKind.invalidEmail);
      return;
    }
    final err = await ref.read(authServiceProvider.notifier).sendPasswordReset(email);
    if (!mounted) return;
    setState(() => _error = err);
    if (err == null) showPdfNovaSnack(context, l.accountResetSent(email));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = ref.watch(authServiceProvider);
    final auth = ref.read(authServiceProvider.notifier);
    final busy = state is AuthSigningIn;
    final c = context.pc;
    // Always the three providers (owner #20): a flow this build can't run (no ids / provider off) says
    // "Configuration required" on tap, never a fake success. Yahoo = e-mail + password, no Yahoo button.
    Widget provider(String id, String label, BrandMark mark, Future<AuthErrorKind?> Function()? flow) => _SocialButton(
      key: Key('account-$id'),
      label: label,
      mark: mark,
      onTap: busy ? null : () async => flow == null ? setState(() => _error = AuthErrorKind.configurationRequired) : _done(await flow()),
    );
    final social = [
      provider('google', l.accountContinueGoogle, BrandMark.google, auth.googleAvailable ? auth.signInWithGoogle : null),
      provider('facebook', l.accountContinueFacebook, BrandMark.facebook, auth.facebookAvailable ? auth.signInWithFacebook : null),
      provider('microsoft', l.accountContinueMicrosoft, BrandMark.microsoft, auth.microsoftAvailable ? auth.signInWithMicrosoft : null),
    ];
    // Providers first, then OR, then e-mail behind its own "Continue with Email" (no provider mark beside the form).
    return Scaffold(
      appBar: PdfNovaFlowHeader(title: widget.create ? l.accountCreate : l.accountSignIn),
      body: state is AuthConfigurationRequired
          ? _ConfigRequired(l: l)
          : SafeArea(
              child: Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    Text(l.accountOptionalBody, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                    const SizedBox(height: 20),
                    for (final b in social) Padding(padding: const EdgeInsets.only(bottom: 10), child: b),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(l.accountOr.toUpperCase(), style: PType.bodySm.copyWith(color: c.textSecondary)),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (!_emailOpen)
                      PdfNovaSecondaryButton(
                        key: const Key('account-continue-email'),
                        label: l.accountContinueEmail,
                        icon: Icons.mail_outline_rounded,
                        onPressed: busy ? null : () => setState(() => _emailOpen = true),
                      ),
                    if (_emailOpen && widget.create) ...[
                      TextFormField(
                        key: const Key('account-name'),
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        decoration: InputDecoration(labelText: l.accountName),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_emailOpen) ...[
                    TextFormField(
                      key: const Key('account-email'),
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: InputDecoration(labelText: l.accountEmail),
                      validator: (v) => _emailRe.hasMatch(v?.trim() ?? '') ? null : l.accountEmailInvalidField,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('account-password'),
                      controller: _password,
                      obscureText: _obscure,
                      autofillHints: [widget.create ? AutofillHints.newPassword : AutofillHints.password],
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: l.accountPassword,
                        helperText: widget.create ? l.accountPasswordRule : null,
                        suffixIcon: IconButton(
                          tooltip: l.accountShowPassword,
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (v) => (v ?? '').length >= (widget.create ? 8 : 1) ? null : l.accountPasswordRule,
                    ),
                    if (!widget.create)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(key: const Key('account-forgot'), onPressed: busy ? null : _forgot, child: Text(l.accountForgotPassword)),
                      ),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        authErrorText(l, _error!),
                        key: const Key('account-error'),
                        style: PType.bodyMd.copyWith(color: c.error),
                      ),
                    ],
                    const SizedBox(height: 16),
                    PdfNovaPrimaryButton(key: const Key('account-submit'), label: widget.create ? l.accountCreate : l.accountSignIn, loading: busy, onPressed: _submit),
                    ],
                    if (!_emailOpen && _error != null) ...[
                      const SizedBox(height: 8),
                      Text(authErrorText(l, _error!), key: const Key('account-error'), style: PType.bodyMd.copyWith(color: c.error)),
                    ],
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: busy ? null : () => context.pushReplacement(widget.create ? '/account/sign-in' : '/account/create'),
                      child: Text(widget.create ? l.accountHaveAccount : l.accountNoAccount),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// One provider per row with its official mark (Google / Facebook / Microsoft branding: mark + "Continue with …").
class _SocialButton extends StatelessWidget {
  const _SocialButton({super.key, required this.label, required this.mark, required this.onTap});
  final String label;
  final BrandMark mark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: c.outline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          foregroundColor: c.textPrimary,
        ),
        child: Row(
          children: [
            BrandMarkIcon(mark),
            Expanded(child: Text(label, textAlign: TextAlign.center, style: PType.labelMd.copyWith(fontWeight: FontWeight.w600))),
            const SizedBox(width: 20),
          ],
        ),
      ),
    );
  }
}

class _ConfigRequired extends StatelessWidget {
  const _ConfigRequired({required this.l});
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [PdfNovaNoteCard(key: const Key('account-config-required'), icon: Icons.manage_accounts_outlined, title: l.accountConfigRequired, body: l.accountConfigRequiredBody)],
    ),
  );
}
