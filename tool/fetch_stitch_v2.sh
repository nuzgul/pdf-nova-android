#!/usr/bin/env bash
# Downloads the Stitch screens listed in tool/stitch_v2_urls*.tsv (slug, html url, png url) into design_reference/v2.
set -u
cd "$(dirname "$0")/.."
mkdir -p design_reference/v2
cat tool/stitch_v2_urls.tsv tool/stitch_v2_urls_c.tsv | while IFS="$(printf '\t')" read -r slug html png; do
  [ -z "$slug" ] && continue
  curl -sL -o "design_reference/v2/$slug.html" "$html"
  curl -sL -o "design_reference/v2/$slug.png" "${png}=s0"  # =s0: full resolution (the bare URL is a thumbnail)
done
# Screens fetched earlier today (phase 3/4) with the same ids
for s in header_footer ocr page_numbers tasks study_ask searchable reading summarize translate pdf_to_image pdf_to_office; do
  cp "design_reference/phase3/$s.html" "design_reference/phase3/$s.png" design_reference/v2/
done
cp design_reference/phase4/template_editor.html design_reference/phase4/template_editor.png design_reference/v2/
ls design_reference/v2 | wc -l
