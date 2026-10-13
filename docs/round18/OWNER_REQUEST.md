# Round 18 — owner request (2026-10-13, full text). Screenshots: owner_shot1_aciclovir_rotated.webp (OCR boxes on a rotated packaging photo, page 2/3; edits not showing; 'ia' + 'ff' drawn horizontal), owner_shot2_lumia.webp (Lumia 610 box: white-on-blue text replaced by a grey speckled block and a big black serif 'L'; OCR asked again on reopen).

````text
Continue working on the EXISTING PDF NOVA Flutter app.

Use the 3 attached screenshots as concrete bug references.

SCREENSHOT 1:
OCR was already performed and text objects are detected, but some edits do not appear correctly / disappear in the final page.

SCREENSHOT 2:
A scanned image/document asks for OCR again even though OCR was already performed. Editing text such as the Lumia 610 content also damages the visual document.

SCREENSHOT 3:
OCR text has rotation/orientation. Added characters do not inherit that orientation or original visual style.

THIS IS A CRITICAL OCR + SCANNED-DOCUMENT EDITING PASS.

Do NOT redesign unrelated parts of PDF NOVA.

Do NOT treat these as 3 isolated UI bugs.

Fix the underlying architecture so:

OCR ONCE
→ OCR result is retained
→ document remains editable when reopened
→ text edits actually render
→ edited text follows original rotation/direction
→ original appearance is preserved
→ neighboring content is never damaged.

==================================================
P0 — OCR MUST BE DONE ONCE, NOT EVERY TIME
==================================================

Current broken workflow:

Open scanned/non-editable PDF
→ PDF NOVA says no editable text
→ user performs OCR
→ OCR succeeds
→ user leaves the tool / returns Home
→ reopen same document
→ PDF NOVA AGAIN asks to perform OCR.

This is wrong.

It wastes:
- processing time
- battery
- CPU
- potentially cloud/AI/OCR quota
- user time

OCR must be persistent and reusable.

==================================================
1. PERSIST OCR IMMEDIATELY
==================================================

Once OCR successfully completes for a document/page:

persist the OCR result IMMEDIATELY.

The user should NOT have to:

Save as new PDF
Apply changes
Export
or edit anything

just to keep OCR.

Example:

Open scanned PDF
→ Run OCR
→ OCR completes
→ immediately go Home without editing
→ reopen same document
→ Edit Text

EXPECTED:
PDF NOVA already knows the OCR result.

NO second OCR request.

==================================================
2. OCR SIDE-CAR / DOCUMENT CACHE ARCHITECTURE
==================================================

Do NOT force a destructive PDF rewrite just to remember OCR.

Create a persistent local OCR data layer.

Something conceptually similar to:

OcrDocumentState {
  documentId
  sourceFingerprint
  sourcePath
  pageCount
  ocrVersion
  processedPages
  createdAt
  updatedAt
}

OcrPageState {
  pageIndex
  pageFingerprint
  pageWidth
  pageHeight
  rotation
  recognizedObjects
}

OcrTextObject {
  id
  text
  polygon
  baseline
  rotation
  confidence
  styleSnapshot
  readingOrder
}

Store this safely in the app database/cache.

The original document can remain untouched.

==================================================
3. IDENTIFY THE SAME DOCUMENT RELIABLY
==================================================

Do not rely only on filename.

Use a stable source identity such as:

- internal document ID
- URI + metadata
- file size
- modification time
- page fingerprint/hash where practical

The OCR cache must survive:

- leaving Edit PDF
- returning Home
- app restart
- phone restart

If the actual source document changes:
invalidate only affected OCR results.

==================================================
4. OCR CACHE INVALIDATION
==================================================

Do NOT rerun OCR unnecessarily.

Reuse OCR unless:

- source file changed
- page image changed
- page removed/replaced
- OCR language/settings materially changed
- user explicitly requests Re-run OCR

If only page 2 changed:
do NOT OCR all 30 pages again.

Invalidate/reprocess page 2 only.

==================================================
5. SCANNER OCR MUST USE THE SAME SYSTEM
==================================================

Current bug:

Scan a document/object
→ enable OCR
→ save scanned PDF
→ later open Edit PDF
→ PDF NOVA asks to OCR AGAIN.

Fix this.

If OCR was enabled during scanning:

the OCR result produced by Scanner must be registered in the SAME reusable OCR repository used by Edit PDF.

Scanner OCR and Edit-PDF OCR must NOT be independent duplicated systems.

Expected:

Scan
→ OCR enabled
→ OCR completes
→ Save PDF
→ open Edit PDF
→ text is immediately editable.

NO duplicate OCR.

==================================================
6. SEARCHABLE PDF + EDITABLE OCR STATE
==================================================

When OCR completes, reuse that result for:

- searchable PDF
- Edit Text
- Search
- Read Aloud
- AI document extraction
- Ask Across PDFs where applicable

Do NOT run separate OCR jobs for each tool unless absolutely necessary.

Create one shared OCR source of truth.

==================================================
P0 — EDITED OCR TEXT SOMETIMES DOES NOT APPEAR
==================================================

Screenshot 1 demonstrates another serious issue.

OCR boxes exist and text can be edited, but after editing:
the new visible content may not appear correctly or may disappear.

Audit the full rendering stack:

OCR object
→ edit state
→ page-space transform
→ preview compositing
→ visual background reconstruction
→ new text rendering
→ export rendering

Find the actual cause.

==================================================
7. ONE SOURCE OF TRUTH FOR OCR EDIT OPERATIONS
==================================================

Create a non-destructive edit model.

Example:

OcrEditOperation {
  objectId
  pageIndex

  originalText
  newText

  originalBounds
  currentBounds

  originalTransform
  currentTransform

  visualStyle

  backgroundPatch
  glyphMask

  isDirty
}

Do NOT directly mutate the already-rendered bitmap repeatedly.

Keep:

ORIGINAL PAGE
+
OCR DATA
+
EDIT OPERATIONS

Then render the current result from those sources.

==================================================
8. PREVIEW AND EXPORT MUST USE SAME RENDERER
==================================================

A common source of bugs is:

editor preview uses one coordinate/render system
while export uses another.

Fix this.

Create a shared OCR edit renderer used by:

- editor preview
- Save/Export

The result seen in preview should match the exported PDF.

==================================================
9. RENDER LAYER ORDER
==================================================

Audit compositing order.

Correct order should conceptually be:

original page
↓
background reconstruction for edited regions
↓
replacement text
↓
other user-added objects/annotations

Do NOT draw replacement text underneath the original raster layer where it becomes invisible.

==================================================
P0 — ROTATION / TEXT DIRECTION MUST BE PRESERVED
==================================================

Screenshot 3 is extremely important.

The original OCR text is rotated/oriented relative to the page.

Example:
characters such as:

ia

are facing downward / vertically because the original text itself is rotated.

When I add:

ff

PDF NOVA currently renders it as normal horizontal left-to-right text.

This is WRONG.

If I edit an existing OCR text object:
new characters must inherit the EXACT SAME transform/orientation as that text object.

==================================================
10. OCR TRANSFORM MODEL
==================================================

Every OCR object must preserve:

- rotation angle
- baseline angle
- page rotation
- polygon orientation
- text direction
- local transform matrix
- writing direction where relevant

Use page-coordinate transforms correctly.

Do NOT store only:

x
y
width
height.

Store full geometry.

Concept:

OcrTextTransform {
  pageRotation
  objectRotation
  baselineAngle
  transformMatrix
  writingDirection
}

==================================================
11. NEW CHARACTERS INHERIT ORIGINAL TRANSFORM
==================================================

Example:

Original:
ia

rotated 90°

User changes:
ia
→ iaff

EXPECTED:

ff follows the SAME:
- rotation
- baseline
- direction
- orientation
- scale
- perspective

It must look as though "ff" was printed with the original text.

Not:

rotated original text + horizontal app-generated "ff".

==================================================
12. PAGE ROTATION VS OBJECT ROTATION
==================================================

Handle these independently.

Example:

page itself = rotated 90°
text relative to page = 0°

is not the same as:

page = 0°
text object = 90°.

Normalize transforms correctly.

Rendering must convert:

OCR/image coordinates
→ PDF page coordinates
→ current viewer coordinates

without losing rotation.

==================================================
13. SUPPORT ARBITRARY ROTATION
==================================================

Do not only handle:

0°
90°
180°
270°.

OCR text may be:

87°
92°
-15°
etc.

Use the actual detected baseline/polygon angle.

==================================================
P0 — PROFESSIONAL STYLE PRESERVATION
==================================================

When modifying OCR text:

changing:

opalia
→ opaliaa

or:

ia
→ iaff

must NOT recreate the whole object using a default PDF NOVA font.

Preserve inferred original appearance as closely as technically possible.

==================================================
14. OCR VISUAL STYLE SNAPSHOT
==================================================

Each OCR object needs a cached style object such as:

OcrVisualStyle {
  fontCandidate
  fontClass
  fontSize
  weight
  italic
  widthScale

  foregroundColor
  opacity

  charSpacing
  wordSpacing

  baseline
  lineHeight

  blur
  edgeSoftness
  scanContrast

  rotation
}

Once inferred:

KEEP IT.

Do NOT recalculate style because the user:
- selects
- moves
- edits
- reopens the document.

==================================================
15. MOVING TEXT MUST NOT CHANGE APPEARANCE
==================================================

If user ONLY moves text:

change only:

position/transform.

DO NOT:
- change font
- rerun OCR
- change color
- rebuild style
- regenerate neighboring text

==================================================
16. EDITING TEXT MUST USE MINIMAL CHANGE
==================================================

If:

Aciclovir opalia
→ Aciclovir opaliaa

do NOT repaint the entire surrounding region unnecessarily.

Compute a text diff.

Concept:

TextEditDiff {
  commonPrefix
  removedRange
  insertedRange
  commonSuffix
}

Use the minimum coherent redraw necessary.

==================================================
17. NEVER DESTROY NEIGHBORING CONTENT
==================================================

Screenshot 2 / previous testing showed that editing one OCR element can ruin the document.

This must NEVER happen.

Before modifying a region:

protect masks belonging to:

- neighboring OCR text
- logos
- graphics
- borders
- lines
- packaging design
- table structures
- icons

Do not use a large white rectangle.

==================================================
18. GLYPH MASK, NOT OCR RECTANGLE
==================================================

OCR bounding box is NOT equivalent to actual text pixels.

Build a tight glyph/text mask inside the OCR region.

Use:

OCR polygon
+
foreground segmentation
+
small anti-alias margin.

Do not blindly do:

boundingBox.inflate(largeAmount)

and erase everything.

==================================================
19. BACKGROUND RECONSTRUCTION
==================================================

For scanned documents/objects:

when changing visible text:

1. isolate original glyph pixels
2. remove only those pixels
3. reconstruct the underlying background
4. protect neighboring content
5. render replacement text

Use local inpainting/texture reconstruction where appropriate.

Do not simply paint:
WHITE.

Packaging/background may contain:

- blue
- gradients
- texture
- noise
- graphics

Preserve them.

==================================================
P0 — LUMIA 610 / PRODUCT PACKAGING CASE
==================================================

Screenshot 2 shows a real product/packaging example.

I added/edited text around:

Lumia 610

and it ruined the visual document.

Create a regression test based on this exact type of case:

- colored packaging
- large brand typography
- smaller neighboring text
- rotated content
- image/background graphics.

==================================================
20. PRODUCT PACKAGING IS NOT NORMAL PAPER
==================================================

For these scanned colored objects:

do NOT assume white-paper reconstruction.

Background reconstruction should preserve:

- color
- gradients
- printed graphics
- logos
- texture

This is especially important for product packaging.

==================================================
21. STYLE MATCHING ON PACKAGING
==================================================

When OCR editing text printed on a package:

analyze the real scanned pixels.

Choose the closest visual font based on:

- glyph proportions
- serif/sans
- condensed/expanded
- weight
- stroke width
- x-height
- roundness

Do NOT default to Inter.

==================================================
22. COLOR MATCHING
==================================================

Sample original text color.

If source text is:

blue
gray
faded black
white

replacement must inherit that actual tone.

Do NOT use generic app palette colors automatically.

==================================================
23. BLEND WITH SCAN QUALITY
==================================================

The replacement should match the scan's:

- sharpness
- compression
- blur
- contrast
- opacity

If the original scan is slightly blurry:
perfect vector-sharp replacement text will look fake.

Apply subtle matching only to the replacement.

==================================================
P0 — SAVE/REOPEN BEHAVIOR
==================================================

Important distinction:

OCR persistence and document modification are NOT the same thing.

OCR data should persist automatically.

Visual document changes should still follow normal Save/Apply behavior.

Example:

Run OCR
→ no visual edit
→ go Home

OCR should remain cached.

But original PDF file does NOT need to be rewritten simply because OCR was analyzed.

==================================================
24. WHEN USER ACTUALLY EDITS TEXT
==================================================

Only after a REAL visible edit:

isDirty = true.

Then display:

Save as new PDF
or appropriate commit action.

OCR analysis alone:
isDirty = false.

==================================================
25. AFTER SAVE — NEW DOCUMENT MUST INHERIT OCR STATE
==================================================

When user saves edited document as a new PDF:

create/migrate OCR metadata for the new document.

Do not throw OCR state away.

The newly exported PDF should immediately remain editable.

==================================================
26. OCR OBJECT IDS MUST SURVIVE SESSION
==================================================

Persist stable object IDs per page where possible.

This makes it possible to:

- reopen
- edit again
- retain style
- recognize previous PDF NOVA OCR edits

==================================================
27. SEARCH LAYER MUST MATCH EDITS
==================================================

If visual OCR text changed:

Lumia 610
→ Lumia 610 Pro

the searchable text layer must also become:

Lumia 610 Pro.

Old text must not remain searchable incorrectly.

==================================================
P1 — OCR UX
==================================================

The current dialog:

"Aucun texte modifiable détecté"

is fine when OCR has genuinely never been performed.

But do NOT show it if cached OCR already exists.

==================================================
28. OCR STATUS
==================================================

Internally support states:

NO_OCR
OCR_PROCESSING
OCR_READY
OCR_STALE
OCR_FAILED

When OCR_READY:

open Edit Text directly.

Do NOT show OCR CTA.

==================================================
29. OPTIONAL RE-RUN OCR
==================================================

User may still need:

Re-run OCR

Place this in:
overflow/options

not as the main workflow once OCR exists.

==================================================
30. SHOW OCR SOURCE STATUS ONLY WHEN USEFUL
==================================================

Optional subtle indicator:

OCR ready

Do not spam the interface.

==================================================
P1 — SHARED OCR ENGINE
==================================================

Audit whether the app currently contains multiple OCR implementations.

Possible duplicated paths:

- Scanner OCR
- Searchable PDF OCR
- Edit PDF OCR
- Read Aloud OCR
- AI extraction OCR

Consolidate where practical into ONE:

OcrRepository
+
OcrProcessingService

with reusable cached results.

==================================================
31. DO NOT RERUN OCR FOR READ ALOUD
==================================================

If document already has cached OCR:

Read Aloud should use it immediately.

Same for:
Search
AI
Edit PDF.

==================================================
32. PERFORMANCE
==================================================

OCR persistence should make reopening MUCH faster.

Measure:

First OCR:
expected processing.

Second open:
should load cached OCR rapidly.

Do not re-run ML/OCR inference.

==================================================
33. STORAGE
==================================================

OCR metadata should be compact.

Do not unnecessarily store huge duplicate page bitmaps.

Cache:

- text
- polygons
- transformations
- styles
- confidence
- fingerprints

Only persist image patches if necessary for active visual edits and manage them with bounded storage.

==================================================
34. SECURITY / PRIVACY
==================================================

Keep OCR locally when using on-device OCR.

Do not upload document text just to persist it.

Do not log recognized sensitive text in production.

==================================================
35. TEST EXACT FLOW #1
==================================================

TEST:

Open scanned PDF
→ message says OCR required
→ Run OCR
→ OCR completes
→ do NOT edit anything
→ Home
→ reopen same PDF
→ Edit Text

PASS CONDITION:

text objects appear immediately.

NO second OCR request.

==================================================
36. TEST EXACT FLOW #2
==================================================

Scanner:

Scan document
→ enable OCR
→ finish scan
→ save PDF
→ open Edit PDF

PASS:

text editable immediately.

NO OCR request.

==================================================
37. TEST EXACT FLOW #3 — EDIT DISAPPEARS
==================================================

OCR document
→ edit a word
→ confirm edit

PASS:

new text is immediately visible in preview.

Save
→ reopen.

PASS:

same edit remains visible.

==================================================
38. TEST EXACT FLOW #4 — ROTATED TEXT
==================================================

Use screenshot 3 case.

Original OCR text orientation:
rotated/downward.

Add:

ff

PASS:

ff inherits same orientation.

Same:
- angle
- baseline
- font style
- color
- scale.

==================================================
39. TEST EXACT FLOW #5 — LUMIA 610
==================================================

Use screenshot 2 / source image if available.

OCR packaging.

Modify only a small part of:

Lumia 610

PASS:

- packaging remains intact
- surrounding blue/white graphics remain intact
- nearby text unaffected
- only intended text changes
- replacement follows original style
- no giant reconstruction artifacts.

==================================================
40. TEST EXACT FLOW #6 — CLOSE/REOPEN APP
==================================================

OCR document
→ close PDF NOVA entirely
→ reopen app
→ reopen document.

PASS:

OCR still available.

==================================================
41. TEST SOURCE DOCUMENT CHANGE
==================================================

Replace/modify source file.

PASS:

stale OCR is detected and invalidated appropriately.

Do not use incorrect cached OCR.

==================================================
42. REGRESSION TESTS
==================================================

Add automated tests for:

- OCR persistence
- same-document recognition
- scanner OCR reuse
- app-restart OCR reuse
- page-level cache invalidation
- visual edit visibility
- rotated-object transform
- arbitrary-angle text
- neighboring-object protection
- style persistence
- searchable-layer update
- exported-document OCR migration.

==================================================
43. VISUAL REGRESSION TESTS
==================================================

For OCR edits:

regions outside edited mask should have near-zero visual difference.

Especially test:

top text edit
with smaller text directly underneath.

Neighboring content must remain unchanged.

==================================================
44. REAL DEVICE TEST
==================================================

Use my connected Android phone.

Run these flows on real device.

Use actual scanned/product images already available if possible.

Do not stop at unit tests.

==================================================
45. CLEAN UP ARCHITECTURE
==================================================

If you find:

- duplicate OCR caches
- duplicate OCR services
- dead OCR processing routes
- obsolete scanned-edit pipeline

consolidate/remove them only after verifying they are unused.

Do not introduce another parallel OCR implementation.

==================================================
46. PRIORITY ORDER
==================================================

Work exactly in this order:

1. Fix OCR persistence/reuse.
2. Unify Scanner/Edit PDF OCR reuse.
3. Fix visual edit not appearing.
4. Fix transform/rotation inheritance.
5. Fix style inheritance.
6. Fix neighboring-content destruction.
7. Fix Lumia/product-packaging editing.
8. Update searchable text after edit.
9. Export/reopen verification.
10. Performance/cache cleanup.
11. Regression tests.

Do NOT spend time polishing minor UI until P0 behavior works.

==================================================
STRICT DEFINITION OF DONE
==================================================

OCR PERSISTENCE is NOT fixed if:
I perform OCR, leave, return and get asked again.

SCANNER OCR is NOT fixed if:
I scan with OCR enabled and Edit PDF asks to OCR again.

TEXT EDITING is NOT fixed if:
new characters disappear.

ROTATION is NOT fixed if:
original text is vertical/rotated but added characters become horizontal.

STYLE is NOT fixed if:
adding "ff" uses a visibly unrelated default font.

VISUAL EDITING is NOT fixed if:
editing Lumia 610 destroys packaging or nearby text.

==================================================
FINAL REPORT
==================================================

Keep final response concise but technical.

Report:

1. Root cause of OCR being requested repeatedly
2. OCR persistence architecture implemented
3. Scanner → Edit PDF OCR reuse result
4. App restart/reopen OCR reuse result
5. Root cause of edits not appearing
6. Preview/export renderer fix
7. Rotation/transform inheritance result
8. Font/style matching result
9. Lumia 610 packaging regression result
10. Neighbor-content protection result
11. Searchable OCR layer update result
12. Performance improvement on second open
13. Automated test result
14. Real-device test result
15. Any remaining limitation

Do NOT say "fixed" unless all exact flows above pass.
````
