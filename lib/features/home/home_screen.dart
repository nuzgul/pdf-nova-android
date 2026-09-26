import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/providers.dart';
import '../../core/services/platform_bridge.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../files/document_actions.dart';
import '../premium/main_top_bar.dart';
import '../tools/tool_info_sheet.dart';
import '../tools/tool_registry.dart';

final recentDocsProvider = StreamProvider.autoDispose<List<Document>>((ref) => ref.watch(documentRepositoryProvider).watch(sort: DocSort.recent));

final libraryUsageProvider = FutureProvider.autoDispose<({int used, int? free, int? total})>((ref) async {
  ref.watch(recentDocsProvider); // refresh when the library changes
  final used = await ref.watch(documentRepositoryProvider).librarySizeBytes();
  final s = await PlatformBridge.instance.storageInfo();
  return (used: used, free: s?.free, total: s?.total);
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.pc;
    final docs = ref.watch(recentDocsProvider);
    final width = MediaQuery.sizeOf(context).width;
    final utilities = allTools.where((t) => availabilityOf(t) == ToolAvailability.ready).length;

    void tool(String id, [Map<String, String> query = const {}]) => launchTool(context, ref, toolById(id).withQuery(query));

    return Scaffold(
      appBar: MainTopBar(section: l.navHome),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.md, PSpace.margin, 0),
            sliver: SliverList.list(
              children: [
                // The top bar already says "Paperly": Home opens straight on search and the quick actions.
                PaperlySearchField(hint: l.homeSearchHint, readOnly: true, onTap: () => context.push('/search')),
                const SizedBox(height: PSpace.lg),
                PaperlySectionHeader(title: l.homeQuickActions, caps: true, trailingText: l.homeOnDevice.toUpperCase()),
                _QuickActions(
                  utilities: utilities,
                  onScan: () => tool('scan'),
                  onImport: () async {
                    final imported = await importFromDevice(context, ref);
                    if (imported.isNotEmpty && context.mounted) openDocument(context, imported.first);
                  },
                  onEdit: () => tool('edit_text'),
                  onTools: () => context.go('/tools'),
                ),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.lg, PSpace.margin, 0),
            sliver: SliverList.list(
              children: [
                _AskCard(onTool: tool),
                const SizedBox(height: PSpace.xl),
                PaperlySectionHeader(
                  title: l.homeRecent,
                  count: (docs.value?.isEmpty ?? true) ? null : docs.value!.length,
                  actionLabel: (docs.value?.isNotEmpty ?? false) ? l.commonSeeAll : null,
                  onAction: () => context.go('/files'),
                ),
              ],
            ),
          ),
          docs.when(
            loading: () => const SliverToBoxAdapter(
              child: SizedBox(height: 120, child: Center(child: CircularProgressIndicator())),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: PaperlyErrorState(title: l.errTitle, message: failureMessage(l, e)),
            ),
            data: (list) => list.isEmpty
                ? SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
                      child: PaperlyCard(
                        padding: const EdgeInsets.all(PSpace.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PaperlyIconTile(icon: Icons.auto_awesome_outlined, color: c.brand),
                            const SizedBox(height: PSpace.md),
                            Text(l.homeEmptyTitle, style: PType.titleMd.copyWith(color: c.textPrimary)),
                            const SizedBox(height: 4),
                            Text(l.homeEmptyBody, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                            const SizedBox(height: PSpace.md),
                            Row(
                              children: [
                                Expanded(
                                  child: PaperlySecondaryButton(
                                    label: l.qaOpenPdf,
                                    icon: Icons.folder_open_outlined,
                                    onPressed: () async {
                                      final imported = await importFromDevice(context, ref);
                                      if (imported.isNotEmpty && context.mounted) openDocument(context, imported.first);
                                    },
                                  ),
                                ),
                                const SizedBox(width: PSpace.gutterSm),
                                Expanded(
                                  child: PaperlyPrimaryButton(label: l.qaScan, icon: Icons.document_scanner_outlined, onPressed: () => tool('scan')),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
                    sliver: SliverList.separated(
                      itemCount: list.length.clamp(0, 3),
                      separatorBuilder: (_, _) => const SizedBox(height: PSpace.gutterSm),
                      itemBuilder: (_, i) => DocumentListRow(doc: list[i]),
                    ),
                  ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.xl, PSpace.margin, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(child: PaperlySectionHeader(title: l.homePopularTools)),
                  Padding(
                    padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
                    child: Text(l.homeUtilitySuite, style: PType.bodyMd.copyWith(color: c.textTertiary)),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: width >= 840 ? 4 : 2,
                mainAxisSpacing: PSpace.md,
                crossAxisSpacing: PSpace.md,
                mainAxisExtent: PaperlyToolCard.extentFor(context),
              ),
              delegate: SliverChildListDelegate([
                for (final id in popularToolIds)
                  Builder(
                    builder: (context) {
                      final t = toolById(id);
                      return PaperlyToolCard(
                        icon: t.icon,
                        color: t.color,
                        title: toolTitle(l, id),
                        subtitle: toolSubtitle(l, id),
                        badge: t.badge == null ? null : PaperlyTag(t.badge!.label(l), tone: t.badge!.tone.tagTone),
                        infoTooltip: l.toolInfoFor(toolTitle(l, id)),
                        onInfo: () => showToolInfo(context, ref, t),
                        onTap: () => launchTool(context, ref, t),
                      );
                    },
                  ),
              ]),
            ),
          ),
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(PSpace.margin, PSpace.xl, PSpace.margin, 120),
            sliver: SliverToBoxAdapter(child: _StorageCard()),
          ),
        ],
      ),
    );
  }
}

/// Home Quick Actions: a 2×2 grid, Scan emphasised. Cards in a row share their height.
class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.utilities, required this.onScan, required this.onImport, required this.onEdit, required this.onTools});
  final int utilities;
  final VoidCallback onScan, onImport, onEdit, onTools;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return LayoutBuilder(
      builder: (context, box) {
        final w = (box.maxWidth - PSpace.gutterSm) / 2;
        Widget pair(PaperlyActionCard a, PaperlyActionCard b) => SizedBox(
          height: math.max(PaperlyActionCard.heightFor(context, a.title, a.subtitle, w), PaperlyActionCard.heightFor(context, b.title, b.subtitle, w)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: a),
              const SizedBox(width: PSpace.gutterSm),
              Expanded(child: b),
            ],
          ),
        );
        return _grid(l, pair);
      },
    );
  }

  Widget _grid(AppLocalizations l, Widget Function(PaperlyActionCard a, PaperlyActionCard b) pair) {
    return Column(
      children: [
        pair(
          PaperlyActionCard(icon: Icons.photo_camera_rounded, title: l.qaScan, subtitle: l.qaScanSub, primary: true, onTap: onScan),
          PaperlyActionCard(icon: Icons.upload_file_rounded, title: l.qaImportPdf, subtitle: l.qaImportSub, onTap: onImport),
        ),
        const SizedBox(height: PSpace.gutterSm),
        pair(
          PaperlyActionCard(icon: Icons.edit_document, title: l.qaEdit, subtitle: l.qaEditSub, onTap: onEdit),
          PaperlyActionCard(icon: Icons.dashboard_customize_outlined, title: l.qaToolsSuite, subtitle: l.qaToolsCount(utilities), onTap: onTools),
        ),
      ],
    );
  }
}

class _AskCard extends StatelessWidget {
  const _AskCard({required this.onTool});
  final void Function(String id, [Map<String, String> query]) onTool;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    Widget chip(IconData icon, String label, VoidCallback onTap) => Pressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(PRadius.input),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(PRadius.input),
          border: Border.all(color: c.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: c.brand),
            const SizedBox(width: 8),
            Text(
              label,
              maxLines: 1,
              style: PType.labelLg.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: PSpace.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(PRadius.sheet),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.brandTint, c.aiTint]),
        boxShadow: PShadow.card(c),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Pressable(
            onTap: () => onTool('ask_pdf'),
            semanticLabel: '${l.homeAskTitle}. ${l.homeAskBody}',
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: PSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(l.homeAskTitle, style: PType.headlineSm.copyWith(color: c.textPrimary, fontSize: 20)),
                            PaperlyAiBadge(label: l.badgeAi, solid: true),
                          ],
                        ),
                      ),
                      Icon(Icons.psychology_outlined, color: c.brand),
                    ],
                  ),
                  const SizedBox(height: PSpace.sm),
                  Text(l.homeAskBody, style: PType.bodyMd.copyWith(color: c.textSecondary, height: 1.5)),
                ],
              ),
            ),
          ),
          const SizedBox(height: PSpace.md),
          PaperlyHScroll(
            padding: const EdgeInsets.symmetric(horizontal: PSpace.lg),
            spacing: 10,
            children: [
              chip(Icons.chat_bubble_outline_rounded, l.toolAskPdf, () => onTool('ask_pdf')),
              chip(Icons.summarize_outlined, l.aiSummarize, () => onTool('summarize')),
              chip(Icons.translate_rounded, l.toolTranslate, () => onTool('translate')),
              chip(Icons.checklist_rounded, l.toolTasks, () => onTool('tasks')),
              chip(Icons.school_outlined, l.homeAiStudy, () => onTool('study')),
              chip(Icons.hub_outlined, l.toolMultiAi, () => onTool('multi_ai')),
              chip(Icons.warning_amber_rounded, l.aiKeyRisks, () => onTool('ask_pdf', {'start': 'risks'})),
              chip(Icons.event_outlined, l.aiFindDates, () => onTool('ask_pdf', {'start': 'dates'})),
              chip(Icons.payments_outlined, l.aiFindAmounts, () => onTool('ask_pdf', {'start': 'amounts'})),
            ],
          ),
        ],
      ),
    );
  }
}

class _StorageCard extends ConsumerWidget {
  const _StorageCard();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.pc;
    final usage = ref.watch(libraryUsageProvider).value;
    final used = usage?.used ?? 0;
    final total = usage?.total;
    final fraction = (total == null || total == 0) ? null : ((total - (usage!.free ?? total)) / total).clamp(0.0, 1.0);
    final gauge = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(PRadius.pill),
          child: LinearProgressIndicator(value: fraction ?? 0, minHeight: 8),
        ),
        const SizedBox(height: 8),
        Text(
          usage?.free == null ? l.commonOnDevice : l.filesDeviceStorage(formatBytes(usage!.free!)),
          textAlign: TextAlign.end,
          maxLines: 2,
          style: PType.labelSm.copyWith(color: c.textTertiary),
        ),
      ],
    );
    final info = Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(color: c.card, shape: BoxShape.circle),
          child: Icon(Icons.phonelink_lock_outlined, color: c.brand),
        ),
        const SizedBox(width: PSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PaperlyFitText(l.homeStorageTitle, maxLines: 2, style: PType.titleMd.copyWith(color: c.textPrimary, fontSize: 17)),
              PaperlyFitText(l.homeStorageUsed(formatBytes(used)), maxLines: 2, style: PType.bodyMd.copyWith(color: c.textSecondary)),
            ],
          ),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(PSpace.lg),
      decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sheet)),
      // The gauge sits beside the text when there's room for both, else under it.
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth >= 300 * MediaQuery.textScalerOf(context).scale(14) / 14
            ? Row(
                children: [
                  Expanded(child: info),
                  const SizedBox(width: PSpace.sm),
                  SizedBox(width: 110, child: gauge),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  info,
                  const SizedBox(height: PSpace.md),
                  gauge,
                ],
              ),
      ),
    );
  }
}
