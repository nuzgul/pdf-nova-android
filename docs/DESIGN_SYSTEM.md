# PDF NOVA design system (round 5: red identity)

Source of truth: `lib/core/design_system/` (exported by `design_system.dart`). Screens never hard-code
interface colours; they read `context.pc` (`PdfNovaColors`) and the helpers below. Document content (ink,
watermark palettes, PDF output colours) is not interface colour and is never recoloured.

## Colour tokens (`tokens.dart`)

| Token | Light | Dark | Use |
|---|---|---|---|
| `brand` | `#C62839` crimson | `#FF7A8A` coral red | primary text / icons / outlines / selected borders |
| `brandStrong` | `#B3243A` | `#D0384C` | **filled** primary controls (white text / icon on it) |
| `brandOn` | white | white | text / icons on `brandStrong` |
| `brandTint` | `#FCE4E8` | `#4A1622` | soft primary backgrounds (icon tiles, tags) |
| `brandDeep` (getter) | `#77214C` | `#862B55` | far end of primary gradients (Upgrade, Explore banner, Scan card, PRO pill) |
| `iris`, `aiTint`, `aiOn` | `#7C6EE6`, `#EEF2FF`, `#4F46E5` | `#9D92FF`, 15 % indigo, `#C3C0FF` | supporting / AI colour family |
| `container`, `containerHigh`, `surfaceContainer`, `divider` | neutral greys `#F3F3F8`, `#E8E8F0`, `#EDEDF3`, `#ECECF3` | slate (unchanged) | tracks, secondary buttons, inputs |
| `border` | outline-variant 50 % | white 11 % | the surface hairline |

WCAG AA (white text on the filled primary, ≥ 4.5:1): light `#B3243A` 6.50:1, light `#C62839` 5.58:1, dark
`#D0384C` 4.83:1; `brandDeep` 9.97:1 / 8.43:1. Red text: `#C62839` on white 5.58:1, `#FF7A8A` on the dark card
5.99:1 (on the dark canvas 7.66:1). Every accent's `brandStrong` passes (emerald dark moved to `#047857`, 5.48:1).
`test/widget/r5_ui_test.dart` checks all of them.

Accents (`PdfNovaAccent`, Settings → Appearance): **crimson (default)**, indigo, violet, emerald, blue, rose.
`PdfNovaColors.light/dark` *are* the crimson palette; `withAccent` swaps only the accent fields.

Rules: filled primary = `brandStrong` + `brandOn` (never `brand` as a fill: on dark it is a light coral). Disabled
filled controls use `disabled` (grey) — never a faded red.

## Primary controls

Red background + white icon / text: main CTAs (`PdfNovaPrimaryButton`, FAB), selected filter / category pills,
selected view toggles, the carousel scroll arrows (`PdfNovaScrollCue`), the "More options below" control, Live
Text View while it asks for attention, Upgrade / PRO.

## Surface (`PdfNovaSurface.of`, `PShadow`)

One surface for everything that sits on the background: `card` tone, 1 px `border` hairline, `PShadow.card`
(soft 14 px drop at 6.5 % + 1 px contact shadow; on dark the hairline carries the separation). `raised: true`
uses `PShadow.raised` for tool cards and floating pieces. `PdfNovaCard` (document rows, quick folders, tool
rows, popular tools, settings groups), `PdfNovaFilterChip`, `PdfNovaSearchField`, the Ask Your PDF card and its
chips, the Tools pills / search / grid tiles, the Files storage strip and the Home storage card use it.
Selected = `brand` 2 px border (cards) or a `brandStrong` fill (pills).

## Background family (`decor.dart`)

`PdfNovaDecor(style:)` / `PdfNovaBackdrop(style:, child:)` (round 9 #30, richer but still quiet): soft radial glow,
cropped discs and overlapping "lens" discs, concentric rings and split (gapped) rings, an "orbit" (two arcs of one
circle in red + iris with a bead and a dial of fine ticks), bundles of 2–3 long curves, a fan of parallel hairlines,
small dot grids cut by the edge, a warm arc, and an occasional accent-red arc + bead (2 per main tab) — line work in
the neutral grey (`textTertiary`), fills in red / iris. Low opacity (fills ≤ .11, lines .06–.2, ×1.5 on dark), partly
off-screen, at the edges / empty zones. No sparkles / stars, no page / file icons. Text contrast over the busiest 0.5 %
of pixels is unchanged (old vs new renders: ≤ 0.2:1 apart; `test/widget/r9_look_test.dart` keeps AA there).
Previews: `docs/round9/look/{old,new}_<style>_<light|dark>[_ui].png`, made by
`R9LOOK=docs/round9/look R9LOOK_PREFIX=new flutter test test/widget/r9_look_snap_test.dart`.

| Style | Where |
|---|---|
| `home` | Home |
| `tools` | Tools |
| `files` | Files |
| `settings` | Settings (wiring requested, see the ui requests) |
| `workflow` | behind every `ToolScaffold` body (all tools), Read Aloud, Translate, Study — quietest member, corners only, never animated |
| `banner` | white shapes on the Explore banner (static) |

The PDF canvas itself is never decorated: tool canvases paint their own opaque page backdrop above it.

## Motion rules

- Ambient (background, round 9 #31): only a very small subset moves, on the main tabs only — home / tools: the orbit ring
  turns (60 s) and a pair of long hairlines drifts (34 s, ±12 / 8 px); files / settings: the orbit only; `workflow`
  (every tool, editor, scanner), `banner`: nothing moves — no timer, no scheduled frame
  (`test/widget/r9_look_test.dart`). Each moving shape is its own cached layer (`RepaintBoundary`) under a `Transform`, and the static
  shapes are one more cached layer (round 6: before, every tick re-recorded the static picture, 20 times a second;
  `test/widget/perf_budget_test.dart` checks it stays 0); a 50 ms timer (≈20 updates/s, not a 60 Hz ticker) drives
  the transforms. Static when: reduced motion
  (`disableAnimations` / `accessibleNavigation`), Android battery saver (`pdfnova/intent` → `powerSave`,
  rechecked on resume), app in background, screen not visible (TickerMode), or jank — more than 10 % of the (at least 6)
  frames of a 2 s window over 16.7 ms while a decoration animates stops it for the session
  (`AmbientMotion.offReason == 'jank'`). Widget tests run static unless `AmbientMotion.debugForce` /
  `enabledByDefault` opt in.
- Discovery rows (`PdfNovaHScroll(autoScroll: true)`): Home Ask Your PDF chips, AI document-insights chips. Every
  4 s of no interaction: one 900 ms step of 60 % of the row width (never a page); a touch / swipe / arrow
  pauses it and it resumes after 6 s of quiet; at the end it glides back to the start (1.4 s). Off with
  reduced motion and whenever ambient motion is off. Never on editing controls (opt-in only).
- Cues: "More options below" — a red pill that folds into a 40 px red disc once learned (per tool); each time it
  appears a soft radial glow opens once and the arrow drops through its disc (fade + slide + scale), twice for
  the pill, once for the disc; no loop, no bounce. Live Text View — red primary pill with a light sweep and a
  3.5 % lift, three times, then still; after the first open it eases back to a plain text button for good
  (`learnedHints: liveText`).
- Durations: `PMotion.fast` 120 ms, `base` 220 ms, `slow` 360 ms; ease-out-cubic.

## Performance rules (round 6)

- Blur only where content really passes under a surface: the bottom dock keeps its backdrop blur (lists scroll under
  it); the main-tab top bar has none (nothing scrolls under it, the blur only re-blurred the flat background each
  frame — same pixels).
- Shadows are the soft `PShadow` tokens (alpha ≤ .12, blur ≤ 24 for surfaces; `test/widget/r6_ui_verify_test.dart`).
- A setting that is not part of the theme never rebuilds the app: `PdfNovaApp` watches accent, theme mode, light
  background and locale only.

## Tools

- `test/widget/r5_ui_test.dart` — theme default / AA / saved accent, ambient motion (transform only, reduced
  motion, jank), auto-scroll (fake time), red controls.
- `test/widget/r5_snap_test.dart` — `R5SNAP=<dir> flutter test test/widget/r5_snap_test.dart` renders Home,
  Files, Tools, Watermark, Read Aloud, Settings in light and dark.
- `integration_test/perf_test.dart` — profile-mode frame timings with the animation on / off, and static
  screenshots of the four tabs (pixel-comparable between builds).
- `test/widget/perf_budget_test.dart` — rebuild / repaint budgets (page-position saves, settings, ambient layers).
