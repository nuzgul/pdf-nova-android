import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/pdf/pdf_tools.dart';
import '../../core/pdf/sf_ops.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

class ProtectScreen extends ConsumerStatefulWidget {
  const ProtectScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<ProtectScreen> createState() => _ProtectScreenState();
}

class _ProtectScreenState extends ConsumerState<ProtectScreen> {
  final _pw = TextEditingController();
  final _confirm = TextEditingController();
  final _owner = TextEditingController();
  bool _obscure = true;
  bool _obscureOwner = true;
  bool _aes128 = false;
  bool _restrict = true;
  bool _allowPrint = true;
  bool _highResPrint = true;
  bool _allowCopy = false;
  bool _allowAnnotations = true;
  bool _allowAssembly = false;

  @override
  void dispose() {
    _pw.dispose();
    _confirm.dispose();
    _owner.dispose();
    super.dispose();
  }

  int get _strength {
    final s = _pw.text;
    var score = 0;
    if (s.length >= 8) score++;
    if (s.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(s) && RegExp(r'[a-z]').hasMatch(s)) score++;
    if (RegExp(r'\d').hasMatch(s)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(s)) score++;
    return score.clamp(0, 4);
  }

  /// Rough brute-force entropy: length × log2(size of the character classes used).
  int get _bits {
    final s = _pw.text;
    var pool = 0;
    if (RegExp(r'[a-z]').hasMatch(s)) pool += 26;
    if (RegExp(r'[A-Z]').hasMatch(s)) pool += 26;
    if (RegExp(r'\d').hasMatch(s)) pool += 10;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(s)) pool += 33;
    return pool == 0 ? 0 : (s.length * log(pool) / ln2).round();
  }

  Widget _eye(bool obscure, VoidCallback toggle) {
    final l = context.l10n;
    return IconButton(tooltip: obscure ? l.passwordShow : l.passwordHide, icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: toggle);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        final mismatch = _confirm.text.isNotEmpty && _confirm.text != _pw.text;
        final ok = _pw.text.length >= 6 && _confirm.text == _pw.text;
        final strength = _strength;
        final colors = [c.error, c.error, c.warning, c.success, c.success];
        final restrict = _restrict;
        return ToolScaffold(
          toolId: 'protect',
          title: l.toolProtect,
          actionLabel: l.protectAction,
          actionIcon: Icons.lock_outline_rounded,
          canRun: ok,
          bottomFooter: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline_rounded, size: 14, color: c.error),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l.protectNoRecovery,
                    textAlign: TextAlign.center,
                    style: PType.bodySm.copyWith(color: c.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          run: (progress) async {
            progress.indeterminate(null);
            final bytes = await protectPdf(
              await File(doc.path).readAsBytes(),
              userPassword: _pw.text,
              ownerPassword: _owner.text,
              currentPassword: password,
              aes128: _aes128,
              allowPrint: !restrict || _allowPrint,
              highResPrint: !restrict || _highResPrint,
              allowCopy: !restrict || _allowCopy,
              allowForms: !restrict || _allowAnnotations,
              allowAnnotations: !restrict || _allowAnnotations,
              allowAssembly: !restrict || _allowAssembly,
              allowEdit: !restrict,
            );
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} protected.pdf', sourceType: SourceType.protected, bytes: bytes)]);
          },
          body: ListView(
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              StitchPageTitle(l.protectTitle, trailing: StitchPill(l.protectStandard(_aes128 ? 'AES-128' : 'AES-256'), icon: Icons.verified_user_outlined)),
              ToolDocHeader(doc: doc, status: doc.encrypted ? l.protectProtectedTag : l.protectUnprotectedTag, statusTone: doc.encrypted ? TagTone.success : TagTone.warning),
              PdfNovaCapsLabel(l.protectEncryption),
              PdfNovaChoiceCard(
                title: 'AES-256 bit',
                subtitle: l.protectAes256Sub,
                badge: l.protectRecommended,
                trailingIcon: Icons.shield_outlined,
                selected: !_aes128,
                onTap: () => setState(() => _aes128 = false),
              ),
              const SizedBox(height: PSpace.sm),
              PdfNovaChoiceCard(title: 'AES-128 bit', subtitle: l.protectAes128Sub, trailingIcon: Icons.history_rounded, selected: _aes128, onTap: () => setState(() => _aes128 = true)),
              const SizedBox(height: PSpace.md),
              PdfNovaSection(
                icon: Icons.key_rounded,
                title: l.protectOpenPassword,
                children: [
                  StitchField(
                    label: l.protectPassword,
                    child: TextField(
                      controller: _pw,
                      obscureText: _obscure,
                      autocorrect: false,
                      enableSuggestions: false,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(hintText: l.protectMinLength, suffixIcon: _eye(_obscure, () => setState(() => _obscure = !_obscure))),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(value: strength / 4, minHeight: 6, color: colors[strength], backgroundColor: c.surfaceContainer),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(strength >= 3 ? Icons.check_circle_outline_rounded : Icons.error_outline_rounded, size: 14, color: colors[strength]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          [
                            switch (strength) {
                              0 || 1 => l.protectWeak,
                              2 => l.protectFair,
                              _ => l.protectStrong,
                            },
                            if (_pw.text.isNotEmpty) l.protectChars(_pw.text.length),
                          ].join(' • '),
                          style: PType.bodySm.copyWith(color: colors[strength], fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (_pw.text.isNotEmpty) Text(l.protectEntropy(_bits), style: PType.bodySm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(l.protectOpenPasswordSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 12),
                  StitchField(
                    label: l.protectConfirm,
                    child: TextField(
                      controller: _confirm,
                      obscureText: _obscure,
                      autocorrect: false,
                      enableSuggestions: false,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        errorText: mismatch ? l.protectMismatch : null,
                        suffixIcon: ok ? Icon(Icons.check_circle_outline_rounded, color: c.success) : null,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: PSpace.md),
              PdfNovaSection(
                icon: Icons.tune_rounded,
                title: l.protectRestrict,
                subtitle: l.protectRestrictSub,
                trailing: StitchToggle(value: restrict, onChanged: (v) => setState(() => _restrict = v), semanticLabel: l.protectRestrict),
                children: [
                  if (restrict) ...[
                    // Stitch: printing is one row with a resolution select (high / low / not allowed).
                    StitchTile(
                      title: l.protectAllowPrint,
                      subtitle: l.protectPrintSub,
                      trailing: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 150),
                        child: StitchDropdown<int>(
                          value: !_allowPrint ? 0 : (_highResPrint ? 2 : 1),
                          items: [(value: 2, label: l.protectPrintHigh), (value: 1, label: l.protectPrintLow), (value: 0, label: l.protectPrintNone)],
                          onChanged: (v) => setState(() {
                            _allowPrint = v != 0;
                            if (v != 0) _highResPrint = v == 2;
                          }),
                        ),
                      ),
                    ),
                    PdfNovaSwitchRow(title: l.protectCopy, subtitle: l.protectCopySub, value: _allowCopy, onChanged: (v) => setState(() => _allowCopy = v)),
                    PdfNovaSwitchRow(title: l.protectAnnotations, subtitle: l.protectAnnotationsSub, value: _allowAnnotations, onChanged: (v) => setState(() => _allowAnnotations = v)),
                    PdfNovaSwitchRow(title: l.protectAssembly, subtitle: l.protectAssemblySub, value: _allowAssembly, onChanged: (v) => setState(() => _allowAssembly = v)),
                    const SizedBox(height: 4),
                    StitchField(
                      label: l.protectOwnerPassword,
                      helper: l.protectOwnerPasswordHelp,
                      child: TextField(
                        controller: _owner,
                        obscureText: _obscureOwner,
                        autocorrect: false,
                        enableSuggestions: false,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          errorText: _owner.text.isNotEmpty && _owner.text == _pw.text ? l.protectOwnerSame : null,
                          errorMaxLines: 3,
                          suffixIcon: _eye(_obscureOwner, () => setState(() => _obscureOwner = !_obscureOwner)),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: PSpace.md),
              PdfNovaNoteCard(title: l.protectLocalTitle, body: l.protectInfo),
            ],
          ),
        );
      },
    );
  }
}

// Removes encryption only after the correct password was entered (verified by PDFium in ToolDocument).
class UnlockScreen extends ConsumerWidget {
  const UnlockScreen({super.key, required this.docId});
  final String docId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: docId,
      builder: (context, doc, password) {
        if (!doc.encrypted) {
          return Scaffold(
            appBar: PdfNovaFlowHeader(title: l.toolUnlock),
            body: PdfNovaEmptyState(icon: Icons.lock_open_rounded, title: l.unlockNotProtected, message: l.unlockNotProtectedBody),
          );
        }
        return ToolScaffold(
          toolId: 'unlock',
          title: l.toolUnlock,
          subtitle: Text(
            doc.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.bodySm.copyWith(color: c.textSecondary),
          ),
          actionLabel: l.unlockAction,
          actionIcon: Icons.lock_open_rounded,
          run: (progress) async {
            progress.indeterminate(null);
            final bytes = await resavePdf(doc.path, password: password, removeSecurity: true);
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} unlocked.pdf', sourceType: SourceType.edited, bytes: bytes)]);
          },
          body: ListView(
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              PdfNovaCard(
                child: Row(
                  children: [
                    PdfNovaIconTile(icon: Icons.verified_user_outlined, color: c.success),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(l.unlockInfo, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Stitch "Remove Metadata" (design_reference/v2/metadata.png): exposure summary with a 1-tap wipe, three
/// sanitization presets, the properties found grouped (identity, device traces, photo EXIF, timestamps) with a
/// remove switch and "Spoof" (a neutral value instead), the /Info dictionary diff, an optional JSON audit log with
/// SHA-256 of both files. The result is re-read and the success screen shows what is really left.
class MetadataScreen extends ConsumerStatefulWidget {
  const MetadataScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<MetadataScreen> createState() => _MetadataScreenState();
}

enum _MetaPreset { complete, selective, legal }

class _MetadataScreenState extends ConsumerState<MetadataScreen> {
  static const _keys = ['title', 'author', 'subject', 'keywords', 'creator', 'producer', 'created', 'modified'];
  static const _pdfKey = {
    'title': '/Title',
    'author': '/Author',
    'subject': '/Subject',
    'keywords': '/Keywords',
    'creator': '/Creator',
    'producer': '/Producer',
    'created': '/CreationDate',
    'modified': '/ModDate',
  };
  final _scaffold = GlobalKey<ToolScaffoldState>();
  Future<PdfMetadata>? _before;
  Future<int>? _exif;
  Set<String>? _remove; // chosen when the properties are known
  final _spoof = <String, String>{};
  bool _stripExif = true;
  bool _audit = false;
  bool _showDiff = false;
  final _open = <int>{0, 1, 2, 3};

  String _label(String k) {
    final l = context.l10n;
    return switch (k) {
      'title' => l.metaTitle,
      'author' => l.metaAuthor,
      'subject' => l.metaSubject,
      'keywords' => l.metaKeywords,
      'creator' => l.metaCreator,
      'producer' => l.metaProducer,
      'created' => l.metaCreated,
      'modified' => l.metaModified,
      _ => k,
    };
  }

  Set<String> _presetFields(_MetaPreset p, List<String> present) => {
    for (final k in present)
      if (switch (p) {
        _MetaPreset.complete => true,
        _MetaPreset.selective => k != 'title' && k != 'author',
        _MetaPreset.legal => k != 'title' && k != 'subject',
      })
        k,
  };

  _MetaPreset? _presetOf(Set<String> remove, List<String> present) {
    for (final p in _MetaPreset.values) {
      final f = _presetFields(p, present);
      if (f.length == remove.length && f.containsAll(remove) && _spoof.isEmpty) return p;
    }
    return null;
  }

  Future<void> _askSpoof(String k, String current) async {
    final l = context.l10n;
    final ctrl = TextEditingController(text: _spoof[k] ?? '');
    final v = await showPdfNovaSheet<String>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: Icons.theater_comedy_outlined,
        title: l.metaSpoofTitle(_label(k)),
        message: l.metaSpoofBody,
        child: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(hintText: k == 'author' ? l.metaSpoofHintAuthor : l.metaSpoofHint),
        ),
        primary: PdfNovaPrimaryButton(label: l.commonApply, onPressed: () => Navigator.pop(ctx, ctrl.text.trim())),
        secondary: _spoof.containsKey(k) ? PdfNovaSecondaryButton(label: l.metaSpoofClear, onPressed: () => Navigator.pop(ctx, '')) : null,
      ),
    );
    if (v == null || !mounted) return;
    setState(() {
      if (v.isEmpty) {
        _spoof.remove(k);
      } else {
        _spoof[k] = v;
        _remove?.remove(k);
      }
    });
  }

  Widget _table(PdfMetadata m, {int? exif}) {
    final c = context.pc;
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (m.fields.isEmpty) Text(l.metaNone, style: PType.bodyMd.copyWith(color: c.textSecondary)),
        for (final e in m.fields.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 110,
                  child: Text(_label(e.key), style: PType.bodySm.copyWith(color: c.textTertiary)),
                ),
                Expanded(
                  child: Text(e.value, style: PType.bodyMd.copyWith(color: c.textPrimary)),
                ),
              ],
            ),
          ),
        if (exif != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l.metaExifCount(exif),
              style: PType.bodyMd.copyWith(color: exif == 0 ? c.successOn : c.warningOn, fontWeight: FontWeight.w600),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        _before ??= File(doc.path).readAsBytes().then((b) => readMetadata(b, password: password));
        _exif ??= countExifImages(doc.path, password: password).catchError((_) => 0);
        return FutureBuilder<PdfMetadata>(
          future: _before,
          builder: (context, snap) {
            final before = snap.data;
            final present = before == null
                ? const <String>[]
                : [
                    for (final k in _keys)
                      if (before.fields.containsKey(k)) k,
                  ];
            if (before != null) _remove ??= _presetFields(_MetaPreset.complete, present);
            final remove = _remove ?? const <String>{};
            return FutureBuilder<int>(
              future: _exif,
              builder: (context, exifSnap) {
                final exif = exifSnap.data ?? 0;
                final strip = _stripExif && exif > 0;
                final found = present.length + exif;
                final selected = remove.length + _spoof.length + (strip ? 1 : 0);
                final preset = _presetOf(remove, present);
                final groups = [
                  (Icons.badge_outlined, l.metaGroupIdentity, ['author', 'title', 'subject', 'keywords'].where(present.contains).toList()),
                  (Icons.laptop_mac_outlined, l.metaGroupDevice, ['creator', 'producer'].where(present.contains).toList()),
                  (Icons.location_on_outlined, l.metaGroupExif, <String>[if (exif > 0) 'exif']),
                  (Icons.history_rounded, l.metaGroupTimes, ['created', 'modified'].where(present.contains).toList()),
                ];
                final kinds = [
                  for (final (_, name, keys) in groups)
                    if (keys.isNotEmpty) name,
                ];
                final high = present.contains('author') || exif > 0;

                Widget card(List<Widget> children, {EdgeInsets padding = const EdgeInsets.all(12)}) => Container(
                  padding: padding,
                  decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                );

                Widget presetCard(_MetaPreset p, String title, String sub, {String? badge, Color? badgeColor}) {
                  final on = preset == p;
                  return Semantics(
                    button: true,
                    selected: on,
                    child: Material(
                      color: c.card,
                      borderRadius: BorderRadius.circular(PRadius.card),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(PRadius.card),
                        onTap: () => setState(() {
                          _spoof.clear();
                          _remove = _presetFields(p, present);
                        }),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(PRadius.card),
                            border: Border.all(color: on ? c.brandStrong.withValues(alpha: .5) : c.border),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: on ? c.brandInk : c.textTertiary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 2,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      children: [
                                        Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
                                        if (badge != null)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(color: badgeColor ?? c.surfaceContainer, borderRadius: BorderRadius.circular(4)),
                                            child: Text(
                                              badge.toUpperCase(),
                                              style: PType.labelSm.copyWith(color: c.textPrimary, fontWeight: FontWeight.w700),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }

                Widget fieldRow(String k) {
                  final exifRow = k == 'exif';
                  final on = exifRow ? _stripExif : remove.contains(k);
                  final spoofed = _spoof[k];
                  final value = exifRow ? l.metaExifCount(exif) : before!.fields[k]!;
                  return Container(
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 4, 6),
                    decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .5), borderRadius: BorderRadius.circular(PRadius.sm)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(exifRow ? l.metaExifPhotos : _label(k), style: PType.labelSm.copyWith(color: c.textSecondary)),
                              Text(
                                value,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PType.titleSm.copyWith(
                                  color: spoofed != null ? c.textTertiary : (on ? c.error : c.textPrimary),
                                  decoration: spoofed != null || (on && k != 'created') ? TextDecoration.lineThrough : null,
                                ),
                              ),
                              if (spoofed != null)
                                Text(
                                  '→ $spoofed',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: PType.labelMd.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
                                )
                              else if (k == 'created' && on)
                                Text('→ 1970-01-01', style: PType.labelMd.copyWith(color: c.brandInk)),
                              if (exifRow) Text(l.metaExifStripSub, style: PType.labelSm.copyWith(color: c.textTertiary)),
                            ],
                          ),
                        ),
                        if (!exifRow && k != 'created' && k != 'modified')
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6),
                            child: Material(
                              color: spoofed != null ? c.brandTint : c.surfaceContainer,
                              borderRadius: BorderRadius.circular(PRadius.sm),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(PRadius.sm),
                                onTap: () => _askSpoof(k, value),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                  child: Text(
                                    l.metaSpoof,
                                    style: PType.labelSm.copyWith(color: spoofed != null ? c.brandInk : c.textPrimary, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        StitchToggle(
                          value: on && spoofed == null,
                          semanticLabel: exifRow ? l.metaExifPhotos : _label(k),
                          onChanged: (v) => setState(() {
                            if (exifRow) {
                              _stripExif = v;
                            } else {
                              _spoof.remove(k);
                              v ? _remove!.add(k) : _remove!.remove(k);
                            }
                          }),
                        ),
                      ],
                    ),
                  );
                }

                final diff = [
                  for (final k in present)
                    if (_spoof[k] case final v?) ...[
                      '- ${_pdfKey[k]} (${before!.fields[k]})',
                      '+ ${_pdfKey[k]} ($v)',
                    ] else if (remove.contains(k))
                      if (k == 'created') ...['- ${_pdfKey[k]} (${before!.fields[k]})', '+ ${_pdfKey[k]} (D:19700101000000Z)'] else '- ${_pdfKey[k]} (${before!.fields[k]})',
                  if (strip) '- EXIF × $exif',
                ];

                return ToolScaffold(
                  key: _scaffold,
                  toolId: 'metadata',
                  unsavedChanges: _spoof.values.any((v) => v.trim().isNotEmpty),
                  title: l.toolMetadata,
                  actionLabel: l.metaApply(selected),
                  actionIcon: Icons.check_rounded,
                  canRun: before != null && selected > 0,
                  secondaryAction: (label: MaterialLocalizations.of(context).cancelButtonLabel, icon: Icons.close_rounded, onPressed: () => Navigator.of(context).maybePop()),
                  run: (progress) async {
                    progress.indeterminate(null);
                    final original = await File(doc.path).readAsBytes();
                    var bytes = strip ? await stripExifImages(doc.path, password: password) : original;
                    bytes = await removeMetadata(bytes, fields: remove.difference(_spoof.keys.toSet()), replace: {..._spoof}, password: password);
                    final after = await readMetadata(bytes, password: password);
                    final tmp = File(p.join((await ref.read(documentRepositoryProvider).workDir()).path, 'meta_check_${DateTime.now().microsecondsSinceEpoch}.pdf'));
                    int? exifAfter;
                    try {
                      await tmp.writeAsBytes(bytes);
                      exifAfter = await countExifImages(tmp.path, password: password);
                    } catch (_) {
                      exifAfter = null;
                    } finally {
                      try {
                        await tmp.delete();
                      } on FileSystemException {
                        // temp file; purged later
                      }
                    }
                    final base = p.basenameWithoutExtension(doc.displayName);
                    final audit = !_audit
                        ? null
                        : const JsonEncoder.withIndent('  ').convert({
                            'file': doc.displayName,
                            'cleanedAt': DateTime.now().toUtc().toIso8601String(),
                            'originalSha256': sha256.convert(original).toString(),
                            'cleanSha256': sha256.convert(bytes).toString(),
                            'removed': [for (final k in remove.difference(_spoof.keys.toSet())) _pdfKey[k]],
                            'replaced': {for (final e in _spoof.entries) _pdfKey[e.key]: e.value},
                            'exifImagesCleaned': strip ? exif - (exifAfter ?? 0) : 0, // pictures inside forms stay (counted)
                            'exifImagesRemaining': exifAfter,
                            'remainingProperties': {for (final e in after.fields.entries) _pdfKey[e.key] ?? e.key: e.value},
                            'processedOnDevice': true,
                          });
                    return ToolOutput(
                      [
                        ToolResultFile(name: '$base clean.pdf', sourceType: SourceType.edited, bytes: bytes),
                        if (audit != null) ToolResultFile(name: '$base audit.json', sourceType: SourceType.edited, bytes: Uint8List.fromList(utf8.encode(audit))),
                      ],
                      details: (context, _) => PdfNovaCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.metaAfter, style: PType.titleMd.copyWith(color: c.textPrimary)),
                            const SizedBox(height: 8),
                            _table(after, exif: exif > 0 ? exifAfter : null),
                          ],
                        ),
                      ),
                    );
                  },
                  body: ListView(
                    padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 24),
                    children: [
                      card([
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                              child: Icon(Icons.description_outlined, color: c.brandInk),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doc.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: PType.titleSm.copyWith(color: c.textPrimary),
                                  ),
                                  Text([if (doc.pageCount != null) l.commonPages(doc.pageCount!), formatBytes(doc.sizeBytes)].join(' • '), style: PType.bodySm.copyWith(color: c.textSecondary)),
                                ],
                              ),
                            ),
                            StitchBadge(l.scanOnDevice, tone: StitchBadgeTone.neutral),
                          ],
                        ),
                        if (before != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(color: (found == 0 ? c.successTint : (high ? c.errorTint : c.warningTint)), borderRadius: BorderRadius.circular(PRadius.sm)),
                            child: Row(
                              children: [
                                Icon(found == 0 ? Icons.verified_outlined : Icons.warning_amber_rounded, size: 18, color: found == 0 ? c.successOn : (high ? c.error : c.warningOn)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    found == 0 ? l.metaNone : l.metaExposure(high ? l.metaExposureHigh : l.metaExposureLow, found),
                                    maxLines: 2,
                                    style: PType.labelMd.copyWith(color: found == 0 ? c.successOn : (high ? c.error : c.warningOn), fontWeight: FontWeight.w600),
                                  ),
                                ),
                                if (kinds.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      kinds.join(' + '),
                                      maxLines: 2,
                                      textAlign: TextAlign.end,
                                      style: PType.labelSm.copyWith(color: c.textSecondary),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          PdfNovaPrimaryButton(
                            label: l.metaWipeAll,
                            icon: Icons.bolt_rounded,
                            onPressed: found == 0
                                ? null
                                : () async {
                                    setState(() {
                                      _spoof.clear();
                                      _remove = _presetFields(_MetaPreset.complete, present);
                                      _stripExif = true;
                                    });
                                    await WidgetsBinding.instance.endOfFrame;
                                    await _scaffold.currentState?.start();
                                  },
                          ),
                        ],
                      ]),
                      if (snap.hasError) ...[
                        const SizedBox(height: PSpace.md),
                        PdfNovaNoteCard(title: l.errTitle, body: failureMessage(l, snap.error!), icon: Icons.error_outline_rounded, tone: TagTone.error),
                      ] else if (before == null)
                        const Padding(padding: EdgeInsets.all(PSpace.lg), child: LinearProgressIndicator())
                      else ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Text(l.metaLevel, style: PType.titleSm.copyWith(color: c.textPrimary)),
                            ),
                            Text(l.metaPresetCount(3), style: PType.labelSm.copyWith(color: c.brandInk)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        presetCard(_MetaPreset.complete, l.metaPresetComplete, l.metaPresetCompleteSub, badge: l.replaceRecommended, badgeColor: const Color(0xFF85F8C4).withValues(alpha: .6)),
                        const SizedBox(height: 8),
                        presetCard(_MetaPreset.selective, l.metaPresetSelective, l.metaPresetSelectiveSub),
                        const SizedBox(height: 8),
                        presetCard(_MetaPreset.legal, l.metaPresetLegal, l.metaPresetLegalSub, badge: l.metaPresetLegalBadge, badgeColor: c.brandTint),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Text(l.metaFieldControls, style: PType.titleSm.copyWith(color: c.textPrimary)),
                            ),
                            PdfNovaRollingText(l.metaSelectedOf(selected, found), value: selected, style: PType.labelSm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (found == 0) PdfNovaNoteCard(title: l.metaNone, icon: Icons.check_circle_outline_rounded, tone: TagTone.success),
                        for (final (i, (icon, name, keys)) in groups.indexed)
                          if (keys.isNotEmpty) ...[
                            card(padding: const EdgeInsets.all(8), [
                              InkWell(
                                borderRadius: BorderRadius.circular(PRadius.sm),
                                onTap: () => setState(() => _open.contains(i) ? _open.remove(i) : _open.add(i)),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                                        child: Icon(icon, size: 18, color: c.brandInk),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          name,
                                          style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                        decoration: BoxDecoration(color: c.errorTint, borderRadius: BorderRadius.circular(PRadius.pill)),
                                        child: Text(
                                          keys.first == 'exif' ? '$exif' : '${keys.length}',
                                          style: PType.labelSm.copyWith(color: c.error, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                      const Spacer(),
                                      Icon(_open.contains(i) ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: c.textSecondary),
                                    ],
                                  ),
                                ),
                              ),
                              if (_open.contains(i))
                                for (final k in keys) fieldRow(k),
                            ]),
                            const SizedBox(height: 8),
                          ],
                        if (present.contains('created')) Text(l.metaCreatedNote, style: PType.labelSm.copyWith(color: c.textTertiary)),
                        if (exifSnap.connectionState != ConnectionState.done) const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: LinearProgressIndicator()),
                        const SizedBox(height: 8),
                        card(padding: const EdgeInsets.all(8), [
                          InkWell(
                            borderRadius: BorderRadius.circular(PRadius.sm),
                            onTap: () => setState(() => _showDiff = !_showDiff),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Row(
                                children: [
                                  Icon(Icons.code_rounded, size: 20, color: c.iris),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      l.metaDiff,
                                      style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: c.surfaceContainer, borderRadius: BorderRadius.circular(4)),
                                    child: Text(
                                      '/Info',
                                      style: PType.labelSm.copyWith(fontFamily: 'monospace', color: c.textSecondary),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(_showDiff ? l.metaHideDiff : l.metaShowDiff, style: PType.labelSm.copyWith(color: c.brandInk)),
                                  Icon(Icons.unfold_more_rounded, size: 18, color: c.brandInk),
                                ],
                              ),
                            ),
                          ),
                          if (_showDiff)
                            Container(
                              margin: const EdgeInsets.only(top: 6),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: const Color(0xFF131B2E), borderRadius: BorderRadius.circular(PRadius.sm)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '// ${l.metaDiffHeader}',
                                    style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Color(0xFF94A3B8)),
                                  ),
                                  if (diff.isEmpty)
                                    const Text(
                                      '  (no change)',
                                      style: TextStyle(fontFamily: 'monospace', fontSize: 11, color: Color(0xFF94A3B8)),
                                    ),
                                  for (final line in diff)
                                    Text(
                                      line,
                                      style: TextStyle(fontFamily: 'monospace', fontSize: 11, height: 1.5, color: line.startsWith('+') ? const Color(0xFF6EE7B7) : const Color(0xFFFCA5A5)),
                                    ),
                                ],
                              ),
                            ),
                        ]),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Checkbox(value: true, onChanged: null),
                            Expanded(
                              child: Text(l.metaPreserve, style: PType.bodySm.copyWith(color: c.textPrimary)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Material(
                          color: _audit ? c.brandTint : c.surfaceContainer,
                          borderRadius: BorderRadius.circular(PRadius.button),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(PRadius.button),
                            onTap: () => setState(() => _audit = !_audit),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(_audit ? Icons.check_box_rounded : Icons.verified_outlined, size: 18, color: c.iris),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      l.metaAudit,
                                      textAlign: TextAlign.center,
                                      style: PType.labelMd.copyWith(color: c.iris, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.check_circle_outline_rounded, size: 16, color: c.tertiary),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(l.metaLocal, style: PType.labelSm.copyWith(color: c.textSecondary)),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
