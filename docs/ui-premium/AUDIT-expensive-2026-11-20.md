# "Make it expensive" audit — PDF NOVA mobile — 2026-11-20

Skill `premium-ui` 2.6.0, `references/expensive-mode.md` (first real run). Branch `claude/premium-ui-expensive` from master
`b053855`. Asked by the skill-maintenance session on the owner's request ("give me current design screenshot and after
apply make expensive rules screenshots"). Not merged, not pushed: the owner sees the screenshots first.

Device: emulator `Paperly_API35` (1080 × 2400, x86_64 running the arm64 QA build `com.pdfnova.app.qa`; the store app on it
untouched), same snapshot data in both rounds, app theme System, light = `cmd uimode night no`, dark = `night yes`.
Screens and clips are taken by `tool/ui/capture_expensive.sh` and `tool/ui/record_expensive.sh` (identical taps and waits).
Numbers that a still cannot show come from `test/widget/expensive_mode_test.dart` (widget clock, 10 ms steps).

## Result per check (20)

| # | Check | Pattern | Result | Evidence |
|---|---|---|---|---|
| A1 | Pressed state on touch-down, ≤ ~100 ms, no debounce | UI-MOTION-001 | **pass** | `Pressable` (buttons.dart) darkens + sinks on `onHighlightChanged`: 0 ms alone, 100 ms inside a scrolling list (Flutter's and Android's tap timeout, needed so a scroll is not a press). Before = after. |
| A2 | Action confirms on the control; success only when real | UI-FEEDBACK-007/024 | **pass** | Primary buttons show their own spinner (`PdfNovaPrimaryButton(loading:)`); `PdfNovaSuccessState` / success mark appear after the job's future completes (tool scaffolds), never on a timer. |
| A3 | Targets 48 dp, hit area larger than the drawing | UI-BUTTON-003 | **pass** | Fixed in the previous round: icon buttons 48 box around 40–44 circles, filter chips 48 box around 40 pill, switches 48, viewer name block 72. |
| A4 | One focus / selection style per shape | UI-WEB-009 | **pass** | Cards: brand 2 px border; pills: brandStrong fill; segmented: raised card on the track; page thumbs: brand border. One style per shape; keyboard focus rings are not a phone concern here. |
| A5 | Haptic only on moments that matter, same frame as the visual | UI-FEEDBACK-029 | **fixed** | Before: `HapticFeedback.selectionClick` on *every* tap of every button, card and chip (`Pressable`), none on a switch flip or a finished job (measured: tap 1, switch 0, success 0). After: tap 0, switch 1 (`StitchToggle`, in the tap frame), success 1 (`PdfNovaSuccessMark`, in the frame the mark starts). Long-press keeps the platform's own haptic. |
| B1 | Surfaces grow from what was touched, leave the same way | UI-MOTION-007 | **pass** | Popup menus open from their anchor; sheets rise from the bottom edge and leave the same way (platform sheet, `showPdfNovaSheet`); Home search bar morphs into the search field (N3 Hero); pages use the platform push / predictive back. Dialogs fade-scale in the centre (Android convention). |
| B2 | Dragged things follow the finger 1:1 from the grab point | UI-MOTION-024 | **pass** | Flutter `ReorderableListView` / `pdfNovaLift` keep the grab offset; scroll views track 1:1. |
| B3 | A released drag keeps its speed | UI-MOTION-025/011 | **pass** | Platform ballistic scroll physics; sheets dismiss with the fling velocity (see `drag.mp4`, `sheet.mp4`). |
| B4 | Any movement can be grabbed mid-flight | UI-MOTION-017 | **pass** | Scroll flings and programmatic glides stop on touch; the discovery auto-scroll pauses on touch (`PdfNovaHScroll`); back gesture can be cancelled. |
| B5 | Edges resist instead of stopping dead | UI-MOTION-026 | **pass** | Material 3 stretch overscroll on Android; 35 % pull resistance on the cloud list (M2). |
| B6 | No overshoot except after a flick; durations by role | UI-MOTION-023 | **fixed 2026-11-21** (owner: "do whatever u recommend") | Durations follow role (`PMotion` fast 120 / base 220 / slow 360 / expand 350 / tab 200 / success 470 ms). Press release spring `pressSpring` damping 16 → 40 (ratio 0.4 → 1.0): peak 1.013 → ≤ 1.001, rests in ~0.3 s (premium_motion_test). |
| B7 | Expanding content pushes neighbours smoothly | UI-MOTION-015 | **pass** | M5 expand: 350 ms ease-out, neighbours follow (`PMotion.expand`). |
| B8 | Only transform / opacity animate; loops bounded, stop off screen | UI-PERF-008/009 | **pass** | Press = `ScaleTransition`; ambient decor = cached layers under `Transform`, stops off screen / in background / on jank / with reduced motion (perf_budget_test); cues run 2–3 times then rest. Chip colour fades are small paint-only boxes. |
| B9 | Reduced motion honoured, scrolling included | UI-WEB-002 | **fixed** | Before: 8 programmatic scrolls glided 200–520 ms with "Remove animations" on (viewer go-to-page 200 ms, scan-review pager, compare / forms / read-aloud / page-boxes `ensureVisible`, tool "more below" cue 520 ms). After: one helper `PMotion.scroll` (jump under reduced motion; `animateTo` refuses a zero duration) and `PMotion.of` on every site: 0 ms (test B9). AI screens (assistant, translate) were left gliding 220–300 ms. **Completed 2026-11-21:** those two scrolls, the onboarding Next and the editor's zoom-to-object now jump; movement (not fades) is instant too: switch knob, page rotation (Organize), expand / collapse panels (editor, Settings, sign), tool header collapse, "more below" pill, saved-actions slide-in, bottom-bar slide-up, onboarding dots (`PMotion.of`, new `PMotion.size` = 1 ms for `AnimatedSize`, whose zero duration asserts). Colour and opacity fades stay. Test B9 movement: knob at its end in the tap frame, panel collapsed one frame later. |
| C1 | A type style per size; text follows system size | UI-TYPE-008/003/011 | **pass** | `PType`: negative tracking ≥ 16 px (−0.6 at 30 px), positive on 11 px labels (+0.22 / +0.55 caps), hierarchy from weight + size + leading; 11 px floor (previous round); no fixed text heights. |
| C2 | Bars and sheets are layers; soft edges; translucency only on bars | UI-SHADOW-003 | **pass** | Lists scroll under the dock; top bars separate with a 4 % soft shadow, not a divider; Android uses an opaque 98 % bar fill as the fallback (iOS keeps the blur). |
| C3 | Depth by dimming for blocking sheets | UI-COMP-028 | **pass** | Modal sheets and dialogs dim the page (platform barrier); non-blocking panels (viewer dock, reading preferences) do not. |
| C4 | A fixed action bar stays legible over every section | UI-COLOR-013 | **pass** | 98 % bar fill (dock, viewer dock, scrubber, reading bar, editor pills): ≤ 5 grey levels of ghost (previous round, measured on the emulator). |
| C5 | Going back restores the place | UI-NAV-015 | **pass** | Tabs are a `StatefulShellRoute.indexedStack` (scroll and filters kept); the viewer reopens on the last page read. |
| C6 | Back closes the open overlay; focus returns | UI-WEB-004 | **pass** | Android Back closes sheets, menus, dialogs, search and the reading original-page view (`PopScope` in the viewer); focus return is not a touch concern. |

Totals: 17 pass, 3 fixed (A5, B9; B6 on 2026-11-21 after the owner left the choice to me).

## For the owner
- B6: keep the 1.3 % release overshoot on presses (M1, approved 2026-11-18) or switch to a critically damped return
  (`pressSpring` damping 16 → 40: no overshoot, rests in ~0.3 s). One token; nothing else changes.
- ~~AI screens still glide under "Remove animations"~~ fixed 2026-11-21 (with every other movement animation, B9).

## Screenshots / clips
`docs/ui-premium/expensive/before/` and `after/` (same names), copied to
`C:\claude\RANDOM\premium-ui-tests\pdfnova-mobile-expensive\before\` and `after\`. A still shows no difference for A5 and
B9 (haptics, reduced-motion scrolls); the screenshots are there to prove nothing visual moved.
