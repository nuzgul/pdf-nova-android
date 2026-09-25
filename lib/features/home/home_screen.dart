import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/providers.dart';
import '../../core/services/platform_bridge.dart';
import '../../core/utilities/l10n_x.dart';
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
    final premium = ref.watch(isPremiumProvider);
    final width = MediaQuery.sizeOf(context).width;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? l.homeGreetingMorning : (hour < 18 ? l.homeGreetingAfternoon : l.homeGreetingEvening);

    void tool(String id) => launchTool(context, ref, toolById(id));

    return Scaffold(
      appBar: MainTopBar(section: l.navHome),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.md, PSpace.margin, 0),
            sliver: SliverList.list(
              children: [
                // Hero
                Row(
                  children: [
                    const PaperlyBrandMark(size: 56),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                l.appName,
                                style: PType.headlineLg.copyWith(color: c.textPrimary, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(width: 8),
                              if (premium) const PaperlyPremiumBadge(),
                            ],
                          ),
                          Text(greeting, style: PType.bodyLg.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: PSpace.lg),
                PaperlySearchField(hint: l.homeSearchHint, readOnly: true, onTap: () => context.push('/search')),
                const SizedBox(height: PSpace.xl),
                PaperlySectionHeader(title: l.homeQuickActions, caps: true, trailingText: l.homeOnDevice.toUpperCase()),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: PSpace.margin - 6),
                children: [
                  PaperlyQuickAction(icon: Icons.document_scanner_outlined, label: l.qaScan, primary: true, onTap: () => tool('scan')),
                  PaperlyQuickAction(
                    icon: Icons.folder_open_outlined,
                    label: l.qaOpenPdf,
                    onTap: () async {
                      final imported = await importFromDevice(context, ref);
                      if (imported.isNotEmpty && context.mounted) openDocument(context, imported.first);
                    },
                  ),
                  PaperlyQuickAction(icon: Icons.photo_library_outlined, label: l.qaImgToPdf, onTap: () => tool('image_to_pdf')),
                  PaperlyQuickAction(icon: Icons.call_merge_rounded, label: l.qaMerge, color: const Color(0xFF0E9F6E), onTap: () => tool('merge')),
                  PaperlyQuickAction(icon: Icons.draw_outlined, label: l.qaSign, onTap: () => tool('sign')),
                  PaperlyQuickAction(icon: Icons.text_fields_outlined, label: l.qaEdit, onTap: () => tool('edit_text')),
                  PaperlyQuickAction(icon: Icons.compress_rounded, label: l.qaCompress, color: const Color(0xFF0E9F6E), onTap: () => tool('compress')),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.lg, PSpace.margin, 0),
            sliver: SliverList.list(
              children: [
                _AskCard(onAsk: () => tool('ask_pdf'), onSummarize: () => tool('summarize'), onActions: () => tool('tasks')),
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

class _AskCard extends StatelessWidget {
  const _AskCard({required this.onAsk, required this.onSummarize, required this.onActions});
  final VoidCallback onAsk;
  final VoidCallback onSummarize;
  final VoidCallback onActions;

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
              style: PType.labelLg.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
    return Pressable(
      onTap: onAsk,
      borderRadius: BorderRadius.circular(PRadius.sheet),
      semanticLabel: '${l.homeAskTitle}. ${l.homeAskBody}',
      child: Container(
        padding: const EdgeInsets.all(PSpace.lg),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(PRadius.sheet),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.brandTint, c.aiTint]),
          boxShadow: PShadow.card(c),
        ),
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
                      PaperlyAiBadge(label: context.l10n.badgeAi, solid: true),
                    ],
                  ),
                ),
                Icon(Icons.psychology_outlined, color: c.brand),
              ],
            ),
            const SizedBox(height: PSpace.sm),
            Text(l.homeAskBody, style: PType.bodyMd.copyWith(color: c.textSecondary, height: 1.5)),
            const SizedBox(height: PSpace.md),
            Wrap(spacing: 10, runSpacing: 10, children: [chip(Icons.summarize_outlined, l.homeAskSummarize, onSummarize), chip(Icons.checklist_rounded, l.toolTasks, onActions)]),
          ],
        ),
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
    return Container(
      padding: const EdgeInsets.all(PSpace.lg),
      decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sheet)),
      child: Row(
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
                Text(l.homeStorageTitle, style: PType.titleMd.copyWith(color: c.textPrimary, fontSize: 17)),
                Text(l.homeStorageUsed(formatBytes(used)), style: PType.bodyMd.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          SizedBox(
            width: 110,
            child: Column(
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
            ),
          ),
        ],
      ),
    );
  }
}
