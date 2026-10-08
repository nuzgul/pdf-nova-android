Continue modifying the EXISTING PDF NOVA Flutter app.

This is a GLOBAL UX CONSISTENCY + DOCUMENT-CANVAS EXPANSION + AUTH/CLOUD + POLISH pass.

IMPORTANT:
- Do NOT redesign unrelated workflows.
- Do NOT fix only one screen.
- Every requirement marked GLOBAL must be implemented through reusable components so the same behavior applies across ALL compatible tools.
- Preserve all working functionality.
- The PDF/document itself must receive MAXIMUM practical screen space.
- Do not claim anything is fixed until tested on real files.

1. GLOBAL FULLSCREEN / EXPAND ICON
Across EVERY PDF-based tool, including: Edit PDF, Sign PDF, Annotate, Redact, Whiteout, Crop, Watermark, Page Numbers, Header & Footer, Add Image, Add Link, Forms, Stamps, OCR, Compare, etc.
Place the Fullscreen / Expand-document icon: TOP-RIGHT CORNER OF THE PDF/PAGE PREVIEW. It should visually belong to the document canvas, not to a random toolbar.
On tap: expand the PDF similarly to CamScanner's document-focus experience; hide non-essential controls; maximize page width/height; keep essential exit/fullscreen control accessible.
Create ONE reusable DocumentFullscreenControl.

2. MAXIMIZE PDF PAGE SIZE EVERYWHERE
GLOBAL RULE: The document/page must be as large as reasonably possible.
Reduce: unused margins; unnecessary left/right empty space; tall helper banners; redundant page-number rows; oversized bottom bars; excessive top-toolbar padding.
Do NOT keep shrinking the PDF just to make space for settings. Use overlays/floating controls where appropriate.

3. REMOVE OLD PAGE NAVIGATION ROW EVERYWHERE
I am repeating this because it is still present in some tools.
REMOVE page-navigation rows such as: < 1 / 2 >, Page 1 of 2, Page 1 sur 2 from BELOW the document.
DO THIS IN EVERY TOOL. Do NOT reserve an extra horizontal row just for page navigation.

4. NEW PAGE NAVIGATION — GLOBAL
For multi-page PDFs: place navigation vertically centered beside the page.
Concept: < 1        PAGE        2 >
More precisely: LEFT side of page: ‹ 1 ; RIGHT side of page: 2 ›
Current/unavailable direction: lower opacity.
Example on page 1/2: LEFT ‹ 1 low opacity because already on page 1; RIGHT 2 › full opacity.
After user navigates to page 2: LEFT ‹ 1 full opacity; RIGHT 2 › low opacity.
Controls should be: floating; compact; vertically centered relative to PDF; not consume document height.
For documents with more pages: show previous/next page number dynamically. Example page 4/12: ‹ 3          5 ›
Optionally show tiny 4 / 12 as an unobtrusive overlay only if useful.

5. SINGLE-PAGE DOCUMENT
If document has only ONE page: do NOT display useless left/right navigation.
You may show 1 / 1 compactly in the top-right canvas area.
If this occupies the old fullscreen location: move fullscreen icon slightly nearby in a logical position.
Never reduce PDF size for 1/1 navigation.

6. GLOBAL SAVE / APPLY / EXPORT RULE
THIS MUST APPLY TO ALL MODIFYING TOOLS.
Large primary buttons such as: Save, Save as new PDF, Apply changes, Apply redaction, Apply numbering, Apply annotation, Export, Convert, Finish & Process must NOT appear simply because the tool opened.
Initial state: NO DIRTY CHANGE → primary commit button hidden → no reserved bottom space.
Only after the user performs a REAL modification: isDirty = true → smoothly reveal the action button. Use a subtle slide/fade from bottom.
Examples: Open Annotate → no Save button. Draw first annotation → Save changes appears. Open Page Numbers → no Apply button. Place/configure page numbers → Apply page numbers appears. Open Header/Footer → no Apply button. Actually add/change something → Apply changes appears.
Implement one shared DirtyDocumentSession/DirtyState mechanism.

7. PAGE NUMBERS TOOL — EXISTING NUMBER DETECTION
In the Page Numbers tool: If PDF NOVA previously added numbering to the document: detect it when possible.
Allow the user to: select existing numbering; reposition; change format; font; size; color; starting number; page range; alignment; margins.
Do NOT blindly add another page-number layer over the previous one.
Persist metadata when PDF NOVA creates numbering where appropriate so future editing can identify it reliably.
Also: hide "Apply numbering" until something actually changes.

8. HEADER & FOOTER — CLEANUP
In Header & Footer: REMOVE redundant navigation/info above/below the PDF such as: Previewing page 1 of 2; file-name repetition; unnecessary description under PDF.
Use the global side-page-navigation system instead.
Immediately BELOW the PDF preview, the FIRST controls should be the relevant tabs/settings.

9. HEADER/FOOTER TABS
For Header and Footer alignment: Left Center Right should appear as compact side-by-side tabs. Example: [ Left ] [ Center ] [ Right ]
This is much easier than large separated fields.
Keep separate Header / Footer sections but make alignment selection compact.

10. HEADER/FOOTER AUTO-DIRTY BUG
Current bug: Open Header/Footer → something is automatically inserted into Footer → app immediately thinks document changed → Save/Apply button appears.
FIX THIS. Opening the tool must NOT modify the PDF.
Initial state: workingDocument == committedDocument; isDirty = false.
Only explicit user actions may create changes.

11. PINCH-TO-ZOOM HELPER — SIZE-AWARE
Current "Pinch with two fingers to zoom" can overflow small PDF canvases. Fix globally.
FIRST APPEARANCE: centered relative to the PDF canvas; text width LIMITED to available page/canvas width; never overflow outside the PDF workspace; wrap normally if PDF is narrow; remain readable; animated hand icon independent of text.
If page is small: use smaller max-width / appropriate wrapping. DO NOT make text tiny merely to fit.

12. PINCH HELPER AFTER USER INTERACTION
After user taps/interacts with page: remove helper text; keep only hand/gesture icon; reduce icon size; reduce opacity; KEEP subtle animation; move it to top-right near the PDF corner.
Do not cover fullscreen button.
If user explicitly taps the small hint icon: dismiss it fully.

13. GLOBAL COLOR CONTROLS
Across: Annotate, Shapes, Text, Highlight, Whiteout, Redact, Watermark, Stamps, Draw, Signature, etc. reduce: color-circle diameter; space between circles; padding around color palette; vertical height.
The visual circles should be noticeably smaller. Keep accessible tap targets using invisible/extended hit areas.
Add: More Colors for full picker.

14. REDACT — COLOR IN TOP TOOLBAR
Move Redaction Color selection into the Redact top options toolbar. Do NOT reserve a large separate section below the PDF. Use a compact color indicator/picker.

15. REDACT — ACTION BUTTON
Initial: no Apply button. After first real redaction area is added: show: Apply redaction smoothly.
Before destructive execution: show confirmation.
Instead of a large permanent warning paragraph, use a concise confirmation modal:
"Redaction permanently removes the selected content and cannot be undone after saving."
[Cancel] [Apply Redaction]
Optional stronger confirmation: first tap opens warning; second explicit confirmation performs redaction.
Do not force user to read a permanent warning taking document space.

16. OBJECT CONTROLS — GLOBAL STANDARD
IMPORTANT GLOBAL RULE: Whenever user adds/selects an object on a PDF: text, image, signature, shape, redaction box, whiteout, link, stamp, annotation, etc. use consistent direct-manipulation controls.
Selected object should have: TOP/appropriate corner: [X] or trash icon = Delete; ONE resize handle: bottom-right corner; ONE rotate handle: keep visible where rotation applies; Object itself: drag anywhere to move freely.
Do NOT surround objects with excessive 8-point resize handles if not necessary.
Prefer modern compact object manipulation similar to the reference screenshot.
Maintain correct behavior under zoom.

17. ANNOTATE PDF — PALM REJECTION
Palm Rejection must default to: ON where supported.
Status indicator: green dot.
Animate the green dot continuously and subtly: scale 1.0 → approx 1.08 → 1.0. Slow smooth loop. No aggressive blinking.

18. LOGO — +30%
The PDF NOVA logo in the top app bar is still too small. Increase its visible size by approximately: 30%
while keeping: aspect ratio; vertical alignment; header balance; no clipping.
Use correct light/dark logo assets. Do not enlarge the entire toolbar unnecessarily.

19. STARTUP INTRO — SHORTER
Current startup intro is too long. Cut it to: 2.75 seconds maximum.
Use: 00:00 → 00:02.75 for both Light and Dark intro videos.
Mute audio completely. At 2.75 sec: smoothly transition into app. Do not replay during normal navigation.

20. LOGIN / REGISTER PROVIDERS
Current authentication UI is missing providers. I expect:
[Google] Continue with Google
[Facebook] Continue with Facebook
[Microsoft] Continue with Microsoft
──────── OR ────────
[Mail] Continue with Email
Yahoo users should be able to register/login through normal email/password because Yahoo is an email provider.
Do NOT add a fake "Sign in with Yahoo" button unless we implement a real Yahoo OAuth provider.
Google: official Google icon. Facebook: official Facebook icon. Microsoft: official Microsoft icon.

21. EMAIL VERIFICATION REFRESH
Preserve previous requirement: after user verifies email externally: return/resume app → reload user/session → status immediately becomes Verified. No logout/login required.

22. DROPBOX — WHAT IS NEEDED
Finish all app-side Dropbox integration possible.
For production Dropbox connection I may need to provide/configure: Dropbox App Key / OAuth Client ID; exact redirect URI; Android deep-link/callback configuration; required scopes in Dropbox Developer Console.
Use OAuth + PKCE. DO NOT require a client secret inside the mobile APK.
At final report tell me EXACTLY which Dropbox values are still missing.

23. ONEDRIVE — WHAT IS NEEDED
Finish all app-side OneDrive integration possible.
For production OneDrive I may need: Microsoft Entra/Azure App Registration Client ID; supported account type/tenant configuration; redirect URI; package/deep-link config; Microsoft Graph delegated permissions.
Expected Graph permissions only as needed, for example: User.Read, Files.ReadWrite, or the smallest scopes required by implementation.
Use OAuth/OIDC + PKCE / MSAL-style public-client architecture. DO NOT put a client secret in the mobile APK.
At final report tell me EXACTLY what remains.

24. FULLSCREEN EXPANSION LIKE CAMSCANNER
Document Focus/Fullscreen should feel similar in purpose to CamScanner: tap expand → PDF occupies almost entire available screen → UI chrome minimizes → controls become overlays → exit control remains accessible.
Do not copy CamScanner visuals/assets. Match the efficiency of its canvas usage.

25. QUICK ACTION NOTIFICATION — DEFAULT ON
PDF NOVA Android Quick Action notification should be: ON BY DEFAULT for eligible Android versions after notification permission is granted.
Actions: Scan, Edit PDF, Sign PDF, Ask AI, plus: X dismiss. Add setting to disable it.

26. QUICK ACTION NOTIFICATION ICON QUALITY
Current notification icon/logo is low quality compared to CamScanner. Fix it.
Android notification icons have platform-specific requirements. Create proper high-quality assets: monochrome notification small icon where Android requires it; correct transparent vector/white silhouette; proper density resources; high-resolution large icon where used; no tiny logo floating inside excessive transparent padding.
The PDF NOVA identity must remain recognizable.
Do NOT simply use a full-color PNG as Android's monochrome status icon if Android will destroy its appearance.
Test on real device.

27. SETTINGS — ACCOUNT FIRST
Reorganize Settings. FIRST section: ACCOUNT & PLAN (Manage Account, Sign In / Profile, Pro status, Restore Purchase, Connected account).
SECOND: APPEARANCE (Theme, Accent, viewer appearance). Then arrange remaining sections logically.
Recommended: 1. Account & Plan 2. Appearance 3. Documents & Viewer 4. Scan & OCR 5. Storage 6. Cloud Drives & Sync 7. Processing / AI 8. Security & Privacy 9. Notifications / Quick Actions 10. Support 11. About

28. DESCRIPTION LENGTH RULE
GLOBAL Settings/Tool description rule: Maximum visible description: 2 lines.
If description requires more than 2 lines: truncate/clamp it. Add: ⓘ information icon. Tap: open bottom sheet/modal containing full explanation.
Use the same reusable information system already used in Tools.
Do not fill screens with long explanatory paragraphs.

29. REDUCE UNNECESSARY COPY
Perform a global UI text audit. Remove descriptions that repeat the title.
Example: Title already says: "Default save location". Do not write 4 lines explaining the obvious unless needed.
Prioritize: Title; Current value/control; very short description; info icon for details.

30. BACKGROUND — MORE VIVID BUT ELEGANT
Current background can feel too empty. Improve the existing PDF NOVA visual system with MORE: circles; partial circles; arcs; geometric lines; curves; subtle layered shapes.
But keep it: MODERN ELEGANT PREMIUM PROFESSIONAL. Do NOT make it childish or busy.
Use: varying sizes; partial off-screen geometry; very low-opacity line work; occasional accent-red elements; dark/light-theme-aware colors.
Avoid: sparkles; stars; AI cliché graphics; random document icons.

31. BACKGROUND MOTION
A very small subset of background geometry can animate. Examples: ultra-slow circle rotation; subtle line drift; gentle parallax/translation.
Only if performance stays smooth. Use transform/opacity-based animation. Respect reduced-motion settings. Do not cause editor/scanner performance issues.

32. EDIT PDF / OTHER TOOL TOP TOOLBARS
Trim unnecessary vertical padding in top toolbars. Keep: icons accessible; text readable; but maximize canvas space.
Toolbars should feel compact, professional, dense enough for productivity.

33. PAGE NUMBERS VS PAGE NAVIGATION — DO NOT CONFUSE THEM
"PAGE NAVIGATION" means moving between PDF pages. Example: ‹ 1       2 › This must be moved to the sides of the PDF globally.
"PAGE NUMBERS TOOL" means adding visible numbers such as: 1, 2, 3 inside the PDF. Do NOT confuse these two concepts.

34. GLOBAL DIRTY-STATE AUDIT
Audit ALL editing/modification tools. Opening a tool must result in: isDirty = false. Changing selection/tab only: usually still false. Real content/style change: isDirty = true.
Examples that SHOULD dirty: add text; edit text; move object; change font; add annotation; create redaction; add watermark; place page numbers; add header; add signature; crop; rotate page if persisted; change PDF content.
Only when dirty: show Save/Apply/Export commit action.

35. TEST ALL PAGE-BASED TOOLS
Test: Edit PDF, Sign, Annotate, Redact, Whiteout, Header/Footer, Page Numbers, Watermark, Crop, Add Image, Add Link, Forms.
Verify: page navigation is NOT below document; page is significantly larger; fullscreen control is top-right of document; helper hints fit page size; primary Save/Apply button hidden until actual change; multi-page navigation works; single-page UI is clean.

36. PERFORMANCE
Do not degrade performance with: more geometry; animations; large logos; notification assets. Profile affected screens. Maintain smooth scrolling and editing.

37. QA
Run: dart format . ; flutter analyze ; flutter test
Add/update tests for: dirty-state action visibility; side-page navigation; single-page state; Header/Footer initial not-dirty state; Page Numbers existing-number recognition; Palm Rejection default; notification default setting; authentication provider buttons; email-verification refresh; description 2-line clamp/info sheet.
Test on real Android device.

38. DO NOT STOP AFTER VISUAL CHANGE
This task is not finished if only UI appearance changes. Verify underlying functionality. Especially: existing page numbers; Header/Footer dirty-state; OAuth provider flows; cloud connection; quick notification deep links; fullscreen behavior; PDF object manipulation.

FINAL REPORT
Keep final response concise. Report:
1. Fullscreen icon global coverage 2. PDF canvas expansion result 3. Global side-page-navigation implementation 4. Dirty-state Save/Apply rule coverage 5. Page Numbers existing-number editing status 6. Header/Footer auto-dirty bug status 7. Redact toolbar/color changes 8. Global object controls implemented 9. Palm Rejection status 10. Logo +30% status 11. Intro duration 12. Google/Facebook/Microsoft auth status 13. Dropbox exact remaining configuration 14. OneDrive exact remaining configuration 15. Quick-action notification + icon quality status 16. Settings reorder 17. 2-line description/info behavior 18. Background redesign/performance 19. flutter analyze/test result 20. Any remaining blocker
Do NOT say "fixed" unless actually tested.
