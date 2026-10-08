# Round 9 — report (2026-10-09)

Owner request: `docs/round9/OWNER_REQUEST.md`. Plan / shared API: `docs/round9/SPEC.md`. Per-area logs: `docs/round9/progress_*.md`.
Evidence: host tests (named below), device runs `docs/round9/qa/{light,dark}/` (emulator Paperly_API35, prod debug build,
`integration_test/round9_device_test.dart`, runner `docs/round9/qa/run_r9_device.sh`). No physical phone was connected.

## The 20 points
1. **Full-screen icon** — one `DocumentFullscreenControl` (lib/features/tools/document_canvas.dart) in the top-right corner of
   the page canvas of every page tool (Edit PDF, Sign, Annotate, Redact, Whiteout, Crop, Watermark, Page Numbers, Header &
   Footer, Add Image, Add Link, Create form, Stamps, OCR, Compare, Letterhead, Grayscale, Resize; Fill forms on its document
   card). The header button is gone. Device: 17 tools, light AND dark, 0 failures (header hidden, page > 80 % of the screen, exit on the canvas).
2. **Canvas** — page rows, file-name subtitles, helper banners and frames removed; tool header 56 → 52 dp; preview-first
   tools give the page 68 % of the body (A4 fills the phone width). Page height on the 411 × 914 dp emulator: Edit PDF 710 dp,
   Create form 644, Sign 570, Annotate 505 (page first, ~70 %), preview-first tools 529 dp = 58 % of the screen (dark run, after
   the last change; round 8: ≈ 340 dp under a 44 dp navigator row).
3. **Side page navigation** — `DocumentCanvas`: ‹ n on the left, n+2 › on the right, vertically centred, the unavailable side at
   35 % opacity, plus a small "n / N" counter top-right. No navigation row anywhere (checked per tool on device).
4. **Dirty-state rule** — `ToolScaffold(dirty:)`: hidden, no reserved space, slides up + fades in on the first real change; used
   by every modifying page tool; undo back to the start hides it again (Edit PDF, Whiteout); page turns / tabs / selection /
   zoom do not count. Device: "nothing to apply on open" + "turning a page is no change" for 16 tools; OCR keeps its Run action
   (it processes the opened file, there is nothing to change); Compare's Export appears with a result.
5. **Page Numbers existing numbering** — PDF NOVA writes numbers in an optional-content layer "PDF NOVA page numbers" + its
   settings as JSON in the document info. On open the tool shows "Page numbers added with PDF NOVA", preloads position,
   format, font, size, colour, start, range, margins; Apply removes the old layer and writes the new one (no second layer).
   Foreign numbering → a notice only. Host: page_numbering_test, round9_design_tools_test (3-page real PDF: 3,4,5 → 5,6,7,
   one number per page, top right). Device (dark): numbered 1, 2, 3 → reopened → found → top right from 5 → exactly 5, 6, 7.
6. **Header/Footer auto-dirty** — fixed. Cause: the starting settings pre-filled the footer (file name, Page X of Y, date).
   Opens empty, no Apply; typing shows Apply; clearing hides it. Host + device (reopened file: only the typed footer on every page).
   Left / Center / Right are compact tabs per section; "Previewing page…", file name and the description under the page are gone.
7. **Redact** — colour = a dot in the top options toolbar (opens the shared colours + More colours); no section under the page;
   Apply only after the first area; concise modal "Redaction permanently removes the selected content and cannot be undone
   after saving." [Cancel] [Apply Redaction]. Device: Cancel keeps the marks; Apply → text gone from the page and the bytes.
8. **Object controls** — one model everywhere (text, image, signature, shape, line, whiteout mask, redaction / link boxes,
   stamp, watermark): delete X top-right, one resize corner bottom-right, rotate where it applies, drag to move; the extra
   stretch handle on pictures / signatures was removed; correct at 2.5× zoom (object_controls_test). Crop keeps its frame handles.
9. **Palm rejection** — ON by default; active once a stylus has touched the screen (finger-only phones still draw); green dot
   pulses 1.0 → 1.08 → 1.0 (2.4 s, still with reduced motion). Host-tested incl. a stylus pointer; no stylus on the emulator.
10. **Logo** — +30 %: main tabs 30 → 39 dp, tool headers 20 → 26 dp, light/dark artwork, no clipping (round8_gaps_test #13).
11. **Intro** — both videos re-cut from the originals to exactly 2.750 s (66 frames), no audio track; transition at 2.75 s
    with a 280 ms crossfade; plays once per cold start (video_intro_test, 8 tests).
12. **Google / Facebook / Microsoft** — the three rows + OR + Continue with Email always show (no Yahoo button). Google and
    Microsoft run the real Firebase flows when configured. Facebook: Firebase alone cannot do it on Android (Facebook TOS);
    the owner OK'd the Facebook SDK, then parked Facebook ("forget the facebook for now"): the row says Configuration required;
    the started SDK work is on branch `worktree-agent-a00959a53ef1f5561` (not merged). Email verification refresh: resume →
    reload + token refresh → Verified (account_verification_resume_test). No real sign-in tested (no provider apps yet).
13. **Dropbox remaining** — create a Dropbox app (Scoped, Full Dropbox), tick account_info.read, files.metadata.read,
    files.content.read, files.content.write; redirect URIs `com.pdfnova.app.oauth://callback` and
    `com.pdfnova.app.qa.oauth://callback`; allow PKCE public clients; send the App key (→ PDFNOVA_DROPBOX_APP_KEY). No secret.
14. **OneDrive remaining** — Entra app registration (any org + personal accounts), platform "Mobile and desktop
    applications" with the same two redirect URIs, public client, Graph delegated offline_access, User.Read, Files.ReadWrite;
    send the Application (client) ID (→ PDFNOVA_MS_CLIENT_ID). No secret. Microsoft SIGN-IN is a separate Firebase step
    (Entra web app + secret pasted by the owner in Firebase). Full steps: `docs/round9/OWNER_CLOUD_AUTH.md`.
15. **Quick actions + icon** — ON by default (asked once after onboarding on Android 13+; a stored OFF stays OFF; blocked state
    with Open settings); Scan / Edit PDF / Sign PDF / Ask AI + X. New white VectorDrawable small icon traced from the mark
    (`docs/round9/notification_icon_preview.png`), crimson accent. Device: posted by the app itself at start with default
   settings (dumpsys: channel quick_actions, colour #C62839); status-bar icon crisp and recognisable (`docs/round9/qa/notif/`).
   Deep links: round 8 routing tests still pass; not re-tapped on the emulator this round.
16. **Settings** — Account & Plan, Appearance, Documents & Viewer, Scan & OCR, Storage, Cloud Drives & Sync, Processing & AI,
    Security & Privacy, Notifications & Quick Actions, Support, About (settings_order_test). Restore purchases added.
17. **2-line rule** — `ClampedDescription`: max 2 lines, ⓘ only when clamped, opens the full text in the shared sheet; every
    Settings row; tool descriptions fit 2 lines in all 6 languages (clamped_description_test). 8 title-repeating descriptions
    removed, 19 tool descriptions shortened.
18. **Background** — more rings, dial ticks, hairline curves, lens discs, two red accents per main tab; tool screens calmer and
    static; one ring (60 s) + one line pair (34 s) move on Home/Tools only, transform-only, off with reduced motion / hidden
    route / battery saver. Text contrast unchanged (≥ 7:1). Static layer painted once over 8 s of motion (r9_look_test).
    Previews: `docs/round9/look/`. Phone frame timings not measured (no phone).
19. **analyze / tests** — flutter analyze: no issues. Full host suite: 995 passed, 44 env-gated skipped, 0 failed (before the
    final 68 % share change; the 103 layout / tool tests rerun after it: all pass).
20. **Blockers** — physical phone (stylus palm rejection, notification look on a real shade, frame timings); provider apps:
    Dropbox app key, OneDrive client ID, Microsoft sign-in (Entra + Firebase), Facebook (parked; Meta developer registration
    is the owner's step); privacy / data-deletion pages on pdf-nova.com; Play app-signing SHA-1 at launch.

## Known limits
- Header & Footer: the top-right header zone sits under the canvas corner controls; edit it with the Right tab.
- Page Numbers: without stored settings, numbering that starts after page 12 is found at Apply, not on open.
- OCR keeps its Run button visible (nothing to change before running it).
