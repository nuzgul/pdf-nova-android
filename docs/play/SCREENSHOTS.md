# Google Play graphics — design system (2026-10-31)

Generator: `python tool/play/make_graphics.py <RAW_DIR> <OUT_DIR>`, in practice
`python tool/play/make_graphics.py C:\claude\app-pdf-nova\dist\play\raw C:\claude\app-pdf-nova\dist\play-store-assets`
(both git-ignored). Output: `screenshots/<lang>/NN_<key>.png` (1080×1920, upload in file order),
`feature-graphic/feature_graphic_<lang>.png` (1024×500), `previews/contact_sheet_<lang>.png` (review only),
`source/<lang>/*.html` (the page each PNG was rendered from: open in Chrome to tweak), `logo/icon_play_512.png`.
Play specs checked 2026-10-31 (support.google.com/googleplay/android-developer/answer/9866151): JPEG or 24-bit PNG
without alpha, 320–3840 px, long side ≤ 2× short side; 9:16 ≥ 1080×1920 and ≥ 4 screenshots for promotion
eligibility; up to 8 per device type; feature graphic 1024×500.

## Inputs
`RAW_DIR/<lang>/<key>.png` = real app captures, 1080×2400 (`adb exec-out screencap -p`), keys `home edit scan sign
convert summary protect tools`, all taken 2026-10-31 on the Paperly_API35 emulator with the QA build (Pro active, no
ads), app language switched in Settings. Sample documents: `tool/play/sample_docs.py` (fictional companies and people,
all six languages). Screen states: Edit = invoice "Bill to" line in the text sheet; Scan = scanner gallery import of a
tilted photo of the contract's page 1 → Crop; Sign = contract page 3, signature above the Client line; Convert = report,
Word selected; Summary = report, real cloud result (Executive brief, Balanced); Protect = contract, scrolled to the
top, AES-256, both password fields filled. Arabic has no Edit slide (`SKIP` in the generator): the text sheet showed no
Arabic text for Arabic PDFs printed by Chrome — fixed in code 2026-10-31; after the release that ships it, retake
`raw/ar/edit.png`, drop `SKIP`, regenerate and upload. ES summary is titled "Contrato" by the AI (regenerating
did not change it).
A slide is rendered for a language only when all its captures exist in that language (no mixed-language UI).
The system status bar and gesture bar of each capture (`BARS`, emulator values) are replaced by a neutral bar (9:30, signal,
wifi, battery) and a gesture pill; everything else inside the phone is the unmodified app screen. Callouts are
enlarged crops of the same capture (boxes in `BOXES`, per-language overrides in `BOXES_LANG` — re-measure them
when a capture is retaken or a language lays a screen out differently).

## Art direction
- Logo unchanged (owner, 2026-10-31). Palette from the logo: Nova red `#d51f35` / deep crimson `#7c0a22`, ink
  `#21141a`, warm ivory `#fbf7f4` with blush `#ffe3e7`; a lilac tint only on the AI slide (matches the in-app AI
  Copilot badge).
- Three backgrounds alternate (ivory → crimson → ivory → ivory → crimson → ivory → night → crimson) so the strip
  reads as a campaign, not a template. One wave ribbon (the logo's fold) runs through all eight slides and joins
  across slide edges on the listing.
- Inter Bold headlines, 3–7 words, one highlighted phrase (red on light, white pill on crimson); one supporting line.
- Phones: CSS device (bezel, edge thickness, punch-hole, side keys), varied 3D angles, two-device hero; callouts
  lift the UI detail that proves the headline (edited text, Detect edges, placed signature, Office formats, key
  points, AES-256, tool tiles); at most two small icon badges per slide.
- Rendered at 2× in headless Chrome and downsampled (Lanczos) for crisp text.

## Upload
`python tool/play/upload_graphics.py dist/play-store-assets` validates a full replacement of
every listing's phone screenshots + feature graphic (en-US, fr-FR, es-ES, es-419, de-DE, it-IT, ar) and discards it;
`--commit` publishes it (listing review by Google). Needs the `play-publisher` service account's "Manage store
presence" permission on PDF NOVA (granted 2026-10-31). First upload committed 2026-10-31.

## Story (order on the listing)
1 hero — all tools in one app (Home + scanner) · 2 edit text · 3 scan · 4 sign · 5 PDF → Word/Excel/PowerPoint ·
6 AI key points (optional, cloud) · 7 AES-256 protection · 8 60+ tools. Claims match `STORE_LISTING.md`
(redaction: Redact tool, production ready in `docs/TOOL_STATUS.md`).
