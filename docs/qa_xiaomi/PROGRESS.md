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

## Bugs found
- X-01 LOW (FIXED, host-tested): Office → PDF on device showed the PDF → Word note ("into an editable Word document").
  `OfficeConvertScreen.fidelityNote` now has a `to == pdf` case → new key `convertFidelityLayoutPdf` (6 languages);
  test in `test/widget/round19_test.dart`. Needs a QA APK to see on the phone.
- Tooling: HyperOS drops a tap sent right after a uiautomator dump → `qa.py guard()` waits 0.5 s. `open_tool.py` opens
  any tool through the app search + document sheet.


## Next
