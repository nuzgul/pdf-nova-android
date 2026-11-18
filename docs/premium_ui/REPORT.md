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
BLOCKED (2026-11-18 19:15). The Redmi Note 13 (9dabaeae) was busy with the round-23 `flutter drive` run until ~19:10;
once free, HyperOS refused every USB install with `INSTALL_FAILED_USER_RESTRICTED: Install canceled by user` — first
after the on-phone "Installer" prompt (injected adb taps are rejected by HyperOS), then immediately without a prompt.
No QA build is installed on the phone now. Bypassing the confirmation is a phone security setting, left to the owner.

To finish (owner at the phone, PowerShell, `C:\claude\app-pdf-nova\.claude\worktrees\premium-motion-ui`):
`C:\dev\android-sdk\platform-tools\adb.exe -s 9dabaeae install -r dist\PDF-NOVA-1.0.0-qa-arm64-premium-motion.apk`
then tap "Installer" on the phone, and check at real speed and at Developer options → Animator duration scale 5x:
dock tab slide (Home → Settings), Tools tile press, Home search bar → search field and Back, Settings → Help → FAQ
expand, Organize pages selection count roll, Merge drag lift, any tool to "Done!" (circle, then tick), and with
"Remove animations" on: everything instant. Before = master build (r22/v14) for comparison.
