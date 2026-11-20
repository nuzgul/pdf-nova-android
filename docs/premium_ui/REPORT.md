# Premium motion standards — PDF NOVA (2026-11-18)

Owner request (2026-11-18): learn the techniques of two Facebook reels, install them as global rules
("Premium mobile UI standards" in `~/.claude/CLAUDE.md`, rules M1–M6 / N1–N3) and make PDF NOVA the first
implementation. Reel analysis with timestamps: `C:\claude\RANDOM\reports\premium-mobile-ui-reels\analysis.md`.
Branch `claude/premium-motion-ui` (worktree `.claude/worktrees/premium-motion-ui`), merged to master 2026-11-19.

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

## Real phone — Redmi Note 13 (2026-11-19)
Merged to master 2026-11-19 (owner: "Merge it"). Phone check on the Redmi Note 13 (HyperOS, 1080x2400, 60 Hz, 3-button
navigation) with `dist/PDF-NOVA-1.0.0-qa-arm64-premium-motion.apk` (worktree), scripted by adb. Slow motion: the phone
records at 60 fps (`screenrecord --size 540x1200`) and each frame was stepped through; frame rates come from the
compositor's own present times (`dumpsys SurfaceFlinger --latency`). **Developer options → Animator duration scale 5x
does not slow this app down** (dock slide 183–200 ms at 5x, same as 1x): Flutter only reads that setting to turn
animations off when it is 0. Evidence: `docs/premium_ui/evidence/redmi/`.

| Rule | What the phone shows at real speed | Evidence | Result |
|---|---|---|---|
| N1 floating capsule | capsule clear of the 3-button navigation bar and the screen edges | `n1_home_dock.jpg` | PASS |
| N2 sliding indicator | one indicator slides Home → Files with a mid-way frame; 167–183 ms per neighbour, 217 ms across the bar. Choppy: the first frame after a tap takes ~65 ms | `n2_dock_slide_frames.jpg` | PASS (timing in spec) |
| N3 search morph | before the fix: no flight, the first frame after the tap is the finished screen. After the fix (2026-11-19, below): the bar rises into the field over ~7 frames while Home fades | `n3_search_push_frames.jpg` → `n3_search_morph_fixed_frames.jpg` | **PASS after the fix** |
| M1 press | Tools tile darkens and shrinks while held, then the document sheet slides up | `m1_press_frames.jpg` | PASS |
| M3 rolling count | Organize "0 sur 4" → 1 → 2 → 3: the old digit rolls up and out, the new one rolls in with a small overshoot; "sur 4" never moves | `m3_count_roll_frames.jpg` | PASS |
| M4 drag lift | Organize page 4 lifts with a shadow, an insertion bar follows, drop re-flows the grid (`input draganddrop`; `input motionevent` drags are ignored on HyperOS, so Merge's row drag was not exercised) | `m4_organize_drag_frames.jpg` | PASS |
| M5 FAQ expand | panel grows over ~10 frames at 60 fps, the rows below slide down in step, chevron turns to up | `m5_faq_expand_frames.jpg` | PASS |
| M6 success | ring draws clockwise from 12 o'clock and closes (~200 ms), then the tick (~170 ms, short leg then long leg) | `m6_success_frames.jpg` | PASS (order; ~0.4 s total) |
| Remove animations | all three animation scales 0: a tab change is 2 frames, indicator and colours jump | `reduced_motion_dock_frames.jpg` | PASS |
| M2 pull | — | — | not run: needs a signed-in cloud drive |

**N3 finding, root cause and fix (2026-11-19).** Every pushed screen in the app had **no page transition at all**
(Search, Help, tools, viewer: finished on the first frame; the same on the round 22 build). Cause: go_router 18 decides
the page type once by looking for `material_ui`'s `MaterialApp` (the new standalone Material package it imports); PDF
NOVA's `MaterialApp` comes from `package:flutter/material.dart`, a different class, so go_router treated the app as a
plain widgets app and wrapped every `builder:` route in a `NoTransitionPage` (0 ms). Found with an on-device trace
(`dur=0`, `NoTransitionPage`, `MaterialApp` present) and reproduced with a 10-line `MaterialApp.router` test; go_router
18.1.4 behaves the same. Fix (branch `claude/page-transition-fix`): every root-navigator route goes through `_flow`,
which now builds Flutter's `MaterialPage` itself (`lib/app/router.dart`); test `test/widget/page_transitions_test.dart`
(real app: Help and Search are `MaterialPage` with the 450 ms Android transition, mid-transition one frame after the
push; fails on master with `NoTransitionPage`). On the Redmi after the fix: the Help push draws 17 frames over ~450 ms
(fade-forward visible, `page_push_help_fixed_frames.jpg`) and the search bar flies into the field. Frame pacing during
transitions is still ~30–40 fps on that phone (gaps 17–33 ms); that is a separate performance item.

**Transition frame rate (2026-11-20).** Measured with `integration_test/transitions_test.dart` (profile build,
`tool/perf/drive.sh 9dabaeae <log> integration_test/transitions_test.dart`; Flutter's own build / raster time per frame).
Build was ~1 ms a frame everywhere; **raster** was the cost: ~22–23 ms on every frame where Home moved (pops back to
Home, tab switches), 10 ms for a still Home. Switching pieces off one by one: the ambient background and the dock's
shadow changed nothing; **the dock's live blur (`BackdropFilter`, sigma 20) cost ~15 ms a moving frame** (an opacity
fade over a page with a backdrop blur forces an offscreen pass every frame). Fix: on Android the dock is a 98 % opaque
fill (rule V11's fallback); iOS keeps the frosted glass (`lib/app/shell.dart`, guarded in
`test/widget/page_transitions_test.dart`).

| Frames while Home moves (Redmi Note 13) | Before | After |
|---|---|---|
| Back to Home from Search / Help / Merge / viewer: raster p50, frames over 16.7 ms | 22.7–23.3 ms, ~95 % | 7.2–8.2 ms, ~10 % (one run 16.6 ms, 37 %) |
| Tab switch to Home / Files | 21.7 ms, 97 % | 7.4–8.4 ms, ~10 % (first run 16.6 ms, 40 %) |
| Opening a screen (p50 / p90) | 4–6 / ~31 ms | 6–7 / ~25 ms (the new screen's first frames) |

The round 23 session's release-gate phone step was also on the Redmi that morning, so single runs may overlap; the
blur-on vs blur-off comparison was made inside one run, and "before" repeated in three runs (22.6–23.3 ms).

On the phone (2026-11-20, `dock_opaque_rest_and_scrolled.jpg`, `dock_opaque_zoom.jpg`): the opaque dock reads cleanly at
rest; with text scrolled under it the 94 % fill lets that text ghost faintly behind the labels (labels stay readable).
Owner chose 98 % (2026-11-20), checked on the Redmi: the text behind the dock is now 2 grey levels below the dock's own fill (was 9 at 94 %), invisible at normal size (`dock_98_rest_and_scrolled.jpg`, `dock_94_vs_98_zoom.jpg`).
