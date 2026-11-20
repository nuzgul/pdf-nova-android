# Premium UI audit — PDF NOVA mobile (Flutter, Android) — 2026-11-20

Skill: `premium-ui` 2.3.0 (first use on a real mobile project). Branch `claude/premium-ui-mobile` from master `a506259`.
Scope (brief): (a) shared foundation, (b) Home / Files and the PDF viewer with its dock, (c) later screens as later
batches. Not ads, billing, accounts or the AI assistant flows. Brand colours, Inter and `docs/DESIGN_SYSTEM.md` are fixed.

## Project read
- Product: dense PDF tool (reader, 17 page tools, scanner, OCR, conversions). Tone **utility**, density **high**.
- Theme and tokens: `lib/core/design_system/` (`tokens.dart` = `PdfNovaColors` ThemeExtension, `PSpace`, `PRadius`,
  `PMotion`, `PType`, `PShadow`, `PdfNovaSurface`; `theme.dart` = `buildPdfNovaTheme`). Shared widgets: `buttons.dart`
  (`Pressable`, primary / secondary / icon buttons, search field, filter chip, segmented), `surfaces.dart` (cards, rows,
  bars, settings), `feedback.dart` (empty / error / success, refresh, progress, sheet body), `tool_ui.dart`.
- Already done in earlier rounds and **kept**: red identity with measured AA tokens (`r5_ui_test`), one surface
  (hairline + soft shadow), dark surface ladder (canvas < card < containerHigh, i.e. D4 already holds), M1–M6 / N1–N3
  motion (press spring, rolling numbers, drag lift, success mark, sliding dock indicator, search morph), reduced-motion
  paths, 48 dp targets on icon buttons / segmented / toggles (round 23), tabular figures on counters, 98 % opaque main
  dock on Android (owner decision 2026-11-20, measured ghosting at 94 %).
- Verdict: the design is already strong and coherent. Per the skill this round **fixes real defects only** and does not
  redesign.

## Renders ("before")
`docs/ui-premium/before/r5_<screen>_<light|dark>.png` — Home, Files, Tools, Watermark, Read Aloud, Settings, **Viewer**
(added to the dev tool `test/widget/r5_snap_test.dart`, 390 dp, real fonts, reduced motion). Command:
`R5SNAP=docs/ui-premium/before [R5SNAP_ONLY=viewer R5SNAP_H=844] flutter test test/widget/r5_snap_test.dart`.
Note: the thick black ring around the Files FAB and the viewer dock in these PNGs is **not a defect** — flutter_test
draws Material elevation shadows as a solid outline (`debugDisableShadows`).

## Findings (measured; trait vocabulary in brackets)

| # | Where | Finding | Evidence | Trait |
|---|---|---|---|---|
| A1 | Viewer dock (`_ActionDock`) and page scrubber (`_PageScrubber`) | Filled with `c.glass` (85 % white / 82 % slate) with **no blur** while PDF pages scroll under them: page text ghosts through the labels | Owner's Redmi screenshot `docs/round19/phone/2_viewer_bar_fr_fontscale110.png` (paragraph text visible behind "Pages", "Signer"); black text under 85 % glass = 1.41:1 ghost vs 1.04:1 at 98 %; same defect the owner already fixed on the main dock (94 % ghosted, 98 % invisible) | low-contrast |
| A2 | Viewer title bar, "1 / 2" go-to-page pill | Tap target ~24 dp tall (pill 20 + 4 padding) | code `pdf_viewer_screen.dart` `_titleBar`; render | — (hit area) |
| A3 | `PdfNovaFilterChip` (Files filters, Tools categories) | Target 40 dp tall, no larger hit area | `buttons.dart` `minHeight: 40` | — (hit area) |
| A4 | Favourite star on document rows (Home, Files) | Filled star `c.warning` #F59E0B on white card = **2.15:1** (< 3:1 for a meaningful icon, WCAG 1.4.11). Dark #FBBF24 on card 8.97:1 is fine | contrast script below | low-contrast |
| A5 | `PdfNovaDocumentRow` meta line | "2 pages • 3.2 KB • 2:1…" — one line, so the **date / time is cut** on a 390 dp phone (worse in FR / DE) | Home / Files renders | weak-hierarchy |
| A6 | Home recent documents, Files list loading | A centred `CircularProgressIndicator` appears at once while the local list loads (usually < 300 ms) → a spinner flash, and no shape of what is coming | `home_screen.dart:95`, `files_screen.dart:435` | abrupt-state-change |
| A7 | `Pressable` pressed state | Fixed black 8 % overlay: visible on light, almost nothing on dark cards (#1E2738 → #1C2434) | `buttons.dart:67` | no-feedback (dark) |
| A8 | Reading view on dark paper (`_ReflowView`) | Hard-coded lavender accent `#A9A3FF` and its own grey ladder instead of the user's accent (crimson by default) | `pdf_viewer_screen.dart:1391-1397` | generic-palette (off-brand) |
| A9 | Badges across tools (scanner, organize, split, tool tiles, Pro pill, thumb placeholder) | 29 places draw text at 9–10 px | grep `fontSize: (9|10)` | low-contrast / readability |
| A10 | Selected filter chips, viewer Edit PDF button | Red `PShadow.bloom` glow (35 %) — decorative depth on a utility; owner-approved look, so only a proposal | `buttons.dart:385`, viewer dock | no-depth (inverse) |

Contrast measurements (WCAG 2 relative-luminance formula on the token hex values): textTertiary light on card
5.81:1, dark on card 5.84:1, dark on containerHigh 4.87:1; textSecondary dark on card 8.78:1; Signed tag 7.07:1;
light `border` hairline on canvas 1.26:1 (decorative separation only, cards also carry the shadow — kept); `premium`
#D97706 on white 3.19:1.

Kept on purpose: the 92 dp document rows (thumbnail + two lines + tags is the content, not padding), the hairline +
soft shadow surface, the red dock and Upgrade gradients, the background family, Inter and the type scale.

## Selector runs (exact commands)

```
S=~/.claude/skills/premium-ui/scripts/select_patterns.py
# Foundation (first run had unknown values snackbar/empty-state/loading, dark-theme/network-loading/share → re-run)
python $S --platform flutter --framework flutter --app tool --density high --tone utility --dark --a11y strict --screen settings,list --component button,chip,input,sheet,toast,loader,skeleton,theme,surface --traits no-feedback,inconsistent-spacing,harsh-dark-mode --goal "shared foundation for a dense PDF tool: press feedback, buttons, inputs, sheets, loading and empty states, dark theme; restrained depth and motion" --has search,loading,sheet,theme,save,images
#  → UI-BUTTON-006, UI-MOTION-001 (M1), UI-INPUT-011, UI-DARK-004 (D4), UI-PERF-007, UI-COMP-039, UI-DARK-003 (D3), UI-LAYOUT-014
# Home / Files
python $S --platform flutter --framework flutter --app tool --density high --tone utility --dark --a11y strict --screen home,list --component list-row,card,search-field,chip,tab-bar,top-bar,badge --traits generic-cards,weak-hierarchy,cluttered --goal "compact readable document list and home for a dense PDF tool; clear hierarchy, restrained depth" --has search,delete,save,images,sheet,loading
#  → UI-SHADOW-005, UI-LAYOUT-007, UI-LAYOUT-003 (V8), UI-COMP-015, UI-COMP-037, UI-TYPE-004, UI-PERF-002 (P2), UI-COLOR-001 (V5)
# Viewer + dock
python $S --platform flutter --framework flutter --app tool --density high --tone utility --dark --a11y strict --screen detail,editor --component top-bar,tab-bar,button,slider,pager,surface,toast --traits weak-hierarchy,low-contrast,no-feedback --goal "PDF viewer with a floating tool dock and page scrubber: clear tool hierarchy, legible over page content, restrained motion" --has search,save,sheet,images
#  → UI-BUTTON-003, UI-BUTTON-006, UI-MOTION-014 (M14), UI-INPUT-015, UI-NAV-013, UI-COLOR-009, UI-FEEDBACK-021, UI-COLOR-001 (V5)
```

## Direction (one look, restrained)
Keep the existing red-on-neutral utility look; fix legibility and touch. Colour roles unchanged (one accent, neutral
text). Surfaces: opaque (98 %) fills for any bar that content scrolls under, no blur on Android. Depth: hairline + soft
shadow as today; no new glows. Motion: none added; M1 press feedback made visible in dark. Targets ≥ 48 dp via hit
areas larger than the visible control. Loading: nothing for 300 ms, then a static skeleton of the known rows.

Chosen: **UI-COLOR-009** (A1, A4), **UI-BUTTON-003** (A2, A3), **UI-PERF-007 + UI-PERF-002** (A6),
**UI-MOTION-001** (A7, dark adaptation), **UI-DARK-004** (checked: holds already; used to justify A7's lighter pressed
layer on dark). A5 is a plain fundamentals fix (no info lost on a row). A8–A10 are later batches (A8 / A10 touch the
approved look → owner's OK).

## Selector feedback
Wrong for this app:
- **UI-BUTTON-006** "explain, don't disable" (foundation #1, viewer #2): conflicts with a deliberate project rule — tool
  Save / Apply stay disabled until a real change (`ToolScaffold(dirty:)`); nothing is "missing" to explain. The pattern
  fits forms, not editors; the selector should down-rank it for `--app tool` / `--screen editor` or when the brief has no
  form.
- **UI-COMP-015** notification badge (Home/Files #4): the app has no notifications; it matched only `--component badge`
  (tags / count bubbles). Badge records should be split: notification badge vs status tag / count.
- **UI-COMP-039** settings structure and **UI-LAYOUT-014** label proximity (foundation #6, #8): pulled in by
  `--screen settings` and `--component input`; a foundation pass is not a settings page. Minor (my screen value), but
  the selector could weight `--component` above `--screen` for a "foundation" goal.
- **UI-INPUT-011** (outside labels, 2 px offset focus ring): web-form oriented; on Android touch the focus ring is rarely
  seen. Conditional at best for Flutter phones.
- **UI-NAV-013** tab-bar keyboard / overflow behaviour: web-centric; the app has a 4-item dock.
Missed (obvious ones):
- **Opaque fill over scrolling content** (glass without blur ghosts content): the single most visible defect here (A1),
  and the owner had already measured it on this app. Only UI-COLOR-009's "scrim on images" comes close; a dedicated
  "floating bar over content: blur or ≥ 95 % opaque" record for touch platforms is missing.
- **UI-BUTTON-003** hit area was not offered in the foundation run even with `--component button,chip --a11y strict`
  (only in the viewer run): chips at 40 dp are a classic foundation defect.
- **Pressed state on dark** (state layer from the on-colour, not black): M1 says "darken 8–10 %", which is invisible on
  dark surfaces; the recipe should say "darken on light, lighten on dark (on-surface state layer)".
- **Minimum text size** for badges / micro labels (A9): no record surfaced for 9–10 px text.
- **Truncated metadata in rows** (A5): no list-row record about keeping the most useful field visible.
