# Round 22 — measured scenarios (flutter test test/e2e/exact_edit_fidelity_test.dart, 2026-11-13)

Outside px = pixels that differ outside the allowed region (the changed glyphs; for a flowed edit the edited line from the change on; for a regenerated page the whole edited line). any / visible (> 24 on a channel).

| Scenario | Saved as | Text | Outside px (any / visible) @144 | @300 | Other pages changed | Bytes before → after | Save ms |
|---|---|---|---|---|---|---|---|
| baseline_invoice | regenerated | ok | 3809 / 3303 | 12892 / 11962 | 0 | 4818 → 4623 | 139 |
| baseline_word | regenerated | ok | 4267 / 2456 | 15328 / 8359 | 0 | 511045 → 517237 | 95 |
| inv_plain_number | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5922 | 93 |
| inv_plain_amount_cmyk | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5922 | 33 |
| inv_plain_kerned_letter | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5919 | 44 |
| inv_plain_spaced_tc_tw | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5922 | 52 |
| inv_plain_bt_first_line | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5923 | 31 |
| inv_plain_bt_second_line | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5923 | 32 |
| inv_plain_bt_kerned_caps | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5920 | 25 |
| inv_plain_table_cell | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5922 | 22 |
| inv_plain_table_qty | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5921 | 30 |
| inv_plain_table_total | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5922 | 36 |
| inv_plain_rotated | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5922 | 31 |
| inv_plain_condensed_tz | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5923 | 23 |
| inv_plain_raised_ts | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5922 | 32 |
| inv_plain_outlined_tr | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5922 | 29 |
| inv_plain_clipped | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5922 | 39 |
| inv_plain_transparent | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5922 | 29 |
| inv_plain_quote_operator | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5921 | 33 |
| inv_plain_dquote_operator | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5924 | 31 |
| inv_plain_width_within_tolerance | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5932 | 29 |
| inv_plain_page_2 | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5366 | 22 |
| inv_plain_page_3 | locked | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5368 | 26 |
| inv_plain_insert_letter | flowed | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5923 | 26 |
| inv_plain_delete_letter | flowed | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5924 | 21 |
| inv_plain_replace_word | flowed | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5927 | 27 |
| inv_plain_narrow_to_wide | flowed | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5923 | 31 |
| inv_plain_grow_kerned_line | flowed | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5920 | 26 |
| inv_plain_shorten_heading | flowed | ok | 0 / 0 | 0 / 0 | 0 | 4818 → 5920 | 32 |
| inv_flate_number | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4986 | 30 |
| inv_flate_amount_cmyk | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4986 | 21 |
| inv_flate_kerned_letter | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4983 | 29 |
| inv_flate_spaced_tc_tw | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4986 | 27 |
| inv_flate_bt_first_line | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4987 | 33 |
| inv_flate_bt_second_line | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4987 | 22 |
| inv_flate_bt_kerned_caps | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4984 | 20 |
| inv_flate_table_cell | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4986 | 26 |
| inv_flate_table_qty | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4985 | 20 |
| inv_flate_table_total | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4986 | 21 |
| inv_flate_rotated | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4986 | 15 |
| inv_flate_condensed_tz | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4987 | 22 |
| inv_flate_raised_ts | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4986 | 17 |
| inv_flate_outlined_tr | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4986 | 15 |
| inv_flate_clipped | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4986 | 17 |
| inv_flate_transparent | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4986 | 24 |
| inv_flate_quote_operator | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4985 | 16 |
| inv_flate_dquote_operator | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4988 | 22 |
| inv_flate_width_within_tolerance | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4996 | 15 |
| inv_flate_page_2 | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4430 | 12 |
| inv_flate_page_3 | locked | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4432 | 15 |
| inv_flate_insert_letter | flowed | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4987 | 18 |
| inv_flate_delete_letter | flowed | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4988 | 17 |
| inv_flate_replace_word | flowed | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4991 | 17 |
| inv_flate_narrow_to_wide | flowed | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4987 | 15 |
| inv_flate_grow_kerned_line | flowed | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4984 | 16 |
| inv_flate_shorten_heading | flowed | ok | 0 / 0 | 0 / 0 | 0 | 3882 → 4984 | 19 |
| inv_split_number | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4916 | 18 |
| inv_split_amount_cmyk | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4917 | 16 |
| inv_split_kerned_letter | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4913 | 16 |
| inv_split_spaced_tc_tw | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4916 | 16 |
| inv_split_bt_first_line | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4917 | 18 |
| inv_split_bt_second_line | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4917 | 18 |
| inv_split_bt_kerned_caps | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4914 | 17 |
| inv_split_table_cell | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4863 | 18 |
| inv_split_table_qty | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4863 | 14 |
| inv_split_table_total | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4863 | 20 |
| inv_split_rotated | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4863 | 21 |
| inv_split_condensed_tz | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4930 | 19 |
| inv_split_raised_ts | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4930 | 16 |
| inv_split_outlined_tr | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4930 | 15 |
| inv_split_clipped | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4930 | 21 |
| inv_split_transparent | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4930 | 25 |
| inv_split_quote_operator | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4930 | 16 |
| inv_split_dquote_operator | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4932 | 17 |
| inv_split_width_within_tolerance | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4879 | 19 |
| inv_split_page_2 | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4758 | 22 |
| inv_split_page_3 | locked | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4760 | 12 |
| inv_split_insert_letter | flowed | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4865 | 14 |
| inv_split_delete_letter | flowed | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4916 | 14 |
| inv_split_replace_word | flowed | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4869 | 16 |
| inv_split_narrow_to_wide | flowed | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4916 | 23 |
| inv_split_grow_kerned_line | flowed | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4914 | 15 |
| inv_split_shorten_heading | flowed | ok | 0 / 0 | 0 / 0 | 0 | 4210 → 4913 | 24 |
| inv_old_text_gone | locked | ok | 0 / 0 | - | 0 | 3882 → 4986 | 14 |
| inv_operators_kept | locked | ok | 0 / 0 | - | 0 | 4818 → 5922 | 15 |
| lib_helvetica_letter | flowed | ok | 0 / 0 | 0 / 0 | 0 | 1801 → 3295 | 16 |
| lib_helvetica_digit | locked | ok | 0 / 0 | 0 / 0 | 0 | 1801 → 3287 | 16 |
| lib_helvetica_right_digit | locked | ok | 0 / 0 | 0 / 0 | 0 | 1801 → 3284 | 15 |
| lib_helvetica_right_grow | flowed | ok | 0 / 0 | 0 / 0 | 0 | 1801 → 3292 | 14 |
| lib_helvetica_center_grow | flowed | ok | 0 / 0 | 0 / 0 | 0 | 1801 → 3290 | 13 |
| lib_helvetica_paragraph_word | locked | ok | 0 / 0 | 0 / 0 | 0 | 1801 → 3286 | 12 |
| lib_helvetica_table_cell | locked | ok | 0 / 0 | 0 / 0 | 0 | 1801 → 3284 | 14 |
| lib_inter_subset_letter | flowed | ok | 0 / 0 | 0 / 0 | 0 | 8085 → 9724 | 29 |
| lib_inter_subset_digit | flowed | ok | 0 / 0 | 0 / 0 | 0 | 8085 → 9713 | 16 |
| lib_inter_subset_right_digit | locked | ok | 0 / 0 | 0 / 0 | 0 | 8085 → 9718 | 14 |
| lib_inter_subset_right_grow | flowed | ok | 0 / 0 | 0 / 0 | 0 | 8085 → 9718 | 15 |
| lib_inter_subset_center_grow | flowed | ok | 0 / 0 | 0 / 0 | 0 | 8085 → 9720 | 13 |
| lib_inter_subset_paragraph_word | locked | ok | 0 / 0 | 0 / 0 | 0 | 8085 → 9712 | 13 |
| lib_inter_subset_table_cell | locked | ok | 0 / 0 | 0 / 0 | 0 | 8085 → 9711 | 12 |
| lib_inter_objstm_letter | flowed | ok | 0 / 0 | 0 / 0 | 0 | 7973 → 9662 | 14 |
| lib_inter_objstm_digit | flowed | ok | 0 / 0 | 0 / 0 | 0 | 7973 → 9651 | 11 |
| lib_inter_objstm_right_digit | locked | ok | 0 / 0 | 0 / 0 | 0 | 7973 → 9656 | 13 |
| lib_inter_objstm_right_grow | flowed | ok | 0 / 0 | 0 / 0 | 0 | 7973 → 9656 | 14 |
| lib_inter_objstm_center_grow | flowed | ok | 0 / 0 | 0 / 0 | 0 | 7973 → 9658 | 12 |
| lib_inter_objstm_paragraph_word | locked | ok | 0 / 0 | 0 / 0 | 0 | 7973 → 9650 | 14 |
| lib_inter_objstm_table_cell | locked | ok | 0 / 0 | 0 / 0 | 0 | 7973 → 9649 | 17 |
| lib_missing_glyph | regenerated | ok | 127 / 103 | - | 0 | 8085 → 228269 | 89 |
| lib_page12_of_40 | locked | ok | 0 / 0 | - | 0 | 62952 → 64585 | 47 |
| office_docx_text_styles_letter | flowed | ok | 0 / 0 | 0 / 0 | 0 | 511045 → 514235 | 59 |
| office_docx_text_styles_digit | regenerated | ok | 4267 / 2456 | 15328 / 8359 | 0 | 511045 → 539535 | 72 |
| office_docx_text_styles_insert | flowed | ok | 0 / 0 | 0 / 0 | 0 | 511045 → 514236 | 63 |
| office_docx_table_image_letter | flowed | ok | 0 / 0 | 0 / 0 | 0 | 237785 → 240076 | 30 |
| office_docx_table_image_digit | locked | ok | 0 / 0 | 0 / 0 | 0 | 237785 → 240074 | 27 |
| office_docx_table_image_insert | flowed | ok | 0 / 0 | 0 / 0 | 0 | 237785 → 240077 | 22 |
| office_docx_columns_letter | locked | ok | 0 / 0 | 0 / 0 | 0 | 77286 → 79019 | 29 |
| office_docx_columns_digit | locked | ok | 0 / 0 | 0 / 0 | 0 | 77286 → 79017 | 29 |
| office_docx_columns_insert | flowed | ok | 0 / 0 | 0 / 0 | 0 | 77286 → 79017 | 27 |
| office_docx_charts_letter | flowed | ok | 0 / 0 | 0 / 0 | 0 | 184074 → 186849 | 26 |
| office_docx_charts_digit | locked | ok | 0 / 0 | 0 / 0 | 0 | 184074 → 186847 | 32 |
| office_docx_charts_insert | flowed | ok | 0 / 0 | 0 / 0 | 0 | 184074 → 186851 | 23 |
| office_xlsx_invoice_letter | locked | ok | 0 / 0 | 0 / 0 | 0 | 216370 → 218205 | 23 |
| office_xlsx_invoice_digit | locked | ok | 0 / 0 | 0 / 0 | 0 | 216370 → 218197 | 26 |
| office_xlsx_invoice_insert | flowed | ok | 0 / 0 | 0 / 0 | 0 | 216370 → 218201 | 28 |
| office_xlsx_grid_letter | locked | ok | 0 / 0 | 0 / 0 | 0 | 226926 → 229912 | 34 |
| office_xlsx_grid_digit | locked | ok | 0 / 0 | 0 / 0 | 0 | 226926 → 229909 | 38 |
| office_xlsx_grid_insert | flowed | ok | 0 / 0 | 0 / 0 | 0 | 226926 → 229908 | 37 |
| office_xlsx_print_letter | flowed | ok | 0 / 0 | 0 / 0 | 0 | 205422 → 208069 | 34 |
| office_xlsx_print_digit | locked | ok | 0 / 0 | 0 / 0 | 0 | 205422 → 208080 | 27 |
| office_xlsx_print_insert | flowed | ok | 0 / 0 | 0 / 0 | 0 | 205422 → 208070 | 30 |
| office_pptx_agenda_letter | locked | ok | 0 / 0 | 0 / 0 | 0 | 140978 → 142190 | 21 |
| office_pptx_agenda_insert | flowed | ok | 0 / 0 | 0 / 0 | 0 | 140978 → 142188 | 20 |
| office_pptx_launch_letter | flowed | ok | 0 / 0 | 0 / 0 | 0 | 173210 → 174266 | 23 |
| office_pptx_launch_digit | locked | ok | 0 / 0 | 0 / 0 | 0 | 173210 → 174273 | 22 |
| office_pptx_launch_insert | flowed | ok | 0 / 0 | 0 / 0 | 0 | 173210 → 174266 | 21 |
| office_pptx_charts_letter | flowed | ok | 0 / 0 | 0 / 0 | 0 | 21913 → 23312 | 16 |
| office_pptx_charts_digit | locked | ok | 0 / 0 | 0 / 0 | 0 | 21913 → 23317 | 14 |
| office_pptx_charts_insert | flowed | ok | 0 / 0 | 0 / 0 | 0 | 21913 → 23313 | 12 |
| integrity_report | locked | ok | 0 / 0 | - | 0 | 180581 → 182255 | 29 |
| integrity_form | locked | ok | 0 / 0 | - | 0 | 10898 → 11543 | 14 |
| integrity_signed | locked | ok | 0 / 0 | - | 0 | 23273 → 24379 | 18 |
| integrity_encrypted | regenerated | ok | 3809 / 3303 | - | 0 | 6014 → 5475 | 49 |
| repeat_0 | locked | ok | 0 / 0 | - | 0 | 3882 → 4986 | 16 |
| repeat_1 | locked | ok | 0 / 0 | - | 0 | 4986 → 6090 | 20 |
| repeat_2 | locked | ok | 0 / 0 | - | 0 | 6090 → 7191 | 16 |
| repeat_undo_0 | locked | ok | 0 / 0 | - | 0 | 7191 → 8292 | 37 |
| repeat_undo_1 | locked | ok | 0 / 0 | - | 0 | 8292 → 9393 | 22 |
| readers | locked | ok | 0 / 0 | - | 0 | 216370 → 218207 | 29 |
| large_sample_100p | locked | ok | 0 / 0 | - | 0 | 132064 → 133499 | 73 |
| large_sample_500p | locked | ok | 0 / 0 | - | 0 | 656533 → 657979 | 313 |
