# Feature matrix

Truthful map of every tool. **Tested** legend: `device` = automated test on the Android emulator against the real
engines; `unit` = host unit/widget test of the logic; `release` = exercised in the minified release APK;
`manual` = exercised by hand on the emulator; `—` = not tested.

State below: **audit baseline (2026-09-25, before the fix pass)**. The "After fixes" column is updated as work lands.

| Feature | Screen / route | Implemented | Functional | Provider | Offline | Cloud | Requires API | Tested | Notes | After fixes |
|---|---|---|---|---|---|---|---|---|---|---|
| PDF Reader | `/viewer` | Yes | Yes | pdfrx (PDFium) | Yes | No | No | manual | search, outline, bookmarks, thumbnails, print | |
| Reading mode / Night filter | `/viewer?reading=1` | Yes | Yes | pdfrx | Yes | No | No | manual | | |
| Read Aloud | `/read-aloud` | Yes | Yes | Android TTS | Yes | No | No | unit (splitter), manual | needs an installed voice | |
| Scan to PDF (+batch, ID, receipt, book) | `/scanner` | Yes | Yes | pure-Dart detection + `image` | Yes | No | No | unit (detection/processing) | detection assumes bright page on darker background; no corner smoothing; book = no dewarp | |
| Image → PDF | `/image-to-pdf` | Yes | Yes | `pdf` package | Yes | No | No | device (via engine), release | | |
| Text → PDF | `/text-to-pdf` | Yes | Yes | `pdf` package | Yes | No | No | manual | | |
| Web page → PDF | `/web-to-pdf` | Yes | Yes | Android WebView print | Needs internet | No | No | device, release | | |
| Edit text (existing) | `/editor` | Yes | Partly | PDFium | Yes | No | No | device | new glyphs fall back to Inter Regular (style not preserved) | |
| Add text / image / shape | `/editor` | Yes | Partly | PDFium | Yes | No | No | device | selection/resize only bottom-right; no rotate; shapes rect/ellipse/line/arrow only; undo floods on drag | |
| Annotate | `/annotate` | Yes | Yes | PDFium annotations | Yes | No | No | device, manual | | |
| Whiteout | `/annotate?tool=whiteout` | Yes | Yes | PDFium | Yes | No | No | device | visual only (labelled) | |
| Sign | `/sign` | Yes | Yes | PDFium image | Yes | No | No | manual | image signature (labelled) | |
| Fill forms | `/forms` | Yes | Yes | Syncfusion | Yes | No | No | device | | |
| Merge / Split / Extract / Organize | `/merge` `/split` `/organize` | Yes | Yes | pdfrx | Yes | No | No | device | | |
| Crop pages | `/crop` | Yes | Yes | PDFium CropBox | Yes | No | No | device | | |
| Compress | `/compress` | Yes | Yes | Syncfusion / raster | Yes | No | No | device | | |
| Flatten / Repair | `/flatten` `/repair` | Yes | Yes | Syncfusion / pdfrx | Yes | No | No | device | | |
| PDF → JPG / PNG / Text | `/pdf-to-image` `/pdf-to-text` | Yes | Yes | pdfrx | Yes | No | No | manual | | |
| **Office → PDF** | `/convert` | UI + HTTP client | **No** | Remote (none deployed) | No | Yes | Conversion server | — | tool greyed out ("needs cloud service") | |
| **PDF → Office** | `/convert?dir=from_pdf` | UI + HTTP client | **No** | Remote (none deployed) | No | Yes | Conversion server | — | greyed out | |
| Protect / Unlock / Metadata | `/protect` `/unlock` `/metadata` | Yes | Yes | Syncfusion / pdfrx | Yes | No | No | device | | |
| Redact (true) | `/redact` | Yes | Yes | raster + verify | Yes | No | No | device | | |
| Watermark / Page numbers / Header-footer / Stamps | `/design` | Yes | Yes | Syncfusion | Yes | No | No | device, unit | | |
| OCR text / Searchable PDF | `/ocr` | Yes | Yes | ML Kit (Latin) + Tesseract (Arabic) | Yes | No | No | device, release | Arabic digits weak (fast model) | |
| Receipt extraction | `/receipt` | Yes | Yes | regex parser | Yes | No | No | unit | | |
| Compare PDFs | `/compare` | Yes | Yes | Myers word diff | Yes | No | No | unit | | |
| Extract tables | `/tables` | Yes | Yes | column heuristic | Yes | No | No | unit, manual | | |
| **Summarize** | `/ai/summary` | UI | **No (not a summary)** | local TF-IDF sentence picking | Yes | — | — | unit | shows 7 verbatim sentences | |
| **Find action items** (Home) | `/ai/summary?focus=actions` | UI | **No (looks like summary)** | keyword filter | Yes | — | — | — | same card as summary | |
| Ask PDF | `/ai/ask` | Yes | Retrieval only | BM25 passages | Yes | — | — | unit, manual | no written answers | |
| **Translate** | `/ai/translate` | HTTP client only | **No** | none | No | Yes | AI backend | — | greyed out | |
| **AI Study** | `/ai/study` | HTTP client only | **No** | none | No | Yes | AI backend | — | greyed out | |
| **Ask across PDFs** | `/ai/multi` | Local retrieval only | **No** | none | — | Yes | AI backend | — | greyed out | |
| Premium (Play Billing) | `/premium` | Yes | Needs Play products | in_app_purchase | — | Play | Play Console products | unit (gate) | | |
| Rewarded ad (+2 credits) | reward sheet | Yes | Yes | AdMob | No | — | AdMob ids | unit, widget | | |
| Interstitial ads | success "Done" | Yes | **Effectively never** | AdMob | No | — | AdMob ids | unit (policy) | one per install; only via Done; see ADS_AUDIT.md | |
| Global search | `/search` | Yes | Partly | Drift + title match | Yes | No | No | — | no tool keywords/accents; stream per keystroke | |
| Auto-purge temp files | Settings | Yes | Partly | startup sweep | Yes | No | No | — | deletes all of `cache/work` at startup, no age rule, misses picker cache | |
