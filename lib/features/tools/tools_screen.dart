import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart';
import '../premium/main_top_bar.dart';
import 'tool_info_sheet.dart';
import 'tool_registry.dart';
import 'tool_search.dart';

/// Filter chips, in the Stitch order (All / Organize / Edit / Convert / Scan & create / Security / AI / Optimize).
enum _Chip { all, organize, edit, convert, create, security, smart, optimize }

/// Grid order from the Stitch grid (Create, Merge, Split, Compress, Edit, Sign, Fill Forms, Scan…); every other tool
/// follows in registry order.
const _gridFirst = [
  'create_pdf', 'merge', 'split', 'compress', 'edit_text', 'sign', 'fill_forms', 'scan', 'id_scan', 'receipt_scan', //
  'ocr', 'ask_pdf', 'summarize', 'translate', 'protect', 'redact', 'watermark', 'page_numbers', 'pdf_to_office', //
  'office_to_pdf', 'excel_to_pdf', 'web_to_pdf', 'grayscale', 'extract_tables',
];

List<ToolDef> get _gridTools => [for (final id in _gridFirst) ?allTools.where((t) => t.id == id).firstOrNull, ...allTools.where((t) => !_gridFirst.contains(t.id))];

const _chipCategories = {
  _Chip.create: {ToolCategory.create, ToolCategory.read},
  _Chip.edit: {ToolCategory.edit, ToolCategory.sign, ToolCategory.design},
  _Chip.convert: {ToolCategory.convert},
  _Chip.optimize: {ToolCategory.optimize},
  _Chip.organize: {ToolCategory.organize},
  _Chip.security: {ToolCategory.security},
  _Chip.smart: {ToolCategory.smart},
};

/// Stitch "Tools (List View)" and "Tools (Grid View)" (design_reference/phase4): "All Tools" with its count and the
/// list / grid switch; the list keeps search, category pills and grouped category cards; the grid is icon + name.
class ToolsScreen extends ConsumerStatefulWidget {
  const ToolsScreen({super.key});
  @override
  ConsumerState<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends ConsumerState<ToolsScreen> {
  _Chip _chip = _Chip.all;
  String _query = '';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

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
    final grid = ref.watch(settingsProvider.select((s) => s.toolsGrid));
    final premium = ref.watch(isPremiumProvider);
    final width = MediaQuery.sizeOf(context).width;
    void setGrid(bool g) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(toolsGrid: g));
    final gridTools = _gridTools;
    final visible = searchTools(l, _query, within: allTools.where((t) => _chip == _Chip.all || _chipCategories[_chip]!.contains(t.category)));
    final byCat = <ToolCategory, List<ToolDef>>{};
    for (final t in visible) {
      (byCat[t.category] ??= []).add(t);
    }

    final header = Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
      child: Row(
        children: [
          Flexible(
            child: Semantics(
              header: true,
              child: Text(
                l.toolsAllTools,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PType.headlineSm.copyWith(color: c.textPrimary),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: c.containerHigh, borderRadius: BorderRadius.circular(PRadius.pill)),
            child: Text(
              '${allTools.length}',
              style: PType.labelSm.copyWith(color: c.textSecondary, fontWeight: FontWeight.w600),
            ),
          ),
          const Spacer(),
          _ViewSwitch(grid: grid, onChanged: setGrid, listTooltip: l.filesListView, gridTooltip: l.filesGridView),
        ],
      ),
    );

    return Scaffold(
      appBar: MainTopBar(section: l.navTools),
      body: Stack(
        children: [
          const Positioned.fill(child: PdfNovaDecor(style: DecorStyle.tools)),
          CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(grid ? 12 : PSpace.margin, 12, grid ? 12 : PSpace.margin, 0),
                sliver: SliverList.list(
                  children: [
                    header,
                    const SizedBox(height: 12),
                    // Grid: every tool at a glance, without search or categories.
                    if (!grid) _SearchBox(controller: _search, hint: l.toolsSearchHint, onChanged: (v) => setState(() => _query = v)),
                  ],
                ),
              ),
              if (grid)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: width < 340 ? 2 : (width >= 600 ? 5 : 3),
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                      mainAxisExtent: 104 * MediaQuery.textScalerOf(context).scale(13).clamp(13, 18) / 13,
                    ),
                    itemCount: gridTools.length,
                    itemBuilder: (context, i) => _ToolTile(tool: gridTools[i], showPro: gridTools[i].pro && !premium),
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: PdfNovaHScroll(
                    padding: const EdgeInsets.fromLTRB(PSpace.margin, 8, PSpace.margin, 6),
                    spacing: 6,
                    children: [for (final ch in _Chip.values) _Pill(label: _chipLabel(ch), selected: _chip == ch, onTap: () => setState(() => _chip = ch))],
                  ),
                ),
                if (visible.isEmpty)
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 300,
                      child: PdfNovaEmptyState(
                        icon: Icons.search_off_rounded,
                        title: l.toolsNoResults,
                        message: l.toolsNoResultsBody,
                        actions: [
                          PdfNovaSecondaryButton(
                            label: l.toolsViewAll,
                            onPressed: () => setState(() {
                              _query = '';
                              _search.clear();
                              _chip = _Chip.all;
                            }),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  // Edit & Markup leads the list; the other sections keep their order.
                  for (final cat in [ToolCategory.edit, ...ToolCategory.values.where((c) => c != ToolCategory.edit)])
                    if (byCat[cat] != null)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.lg, PSpace.margin, 0),
                        sliver: SliverList.list(
                          children: [
                            PdfNovaSectionHeader(
                              title: categoryTitle(l, cat),
                              dotColor: cat == ToolCategory.smart ? null : _dotColors(c)[cat.index],
                              leadingIcon: cat == ToolCategory.smart ? Icons.auto_awesome : null,
                              trailingText: l.toolsCount(byCat[cat]!.length).toUpperCase(),
                            ),
                            for (final t in byCat[cat]!)
                              Padding(
                                padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
                                child: _ToolListCard(tool: t, showPro: t.pro && !premium),
                              ),
                          ],
                        ),
                      ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(PSpace.margin, 24, PSpace.margin, 0),
                  sliver: SliverToBoxAdapter(child: _SuggestCard()),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Stitch list/grid switch: the list screen shows a round pill track, the grid screen a rounded-xl one.
class _ViewSwitch extends StatelessWidget {
  const _ViewSwitch({required this.grid, required this.onChanged, required this.listTooltip, required this.gridTooltip});
  final bool grid;
  final ValueChanged<bool> onChanged;
  final String listTooltip, gridTooltip;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    Widget option(IconData icon, String tip, bool isGrid) {
      final on = grid == isGrid;
      return Tooltip(
        message: tip,
        child: Semantics(
          button: true,
          selected: on,
          label: tip,
          excludeSemantics: true,
          onTap: () => onChanged(isGrid),
          child: InkResponse(
            onTap: () => onChanged(isGrid),
            radius: 22,
            child: SizedBox.square(
              dimension: 44, // touch target; the visible button is 32
              child: Center(
                child: AnimatedContainer(
                  duration: PMotion.fast,
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: on ? c.brandStrong : Colors.transparent,
                    borderRadius: BorderRadius.circular(grid ? PRadius.sm : PRadius.pill),
                    boxShadow: on ? PShadow.card(c) : null,
                  ),
                  child: Icon(icon, size: 18, color: on ? Colors.white : c.textSecondary),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(color: grid ? c.container : c.containerHigh, borderRadius: BorderRadius.circular(grid ? PRadius.card : PRadius.pill), boxShadow: grid ? PShadow.card(c) : null),
      child: Row(mainAxisSize: MainAxisSize.min, children: [option(Icons.format_list_bulleted_rounded, listTooltip, false), option(Icons.grid_view_rounded, gridTooltip, true)]),
    );
  }
}

/// Stitch search: h-11, rounded-2xl, white, shadow-sm, search icon left and a clear button right.
class _SearchBox extends StatefulWidget {
  const _SearchBox({required this.controller, required this.hint, required this.onChanged});
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  @override
  State<_SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<_SearchBox> {
  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Container(
      decoration: PdfNovaSurface.of(c, radius: 16),
      child: TextField(
        controller: widget.controller,
        onChanged: (v) {
          widget.onChanged(v);
          setState(() {});
        },
        textInputAction: TextInputAction.search,
        style: PType.bodyMd.copyWith(color: c.textPrimary),
        decoration: InputDecoration(
          hintText: widget.hint,
          filled: false,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          prefixIcon: Icon(Icons.search_rounded, size: 20, color: c.textSecondary),
          suffixIcon: widget.controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                  icon: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(color: c.surfaceContainer, shape: BoxShape.circle),
                    child: Icon(Icons.close_rounded, size: 16, color: c.textSecondary),
                  ),
                  onPressed: () {
                    widget.controller.clear();
                    widget.onChanged('');
                    setState(() {});
                  },
                ),
        ),
      ),
    );
  }
}

/// Stitch category pill: h-8 rounded-full; selected on primary-container, others white with shadow-sm.
class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(PRadius.pill),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(PRadius.pill),
          child: Container(
            constraints: const BoxConstraints(minHeight: 32),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: selected
                ? BoxDecoration(
                    color: c.brandStrong,
                    borderRadius: BorderRadius.circular(PRadius.pill),
                    border: Border.all(color: c.brandStrong),
                    boxShadow: PShadow.card(c),
                  )
                : PdfNovaSurface.of(c, radius: PRadius.pill),
            child: Text(
              label,
              style: PType.labelMd.copyWith(color: selected ? c.brandOn : c.textSecondary, fontWeight: selected ? FontWeight.w600 : FontWeight.w500),
            ),
          ),
        ),
      ),
    );
  }
}

List<Color> _dotColors(PdfNovaColors c) => [c.brand, c.iris, c.success, c.warning, c.brand, c.iris, c.success, c.textTertiary, c.brand, c.iris];

/// List view card (the original PDF NOVA tools list): white rounded card, coloured icon tile, title with its
/// NEW / HD / AI badge (and PRO for free users), two-line description and the (i) button for the info sheet.
class _ToolListCard extends ConsumerWidget {
  const _ToolListCard({required this.tool, required this.showPro});
  final ToolDef tool;
  final bool showPro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = tool;
    final a = availabilityOf(t);
    final title = toolTitle(l, t.id);
    final badge = t.badge == null ? null : PdfNovaTag(t.badge!.label(l), tone: t.badge!.tone.tagTone, icon: t.badge!.tone == ToolBadgeTone.ai ? Icons.auto_awesome : null);
    return PdfNovaToolRow(
      icon: t.icon,
      color: t.color,
      title: title,
      subtitle: toolSubtitle(l, t.id),
      badge: badge == null && !showPro
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ?badge,
                if (badge != null && showPro) const SizedBox(width: 6),
                if (showPro) const PdfNovaTierPill(pro: true, label: 'PRO'),
              ],
            ),
      enabled: a == ToolAvailability.ready,
      disabledReason: a == ToolAvailability.needsBackend ? l.toolDisabledNeedsBackend : l.toolDisabledNotReady,
      infoTooltip: l.toolInfoFor(title),
      onInfo: () => showToolInfo(context, ref, t),
      onTap: () => launchTool(context, ref, t),
    );
  }
}

/// Stitch "Can't find a tool?" card: a real way to ask — opens a support e-mail.
class _SuggestCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.container,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.outlineVariant.withValues(alpha: .3)),
      ),
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline_rounded, color: c.brandStrong),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.toolsSuggestTitle, style: PType.titleSm.copyWith(color: c.textPrimary)),
                Text(l.toolsSuggestBody, style: PType.bodySm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StitchSmallButton(
            label: l.toolsSuggest,
            onPressed: () => launchUrl(Uri(scheme: 'mailto', path: AppConfig.supportEmail, query: 'subject=${Uri.encodeComponent('${AppConfig.appName} tool suggestion')}')),
          ),
        ],
      ),
    );
  }
}

/// Grid view tile (Stitch): min-h 104, p-space-sm, rounded-xl white card, 44 px pastel icon tile, 13 px name,
/// all centred; a small PRO pill (free users, Pro tools) or NEW in the corner.
class _ToolTile extends ConsumerWidget {
  const _ToolTile({required this.tool, required this.showPro});
  final ToolDef tool;
  final bool showPro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.pc;
    final t = tool;
    final ready = availabilityOf(t) == ToolAvailability.ready;
    final title = toolTitle(l, t.id);
    final isNew = t.badge?.label(l) == l.badgeNew;
    return Opacity(
      opacity: ready ? 1 : .5,
      child: Semantics(
        button: true,
        enabled: ready,
        label: showPro ? '$title, PRO' : title,
        excludeSemantics: true,
        onTap: ready ? () => launchTool(context, ref, t) : null,
        child: Material(
          color: c.card,
          borderRadius: BorderRadius.circular(PRadius.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(PRadius.card),
            onTap: ready ? () => launchTool(context, ref, t) : null,
            onLongPress: () => showToolInfo(context, ref, t),
            child: Ink(
              decoration: PdfNovaSurface.of(c),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: t.color.withValues(alpha: .12), borderRadius: BorderRadius.circular(PRadius.card)),
                          child: Icon(t.icon, color: t.color, size: 22),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: PType.labelMd.copyWith(color: c.textPrimary, height: 1.2),
                        ),
                      ],
                    ),
                  ),
                  if (showPro) const PositionedDirectional(top: 6, end: 6, child: PdfNovaTierPill(pro: true, label: 'PRO')),
                  if (isNew && !showPro)
                    PositionedDirectional(
                      top: 6,
                      end: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(color: c.successTint, borderRadius: BorderRadius.circular(PRadius.pill)),
                        child: Text(
                          l.badgeNew.toUpperCase(),
                          style: PType.labelSm.copyWith(fontSize: 10, height: 1.1, fontWeight: FontWeight.w700, color: c.successOn),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
