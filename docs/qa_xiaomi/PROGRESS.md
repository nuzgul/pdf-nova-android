# Every-tool phone QA — Xiaomi Redmi Note 13 (owner 2026-10-19: "test evrytool")

Owner rule for this round: pause cleanly at 99 % weekly usage (save here + HANDOFF "proceed", commit).
Device: Xiaomi Redmi Note 13 23124RA7EO, HyperOS / Android 15, adb `9dabaeae` (`SER=9dabaeae` for `docs/qa_device/tools/qa.py`;
Git Bash needs `MSYS_NO_PATHCONV=1` for /sdcard paths). QA APK from master 827c691 (installed 2026-10-19 14:49).
Fixtures: `docs/qa_device/tools/make_fixtures.py` → pushed to /sdcard/Download/NovaQA.
Order: rows NOT TESTED / PARTIAL in `docs/FULL_DEVICE_QA_REPORT.md` first, then a pass over the rest.

## Results
| Tool / area | Result | Note |
|---|---|---|
| Add Image | PASS | picked a PNG, moved it, Flatten & embed → 400×160 image XObject on p1 where placed |
| Add Link | PASS | double-tap word → Add link → Website example.com → /Link /URI https://example.com on "Report" |
| Whiteout | PASS | box mask over the table → saved copy shows white box, text above kept |
| Crop | PASS | corner drag + confirm → CropBox 189×248 mm on all 11 pages (LOW: left "10 mm" label under the ‹ page button) |
| Repair | PASS | damaged.pdf: "Cross-reference table broken" found → repaired copy parses strict, 11 pages, text kept |
| Organize: duplicate / insert blank / extract | PASS | 11 → 13 pages (p2, blank, p2 dup); extract p3 → 1-page file "Section 3" |
| Sign: type + image | PASS | typed "Emna QA" + picked PNG, both placed → Signed folder, 2 XObjects, drawn where placed |
| PDF → PowerPoint | PASS | 11 slides, editable text runs (~20 s) |
| PDF → PNG | PASS | 11 PNG 1240×1754 (150 dpi) in Documents/PDF NOVA/Images; Done → same tool fresh |
| PowerPoint → PDF | PASS | pptx_launch 2 p.; pptx_charts line chart drawn right. FIXED X-01 (note text) |
| Word → PDF | PASS | re-run, file created |
| Image → PDF | PASS | 2 picked, one removed in the tray → 1-page A4 PDF |
| Read Aloud → MP3 | PASS | this page → "MP3 ready 0:26" → Save → Documents/PDF NOVA/Audio, valid MPEG frames. FIXED X-02 |
| Redact: whole page | PASS | page all black, no text layer, metadata stripped. Note: a vertical swipe that starts on the page (to scroll the panel) leaves a thin 4 pt mark (box editor keeps narrow strokes by design) |
| Viewer: 500-page file | PASS | 501 pages open; Go to page 400; search "INV-1450" → 1 match, lands on p. 450 |
| Viewer: print / selection | PASS | ⋮ Print → system print dialog (A4); long-press offers Select all |
| Offline (no Wi-Fi / no SIM on this phone) | PASS | AI Study → consent → "No internet connection." |
| OCR French | PASS | scan_fr (1.2° tilt): accents, €, "1 248,50" read; LOW: the line with an em dash came out split and after the next line |
| Biometric app lock | PASS | switch → system "Unlock PDF NOVA" prompt; Back cancels and the switch stays off (owner's pattern not entered) |
| Files: Signed filter, Move to folder | PASS | Signed (1) lists the signed file; New folder "QAfolder" → 1 file |
| Failure: invalid PDF from the picker | FIXED X-03 → PASS | now "Something went wrong · fake.pdf: This PDF appears to be damaged…" above the picker |
| Compress | PASS | optimised file → "already well optimized… kept as is" |
| Merge | PASS | 3 files picked in the sheet → 5 pages in order |
| Page numbers | PASS | Bottom right → 1…5 on mixed page sizes (Apply appears after the first change) |
| Re-check on QA APK 831dbc2 (installed 17:47) | PASS | X-01 note reads "Converted on your phone into a PDF…"; X-02 MP3 save → no snackbar left after 10 s; X-03 as above |

## Bugs found
- X-01 LOW (FIXED, host-tested): Office → PDF on device showed the PDF → Word note ("into an editable Word document").
  `OfficeConvertScreen.fidelityNote` now has a `to == pdf` case → new key `convertFidelityLayoutPdf` (6 languages);
  test in `test/widget/round19_test.dart`. Needs a QA APK to see on the phone.
- X-02 MEDIUM (FIXED, host-tested): a snackbar with an action ("Saved … · Share" after MP3, "Saved · View file" after a
  tool save, `showPdfNovaSnack` with an action) never closed: Flutter 3.47 defaults `persist` to true when an action is
  set; it stayed over every later screen. `persist: false` in the 3 places; test `test/widget/snackbar_persist_test.dart`.
- X-03 MEDIUM (FIXED, host-tested): importing an invalid PDF from the document picker sheet failed silently — the error
  snackbar was drawn under the sheet. New `showPdfNovaError` (feedback.dart): inside a bottom sheet the message comes as a
  sheet on top, elsewhere a snackbar; used by `importFromDevice`. Test `test/widget/sheet_error_test.dart`.
- Tooling: HyperOS drops a tap sent right after a uiautomator dump → `qa.py guard()` waits 0.5 s, and a tap is a 110 ms press (`input tap` is often dropped on HyperOS: it looked like dead buttons). `open_tool.py` opens
  any tool through the app search + document sheet.

| AI Study (cloud, Wi-Fi 2026-10-20) | PASS | pptx_launch → 10 flashcards, "From page 1" links |
| Ask PDF (cloud) | PASS | "When is the launch" → "2025" with Open Page 1 |
| Summarize (cloud) | PASS | PDF NOVA AI in 1.3 s, key points with page links |
| Web page → PDF | PASS | https://example.com → "Example Domain.pdf", 2 pages; LOW: the page served to the phone carried several language versions and Clean reader printed it as a narrow centred column |

Low observations (not fixed): Office → PDF button reads "Choose Word document" although PPTX / XLSX are accepted;
Watermark presets row sits under the "More options below" pill (tap needed a scroll first).

## Next
- Cloud drives (Google Drive / Dropbox / OneDrive sign-in) still to try with the owner.
- Not re-run on this phone (passed on the S24 FE 2026-10-12): the other ~45 rows of FULL_DEVICE_QA_REPORT.md.
