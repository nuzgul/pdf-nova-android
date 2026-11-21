# Handoff entries of the premium-ui sessions (2026-11-20/21), superseded by the summary in docs/HANDOFF.md

**"Make it expensive" run (2026-11-20/21; branch `claude/premium-ui-expensive`, merged to master 2026-11-21 on the owner's
"Yes, merge", not pushed; audit `docs/ui-premium/AUDIT-expensive-2026-11-20.md`).** Premium-ui 2.6.0 expensive mode, first real run:
20 checks — 17 pass, 2 fixed (haptics only on switch flips and real successes, not every tap; programmatic scrolls jump
under reduced motion via `PMotion.scroll`), 1 left for the owner (B6: the 1.3 % press release overshoot of M1 vs "no
overshoot"; on 2026-11-21 the owner left it to me: applied, `pressSpring` damping 16 → 40, no overshoot, rests in ~0.3 s). Before / after: 12 emulator screenshots + 4 clips each in
`docs/ui-premium/expensive/`, copied to `C:\claude\RANDOM\premium-ui-tests\pdfnova-mobile-expensive\`; pixel-identical
except Home's auto-scrolling chip row (both fixes are non-visual). Scripts `tool/ui/capture_expensive.sh`,
`record_expensive.sh`. Pending: real-phone feel of the haptics and the new press return (phone not connectable 2026-11-21).

**Premium UI round 2 (2026-11-20, owner: "finish everything"; merged to master and pushed; device check done on the
emulator on the owner's "Use emulator" — the Redmi was not connected; results `docs/ui-premium/PROGRESS.md`).** The emulator
run found and fixed four more defects: a 95 % reading-view bottom bar, red fill used as text on dark panels, 90-92 % editor
pills over the page, and solid tags with white labels on light fills in dark (AI Copilot 1.6:1). S3: the viewer name + "x / n" block is
the Go to page button (72 dp target, no visual change). B3: reading view on dark paper uses the user accent made
readable (`PdfNovaColors.readable`, was fixed lavender). B4: no interface text under 11 px (`PType.micro` 11 px, 18
overrides removed; PDF template output untouched). B5: no red glow on selected filter chips. B6: off switches
(StitchToggle + themed Switch) get a 2 px `outline` edge (1.7:1 → 4.5:1) and a 48 dp touch box. Tests: analyze clean;
full suite 1,448 passed / 68 skipped / 0 failed (worktree with `test_assets` linked); perf 7/7; `premium_ui_mobile_test` 13/13.
QA APK build was started in the worktree (`build/app/outputs/flutter-apk/app-qa-release.apk`; log in the session scratchpad).
Open: a Redmi / S24 pass of the same checks (the emulator stands in for now); the 11 px badges in tool screens were only
checked in host renders. QA APK `dist/PDF-NOVA-1.0.0-qa-arm64-premium-ui.apk` in the worktree (not on any phone).

**Premium UI skill round (2026-11-20; branch `claude/premium-ui-mobile`, merged to master 2026-11-20 on the owner's "Yes, full suite + merge"; `docs/ui-premium/` AUDIT, PLAN,
PROGRESS, before / after renders).** The global `premium-ui` skill (v2.3.0) applied to the mobile app; the design was
already strong, so only measured defects were fixed, in the design system: `PdfNovaColors.barFill` (98 %, the owner's dock
value) now also fills the viewer dock and page scrubber (page text ghosted through the 85 % glass); the pressed layer is
the text colour at 8 % (visible on dark); filter chips answer in 48 dp; favourite star 3.19:1 (was 2.15:1); document rows
show the date (meta on 2 lines, rows ~20 dp taller on phones); `PdfNovaListSkeleton` (300 ms delay, static rows) replaces
the spinner flash on Home / Files. `r5_snap_test` can render the viewer (`R5SNAP_ONLY=viewer R5SNAP_H=844`). Tests:
analyze clean; `premium_ui_mobile_test` 8/8 + 22 related widget files pass (54 + 183). Open for the owner: the viewer
"1 / 2" pill is a 24 dp target (PLAN S3, three options); later batches B3–B6 (reading-view lavender accent, 9–10 px
badges, bloom glows, other screens). Pending device check: viewer dock over real pages, pressed layer on dark, skeleton
on a slow first open. Full suite before the merge (gate style): 1,338 passed / 98 skipped / 38 failed — all 38 in 8 files
that need git-ignored data a worktree lacks (`test_assets/`, `test/fixtures/test_signer*.p12`; linked / copied from the
main checkout, then those 8 files 236 passed / 1 skipped / 0 failed); perf budgets 6/7, the 7th (tool search 265 vs
250 ms wall-clock, PC shared with another session) passes alone 2/2. **On "proceed":** owner's OK on S3 / B3–B6.

