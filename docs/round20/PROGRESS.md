# Round 20 — feature-gap quick wins (2026-10-17)

Source: the research `docs/research/feature-gap-2026-10.md` (branch `claude/bold-mirzakhani-86f077`, not merged).
Owner: "Do all of that"; weekly usage was 70 %, so the owner chose quick wins now, no All-files access, and share-link /
request-signatures later (they need the R2 card and an e-mail service).

## Done (host-tested; not yet tried on the phone)
1. **Open with PDF NOVA for Word / Excel / PowerPoint / text**: manifest VIEW (+ SEND without text/plain) for
   docx / xlsx / pptx / txt; `MainActivity.safeName` keeps the extension (or derives it from the MIME type);
   `lib/features/conversion/open_any.dart` converts on the phone (Office engine / `textToPdf`), the PDF is saved to the
   library and opened. Legacy .doc/.xls/.ppt are not offered (cloud-only). Test: `test/core/open_any_test.dart`.
2. **Business card → Add to contacts**: `ContactCard.toContactFields` → `PlatformBridge.addContact` →
   `ContactsContract.Intents.Insert` (contacts app's own form, filled in; no contacts permission). Copy contact stays.
   Test: `test/core/business_card_test.dart`.
3. **Audio summary**: "Save as audio (MP3)" on the summary (Summarize screen + summary cards); the phone's voice engine
   via `exportSpeechMp3`, saved like other exports. Free (on-device TTS; the summary itself is behind the AI gate).
4. **AI citations**: they already opened the cited page; now the viewer also highlights the quote's first words
   (`/viewer?...&find=`; the view stays on the cited page).

## Not done (next rounds)
- Voice questions in Ask PDF; layout-preserving translation; magic eraser for scans; auto-detect form fields;
  handwriting OCR (AI vision); share as link / QR (needs R2 card); request signatures (needs e-mail service + terms);
  "find all documents" list (owner: no All-files access).
- Phone QA of items 1–4 (open a .docx from Files / WhatsApp, Add to contacts on a card scan, MP3 of a summary,
  tap a citation).
