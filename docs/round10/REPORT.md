# Round 10 — report (2026-10-09, "do it all" leftovers)
Plan and per-track logs: `docs/round10/PLAN.md`, `progress_{phone,emulator,arabic,pdf2word,perf}.md`. Evidence: `docs/round10/phone/`,
`docs/round10/emulator/`. Phone: Samsung S24 FE (Android 16). Installed on the phone: `dist/PDF-NOVA-1.0.0-qa-free-testads-arm64.apk`
(QA, Free plan, Google test ads) with every code change below.

| Item | Result | Evidence |
|---|---|---|
| Page Numbers on the phone | test bug (tap under the "More options below" pill), test fixed; flow passes on the phone | progress_phone.md A1 |
| Real-phone speed | cold start 0.3–0.6 s; Home / viewer / Sign 120 fps; Edit PDF drawing: UI work per frame −24 %, no page re-render on leaving focus (58 ms → 0) | progress_phone.md A2, progress_perf.md |
| Home idle redraw | the Upgrade pill twinkled forever (120 fps redraw on Home): now one twinkle per burst, still in between | top_bar_test |
| Release smoke (phone) | Redact, Convert, dark theme pass | progress_phone.md A4 |
| Native ad card in dark | light card in both themes (the template's white outline cannot be styled) | ad_slot.dart |
| PDF → Word | a short line above a longer one ends its paragraph; round 8 fixtures unchanged | pdf_to_office_fidelity_test |
| Arabic Office → PDF | Noto Sans Arabic ExtraCondensed (OFL): lines within 1–2 % of Word (were 8–10 % wider) | office_to_pdf_test |
| Lato licence | italics ship unmodified (assets/fonts/hf), +1.2 MB | bundled_fonts_test |
| Header & Footer | top-right zone tappable through the page counter | hf_preview_test |
| Scanner (emulator) | camera-scan flow light + dark pass; 8/8 posters pass (= round 8); light-desk poster passes as a clean crop at ZOOM 1 | progress_emulator.md |
| Decisions (owner: "do whatever you recommend") | Lato unmodified; Arabic font yes; no export rewrite; support e-mail unchanged; Facebook parked; F: kept | — |

Open: a real-world scan on the phone (sheet on a desk beside a keyboard) cropped desk + keyboard + hand and offered a false
"Trombone" (clip) removal — needs the owner's photo of that scene to reproduce and fix. Owner-side items: HANDOFF "What the owner
must provide" + round 9 report point 20.
