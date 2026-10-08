# Round 8 progress (spec: SPEC.md). Work in the spec's order; quick wins first while usage is short. One commit per step;
# tick here + one log line each time (a hard usage cut must lose at most the step in progress).

Quick wins (done first because usage is nearly out):
- [x] Q1 #32 scan: "Make searchable with OCR" OFF by default
- [x] Q2 #16 Files/Settings cloud: remove SharePoint (mobile), drop the description under Connected cloud drives
- [x] Q3 #15 Files recent: 5 first, "Show more" +10
- [x] Q4 #34 Read Aloud: OCR attaches text to the session (no save round trip)
- [x] Q5 #42 Edit PDF duplicate text (investigate + fix + reopen test)

P0 shared UX: [~] 1 canvas  [~] 2 fullscreen  [x] 3 floating navigator  [~] 4 hints  [x] 5 object controls  [~] 6 conditional Save
P0 critical: [x] 7 style preservation  [x] 8 grouping  [x] 9 duplicate text (Q5)  [x] 10 Read Aloud (Q4)  [x] 11 true redaction
             [x] 12 scan quality/perf/background (#26–#31, #33; device check open)
P1: [x] Sign  [~] Scan review  [x] HF/PageNumbers/Letterhead/Watermark  [~] PDF↔Office + Excel→PDF  [~] Files/Settings
P1 platform: [ ] Drive [ ] Dropbox [ ] OneDrive (owner apps pending, round 7) [ ] account [x] notification
Monetisation: [x] banner slots [~] 15 s + 3 docs [x] 2-ad AI gate [x] Pro (#19)
P2: [x] templates (#62) [x] import (#63) [x] object cleanup / AI scan (#29 / #30)
QA: [x] analyze/test (final: analyze clean, ledger 147 confirmed / 3 env-gated) [~] device E2E (ads owner-deferred to a phone; posters + camera scan rerun owed) [x] tool audit (TOOL_STATUS final audit 2026-10-08) [x] report (final QA 2026-10-08)

## Log
- Q1 4e31242: scan export OCR off by default; batch device test opts in.
- Q2: CloudDrive.mobile (Drive, Dropbox, OneDrive) in Files/Cloud/Settings, SharePoint not offered; Settings cloud row: no name list, no PRO badge (cloud is free); tests 28/28.
- Q3: Files recent 5 first + "Show more" (+10), list and grid (SliverMainAxisGroup, still lazy); string filesShowMore ×6; files_controls_test +1 (5 → 15 → 17).
- Q4: Read Aloud "OCR Text" recognises the page in place (pageTextsWithOcr + OCR cache), text joins the session (_fullText: text layer else OCR) for Live Text View, playback, margins and MP3 export; no push to the OCR tool, nothing saved. Test read_aloud_ocr_test (fake OCR, real PDFium) + round3 10/10.
- Q5 (#42): root cause in the EDITOR PREVIEW: an edited/moved/deleted native text kept its original words in the page image
  (only OCR lines got a paper patch) -> both visible. Now every changed text is covered where it was and redrawn at the new place.
  Export already removed the original (checked on the owner's real invoice: 63 objects, line replaced once). Also: twins (same
  words drawn again in place: fake bold/shadow) are one editable box and edited together on save. Tests: edit_text_preview_test
  5/5 (3 fail on the old code) + editor suites 23/23. Device check of the editor still to do.
- Redact #56-61: "N areas" count (page info left to the navigator), 1-line how-to, Redact whole page = icon in the mode bar,
  Apply hidden until a mark (new ToolScaffold.hideActionUntilReady, slides in via AnimatedSize), confirmation dialog
  (title/body/Permanently redact) instead of the standing warning; true redaction already proven by security_e2e.
  Test redact_screen_test 1/1; security/editor e2e 16/16. ToolScaffold flag ready for the global #6 conditional Save.
- Sign #46-47 (+#4): standing Auto-save/Date options -> Save to Vault / Add Date toggle chips only while making a signature;
  note = one small centred line, full text in a tap tooltip; Apply & save hidden until a signature is placed. Found+fixed: Draw/
  Type/Image rows overflowed 9 px at 412 dp (initials chip now scales down); reduced motion made the panel AnimatedSize jump
  inside layout (zero duration) -> 1 ms. Test sign_screen_test. Still to do for Sign: #44 bigger page, #45 floating navigator.
- Scan review #22-25: header [‹ Retake] [1 / N] [Done · N] (40 dp, one line, no dots), Crop/Rotate/Clean/Delete icon-only
  (tooltip + semantics, 40 dp circles, 48 dp target), Smart Filters smaller (title titleSm, 50 dp tiles, row 80), pinch/hold hint
  floats over the page and fades after the first touch. UI only, no widget test yet (session + preview processing needed);
  verify on device. Still to do: #26-31 (sharpen, colour, preview sample, object/finger, background) and #33 perf.
- #49: Watermark | Page Numbers | Header & Footer switch bar removed inside Watermark/Page Numbers and Header & Footer (the user picked the tool). Design tests 16/16. Still: #48 preview first, #50 Left/Center/Right tabs, #51.
- #52-53: PDF↔Office: no file yet = one centred "Choose / Upload PDF" / "Choose Word document" button (+ accepted formats line), the file card only once chosen. Tests round2/text_wrap/screens 27/27. Still: #54 separate Excel→PDF tool.
- #13: top-bar wordmark 24 -> 30 dp (main tabs + Settings breadcrumb); main tabs drop the Home/Files/Tools subtitle (semantics label keeps it). top_bar_test updated, screens/phase4 green.
- #14: Files empty state no longer has its own import button (it sat half under the nav); the floating Add document (above the nav) is the single add action. Files tests 19/19.
- #20: Settings sections reordered: App & Theme, Document & Engine, Cloud & Sync, AI & Processing, Security, Membership, Support (settings_order_test; Settings tests 86/86). Descriptions trimmed to one line at 412 dp in all six languages (d251fdd, batch-fix round 1).
- #9/#35: EditorInfoBar (all editor helpers, 6 uses) compact + centred: labelSm, 13 dp icon, 3 dp vertical padding, eased in once. Editor widget tests 21/21. Still: collapse after interaction, separate hand animation.
- #11: editor colour rows (colorSwatches, whiteout cover, no fill): 28 dp dots in 40 dp tap areas, 2 dp selected ring, smaller check. Editor tests green (inspector ring test updated 3 -> 2). Still: other tools' palettes (stamps, watermark, signature) + "More colors".
- #50: Header & Footer zones = compact Left / Center / Right tabs (PdfNovaSegmented) with only the chosen zone's editor below (was 3 stacked cards). HF tests 15/15.
- #54: new tool excel_to_pdf (Convert category, Tools grid, search keywords, description + use case in 6 languages): /convert?kind=excel = the Office → PDF screen and engine limited to XLSX/XLS/ODS ("Choose Excel spreadsheet"). Engine already e2e-tested for XLSX→PDF (create_convert_e2e); the new entry is not driven end to end through the UI yet.
- #3/#45: Sign page navigator floats over the page (no reserved row); Edit PDF's already floated. Still to float: page_boxes_screens (crop/resize), pdf_tools_screens:1663, study page scope.
- #8: pinch hint centred over the page first, glides to the page top-right after the first touch, small/faint, 6 gentle pulses, tap removes; placed with Positioned.fill in all 3 page canvases (follows page bounds, no layout space). round3 pinch tests 10/10. Scheduled 16:10 run DISABLED (this session keeps working; avoid two sessions on one repo).
- #2: reusable full-screen document focus in ToolScaffold (focusable: full-screen button in the header; hides header + action bar; one exit button top corner; DocumentFocus.activeOf lets a tool hide its own chrome; zoom/page/edits kept because nothing is rebuilt). On in Edit PDF/Annotate (tool tabs + helpers hidden), Sign (signature panel hidden) and Redact. Test in redact_screen_test; editor/sign suites 19/19. Still: other page tools opt in.
- #4/#6: Save as new PDF (Edit PDF / Annotate) hidden until the first change (hideActionUntilReady); also on in Redact and Sign. focused_edit_test updated (no Save before a change). Still: other tools where a change is required.
- #65: first interstitial after 15 s of active use (was 30 s); a rewarded ad resets the free allowance to 3 successful saves/exports (top-up, never lowers; was +2); failures never count (existing). Tests: credit_repository, monetization_coordinator, tool_monetization updated + green. Still: #64 banner slots on Home/Tools/Files, #66 two-ad AI gate (AI Study + Ask PDF Pro-only).
- #66 investigation (not built yet): cloud_gate.requireCloud (daily quota, AppConfig.freeAiActionsPerDay=10) is used only by
  AI Study and Translate; ai_assistant_screen (Ask PDF, Summarize, Tasks, Insights…) calls the cloud with NO free limit at
  all (_cloud = provider != null && aiConsent). To build: replace the daily quota with the 2-rewarded-ad gate (adProviderProvider
  .showRewarded twice, "Ad 1 / 2", "Ad 2 / 2"; RewardEarned only) for free users, block AI Study + Ask PDF for free (Pro offer),
  and route ai_assistant_screen's cloud sends through the same gate; Pro = no ads, all AI. Update premium_screen row + tests.
- NEXT after that (in order): [x] #5 Done returns to the same tool fresh; #64 banner slots; Edit PDF #38-41 style/grouping;
  scanner #26-31,#33; #21 notification (needs a plugin or Kotlin RemoteViews); #62-63 templates; [x] #67 security; [x] #68 perf; QA + APK.
- #66/#19: daily AI quota removed; requireCloud = Pro offer (AI Study, Ask PDF questions) -> consent -> Free: "Ad 1 / 2", "Ad 2 / 2"
  (user-started, RewardEarned only; closed/unavailable = nothing sent, input kept); Pro no ads. Assistant cloud sends now gated (were
  unlimited). PRO pill only Ask PDF + AI Study; premium "2 ads each". ai_ad_gate_test 8/8. Limit: unlock not server-verified (needs SSV).
- #5: ToolScaffold Done (no onDone) relaunches the same tool through launchTool(replace: true): the registry entry route + query, document tools pick a document first, the finished screen is replaced (pushReplacement) so Back goes where the tool was opened from; picker closed = leave the tool; safe-transition ad kept; scanner keeps its own onDone. tool_done_restart_test 3/3 (fail on old code); scaffold/monetization/routes tests 31/31.
- #64: Free = reserved native ad slot (AdSlot, built once by the shell) above the tab bar on Home/Files/Tools via new AdProvider.loadSlotAd (official AdMob native, same unit/consent as the panel); page ends above it (extendBody off), no fill = no slot/no space, Pro never; compact panel now Settings-only (never two ads); Files FAB not lifted 76 dp when an ad sits above the dock. ad_slot_test 3/3 (layout fails with the old extendBody); ads/files/shell tests 112/112. Device check of the real native ad in the 104 dp slot still to do.
- #21: optional quick-actions notification (Settings > App preferences switch, off by default): Kotlin RemoteViews (QuickActions.kt)
  Scan / Edit PDF / Sign / Ask AI + close, own "Quick actions" channel (low importance, no sound/vibration/badge), PDF NOVA mark;
  POST_NOTIFICATIONS asked only when turned on (refused = stays off + snack with Settings link); buttons = explicit PendingIntents
  to MainActivity (nothing new exported; ids whitelisted in Kotlin and Dart) -> launchTool from the root navigator; X hides it until
  the next app start; a non-exported receiver re-posts it after reboot (first unlock) / app update only while on. Tests
  quick_actions_notification_test 6/6, settings/screens suites 116/116. Device (Paperly_API35, debug QA): prompt only on toggle,
  notification drawn, Scan (warm) -> scanner, Sign -> picker, Edit PDF (cold start) -> picker -> Edit PDF, X removes, reboot re-posts.
- #26/#27: pastel fills no longer bleached (_flatten: a crisp 6–30-level edge stops the paper growth); Auto/Document/Color = one
  hue-keeping levels LUT from a measured black point (flare) instead of per-channel stretch/gamma (Color had red text, Document
  crushed colours); text sharpening = luma-only clamped unsharp (no halo/fringe), on by default except Original/B&W, Adjust switch
  real (disabled there, Reset = on). Lab page: Auto chroma ×1.00 Δluma −1.5, Document ×1.16/−13.5, Color ×1.30/−15.7, edges
  ×1.16–1.34, rims ≤ 0.9 (old 2.0, fringes 23). ms 12 MP (median 5) before→after: auto 4195→3744, doc 3736→3676, color
  4599→3577, gray 3488→3700, bw 3808→3776. scan_colour_test 3/3 + scan_adjust_test (fail on old code), benchmark colour gate
  (colouredDocument ×1.15) 12/12, scanner suites 84/84.
- #41 (+#38/#39 checks): Edit Text joins a line drawn one object per word / glyph (pdf package, PDF NOVA's own spaced
  rewrites) into one box: same font/size/colour/weight/slant/render mode, same view baseline, <= 0.9 em apart (native
  multi-word runs, RTL and non-horizontal text untouched; glyph runs get spaces where the gap beats the median).
  TextObjectEdit.members: save moves / rewrites (lead's place and style, whole-line box for Fit / Wrap) and removes every
  member and twin (twins now also go when the text was rewritten in place); inspector measures the whole line; preview
  cover = line box. Limits: lines only (no paragraphs); a letter-spaced heading is rewritten without its tracking.
  Tests: editor_e2e grouping (reopened: new line once, old words gone, font/size/colour/baseline kept, delete/move hit
  every word), inspector line test + preview drag test (fail on old code); editor suites 90/90, analyze clean.
- #62 templates: +1 free (Slate) +3 Pro per category (100 templates, 3 free / 7 Pro each). Pro = new layouts, not recolours:
  Atelier (hanging headings, serif display + small caps), Meridian (dark panel + full-width info strip, zebra rows),
  Folio (two-column rail with facts / side fields, numbered sections); all three: labelled header facts, invoice total up
  front + total panel, proposal sign-off block, running footer with page / pages. Gate = t.pro + isPremiumProvider (as
  before). Also fixed: long pricing tables / modern+executive CVs threw 'more than 20 pages' (sections + table rows now
  break across pages; the 60 old templates are pixel-identical on sample content). Tests: templates_test 6/6 (counts per
  category, every template text layer, premium facts/footer, 10x content in all 100 + Arabic for new), phase4 +1 gating.
- #48/#3/#2/#4/#11/#12 Watermark, Page Numbers, Stamps, HF, Letterhead, Grayscale, Resize, Crop, Whiteout, Add Image, Add Link: shared
  PreviewFirstLayout = live page first, navigator chip under the page, settings below, focusable; Letterhead real live preview; Apply
  waits for a change in Letterhead/Whiteout/Add Image/Add Link; compact palettes + icon toolbars. Fixed Add Image imagePath '' from
  Tools; stale sign_ux_test. page_tools_layout_test 12/12, widget suite + design/links e2e green. Create form/Fill forms not focusable yet.
- #67 security pass (docs/SECURITY.md §8): backup rules + device_* domains; incoming content:// URIs of PDF NOVA's own providers
  refused (confused deputy; device: own share_provider URI not copied, MediaStore URI still imported); app lock on = no
  recent-apps snapshot on Android 13+ (setRecentsScreenshotEnabled via PlatformBridge.hideInRecents); release builds silence
  debugPrint (ours/plugins/FlutterError), uncaught errors type only. Rechecked OK: exported components/deep links, FileProviders,
  cleartext, WebView, secrets, temp files; OSV: 0 advisories in 210 locked Pub packages. Tests android_security 4/4,
  release_logs 1/1, app_lock 5/5; QA APK built. Open: recents check on a phone with the lock on (emulator keyguard PIN not typed),
  zip-bomb cap for OOXML, server rate limits / App Check (owner).
- QA batch 1: flutter analyze clean; full flutter test 763 passed / 24 skipped (env-gated: live AI, Office visual QA, vault E2E) / 0 failed, no fix needed; QA APK (HANDOFF command + firebase_qa defines) -> dist/PDF-NOVA-1.0.0-qa-arm64.apk 91,133,513 B (com.pdfnova.app.qa 1.0.0-qa); TOOL_STATUS: round 8 section + stale rows (100 templates, SharePoint off mobile, security). No device E2E in this batch.
- #6/#7 object controls: one shared ObjectControls (pdf_editor/object_controls.dart) on every selected object of Edit PDF, Annotate,
  Add Image, Whiteout, Sign (PageEditCanvas: text, stamp, picture, signature, shapes, line/arrow ends, ink, whiteout, note, markup),
  Redact, Links, Form builder (PageBoxEditor) and the Stamps tool's hand-placed stamp (resize + tilt, no delete): X delete top-right
  (the only delete; toolbar trash buttons removed), resize bottom-right (text font follows, pictures keep proportions), rotate stem
  where it turns, stretch on pictures; the body moves (a small object from its middle too). Placed in screen space through the page
  transform: one size at every zoom, 48 dp targets. object_controls_test 8/8 (handles per type at 1x/2.5x; same gestures at 1x, 2.5x
  and landscape-while-zoomed give the same page points; reopened: text baseline/angle/size, picture box, redaction black box; stamp
  corner/stem when zoomed); box_editor/round3/multiselect updated. Device check still to do.
- #35/#36/#40/#43/#44 Edit PDF + Sign layout: the editor helper (Edit Text, now also Add Text instead of the panel line) is
  one compact line whose hand taps by itself (6 taps, still under reduced motion), folds into a faint hand in the page's
  corner at the first touch (tap = text again, a new message shows again); page margins 6 -> 2 dp, navigator room 52 -> 48;
  edit-text inspector without icon tile / title / paragraph (Delete = icon on the Detected line, text field first, Apply);
  Add text prompt without icon tile; placed text moves / resizes / turns / deletes with the shared ObjectControls. Sign: no
  grabber, pad 24 -> 18 % of the height, Undo / Clear inside the pad, Place on page beside the inks, Initials / Save to
  Vault / Add Date one text-only toggle line, page padding 16 -> 4 dp. Page height at 360 / 412 dp: Edit Text 492 -> 503 /
  566 -> 577 (+40 once the helper folds), Sign vault 452 -> 488 / 537 -> 571, Sign draw 214 -> 326 / 301 -> 460 (test font;
  with Inter at 360 dp: en one toggles line, page 412; de two lines, page 366, no overflow). edit_sign_layout_test 9/9 (fail
  on the old code); editor + sign suites 63/63.
- #38/#39 style preservation, measured end to end (edit_style_e2e_test: a page drawn like real PDFs, read as the editor reads it,
  edited through TextObjectEdit -> applyEdits, reopened with PDFium). Already kept: subset-name normalisation (ABCDEF+Arial-BoldMT
  -> Arial bold), family / size / weight / slant / colour / baseline, rotation, Tz, native Tc / Tw. Gaps proven and fixed:
  right-aligned / centred lines now keep their right edge / centre (alignment from the paragraph's shared edge, OCR's rule now
  shared: continuesParagraph / paragraphAlign), Wrap uses the paragraph's own line pitch (was 1.2 em), a glyph-by-glyph line
  keeps its tracking + word gap (inferred from the glyph origins; inspector measures it too), Fit no longer counts the spacing
  after the last glyph (a spaced heading was shrunk 1.5 %); the canvas preview follows alignment / pitch / spacing. Tests:
  edit_style_e2e_test (fails on the old engine), edit_text_preview_test +1, editor_e2e grouping updated (heading glyph by
  glyph again); editor / sign / OCR suites 109/109. Limit: a lone line counts as centred / right-aligned by page position.
- #28 scan sliders: brightness / contrast are now the LAST step of processScan (one 256-entry LUT instead of package:image's
  per-pixel Color objects; same formula) and ScanEdit has value equality; the review preview is processed once from the
  untoned edit and the tone is drawn live as a ColorFilter.matrix (ScanEdit.toneMatrix): no reprocessing per slider tick,
  full resolution only on export. Debug stage images only when the corners move (each tick wrote seven 1600-px PNGs).
  Tests: scan_adjust_test (slow drags: 1 preview run, matrix = edit; fails on the old per-tick key) + scan_processing
  (export = untoned page through the matrix, ±1).
- #33 scanner profile (scan_perf_test "capture → PDF stage profile": 12 MP photo, host JIT, median of 3) and proven waste removed,
  every output unchanged (all 33 benchmark images byte-identical before/after; shrinkAverage = copyResize bit for bit, tested):
  package:image's Color-object resize -> byte-level box average (shrinkAverage); edge refinement sorted 7 values 4x per probed
  position (-> selection), blurred its 3 MP planes with a 9-tap loop (-> separable) and probed a flat page's sides 5x (-> stops
  when no corner moves); illumination grid filters boxed every tap (num.clamp + a min/max tear-off) and inpainted radii that
  had nothing left to fill; batch/duplex export encoded each page, then decoded the JPEG again for the blank check (-> judged
  in memory, processScanUnlessBlank). Before -> after: capture 3017 -> 2130 ms (resize 294 -> 166, refine 1063 -> 456),
  review preview 1264 -> 933, export 4452 -> 3446 (minify 492 -> 299, cleanup 1170 -> 702, blank check 389 -> 34);
  benchmark suite 59 -> 42 s. Left: JPEG decode (≈ 0.95 s per 12 MP decode, package:image) at capture and again at export.
- #31 clean bounds: the benchmark now measures desk left along the output's edges (scanner_metrics edgeSeams: outer 2 px
  visibly darker than the paper while the page 12 px in is paper; gate 0.5 % in Document, Auto and B&W). Before: 1-px grey or
  black seams on 5 of 11 scenes (max of the three filters: whiteOnBlack 10.4 %, partlyShadowed 14.3, printedArabic 27.5,
  manualCornerAdjust 7.0, real light desk 13.1; the optics blur a dark desk 1–2 px into the page, 0.75–0.9 x the paper,
  which the photo-stage whitening (< 0.7 x) leaves and the filters then turn into a line). Now every filter but Original
  ends with _cleanBounds: in a band of 0.5 % of the short side, pixels connected to the outer 2 px, > 12 darker than the
  paper while the page just inside the band is paper, take that paper's colour; content up to the edge (dark inside too),
  a wider desk strip (wrong outline: still reported by the quality check, not hidden) and a coloured strip along a whole
  side stay. After: 0.00 % on all 10 synthetic scenes, 0.12 % on the real photo; bg% (geometry) unchanged, page = A4
  within 0.0 %. Test scan_processing "clean bounds" (fails on the old code: edge luma 207 < 245). Limit: in Grayscale/B&W
  a coloured strip thinner than the band along the very edge cannot be told from a seam and is painted over.
- #29 objects over the paper (scan_objects.dart, run by the review's quality check on the 800-px warped page): only what is
  THICK (≥ 3 mm from any paper, so text, rules, handwriting and signatures never can be) and shaded (photo luma σ ≥ 6: a printed
  fill is flat), 80 mm² … 12 % of the page, ≤ 2 sides: finger = skin over 60 % entering from one side; pen = a 4–20 mm bar ≥ 4×
  as long, ≥ 5° off the page axes; clip = compact, not skin, entering one side 8–60 mm wide. Anything else is left alone. Found =
  a review banner "Finger over the page · Remove · ×" (never removed by itself, not a retake reason); Remove = ScanEdit.erase
  (cells over the unturned page: the object, its shadow, +1.5 mm) filled before the filters from known paper around it
  (growing box, text next to it excluded), preview and export alike; Undo puts it back; a new outline drops it. What the
  object hid is not recovered (paper). Benchmark +2 scenes (fingerOnEdge, penOnPage): found exactly there, nothing on the 11
  others + the real photo; fill ≤ 5.0 mm past object + shadow (gate 6), Document output under the object paper. Tests:
  scan_quality "objects" (pen + clip found; signature, marker, printed band / stamp never), scan_processing "object removal"
  (only the cells change, paper tint kept, turns, outline drops it), scan_adjust_test banner Remove / Undo / close;
  scanner suites 98/98. Cost: review quality check 352 -> 529 ms (12 MP profile, background isolate). Limits: tuned on
  synthetic scenes; mm scale assumes an A4-sized page (a finger on a receipt is left); no device photos yet.
- #30 on-device ML: decided NOT to add a model. The classical pipeline passes every benchmark gate (13 scenes: corner error
  ≤ 0.35 %, real light-desk photo 1.33 % < 2 %; objects found with 0 false reports), so a model could not measurably help on
  what we can measure; ML Kit's document scanner is a Google UI flow (its own camera / crop / filters, Play services) that
  would replace this pipeline rather than help it, and a segmentation model adds MB to the APK with no host gate to prove it.
  On-device ML stays where it already helps: ML Kit text recognition (OCR). Revisit only with failing real photos added as
  benchmark fixtures first.
- #19 Pro entitlement: isPremiumProvider is the one gate (ads, rewarded unlocks, credits, AI, Pro templates); its Play
  cache is never trusted alone (non-Pro product id, developer row outside debug, or no Play answer for 14 days = Free;
  every refresh restarts the grace); purchase states complete on the Premium screen (Processing, payment pending, cancelled,
  failed, nothing to restore, welcome, "Pro has ended", "Pro is paused", offline-grace note); the app sends this device's
  Play token (else the account ID token) with AI calls and the Worker answers AI Study (study / study_assess) 402 unless
  Google Play (play.ts, now product-checked) or the account's verified entitlement says Pro (account.ts proOf, 10 min cache);
  Ask PDF stays app-gated (shares "ask" with free follow-ups). Owner: Worker secret PLAY_SERVICE_ACCOUNT_JSON + var
  PLAY_PACKAGE_NAME (until then the server cannot ask Play). Tests: entitlement_state_test 11/11 (buy/pending/cancel/restore,
  refund -> Free, offline grace, forged rows / debug switch cannot make isPremiumProvider true), premium_screen_test 7/7,
  ai_provider_test 402, worker npm test 37/37 (+3: product mismatch, Play proof cached, account proof).
- #63 My designs (Pro): import a PDF, a picture (PNG/JPEG/WebP) or a Word .docx (converted on the phone) as a design,
  kept in app-private storage (my_designs/<id>.pdf + .json); its largest blank band is measured at import (header /
  footer found, frames' sides ignored) so a template's text goes under the letterhead. Create PDF: "My designs" card
  (PRO for Free -> offer) -> list (thumbnail, rename, delete, Import) -> pick a document type -> that category's Minimal
  template editor with the design behind preview + export (renderTemplatePdf top/bottom margins + addLetterhead).
  Letterhead tool: "My designs" source (PRO for Free). Gate = isPremiumProvider everywhere, deep links included.
  Fixed on the way: rename sheet disposed its controller while closing; thumbnails read from memory (no file lock).
  Tests: my_designs_e2e 4/4 (PDF / PNG / DOCX imported -> letter / invoice created -> reopened with PDFium: design
  text / colour / picture behind, template text layer under the header; rename, delete; bad files refused),
  my_designs_test 3/3 (Free: card PRO + offer, screen + editor locked; Pro: list, rename, delete, editor), Letterhead
  Free offer (page_tools_layout_test); templates / phase4 / design_e2e green. Limits: first page only, A4 output,
  a Word template's own text is background (not fields).
- #10 More options below (lane hints): centred pill with the animated arrow first; a tap or a manual scroll folds it into the
  arrow-only disc that glides to the end side (right; left in RTL) and keeps a subtle motion (the arrow drops through it once
  every 3 s, a timer in between so nothing is drawn while it rests; none with reduced motion); each tap scrolls the next hidden
  section (next child of the scroll content not fully in view) to the top, else most of a screen; 40 dp disc in a 48 dp target
  with a screen-reader tap. Hint layer spans the whole body (was sized by narrow content). more_below_hint_test 5/5 (fails on
  the old code: start-aligned, fixed 70 % jumps, no resting motion); round2/round3/r5 tests unchanged (round2 "Certificates"
  fails before and after: pre-existing, not this lane).
- #2 forms (lane hints): Create form + Fill forms are focusable. Create form keeps the page (same PageBoxEditor state, same
  page) and the field-type chips, hides the Fill / Build tabs and the how-to line (Visibility, so no slot is rebuilt); Fill
  forms keeps the fields (typed values), jump and autofill, hides the document card, tabs and toolbox. ToolScaffold wraps
  every body in one SafeArea that is on only in focus (header / action bar gone = nothing else keeps the body off the system
  bars); PreviewFirstLayout drops its own inset maths. forms_focus_test 2/2 (with 24 / 20 dp system bars);
  page_tools_layout / redact / edit_sign_layout / sign / hf_preview / tool_done_restart 28/28.
- #51 Header & Footer (lane hints): the preview is interactive: a tap on one of the six zones on the page (header / footer
  x left / centre / right, where its content is drawn: mirrored even pages swap left and right, the outline now too) picks
  it, zooms to its band and brings its slot settings into view; targets >= 48 dp tall inside the page, labelled
  "Header, Right slot". Page 60 % of the body (was 50 %), pinch zoom + shared hint and floating navigator were already
  there; "Live render" pill moved to the top-start corner (top-end is the pinch hint's). hf_preview_test 3/3 (2 new, fail
  on the old code), page_tools_layout_test 12/12.
- #12 remaining toolbars (lane hints): Edit PDF / Annotate tool tabs are 48 dp icons with a tooltip (long press) and a
  screen-reader label; only the tool in use shows its name; strip 48 dp inside a 50 dp bar (was 52, 44 dp items).
  Organize's selection bar (Rotate left / right, Duplicate, Extract, Delete) = one 48 dp icon row (was icon + 2-line
  label), labels on tooltip + semantics, enabled state exposed, Extract a real toggle. compact_toolbars_test 2/2 (fail on
  the old code); focused_edit / edit_sign_layout / ocr_edit now pick tools by tooltip; editor suites + e2e 53/53.
- #12 rest (lane hints): Annotate's tool strip = 48 dp icons with tooltip + screen-reader label, only the tool in use
  named (56 -> 48 dp); Add Image Reset view / Fit image = icon buttons (were text chips); Crop's Auto-Snap in the file
  card and Organize's Select all = icons (same action as the "Snap to content" preset / a tooltip). compact_toolbars_test
  4/4 (Annotate strip, Add Image added).
- #69 (lane hints): every Semantics(button, excludeSemantics) wrapper now carries the tap (excludeSemantics dropped the
  InkWell's, so TalkBack announced buttons that did nothing: design-system buttons / chips / segmented / choice cards /
  view toggle / profile / action card / upgrade CTA, dock, tool tiles, page grids, swatches, scanner, scan review,
  Organize's selection bar - Extract was dead after the #12 commit). Visuals kept, targets 48 dp: icon-button ring
  answers taps, segmented 48 tall (pill 40), colour rows 28 dp dots in 48 dp (was 40), page-navigator arrows 48 (chip
  still drawn 42), zoom buttons in Crop / Grayscale / Whiteout normal density, avatar 48, Organize pills / Select all /
  Save 36 dp in 48 dp rows, pinch hint 48. Colour dots named ("Yellow", not "#FDE047"); the box editor's drawing surface
  left out of semantics (unlabelled tap); Add Link kinds announced unavailable until a link is selected.
  a11y_audit_test 23/23 (18 tools with a PDF open: Android tap-target + labelled-target guidelines, no dead button;
  Home / Files / Tools / Settings: no dead button; icon ring / segment band / screen-reader tap) - fails on the old code.
- #70 (lane hints): text_wrap_audit_test + the 20 round-8 tools (2-page PDF, 6 languages, 320 / 320 at 130 % /
  360 at 160 % / 412 dp): 11 failed, now 20/20. Fixes: PdfNovaGridRows (rows at least the old ratio, a tile grows when
  it needs to) for Stamps, Resize formats, Add Link kinds (fixed-ratio grids overflowed); PdfNovaEndOrBelow (a pill /
  tag goes under the title on a narrow card) for HF / Watermark / Page Numbers / Stamps card heads and Redact PII;
  Wraps for Grayscale proof + zoom, Crop presets + custom ratio, Sign vault title + tag, PDF -> Office section notes;
  PdfNovaFitText for stat tiles (Grayscale, Resize), margin legends, HF zone name, Add Link titles / looks, Crop margin
  labels; Crop margins one a row when narrow; Sign vault cards grow with the text. Standard phones keep their look.
- #68 performance pass (host profile of every area in the spec; a fix only where a measurement showed waste; outputs
  unchanged). Profiled and already within budget: startup (bootstrap work in parallel, database on its own isolate,
  tabs built on first visit), idle Home / Files / Tools (2 s: 0 rebuilds, 0 repaints), Home / Files (10 page-position
  saves -> 0 rebuilds; opening a document 1,201), settings (night reading / learned hint 2 rebuilds), Tools search
  (10 searches 27 ms), viewer (150 pages: ready 337 ms, 9 of 150 thumbnails built, PdfViewer / dock rebuilt 0 times
  on page changes), scanner (#33 stage profile), OCR (one reading per page + language, cached, off the UI isolate).
  Found and fixed (before -> after, 412 x 900 phone, host):
  1. Edit PDF / Annotate / Add Image / Whiteout / Sign placement (shared PageEditCanvas): each move of a dragged object
     called the host's setState -> the whole editor rebuilt and the screen repainted per move: 601 rebuilds (561 outside
     the page canvas), 264 paints (194 outside) -> 40 / 70, 0 outside. The canvas redraws itself and has its own layer;
     the host hears about the drag once, at its end. Annotate pen: 89 paints per point (88 outside) -> 27 (0 outside).
     Whiteout's X / Y / size line still follows the drag live (EditHistory notifies live steps; only that line listens).
  2. Sign pad: each point rebuilt Undo / Clear / Place on page (78 elements) and, inside SignLayout's LayoutBuilder,
     re-laid out and repainted the whole screen (498 paints) -> 0 rebuilds, 1 paint (the painter repaints from the
     controller; the buttons listen to "empty" only).
  3. Read Aloud: each spoken word was a setState of the whole screen: page view 707 rebuilds / 385 paints, live text
     763 / 403 -> 2 / 23 (0 outside the view), 2 / 121 (80 outside: the sentence's column is laid out again). The
     auto-scroll to the sentence no longer restarts at every word.
  4. PDF -> Word / Excel / PowerPoint: the OOXML package was built on the UI isolate (150-page handbook: one 648 ms
     freeze) and the layout of all pages ran in one go (150-page text report: 273 ms Word, 195 ms Excel) -> package
     in an isolate, layout pauses for the UI between pages: longest freeze 18-24 ms (Word), 7-12 ms (Excel), handbook
     587-658 -> 30-44 ms. Each
     8-page PDFium read reopened the file (~70 ms each, 19 opens for 150 pages) -> one open: Word 4.0 -> 1.5-1.8 s,
     Excel 3.6 -> 1.2-1.3 s. Reading Mode's headings scan had the same reopen (11 opens) -> one open, 8-page
     batches: 1.7 -> 1.0 s, a page turn during the scan still waits ~50 ms.
  5. Test harness: pumpScreen rebuilt its MaterialApp on every settings change (the app watches the accent only), so
     a learned hint animated the whole theme in tests (950 rebuilds a frame for 300 ms); now selects the accent.
  Measured, left: placed photos decode at full size (needed for 5x zoom; the crop step shares that decode); Office ->
  PDF already parses / renders in isolates; device frame timings not run this step (emulator software GPU).
  Tests: perf_round8_test 5/5 + conversion_ui_stall_test 2/2 (all fail on the old code); editor / sign / Read Aloud /
  viewer / page tools / a11y widget suites 123/123; e2e + conversion / editor core suites 160/160; flutter analyze clean.
- QA ledger + selector + coverage (254bd6e, no retest): docs/round8/qa/LEDGER.md = last confirmed pass per host test file
  (full suite at 9886e99: 872 / 24 env-skipped / 0, later scoped runs bb7a5e5, 9a62b0c, b8f6fe7, 3732119) and per device flow
  (11 round8_device_test flows light + dark at 2c16280; scanner posters never at a commit), evidence logs in qa/evidence.
  tool/affected_tests.py (--ledger / --flows / <commit>, --self-test) + qa/flow_deps.json pick only what is new, failed or
  affected; today: 62 host files to run (lib changed after their pass), 83 confirmed, 3 env-gated; 7 new device flows.
  COVERAGE.md maps all 70 items. New host tests: scan_review_ui_test 2/2 (#22-25, #32); round8_gaps_test 10/13 with 3
  real GAPS: #20 Settings descriptions over one line (8 rows), #11 no More colors in the shared palette, #11 Annotate
  dots 36 dp. New Soft-checked device flows (not run: no device build in this step): camera scan, ads with Google test
  units, open-with intents (own provider refused), 150-page PDF, Read Aloud OCR, Edit PDF OCR, My designs (FLAVOR=qa);
  runner qa/run_r8_coverage.sh. Device GAP seen earlier: posters fingerOnEdge (no finger offered on the emulator photo).
- Batch-fix round 1 (the failures of device round 1, docs/round8/qa/device_round_1.md; emulator not touched):
  d251fdd #20 every Settings description on one line at 412 dp in en/fr/ar/es/de/it (round8_gaps_test checks all six) +
  #11 "More colours" ends every colour row, Annotate dots 28 dp in 48 dp targets (was 36 in 44). 7b19fa9: the entry
  never takes room from the dots (in view when the row fits, else the scrolling row's last item: the Edit Text
  inspector's 5th dot had gone under the scroll arrow, E13). 683875f: screens_test looks for the new #20 text.
  53d8ffb l10n: d251fdd's patch had appended the changed keys a second time (CRLF "$" miss); one entry per key again.
  cb12fae ads #64 #65: the Free slot asks again as soon as consent allows ads (ConsentService.adsReady; it waited for a
  return from Settings); _initAds listens to entitlementProvider while it waits (a QA override of the Pro gate left it
  paused, so consent was never gathered); the session clock starts with the app (ad_slot_test, app_start_ads_test).
  4e15588 QA flows: the AI gate's "Watch ad" is tapped once hit-testable; My designs checks the letter's top against the
  letterhead with PDFium characters (form XObjects included; checked on host on all ten letter styles);
  run_r8_coverage.sh default NAME without the backslash bash drops (test/tool/qa_runner_test).
  8665711 open with: Flutter deep linking off on MainActivity (the content:// URI went to go_router, whose error page
  covered the viewer); android_security_test checks it.
  2569101 scan review: the B&W Doc icon follows the theme's text colour (near-black on dark before); light unchanged.
  54f0f61 tool action bar: the secondary button takes its own width up to half the bar ("Preview all" had 66 dp);
  French designPreviewAll "Tout voir" so "Appliquer la numérotation" keeps its room (round8_gaps_test, six languages).
  ca89dd7 scanner: when the outline can't tell the lens, a paper size some plausible lens gives (19 mm to 2x zoom) and
  within 6 % is taken exactly (whiteOnWhite on the emulator: 1.476 -> A4; its outline was right).
  Not fixed here: poster light_desk_preview (no candidate within 10 % of the page among 6543 on the pulled emulator
  photo: the page's sides on the light desk are not generated; known miss; the original fixture passes on host),
  poster fingerOnEdge (emulator photo: flat finger), the test native ad's "Incorrect native ad response" (Google's
  answer on the emulator), emulator exits (host). Host at ca89dd7 + 683875f: every file at ca89dd7 904 passed / 24 env-gated / 2 failed (E13: the inspector's blue under the arrow -> 7b19fa9 "More colours never takes room from the dots"; screens_test's old #20 text -> 683875f), the 54 affected files at 683875f 378 / 13 env-gated / 0 (E14); flutter analyze clean.
- Batch-fix round 2 (the failures of device round 2, docs/round8/qa/device_round_2.md; emulator not touched):
  87144ee Object controls (REGRESSION, not caused by a commit: a race): Add Text's sheet keyboard was still closing when
  the 280 ms focus zoom ended, so the view kept the short canvas's 2.5x cap and translation (the X off screen). A view
  still holding the focus zoom is computed again whenever the canvas changes size; a view the person moved is kept
  (focused_edit_test, fails on the old code: 2.5x kept after the canvas grows).
  cb8b607 Sign dark: the pad, the typed previews and the saved signatures are drawn on paper (light theme surfaces) in
  dark theme, the near-black swatch has an outline; light pixel-identical (sign_screen_test, contrast >= 3:1).
  fb6e58f Redact dark: new errorStrong token for destructive fills with white text (dark #D32F2F 5.0:1; light = the
  old #BA1A1A); PdfNovaPrimaryButton(destructive) and Compare's deleted count (r5_ui_test, every accent, both themes).
  d9280d2 open with: the continuous viewer draws every page as wide as the widest one, so the zoom that fits the
  screen fits a landscape page too (it was cut on both sides, unreachable by zooming out); same-width documents keep
  their layout (large_pdf_viewer_test, two mixed documents).
  79c697e ads flow: the interstitial is counted once the runner has closed it (it waited 20 s, the closer needs 36 s;
  the AI step's rewarded ad then got RewardBusy); qa_runner_test keeps the wait longer than the closer.
  Not fixed here (reasons in the batch report): the native test ad on Home / Files / Tools (Google answers every
  native request "Incorrect native ad response. Click actions were not properly specified" on this google_apis
  emulator image without Play Store, engineering-notes: the emulator rejects AdMob native test ads), poster
  light_desk_preview (the poster is a screenshot carrying the old green outline overlay; under the emulator's
  perspective the page's sides are not generated as candidates: known miss), poster fingerOnEdge (the poster's
  finger is a flat capsule, shade sigma 3.2 < 6; the guard keeps printed solid fills from being erased), emulator
  exits during ads SDK runs (host / emulator). Host at 79c697e: the 85 files the selector picks (the design-system fix selects most) 538 passed / 0 skipped / 0 failed (E15); flutter analyze clean. Device: every flow is selected for the next round (lib/core/design_system changed).
- Final QA + audit (2026-10-08, HEAD 200baf6, code 60bd9d1): flutter analyze clean; host selector 0 to run (147 confirmed, 3 env-gated: conversion_visual_test needs Microsoft Office, snapshot_test / r5_snap_test are screenshot generators) (LEDGER E17). QA APKs: `--split-per-abi` with both ABIs fails against the app's ndk abiFilters (known gotcha), so arm64 (520 s) and x86_64 (424 s) were built separately with the HANDOFF command; dist/PDF-NOVA-1.0.0-qa-arm64.apk 91,330,657 bytes. Release smoke x86_64 on the emulator, light only by owner order: Edit PDF (replace + save + reopened), Sign (draw + place + save), Scan (capture, pen removal, OCR off, export), FATAL 0 (LEDGER D21). Still owed on the device (selected, not run within the deadline): camera-scan flow light + dark at 60bd9d1 (scan_objects.dart changed), posters dark at 60bd9d1, posters whiteOnBlack / colouredDocument / whiteOnWhite light; light_desk_preview poster fails (emulator artefact, see device_round_3). Ads: untested on the emulator by owner decision (needs a real phone). TOOL_STATUS: final audit table of every registry tool.
