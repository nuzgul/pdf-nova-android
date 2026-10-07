# Round 8 progress (spec: SPEC.md). Work in the spec's order; quick wins first while usage is short. One commit per step;
# tick here + one log line each time (a hard usage cut must lose at most the step in progress).

Quick wins (done first because usage is nearly out):
- [x] Q1 #32 scan: "Make searchable with OCR" OFF by default
- [x] Q2 #16 Files/Settings cloud: remove SharePoint (mobile), drop the description under Connected cloud drives
- [x] Q3 #15 Files recent: 5 first, "Show more" +10
- [x] Q4 #34 Read Aloud: OCR attaches text to the session (no save round trip)
- [ ] Q5 #42 Edit PDF duplicate text (investigate + fix + reopen test)

P0 shared UX: [ ] 1 canvas  [ ] 2 fullscreen  [ ] 3 floating navigator  [ ] 4 hints  [ ] 5 object controls  [ ] 6 conditional Save
P0 critical: [ ] 7 style preservation  [ ] 8 grouping  [ ] 9 duplicate text (Q5)  [x] 10 Read Aloud (Q4)  [ ] 11 true redaction
             [ ] 12 scan quality/perf/background
P1: [ ] Sign  [ ] Scan review  [ ] HF/PageNumbers/Letterhead/Watermark  [ ] PDF↔Office + Excel→PDF  [ ] Files/Settings
P1 platform: [ ] Drive [ ] Dropbox [ ] OneDrive (owner apps pending, round 7) [ ] account [ ] notification
Monetisation: [ ] banner slots [ ] 15 s + 3 docs [ ] 2-ad AI gate [ ] Pro
P2: [ ] templates [ ] import [ ] object cleanup / AI scan
QA: [ ] format/analyze/test [ ] device E2E [ ] tool audit [ ] report

## Log
- Q1 4e31242: scan export OCR off by default; batch device test opts in.
- Q2: CloudDrive.mobile (Drive, Dropbox, OneDrive) in Files/Cloud/Settings, SharePoint not offered; Settings cloud row: no name list, no PRO badge (cloud is free); tests 28/28.
- Q3: Files recent 5 first + "Show more" (+10), list and grid (SliverMainAxisGroup, still lazy); string filesShowMore ×6; files_controls_test +1 (5 → 15 → 17).
- Q4: Read Aloud "OCR Text" recognises the page in place (pageTextsWithOcr + OCR cache), text joins the session (_fullText: text layer else OCR) for Live Text View, playback, margins and MP3 export; no push to the OCR tool, nothing saved. Test read_aloud_ocr_test (fake OCR, real PDFium) + round3 10/10.
