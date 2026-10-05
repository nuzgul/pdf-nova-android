# PDF NOVA design system — "Luminous Utility" (Stitch asset 0d9828d0a9934c81a94082127f02343f)

Retrieved with `stitch-api/list_design_systems(projectId=3398896760604376403)`. Implemented in
`lib/core/design_system/tokens.dart` + `theme.dart`.

## Colors (light)
| Token | Value | PDF NOVA token |
|---|---|---|
| Canvas (Level 0) | `#FAF8FF` (screens) / `#F9FAFC` (spec prose) | `canvas` |
| Card (Level 1) | `#FFFFFF` + 1px `rgba(15,23,42,.06)` | `card`, `border` |
| Container slate | `#F2F3FF` / `#F0F3F8` | `container` |
| Container high | `#E5E7F6` | `containerHigh` |
| Primary (Deep Indigo) | `#4F46E5` | `brand` |
| Primary strong (filled CTAs) | `#3525CD` | `brandStrong` |
| Electric Iris | `#7C6EE6` | `iris` |
| AI tint | `#EEF2FF` | `aiTint` |
| On-surface | `#171B26` | `textPrimary` |
| On-surface-variant | `#464555` | `textSecondary` |
| Slate (inactive tabs) | `#64748B` | `textTertiary` |
| Outline variant | `#C7C4D8` | `disabled` |
| Emerald | `#10B981` (tint `#6FFBBE`, on `#005338`) | `success*` |
| Amber | `#F59E0B` | `warning` |
| Premium gold | `#D97706` | `premium` |
| Error | `#BA1A1A` (crimson `#EF4444` for destructive) | `error` |

## Colors (dark, from spec)
Base obsidian `#0B0F19`, slate canvas `#131A29`, midnight card `#1E2738`, borders `rgba(255,255,255,.08)`,
AI tint `rgba(91,77,255,.15)`, glass `rgba(19,26,41,.82)`.

## Typography — Inter
display-lg 30/38 700 −0.02em · headline-lg 26/34 600 · headline-md 22/28 600 · headline-sm 18/24 600 ·
title-md 16/22 600 · body-lg 16/24 · body-md 14/20 · body-sm 13/18 · label-lg 14/20 500 · label-md 12/16 500 ·
label-sm 11/14 600 · micro 10/12 600 +0.04em. Tabular figures for sizes/pages.

## Spacing / radius / elevation
4px sub-grid, 8px rhythm. Margins 16/20, gutters 12/16, space 4/8/16/24/32.
Radius: badge 6, sm 8, input 12, button 14, card 16, sheet 24, pill 9999.
Level 1 shadow `0 2 8 -2 @4%` + `0 8 24 -4 @6%`; Level 2 glass blur 20; Level 3 `0 16 36 -8 @16%`;
luminous bloom `0 8 20 -4 rgba(79,70,229,.35)`.

## Components
Primary button 48px (+inset highlight, press scale .98); ghost button on container fill; quick actions 64px
rounded squares, Scan = gradient `#4F46E5→#7C6EE6`; document card 16px radius with 6px thumbnail radius;
AI badge indigo tint w/ sparkle; bottom nav 4 tabs, glass, 64px, active indigo + 16×3 pill.
Icons: Material Symbols Outlined → Flutter `Icons.*_outlined/_rounded`.
