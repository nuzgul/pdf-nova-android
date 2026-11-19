# Premium motion standards — PDF NOVA (2026-11-18)

Owner request (2026-11-18): learn the techniques of two Facebook reels, install them as global rules
("Premium mobile UI standards" in `~/.claude/CLAUDE.md`, rules M1–M6 / N1–N3) and make PDF NOVA the first
implementation. Reel analysis with timestamps: `C:\claude\RANDOM\reports\premium-mobile-ui-reels\analysis.md`.
Branch `claude/premium-motion-ui` (worktree `.claude/worktrees/premium-motion-ui`), not merged.

## What changed (shared components first)

| Rule | Where it applies in PDF NOVA | What changed | How to see it |
|---|---|---|---|
| M1 press: 95 %, spring back with one overshoot | Every `Pressable` (primary / secondary buttons, filter chips, cards with onTap, home chips) + Tools tiles | `Pressable` (buttons.dart): AnimationController, 100 ms ease-out press-in to `PMotion.pressScale` 0.95, ~8 % darker fill, release = spring (stiffness 400, damping ratio 0.4 → ~1.3 % overshoot, rests in ~0.5 s); Tools `_ToolTile` now uses it (was a bare InkWell). Spec 0.98 (Stitch) replaced by the rule's 0.95 | Hold any primary button (e.g. a tool's Export): it shrinks and darkens; release: it bounces once |
| M2 pull with 35 % resistance | Cloud browser list (the app's only pull-to-refresh) | `PdfNovaRefresh` (feedback.dart) wraps `RefreshIndicator`; the list follows the finger at 35 % on Android's clamping scroll and glides back | Settings → Cloud → a connected drive → pull the list down |
| M3 rolling digits, 100 ms apart | Six live selection counters: Organize pages "x of y selected", Translate / Watermark scope "n pages", Insert pages, Extract images, Metadata "n / m selected" | `PdfNovaRollingNumber` / `PdfNovaRollingText` (rolling_number.dart): odometer strip per digit, right-most first, 100 ms stagger, 350 ms each, easeOutBack, tabular figures | Organize pages → tap pages: the count rolls |
| M4 drag lift 105 %, others slide | Merge list, Image→PDF strip, Scan review strip, Bookmarks (TOC) editor | `pdfNovaLift()` proxyDecorator (surfaces.dart): 1.05 scale, brand border + brand shadow, settles on drop. Others slide with Flutter's reorderable animation (fixed 250 ms, not 200) | Merge → drag a file by its handle |
| M5 card expand ease-out 350 ms | Help FAQ cards, template preview card | `ExpansionTile.expansionAnimationStyle` / `AnimatedSize` → `PMotion.expand` 350 ms + `easeOutCubic` (were 200 ms ease-in / 220 ms) | Settings → Help → tap a question |
| M6 success: circle, then tick, 470 ms | Every tool's success screen (`PdfNovaSuccessState`: tool scaffold, Study, Compare, Premium) | `PdfNovaSuccessMark` (feedback.dart): CustomPainter, circle 0–60 %, tick 60–100 %, tinted disc + glow (was a scaled check icon) | Run any tool to "Done!" |
| N1 floating capsule bar, tinted shadow | Phone bottom dock (`lib/app/shell.dart`) | Full-width glass bar → frosted capsule 70 dp, inset 12 dp, brand-tinted shadow; page still runs under it (bottom padding follows) | Any main tab |
| N2 one sliding indicator | Same dock | Per-tab 16 px underline → one translucent brand rounded square + dot that slides 200 ms (easeOutCubic) to the tapped tab; icon outline→filled kept | Tap Home → Settings |
| N3 search morph | Home search bar → Search screen | `PdfNovaSearchHero`: the bar flies and resizes into the search field (Hero); keyboard opens when the morph ends (was `autofocus`) | Home → tap the search bar, then Back |
| — notification dot (N1) | none | PDF NOVA has no unread state | not applicable |

Reduced motion (Android "Remove animations"): press keeps only the darkening, no pull translation, numbers change at
once, no lift growth, expand / dock slide instant, success mark drawn at once.

## Tests
- New `test/widget/premium_motion_test.dart` (8): press 0.95 / overshoot / rest, reduced-motion press, pull 35 %,
  digit stagger + final value, rolling text reduced motion, lift 1.05 / reduced, success timing split + reduced.
- `flutter analyze`: clean.
- `flutter test test/widget test/tool/snapshot_test.dart`: 484 passed / 33 skipped / 3 failed under parallel load
  (round2 "Saved successfully", round9 Sign, tool_done_restart) — each of the three files passes run alone
  (`--concurrency=1`: 3/3, 10/10, 11/11): the known load flakes.

## Device
Owner moved the check to the emulator (2026-11-18 evening): the Redmi Note 13 is reserved for the round-23 perf runs.
Emulator `Paperly_API35` (Android 15, x86_64, 1080x2400). Before = master QA build (x64, versionCode 14), after =
`dist/PDF-NOVA-1.0.0-qa-x64-premium-motion.apk` (this branch). Same flows, same taps, scripted by adb; recordings by
the emulator console (guest `screenrecord` writes empty files on this image). Evidence in `docs/premium_ui/evidence/`.

| Rule | Before (master) | After (this branch) | Evidence | Result |
|---|---|---|---|---|
| N1 floating capsule | full-width flat bar on the screen edge | inset frosted capsule, rounded, tinted shadow, content runs under it | `before_after_screens.jpg` col 1–2 | PASS |
| N2 sliding indicator | underline fades out on Home, fades in on Settings | one rounded indicator + dot travels Home → Files → Tools → Settings | `strip_dock_…jpg`, `a_dock.webm` | PASS (path); timing see below |
| N3 search morph | field pushed in with the page | bar flies into the field; keyboard opens after the move | `b_/a_search.webm`, screens col 3 | PASS |
| M1 press | tile stays white, opens at once | tile darkens and shrinks while held, then opens | `strip_press_…jpg`, `a_press.webm` | PASS (darken visible; 0.95 / overshoot checked by widget test) |
| M4 drag lift | flat Material elevation, no scale | 105 % lift with brand border and brand shadow; others slide | screens col 4, `a_drag.webm` | PASS |
| M6 success | filled check icon scales in | ring draws clockwise from 12 o'clock, closes, then the tick starts | `strip_done_…jpg`, `a_done.webm` | PASS (order) |
| M2 / M3 / M5 | — | — | widget tests only | not exercised on the emulator (needs a connected cloud drive / Organize / Help flow) |

Timing caveat: the host was at 100 % CPU and low RAM (other sessions' Gradle builds and test suites), and the emulator
dropped frames (duplicated frames at 24 fps): the dock slide and success mark ran visibly slower than their 200 /
470 ms specs. Order and shape are verified; exact speed and spring feel still need a real phone at real speed and at
Developer options → Animator duration scale 5x. Reduced motion was checked by widget tests, not on a device.

Redmi note: on 2026-11-18 19:41 an install of this build on the Redmi succeeded once (HyperOS refused earlier tries),
4 s before the round-23 session's next run, which reinstalled its own build; that session confirmed its numbers are fine.

Pending on a real phone (Redmi, when round 23 releases it): real-speed + 5x checks of all rows above, plus M2 (Cloud
browser pull), M3 (Organize count roll), M5 (Help FAQ expand) and "Remove animations" on.
