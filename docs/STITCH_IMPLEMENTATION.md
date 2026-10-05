# Stitch → Flutter implementation map

Stitch project **PDF NOVA Mobile PDF Toolkit** (`3398896760604376403`) was retrieved through the `stitch-api`
MCP server (`list_screens`, `list_design_systems`). All 15 assets (14 screens + the design system were downloaded with
`tool/fetch_stitch.sh` into `design_reference/` (HTML + 780px screenshots)). These references are development-only
and are not bundled in the APK (not listed under `flutter: assets`).

| # | Stitch screen | ID | Reference | Flutter implementation |
|---|---|---|---|---|
| 01 | PDF NOVA - Files | 12e9cc2c6e0c4a7da4c3fef694154052 | `design_reference/files/` | `features/files/files_screen.dart` → `FilesScreen` |
| 02 | PDF NOVA - Home Workspace | 68856597490f4640a604b151b7bce424 | `design_reference/home/` | `features/home/home_screen.dart` → `HomeScreen` |
| 03 | PDF NOVA Brand Mark | 94293da321794103bb525dfeab9ed402 | superseded 2026-10-05 by the owner's wordmark (`tool/branding/pdfnova_logo_*.webp`, old SVG deleted) | `core/design_system/brand_mark.dart` (vector painter), launcher/adaptive icons, splash |
| 04 | Design System | asset 0d9828d0a9934c81a94082127f02343f | `design_reference/design_system/DESIGN.md` | `core/design_system/tokens.dart`, `theme.dart`, components |
| 05 | PDF NOVA - Tools Suite | b7866aa6a3b54aa6bad242243e5d94a2 | `design_reference/tools/` | `features/tools/tools_screen.dart` + `tool_registry.dart` |
| 06 | PDF NOVA - Settings | 0f79ba9099e64c03869a543dfb91c574 | `design_reference/settings/` | `features/settings/settings_screen.dart` |
| 07 | PDF NOVA - Ask PDF AI Copilot | 199873c3a4cb480388d85187767339db | `design_reference/ai_copilot/` | `features/ai/ai_assistant_screen.dart` |
| 08 | PDF NOVA - PDF Viewer & Reader | 444e95d5e2184cfca2fdf10474a42c1e | `design_reference/viewer/` | `features/viewer/pdf_viewer_screen.dart` |
| 09 | PDF NOVA - Scanner Camera | eb8e312a0cd04c3aaddf5fe2a7305b92 | `design_reference/scanner/` | `features/scanner/scanner_screen.dart` |
| 10 | PDF NOVA - Sign PDF & eSignature | 0d4fba0718e349b49e2ee4535c678e3c | `design_reference/signature/` | `features/sign/sign_screen.dart` (+ `signature_capture.dart`) |
| 11 | PDF NOVA - Premium Pro Upgrade | 45d93d4d500d4a31a2bd455f44d95d0f | `design_reference/premium/` | `features/premium/premium_screen.dart` |
| 12 | PDF NOVA - Scan Review & Enhancement | e38e9637fef04c489aa4321770970001 | `design_reference/scan_review/` | `features/scan_review/scan_review_screen.dart` |
| 13 | PDF NOVA - Compress PDF | e6969b0ff9104fc9baf9412d3c2e05cc | `design_reference/compression/` | `features/compression/compress_screen.dart` |
| 14 | PDF NOVA - 30-Sec In-App Interstitial Ad | b7b45ad2bcae4092a54ab7ded32d689b | `design_reference/monetization/` | `features/premium/reward_unlock_sheet.dart` (PDF NOVA UX around the official ad; no fake ad) |
| 15 | PDF NOVA - Edit PDF (Add & Modify Text) | e29399879d2147809b043a36420ff4c1 | `design_reference/editor/` | `features/pdf_editor/editor_workspace.dart` (+ `page_edit_canvas.dart`, `edit_items.dart`); the same workspace powers Annotate |

## Deliberate, documented deviations from the mockups
Mockups contain illustrative content that would be false in a real app. Structure and styling are kept;
the claims are replaced with real data or removed:

- **Account/avatar & "Good morning, Alex", "Log Out"** — PDF NOVA has no account (spec §62). The avatar button
  opens "Your PDF NOVA" (plan, free operations, privacy promise); greeting has no name; no Log Out row.
- **"Instant Sync", "Sync on", "Vault Storage 25.3 GB of 100 GB", "Zero-Knowledge Vault Sync"** — no cloud sync
  exists. Replaced by "On-device" / "Local only" and the real PDF NOVA library size + real device free space.
- **Fixed stats (Encrypted Files 284, AI Summaries 142)** → real document count, real export count, cloud state.
- **"-80%", "Around 4.1 MB (-72%)" estimates** — Compress shows only real before/after sizes after running.
- **"Model v4.2 • On-Device", "99.4% citation confidence"** — not shown; AI answers show only real citations.
- **Premium prices / "7-day free trial" / "SAVE 45%"** — come exclusively from Google Play product details.
- **30-sec ad countdown, "Skip in 3s"** — the ad UI is owned by Google Mobile Ads; PDF NOVA shows only its own
  pre-ad explanation and post-ad result.
- **Pushed flows hide the bottom navigation** (Stitch renders the tab bar on every frame of the prototype).
  Full-screen tools keep the tab state intact underneath and give editors/scanner the whole screen.
- **Settings "Accent tint" and "Biometric app lock"** — not implemented in v1 (not in the product spec);
  omitted rather than shown as non-functional switches.
- **Sign PDF: "Secured 256-bit SHA eSign", "Valid eSign v2", "ESIGN / eIDAS Compliant", "Audit Trail 21 CFR",
  "Doc Hash", "Encrypted Vault"** — PDF NOVA places image signatures; it does not create certificate-based digital
  signatures, audit trails or an encrypted vault. These claims are removed and the screen states "Image signature —
  not a certificate-based digital signature". Saved signatures are kept only when the user opts in ("Save for reuse
  on this device", off by default). Tabs Saved / Draw new / Type (+ Import photo), date stamp, extra fields kept.
- **Ask PDF: "Model v4.2 • On-Device", "99.4% Citation Confidence", "Insert as Annotation", "Export to Note",
  microphone input, generated comparison tables** — not implemented or not true; answers show the real mode tag
  (On-device / PDF NOVA AI), real page chips, Copy / Listen / Share. "Private on-device indexing" is kept because
  the index really is built on the device.
- **Edit PDF** follows the Stitch tab strip (Edit text / Add text / Image / Erase / Shape) and the Typography Studio
  panel (font, size, bold/italic/underline/strike, alignment, colour, duplicate, delete). Erase is labelled as a
  visual whiteout with a pointer to Redact. Pinch-zoom inside the editor is not offered in v1 (it competed with the
  drawing gestures); the page is fitted to the available space.

## Screens designed in the Stitch language (no mockup existed)
Annotate, Fill Forms, Redact, Read Aloud, Compare PDFs, Extract Tables, Web → PDF, Office conversion, OCR,
Receipt extraction, Merge, Split, Organize, Image → PDF, PDF → Image, Protect/Unlock/Metadata, Watermark/Page
numbers/Header-footer/Stamps, Onboarding, Help/About/Privacy — all built from the same tokens and components
(`PdfNovaFlowHeader`, cards, filter chips, info pills, bottom action bar via `ToolScaffold`).
