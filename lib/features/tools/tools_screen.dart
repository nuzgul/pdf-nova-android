import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/design_system.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart';
import '../premium/main_top_bar.dart';
import 'tool_info_sheet.dart';
import 'tool_registry.dart';
import 'tool_search.dart';

/// Filter chips group the ten categories like the Stitch "Tools Suite" (All / Create / Edit / Convert / …).
enum _Chip { all, create, edit, convert, optimize, organize, security, smart }

const _chipCategories = {
  _Chip.create: {ToolCategory.create, ToolCategory.read},
  _Chip.edit: {ToolCategory.edit, ToolCategory.sign, ToolCategory.design},
  _Chip.convert: {ToolCategory.convert},
  _Chip.optimize: {ToolCategory.optimize},
  _Chip.organize: {ToolCategory.organize},
  _Chip.security: {ToolCategory.security},
  _Chip.smart: {ToolCategory.smart},
};

class ToolsScreen extends ConsumerStatefulWidget {
  const ToolsScreen({super.key});
  @override
  ConsumerState<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends ConsumerState<ToolsScreen> {
  _Chip _chip = _Chip.all;
  String _query = '';

  String _chipLabel(_Chip c) {
    final l = context.l10n;
    return switch (c) {
      _Chip.all => l.chipAll,
      _Chip.create => l.chipCreate,
      _Chip.edit => l.chipEdit,
      _Chip.convert => l.chipConvert,
      _Chip.optimize => l.chipOptimize,
      _Chip.organize => l.chipOrganize,
      _Chip.security => l.chipSecurity,
      _Chip.smart => l.chipSmart,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final visible = searchTools(l, _query, within: allTools.where((t) => _chip == _Chip.all || _chipCategories[_chip]!.contains(t.category)));
    final byCat = <ToolCategory, List<ToolDef>>{};
    for (final t in visible) {
      (byCat[t.category] ??= []).add(t);
    }
    final dotColors = [c.brand, c.iris, c.success, c.warning, c.brand, c.iris, c.success, c.textTertiary, c.brand, c.iris];

    return Scaffold(
      appBar: MainTopBar(section: l.navTools),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.md, PSpace.margin, 0),
            sliver: SliverList.list(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(l.toolsTitle, style: PType.displayLg.copyWith(color: c.textPrimary, fontSize: 30)),
                          ),
                          const SizedBox(height: 4),
                          Text(l.toolsSubtitle(allTools.length), style: PType.bodyMd.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ),
                    PaperlyTag(l.toolsProFree, tone: TagTone.brand),
                  ],
                ),
                const SizedBox(height: PSpace.md),
                PaperlySearchField(hint: l.toolsSearchHint, onChanged: (v) => setState(() => _query = v)),
                const SizedBox(height: PSpace.md),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
                children: [
                  for (final ch in _Chip.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: PaperlyFilterChip(label: ch == _Chip.all ? '${_chipLabel(ch)} (${allTools.length})' : _chipLabel(ch), selected: _chip == ch, onTap: () => setState(() => _chip = ch)),
                    ),
                ],
              ),
            ),
          ),
          if (visible.isEmpty)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 300,
                child: PaperlyEmptyState(icon: Icons.search_off_rounded, title: l.toolsNoResults),
              ),
            )
          else
            for (final cat in ToolCategory.values)
              if (byCat[cat] != null)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.lg, PSpace.margin, 0),
                  sliver: SliverList.list(
                    children: [
                      PaperlySectionHeader(
                        title: categoryTitle(l, cat),
                        dotColor: cat == ToolCategory.smart ? null : dotColors[cat.index],
                        leadingIcon: cat == ToolCategory.smart ? Icons.auto_awesome : null,
                        trailingText: l.toolsCount(byCat[cat]!.length),
                      ),
                      for (final t in byCat[cat]!)
                        Padding(
                          padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
                          child: Builder(
                            builder: (context) {
                              final a = availabilityOf(t);
                              return PaperlyToolRow(
                                icon: t.icon,
                                color: t.color,
                                title: toolTitle(l, t.id),
                                subtitle: toolSubtitle(l, t.id),
                                badge: t.badge == null ? null : PaperlyTag(t.badge!.label(l), tone: t.badge!.tone.tagTone, icon: t.badge!.tone == ToolBadgeTone.ai ? Icons.auto_awesome : null),
                                enabled: a == ToolAvailability.ready,
                                disabledReason: a == ToolAvailability.needsBackend ? l.toolDisabledNeedsBackend : l.toolDisabledNotReady,
                                infoTooltip: l.toolInfoFor(toolTitle(l, t.id)),
                                onInfo: () => showToolInfo(context, ref, t),
                                onTap: () => launchTool(context, ref, t),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }
}
