# Round 17 — owner request (2026-10-12, full text)

Screenshots (owner, phone): `owner_screenshot_before.jpg` (packaging scan, OCR boxes; "Dermic cream" edited) and
`owner_screenshot_after.jpg` ("Aciclovir opalia" -> "Aciclovir opaliaa": whole line retyped in one generic bold
sans, the small "Aciclovir" under it erased, the text running past its box).

````text
Continue modifying the EXISTING PDF NOVA Flutter app.

Use the attached screenshot as the PRIMARY bug reference.

This is a CRITICAL OCR EDITING BUG.

In the screenshot I OCR-scanned a non-editable document.

Original visible text was approximately:

Aciclovir opalia

I edited ONLY the end of the text and added:

a

so it became:

Aciclovir opaliaa

But PDF NOVA:

1. changed the visual appearance of the whole text,
2. rebuilt too much of the text region,
3. damaged/removed smaller text underneath,
4. made the edited region obviously look recreated.

This is NOT acceptable for a professional PDF editor.

I want OCR editing to modify ONLY what the user changes and preserve the scanned document appearance as closely as technically possible.

==================================================
P0 — FIX THE ROOT CAUSE, NOT THE UI
==================================================

Do NOT solve this by:

- changing only the font dropdown,
- reducing a bounding box visually,
- painting a white rectangle,
- using a generic font,
- regenerating the whole OCR line,
- flattening a large area around selected text.

Audit the COMPLETE OCR editing pipeline first:

scanned page
→ OCR detection
→ OCR grouping
→ selected text object
→ background removal
→ replacement rendering
→ export PDF

Find exactly why editing:

"opalia"
→ "opaliaa"

causes the entire line and nearby text to change.

==================================================
1. SEPARATE OCR RECOGNITION FROM OCR VISUAL EDITING
==================================================

Searchable OCR and visual editing are different systems.

SEARCHABLE OCR:
- invisible text layer
- search
- copy
- AI
- Read Aloud

VISUAL OCR EDITING:
- modifies visible scanned pixels

Do NOT rebuild the whole scanned page from OCR text.

The original scan/image must remain the visual source of truth.

Only the pixels belonging to the edited text region should be changed.

==================================================
2. NEVER MODIFY NEIGHBORING TEXT
==================================================

This is the most obvious bug in the screenshot.

Editing the large:

"Aciclovir opalia"

must NOT affect the small text below it.

Create strict editable-region isolation.

Every OCR object should have:

- exact original bounding polygon
- text baseline
- text mask
- safety margin
- neighboring-object exclusions
- source pixel patch

When preparing the edit mask:

DO NOT blindly expand the rectangle vertically/horizontally.

Before altering pixels, subtract masks belonging to neighboring OCR objects.

Example:

Large OCR text:
Aciclovir opalia

Small OCR text underneath:
some smaller packaging text

The mask for the large text must NEVER overlap the smaller object's glyphs.

==================================================
3. USE GLYPH/TEXT MASKS, NOT GIANT RECTANGLES
==================================================

Current implementation appears to be operating on an oversized rectangular OCR box.

Replace this with a tighter text-region mask.

Prefer:

OCR polygon
+
foreground/glyph segmentation

instead of:

boundingBox.inflate(...)

For each OCR text region:

1. start from OCR polygon
2. detect foreground text pixels
3. generate a tight glyph mask
4. apply only a SMALL antialiasing margin
5. protect neighboring OCR masks
6. protect graphical structures

Do not erase everything inside the OCR bounding rectangle.

==================================================
4. DO NOT REBUILD THE ENTIRE LINE FOR ONE CHARACTER
==================================================

If user changes:

opalia
→ opaliaa

do NOT unnecessarily repaint:

Aciclovir

if that section did not change.

Implement change analysis.

Compare:

originalText
vs
editedText

Determine:

common prefix
changed span
common suffix

For example:

original:
Aciclovir opalia

edited:
Aciclovir opaliaa

Common prefix:
Aciclovir opalia

Changed span:
+a

This should allow a minimal-edit strategy where possible.

==================================================
5. MINIMAL-DIFF VISUAL EDITING
==================================================

Create an OCR text edit diff.

Something like:

OcrTextEditDiff {
  commonPrefix
  removedText
  insertedText
  commonSuffix
  changedCharacterRange
}

If only characters at the END are inserted:

prefer extending/redrawing only the necessary trailing text region.

Do NOT reconstruct unchanged characters unnecessarily.

If replacement occurs in the middle:
re-render the minimum coherent text run needed for correct spacing.

==================================================
6. STYLE MUST STAY VISUALLY IDENTICAL
==================================================

The original scan does NOT contain real PDF font metadata.

So do not pretend to extract an exact font.

Instead create high-quality VISUAL STYLE MATCHING.

For every OCR text object infer and preserve:

OcrVisualStyle {
  estimatedFontFamily
  familyClass
  fontSize
  weight
  italic
  widthScale
  characterSpacing
  wordSpacing
  textColor
  opacity
  baseline
  rotation
  lineHeight
  blurAmount
  edgeSoftness
  contrast
}

Changing text characters must NOT reset this style.

Moving text must NEVER recalculate it unless explicitly requested.

==================================================
7. IMPROVE FONT MATCHING
==================================================

The screenshot has packaging typography.

Do NOT default it to:

Inter
Roboto
Noto Sans
or another generic app font

unless that is genuinely the closest match.

Build/repair an OCR VisualFontMatcher.

Candidate comparison should consider:

- serif / sans-serif
- condensed / normal / expanded
- glyph proportions
- x-height
- stroke thickness
- roundness
- width
- boldness
- slant

Use the expanded font library already being added to PDF NOVA.

Select the closest compatible face.

==================================================
8. WIDTH MATCHING IS CRITICAL
==================================================

Even the correct approximate font can look wrong if its metrics differ.

Support horizontal scaling / character spacing adjustment where needed.

Example:

original OCR region width = 620 px

replacement rendering natural width = 660 px

do not blindly let it overflow.

Adjust carefully:

- font size
- horizontal scale
- character spacing

while preserving visual height and baseline.

Do not excessively distort text.

==================================================
9. PRESERVE ORIGINAL COLOR
==================================================

Sample actual foreground pixels from the source scan.

The text in the screenshot is blue.

Do NOT simply use a generic blue swatch.

Estimate:

- median foreground RGB/Lab
- opacity/contrast
- local brightness

Replacement should match the scanned blue as closely as possible.

==================================================
10. PRESERVE SCANNED APPEARANCE
==================================================

Replacement text currently looks cleaner/different than the scan.

Match:

- slight blur
- antialiasing
- compression softness
- opacity
- contrast
- scan texture

If original typography is slightly soft because of camera/scanning:
replacement should blend naturally.

Do NOT intentionally blur the entire document.

Apply matching only to the replacement region.

==================================================
11. BACKGROUND RECONSTRUCTION
==================================================

When visible scanned text is changed:

original glyph pixels must be removed.

BUT background reconstruction must be local and structure-aware.

Use techniques such as:

- local inpainting
- nearby texture reconstruction
- edge-aware interpolation

Do NOT use a large white fill.

For the screenshot background:
preserve the package/background texture.

==================================================
12. PROTECT NEIGHBORING GRAPHICS
==================================================

Before inpainting create protected masks for:

- neighboring OCR text
- lines
- borders
- logos
- shapes
- images
- table/grid lines

The small text below the selected text must be protected.

If mask collision occurs:

reduce edit mask automatically.

Never erase another recognized text object.

==================================================
13. OCR OBJECT OVERLAP CHECK
==================================================

Before every visual edit:

calculate intersection with other OCR objects.

If:

editMask ∩ neighboringTextMask > tolerance

then:
- shrink mask
- segment glyphs more precisely
- or split OCR region

Do NOT proceed with destructive oversized mask.

==================================================
14. BETTER OCR GROUPING
==================================================

Audit OCR grouping.

The app should understand:

WORD
LINE
TEXT RUN

Do not create one giant OCR block that includes unrelated text below it.

Grouping criteria:

- baseline similarity
- horizontal proximity
- font/height similarity
- line overlap
- reading order
- OCR confidence

In the screenshot:

"Aciclovir opalia"

and the smaller text below are clearly different text runs.

They must never share the same destructive edit region.

==================================================
15. USER SELECTION PRECISION
==================================================

When user taps OCR text:

highlight ONLY the selected text run.

Selection box should reflect actual editable object.

If OCR grouping is too broad:
allow the user to select a more precise word/run.

Do not show a giant box extending into neighboring content.

==================================================
16. MOVE-ONLY MUST NOT RE-RENDER
==================================================

If user only MOVES an OCR text object:

do NOT regenerate the text style.

Do NOT rerun OCR.

Do NOT choose another font.

Do NOT repaint neighboring areas.

Move operation should use the cached visual-style object.

==================================================
17. ORIGINAL PIXEL PATCH
==================================================

For each editable OCR object, cache:

- original image patch
- original glyph mask
- reconstructed background patch
- visual style
- OCR text
- neighboring-object masks

This allows:

undo
redo
move
edit

without progressively degrading the image.

==================================================
18. NON-DESTRUCTIVE WORKING MODEL
==================================================

Do NOT repeatedly edit the already-modified bitmap.

Keep:

originalPageImage

plus:

edit operations

Something like:

OcrEditOperation {
  objectId
  originalText
  newText
  originalBounds
  currentBounds
  style
  mask
  transform
}

Render preview from original + operations.

This prevents cumulative quality degradation.

==================================================
19. UPDATE SEARCHABLE OCR LAYER
==================================================

Visible edit and OCR/search layer must stay synchronized.

If:

opalia
→ opaliaa

after export:

search("opaliaa")
should find it.

Old:
opalia

must not remain as a duplicate searchable text layer where incorrect.

==================================================
20. UNDO / REDO
==================================================

Test:

OCR text edit
→ undo
→ exact original pixels restored

Redo
→ edited version restored.

Undo must NOT leave:
- white rectangle
- partially reconstructed background
- damaged neighboring text

==================================================
21. EXPORT MUST MATCH PREVIEW
==================================================

The professional result matters in the EXPORTED PDF.

Test:

OCR
→ Edit
→ Save as new PDF
→ close app/document
→ reopen exported PDF

The exported result should match the good preview.

No preview-only solution.

==================================================
22. EXACT TEST USING THIS SCREENSHOT CASE
==================================================

Reproduce this exact scenario.

Use the attached sample/similar source.

Original:
Aciclovir opalia

Change only:

opalia
→ opaliaa

Expected:

- Aciclovir remains visually unchanged
- opalia retains same visual style
- additional "a" blends naturally
- text stays blue
- baseline stays the same
- size stays the same
- neighboring small text remains completely untouched
- background remains intact

Take BEFORE and AFTER crops for comparison.

==================================================
23. TEST MORE DIFFICULT CASES
==================================================

Also test:

A.
add one character at end

B.
delete one character

C.
replace one character

D.
replace one complete word

E.
change a short word to longer word

F.
move text without editing

G.
text with another OCR object immediately below

H.
text near line/border

I.
colored text

J.
small text

==================================================
24. PROFESSIONAL FALLBACK
==================================================

If visual match confidence is too low:

do NOT silently create ugly generic text.

Provide internally a confidence score.

If needed, allow user to adjust:

Font
Size
Weight
Color
Spacing

but AUTO must attempt the best match first.

The user should not normally need to correct everything manually.

==================================================
25. EDIT TEXT INSPECTOR
==================================================

When OCR text is selected, show compact detected style.

Example:

Font   Closest match
Size   24
Color  ■
Weight Regular

Do not cover half the document.

Use a compact contextual inspector.

==================================================
26. DO NOT CHANGE THE WHOLE PAGE INTO EDITABLE TEXT
==================================================

The page must remain a scanned document.

Only edited areas should be reconstructed.

Do NOT convert every recognized text object into clean generated typography.

That destroys the document's visual authenticity.

==================================================
27. PERFORMANCE
==================================================

Do NOT run heavy OCR/style analysis on every drag frame.

Cache:

- OCR results
- style inference
- glyph masks
- background patches

Run heavier processing when:
- OCR first completes
- object first selected if needed
- actual content changes

Moving should remain smooth.

==================================================
28. DEBUG MODE
==================================================

In QA/DEBUG only provide diagnostics for selected OCR object:

OCR text
Object ID
Bounds
Glyph mask bounds
Detected font class
Chosen font
Size
Color
Style confidence
Neighbor count
Mask overlap %
Background reconstruction method

This will help us verify why another text gets damaged.

Do not show this in production UI.

==================================================
29. AUTOMATED REGRESSION TEST
==================================================

Add a regression fixture based on this exact bug.

Test:

two OCR lines close vertically.

Top:
Aciclovir opalia

Bottom:
small neighboring text

Edit top to:
Aciclovir opaliaa

Assert:

bottom-region pixel difference ≈ zero / below strict threshold.

This is critical.

Also verify top replacement only modifies expected region.

==================================================
30. VISUAL REGRESSION
==================================================

Create image-comparison tests.

For regions NOT involved in the edit:

pixel/perceptual difference should be effectively zero.

For edited region:
difference should be restricted to required changed glyph/background pixels.

This bug should never return unnoticed.

==================================================
31. SAVE BUTTON / DIRTY STATE
==================================================

Preserve global behavior:

Open OCR editor:
no Save button.

Actual text modification:
isDirty = true
→ Save as new PDF appears.

Selection alone must not mark dirty.

==================================================
32. DO NOT BREAK NORMAL EDITABLE PDFs
==================================================

This OCR visual-edit pipeline is for scanned/raster PDFs.

Do NOT regress normal PDF text editing.

Keep separate strategies:

TRUE PDF TEXT
→ preserve actual PDF font/style/resources.

OCR/SCANNED TEXT
→ preserve original raster appearance + visually matched replacement.

==================================================
33. CLEAN ARCHITECTURE
==================================================

Prefer reusable components/services such as:

OcrVisualEditService
OcrObjectSegmenter
OcrStyleAnalyzer
VisualFontMatcher
TextRegionMaskBuilder
BackgroundReconstructor
OcrEditRenderer

Avoid putting all logic into one Flutter widget.

==================================================
34. RUN REAL QA
==================================================

Run:

dart format .
flutter analyze
flutter test

Then test on the connected Android phone.

Use several real scanned images/PDFs.

Do not finish after unit tests.

==================================================
STRICT DEFINITION OF DONE
==================================================

This issue is NOT fixed if adding one "a":

- changes the whole font,
- changes the blue color,
- changes font size,
- moves baseline,
- redraws the entire line unnecessarily,
- erases text underneath,
- creates a large clean rectangle,
- makes replacement obviously computer-generated.

The target is:

EDIT THE CONTENT,
NOT THE DOCUMENT'S VISUAL IDENTITY.

The user should look at the exported document and feel that the edited text naturally belongs there.

==================================================
FINAL REPORT
==================================================

Keep report concise.

Report:

1. Exact root cause of the screenshot bug
2. Why the small text underneath was deleted
3. OCR region/mask fix
4. Minimal-diff text editing implementation
5. Visual font/style matching result
6. Color matching result
7. Background reconstruction result
8. Neighbor-text protection result
9. "opalia" → "opaliaa" real-device result
10. Export/reopen result
11. Visual regression-test result
12. Performance impact
13. Remaining technical limitation, if any

DO NOT call this fixed unless the exact one-character scenario passes after export and reopen.
````
