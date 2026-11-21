import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/pdf/pdf_ops.dart' show passwordOnce;
import '../../core/utilities/l10n_x.dart';

/// Asks for a PDF password and verifies it with PDFium before returning it. The password lives only in
/// memory for the current screen; it is never stored or logged. No guessing/bypass is attempted.
Future<String?> askPdfPassword(BuildContext context, String path, {String? title}) async {
  // Only an owner password (copying / printing restricted: bank statements, e-books): the file opens without one,
  // so there is nothing to ask. The library marks such a file as encrypted, and the sheet refuses an empty
  // password, so it could not be opened anywhere (audit 2026-11-21).
  if (await opensWithoutPassword(path)) return '';
  if (!context.mounted) return null;
  return showPdfNovaSheet<String>(
    context,
    builder: (_) => _PasswordSheet(path: path, title: title),
  );
}

/// Whether PDFium opens [path] with the empty user password. False for a file that needs one and for an unreadable
/// file (the sheet then says which).
Future<bool> opensWithoutPassword(String path) async {
  PdfDocument? doc;
  try {
    doc = await PdfDocument.openFile(path, passwordProvider: () => null, firstAttemptByEmptyPassword: true);
    return true;
  } catch (_) {
    return false;
  } finally {
    await doc?.dispose();
  }
}

class _PasswordSheet extends StatefulWidget {
  const _PasswordSheet({required this.path, this.title});
  final String path;
  final String? title;
  @override
  State<_PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends State<_PasswordSheet> {
  final _ctrl = TextEditingController();
  bool _obscure = true;
  bool _checking = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final pw = _ctrl.text;
    if (pw.isEmpty) return;
    setState(() {
      _checking = true;
      _error = null;
    });
    PdfDocument? doc;
    try {
      // passwordOnce: `() => pw` made pdfrx retry a wrong password forever (endless "checking" on Android).
      doc = await PdfDocument.openFile(widget.path, passwordProvider: passwordOnce(pw), firstAttemptByEmptyPassword: false);
      if (mounted) Navigator.pop(context, pw);
    } on PdfPasswordException {
      if (mounted) setState(() => _error = context.l10n.errIncorrectPassword);
    } catch (e) {
      if (mounted) setState(() => _error = failureMessage(context.l10n, e));
    } finally {
      await doc?.dispose();
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return PdfNovaSheetBody(
      icon: Icons.lock_outline_rounded,
      title: widget.title ?? l.passwordTitle,
      message: l.passwordBody,
      child: TextField(
        controller: _ctrl,
        autofocus: true,
        obscureText: _obscure,
        enableSuggestions: false,
        autocorrect: false,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          hintText: l.passwordHint,
          errorText: _error,
          suffixIcon: IconButton(
            tooltip: _obscure ? l.passwordShow : l.passwordHide,
            icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),
      ),
      primary: PdfNovaPrimaryButton(label: l.commonOpen, loading: _checking, icon: Icons.lock_open_rounded, onPressed: _submit),
      secondary: PdfNovaSecondaryButton(label: l.commonCancel, onPressed: () => Navigator.pop(context)),
    );
  }
}
