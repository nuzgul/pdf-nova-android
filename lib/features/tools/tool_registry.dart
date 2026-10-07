import 'package:flutter/material.dart';

import '../../core/design_system/surfaces.dart' show TagTone;
import '../../l10n/generated/app_localizations.dart';

enum ToolCategory { read, create, edit, sign, organize, optimize, convert, security, design, smart }

enum ToolAvailability { ready, needsBackend, notReady }

/// How a tool gets its input when launched from the Tools tab.
enum ToolInput { none, document, documents }

class ToolDef {
  const ToolDef({
    required this.id,
    required this.category,
    required this.icon,
    required this.color,
    required this.route,
    this.input = ToolInput.document,
    this.badge,
    this.availability = _ready,
    this.query = const {},
  });

  final String id;
  final ToolCategory category;
  final IconData icon;
  final Color color;
  final String route;
  final ToolInput input;
  final ({String Function(AppLocalizations) label, ToolBadgeTone tone})? badge;
  final ToolAvailability Function() availability;
  final Map<String, String> query; // extra query params (e.g. scanner mode)

  static ToolAvailability _ready() => ToolAvailability.ready;

  /// Marked PRO for free users: the AI Copilot tools (free accounts get a limited AI quota, Pro is unlimited).
  /// Nothing is locked by this; the free operation limit works as before.
  bool get pro => badge?.tone == ToolBadgeTone.ai;

  ToolDef withQuery(Map<String, String> q) =>
      ToolDef(id: id, category: category, icon: icon, color: color, route: route, input: input, badge: badge, availability: availability, query: {...query, ...q});
}

enum ToolBadgeTone {
  brand(TagTone.brand),
  success(TagTone.success),
  ai(TagTone.ai),
  neutral(TagTone.neutral);

  const ToolBadgeTone(this.tagTone);
  final TagTone tagTone;
}

// Stitch tints used for tool tiles (Tools Suite screen).
const _indigo = Color(0xFF4F46E5);
const _orange = Color(0xFFEA7A20);
const _green = Color(0xFF0E9F6E);
const _teal = Color(0xFF0891B2);
const _pink = Color(0xFFDB2777);
const _blue = Color(0xFF2563EB);
const _slate = Color(0xFF475569);
const _violet = Color(0xFF7C3AED);
const _red = Color(0xFFDC2626);

/// Every entry here is wired to a real implementation or clearly marked unavailable.
final List<ToolDef> allTools = [
  // READ
  const ToolDef(id: 'reader', category: ToolCategory.read, icon: Icons.chrome_reader_mode_outlined, color: _indigo, route: '/viewer'),
  const ToolDef(id: 'read_aloud', category: ToolCategory.read, icon: Icons.record_voice_over_outlined, color: _violet, route: '/read-aloud'),
  const ToolDef(id: 'reading_mode', category: ToolCategory.read, icon: Icons.menu_book_outlined, color: _teal, route: '/viewer', query: {'reading': '1'}),
  // CREATE
  ToolDef(
    id: 'create_pdf',
    category: ToolCategory.create,
    icon: Icons.note_add_outlined,
    color: _violet,
    route: '/create',
    input: ToolInput.none,
    badge: (label: (l) => l.badgeNew, tone: ToolBadgeTone.brand),
  ),
  ToolDef(
    id: 'scan',
    category: ToolCategory.create,
    icon: Icons.document_scanner_outlined,
    color: _indigo,
    route: '/scanner',
    input: ToolInput.none,
    badge: (label: (l) => l.badgeHd, tone: ToolBadgeTone.brand),
  ),
  const ToolDef(id: 'duplex_scan', category: ToolCategory.create, icon: Icons.flip_rounded, color: _teal, route: '/scanner', input: ToolInput.none, query: {'mode': 'duplex', 'auto': '1'}),
  const ToolDef(id: 'high_speed_scan', category: ToolCategory.create, icon: Icons.burst_mode_outlined, color: _violet, route: '/scanner', input: ToolInput.none, query: {'mode': 'batch', 'auto': '1'}),
  const ToolDef(id: 'id_scan', category: ToolCategory.create, icon: Icons.badge_outlined, color: _teal, route: '/scanner', input: ToolInput.none, query: {'mode': 'id'}),
  const ToolDef(id: 'receipt_scan', category: ToolCategory.create, icon: Icons.receipt_long_outlined, color: _green, route: '/scanner', input: ToolInput.none, query: {'mode': 'receipt'}),
  const ToolDef(id: 'book_scan', category: ToolCategory.create, icon: Icons.auto_stories_outlined, color: _orange, route: '/scanner', input: ToolInput.none, query: {'mode': 'book'}),
  const ToolDef(id: 'image_to_pdf', category: ToolCategory.create, icon: Icons.photo_library_outlined, color: _indigo, route: '/image-to-pdf', input: ToolInput.none),
  const ToolDef(id: 'text_to_pdf', category: ToolCategory.create, icon: Icons.description_outlined, color: _indigo, route: '/text-to-pdf', input: ToolInput.none),
  const ToolDef(id: 'web_to_pdf', category: ToolCategory.create, icon: Icons.public_outlined, color: _blue, route: '/web-to-pdf', input: ToolInput.none),
  // EDIT
  const ToolDef(id: 'edit_text', category: ToolCategory.edit, icon: Icons.text_fields_outlined, color: _indigo, route: '/editor'),
  const ToolDef(id: 'annotate', category: ToolCategory.edit, icon: Icons.edit_outlined, color: _orange, route: '/annotate'),
  const ToolDef(id: 'add_image', category: ToolCategory.edit, icon: Icons.add_photo_alternate_outlined, color: _pink, route: '/editor', query: {'tab': 'image'}),
  const ToolDef(id: 'whiteout', category: ToolCategory.edit, icon: Icons.format_color_reset_outlined, color: _slate, route: '/annotate', query: {'tool': 'whiteout'}),
  const ToolDef(id: 'find_replace', category: ToolCategory.edit, icon: Icons.find_replace_rounded, color: _blue, route: '/find-replace'),
  const ToolDef(id: 'add_links', category: ToolCategory.edit, icon: Icons.link_rounded, color: _indigo, route: '/add-links'),
  // SIGN
  ToolDef(id: 'sign', category: ToolCategory.sign, icon: Icons.draw_outlined, color: _green, route: '/sign', badge: (label: (l) => l.badgeEsign, tone: ToolBadgeTone.success)),
  const ToolDef(id: 'cert_sign', category: ToolCategory.sign, icon: Icons.verified_outlined, color: _blue, route: '/cert-sign'),
  const ToolDef(id: 'fill_forms', category: ToolCategory.sign, icon: Icons.edit_note_outlined, color: _teal, route: '/forms'),
  const ToolDef(id: 'create_form', category: ToolCategory.sign, icon: Icons.dynamic_form_outlined, color: _violet, route: '/create-form'),
  // ORGANIZE
  const ToolDef(id: 'merge', category: ToolCategory.organize, icon: Icons.call_merge_rounded, color: _indigo, route: '/merge', input: ToolInput.none),
  const ToolDef(id: 'split', category: ToolCategory.organize, icon: Icons.call_split_rounded, color: _violet, route: '/split'),
  const ToolDef(id: 'organize', category: ToolCategory.organize, icon: Icons.grid_view_outlined, color: _teal, route: '/organize'),
  const ToolDef(id: 'extract_pages', category: ToolCategory.organize, icon: Icons.content_cut_rounded, color: _green, route: '/split', query: {'mode': 'extract'}),
  const ToolDef(id: 'crop_pages', category: ToolCategory.organize, icon: Icons.crop_rounded, color: _orange, route: '/crop'),
  const ToolDef(id: 'insert_pages', category: ToolCategory.organize, icon: Icons.add_box_outlined, color: _indigo, route: '/insert-pages'),
  const ToolDef(id: 'remove_blank', category: ToolCategory.organize, icon: Icons.delete_sweep_outlined, color: _red, route: '/remove-blank'),
  const ToolDef(id: 'resize_pages', category: ToolCategory.organize, icon: Icons.aspect_ratio_rounded, color: _teal, route: '/resize-pages'),
  const ToolDef(id: 'toc', category: ToolCategory.organize, icon: Icons.toc_rounded, color: _violet, route: '/toc'),
  // OPTIMIZE
  const ToolDef(id: 'compress', category: ToolCategory.optimize, icon: Icons.compress_rounded, color: _green, route: '/compress'), // no marketing % — results show real sizes
  const ToolDef(id: 'flatten', category: ToolCategory.optimize, icon: Icons.layers_clear_outlined, color: _slate, route: '/flatten'),
  const ToolDef(id: 'repair', category: ToolCategory.optimize, icon: Icons.build_outlined, color: _orange, route: '/repair'),
  const ToolDef(id: 'grayscale', category: ToolCategory.optimize, icon: Icons.filter_b_and_w_outlined, color: _slate, route: '/grayscale'),
  // CONVERT
  const ToolDef(id: 'pdf_to_jpg', category: ToolCategory.convert, icon: Icons.image_outlined, color: _pink, route: '/pdf-to-image', query: {'format': 'jpg'}),
  const ToolDef(id: 'pdf_to_png', category: ToolCategory.convert, icon: Icons.photo_outlined, color: _pink, route: '/pdf-to-image', query: {'format': 'png'}),
  const ToolDef(id: 'pdf_to_text', category: ToolCategory.convert, icon: Icons.text_snippet_outlined, color: _blue, route: '/pdf-to-text'),
  const ToolDef(id: 'extract_images', category: ToolCategory.convert, icon: Icons.collections_outlined, color: _pink, route: '/extract-images'),
  const ToolDef(id: 'pdfa', category: ToolCategory.convert, icon: Icons.inventory_2_outlined, color: _slate, route: '/pdfa'),
  // Excel → PDF (owner, round 8 #54): the Office → PDF screen and engine, limited to spreadsheets.
  ToolDef(
    id: 'excel_to_pdf',
    category: ToolCategory.convert,
    icon: Icons.table_chart_outlined,
    color: _green,
    route: '/convert',
    query: const {'kind': 'excel'},
    input: ToolInput.none,
    badge: (label: (l) => l.badgeOnDevice, tone: ToolBadgeTone.neutral),
  ),
  ToolDef(
    id: 'office_to_pdf',
    category: ToolCategory.convert,
    icon: Icons.upload_file_outlined,
    color: _blue,
    route: '/convert',
    input: ToolInput.none,
    badge: (label: (l) => l.badgeOnDevice, tone: ToolBadgeTone.neutral),
  ),
  ToolDef(
    id: 'pdf_to_office',
    category: ToolCategory.convert,
    icon: Icons.table_chart_outlined,
    color: _green,
    route: '/convert',
    query: const {'dir': 'from_pdf'},
    badge: (label: (l) => l.badgeOnDevice, tone: ToolBadgeTone.neutral),
  ),
  // SECURITY
  ToolDef(id: 'protect', category: ToolCategory.security, icon: Icons.lock_outline_rounded, color: _slate, route: '/protect', badge: (label: (l) => l.badgeAes, tone: ToolBadgeTone.brand)),
  // 'unlock' (password removal, /unlock) is not listed for now: kept inactive until it is reviewed.
  const ToolDef(id: 'redact', category: ToolCategory.security, icon: Icons.format_strikethrough_rounded, color: _red, route: '/redact'),
  const ToolDef(id: 'metadata', category: ToolCategory.security, icon: Icons.policy_outlined, color: _teal, route: '/metadata'),
  // DESIGN
  const ToolDef(id: 'watermark', category: ToolCategory.design, icon: Icons.water_drop_outlined, color: _blue, route: '/design', query: {'type': 'watermark'}),
  const ToolDef(id: 'page_numbers', category: ToolCategory.design, icon: Icons.format_list_numbered_rounded, color: _indigo, route: '/design', query: {'type': 'page_numbers'}),
  const ToolDef(id: 'header_footer', category: ToolCategory.design, icon: Icons.view_day_outlined, color: _violet, route: '/design', query: {'type': 'header_footer'}),
  const ToolDef(id: 'stamp', category: ToolCategory.design, icon: Icons.approval_outlined, color: _orange, route: '/design', query: {'type': 'stamp'}),
  const ToolDef(id: 'letterhead', category: ToolCategory.design, icon: Icons.branding_watermark_outlined, color: _indigo, route: '/letterhead'),
  // SMART
  ToolDef(id: 'ocr', category: ToolCategory.smart, icon: Icons.document_scanner_outlined, color: _indigo, route: '/ocr', badge: (label: (l) => l.badgeOnDevice, tone: ToolBadgeTone.neutral)),
  const ToolDef(id: 'searchable_pdf', category: ToolCategory.smart, icon: Icons.manage_search_rounded, color: _teal, route: '/ocr', query: {'searchable': '1'}),
  ToolDef(id: 'ask_pdf', category: ToolCategory.smart, icon: Icons.chat_bubble_outline_rounded, color: _indigo, route: '/ai/ask', badge: (label: (l) => l.badgeAi, tone: ToolBadgeTone.ai)),
  ToolDef(id: 'summarize', category: ToolCategory.smart, icon: Icons.summarize_outlined, color: _violet, route: '/ai/summary', badge: (label: (l) => l.badgeAi, tone: ToolBadgeTone.ai)),
  ToolDef(id: 'tasks', category: ToolCategory.smart, icon: Icons.checklist_rounded, color: _green, route: '/ai/tasks', badge: (label: (l) => l.badgeAi, tone: ToolBadgeTone.ai)),
  const ToolDef(id: 'compare', category: ToolCategory.smart, icon: Icons.compare_outlined, color: _orange, route: '/compare', input: ToolInput.none),
  const ToolDef(id: 'extract_tables', category: ToolCategory.smart, icon: Icons.table_rows_outlined, color: _green, route: '/tables'),
  const ToolDef(id: 'receipt_extract', category: ToolCategory.smart, icon: Icons.receipt_outlined, color: _green, route: '/receipt'),
  ToolDef(id: 'translate', category: ToolCategory.smart, icon: Icons.translate_rounded, color: _blue, route: '/ai/translate', badge: (label: (l) => l.badgeAi, tone: ToolBadgeTone.ai)),
  ToolDef(id: 'study', category: ToolCategory.smart, icon: Icons.school_outlined, color: _pink, route: '/ai/study', badge: (label: (l) => l.badgeAi, tone: ToolBadgeTone.ai)),
  ToolDef(id: 'multi_ai', category: ToolCategory.smart, icon: Icons.hub_outlined, color: _violet, route: '/ai/multi', input: ToolInput.none, badge: (label: (l) => l.badgeAi, tone: ToolBadgeTone.ai)),
];

/// Tools whose screens are implemented. Anything else renders disabled ("Coming soon") — never a fake flow.
const Set<String> implementedTools = {
  'reader', 'reading_mode', //
  'merge', 'split', 'extract_pages', 'organize',
  'create_pdf', 'image_to_pdf', 'text_to_pdf', 'pdf_to_jpg', 'pdf_to_png', 'pdf_to_text',
  'compress', 'flatten', 'repair',
  'protect', 'metadata',
  'watermark', 'page_numbers', 'header_footer', 'stamp',
  'scan', 'high_speed_scan', 'id_scan', 'receipt_scan', 'book_scan',
  'ocr', 'searchable_pdf', 'receipt_extract',
  'edit_text', 'annotate', 'add_image', 'whiteout', 'sign', 'cert_sign', 'fill_forms', 'redact',
  'read_aloud', 'compare', 'extract_tables', 'crop_pages', 'web_to_pdf', 'office_to_pdf', 'excel_to_pdf', 'pdf_to_office',
  'ask_pdf', 'summarize', 'tasks', 'translate', 'study', 'multi_ai', // generative parts say so when Cloud AI isn't configured
  'insert_pages', 'remove_blank', 'grayscale', 'resize_pages', 'extract_images', 'toc', 'letterhead', 'pdfa', //
  'find_replace', 'create_form', 'add_links', 'duplex_scan',
};

ToolAvailability availabilityOf(ToolDef t) {
  final a = t.availability();
  if (a != ToolAvailability.ready) return a;
  return implementedTools.contains(t.id) ? ToolAvailability.ready : ToolAvailability.notReady;
}

ToolDef toolById(String id) => allTools.firstWhere((t) => t.id == id);

/// Home → Popular Tools, in this order.
const popularToolIds = ['edit_text', 'scan', 'find_replace', 'office_to_pdf', 'ocr', 'pdf_to_jpg']; // Compress and Split stay in Tools

String toolTitle(AppLocalizations l, String id) => switch (id) {
  'reader' => l.toolReader,
  'insert_pages' => l.toolInsertPages,
  'remove_blank' => l.toolRemoveBlank,
  'grayscale' => l.toolGrayscale,
  'resize_pages' => l.toolResizePages,
  'extract_images' => l.toolExtractImages,
  'toc' => l.toolToc,
  'letterhead' => l.toolLetterhead,
  'pdfa' => l.toolPdfA,
  'find_replace' => l.toolFindReplace,
  'create_form' => l.toolCreateForm,
  'add_links' => l.toolAddLinks,
  'duplex_scan' => l.toolDuplexScan,
  'read_aloud' => l.toolReadAloud,
  'reading_mode' => l.toolReadingMode,
  'scan' => l.toolScan,
  'high_speed_scan' => l.toolHighSpeedScan,
  'id_scan' => l.toolIdScan,
  'receipt_scan' => l.toolReceiptScan,
  'book_scan' => l.toolBookScan,
  'image_to_pdf' => l.toolImageToPdf,
  'text_to_pdf' => l.toolTextToPdf,
  'create_pdf' => l.toolCreatePdf,
  'web_to_pdf' => l.toolWebToPdf,
  'edit_text' => l.toolEditText,
  'annotate' => l.toolAnnotate,
  'add_image' => l.toolAddImage,
  'whiteout' => l.toolWhiteout,
  'sign' => l.toolSign,
  'cert_sign' => l.toolCertSign,
  'fill_forms' => l.toolFillForms,
  'merge' => l.toolMerge,
  'split' => l.toolSplit,
  'organize' => l.toolOrganize,
  'extract_pages' => l.toolExtractPages,
  'crop_pages' => l.toolCropPages,
  'compress' => l.toolCompress,
  'flatten' => l.toolFlatten,
  'repair' => l.toolRepair,
  'pdf_to_jpg' => l.toolPdfToJpg,
  'pdf_to_png' => l.toolPdfToPng,
  'pdf_to_text' => l.toolPdfToText,
  'office_to_pdf' => l.toolOfficeToPdf,
  'excel_to_pdf' => l.toolExcelToPdf,
  'pdf_to_office' => l.toolPdfToOffice,
  'protect' => l.toolProtect,
  'unlock' => l.toolUnlock,
  'redact' => l.toolRedact,
  'metadata' => l.toolMetadata,
  'watermark' => l.toolWatermark,
  'page_numbers' => l.toolPageNumbers,
  'header_footer' => l.toolHeaderFooter,
  'stamp' => l.toolStamp,
  'ocr' => l.toolOcr,
  'searchable_pdf' => l.toolSearchable,
  'ask_pdf' => l.toolAskPdf,
  'summarize' => l.toolSummarize,
  'tasks' => l.toolTasks,
  'compare' => l.toolCompare,
  'extract_tables' => l.toolExtractTables,
  'receipt_extract' => l.toolReceiptExtract,
  'translate' => l.toolTranslate,
  'study' => l.toolStudy,
  'multi_ai' => l.toolMultiAi,
  _ => id,
};

String toolSubtitle(AppLocalizations l, String id) => switch (id) {
  'insert_pages' => l.toolInsertPagesSub,
  'remove_blank' => l.toolRemoveBlankSub,
  'grayscale' => l.toolGrayscaleSub,
  'resize_pages' => l.toolResizePagesSub,
  'extract_images' => l.toolExtractImagesSub,
  'toc' => l.toolTocSub,
  'letterhead' => l.toolLetterheadSub,
  'pdfa' => l.toolPdfASub,
  'find_replace' => l.toolFindReplaceSub,
  'create_form' => l.toolCreateFormSub,
  'add_links' => l.toolAddLinksSub,
  'duplex_scan' => l.toolDuplexScanSub,
  'reader' => l.toolReaderSub,
  'read_aloud' => l.toolReadAloudSub,
  'reading_mode' => l.toolReadingModeSub,
  'scan' => l.toolScanSub,
  'high_speed_scan' => l.toolHighSpeedScanSub,
  'id_scan' => l.toolIdScanSub,
  'receipt_scan' => l.toolReceiptScanSub,
  'book_scan' => l.toolBookScanSub,
  'image_to_pdf' => l.toolImageToPdfSub,
  'text_to_pdf' => l.toolTextToPdfSub,
  'create_pdf' => l.toolCreatePdfSub,
  'web_to_pdf' => l.toolWebToPdfSub,
  'edit_text' => l.toolEditTextSub,
  'annotate' => l.toolAnnotateSub,
  'add_image' => l.toolAddImageSub,
  'whiteout' => l.toolWhiteoutSub,
  'sign' => l.toolSignSub,
  'cert_sign' => l.toolCertSignSub,
  'fill_forms' => l.toolFillFormsSub,
  'merge' => l.toolMergeSub,
  'split' => l.toolSplitSub,
  'organize' => l.toolOrganizeSub,
  'extract_pages' => l.toolExtractPagesSub,
  'crop_pages' => l.toolCropPagesSub,
  'compress' => l.toolCompressSub,
  'flatten' => l.toolFlattenSub,
  'repair' => l.toolRepairSub,
  'pdf_to_jpg' => l.toolPdfToJpgSub,
  'pdf_to_png' => l.toolPdfToPngSub,
  'pdf_to_text' => l.toolPdfToTextSub,
  'office_to_pdf' => l.toolOfficeToPdfSub,
  'excel_to_pdf' => l.toolExcelToPdfSub,
  'pdf_to_office' => l.toolPdfToOfficeSub,
  'protect' => l.toolProtectSub,
  'unlock' => l.toolUnlockSub,
  'redact' => l.toolRedactSub,
  'metadata' => l.toolMetadataSub,
  'watermark' => l.toolWatermarkSub,
  'page_numbers' => l.toolPageNumbersSub,
  'header_footer' => l.toolHeaderFooterSub,
  'stamp' => l.toolStampSub,
  'ocr' => l.toolOcrSub,
  'searchable_pdf' => l.toolSearchableSub,
  'ask_pdf' => l.toolAskPdfSub,
  'summarize' => l.toolSummarizeSub,
  'tasks' => l.toolTasksSub,
  'compare' => l.toolCompareSub,
  'extract_tables' => l.toolExtractTablesSub,
  'receipt_extract' => l.toolReceiptExtractSub,
  'translate' => l.toolTranslateSub,
  'study' => l.toolStudySub,
  'multi_ai' => l.toolMultiAiSub,
  _ => '',
};

String categoryTitle(AppLocalizations l, ToolCategory c) => switch (c) {
  ToolCategory.read => l.catRead,
  ToolCategory.create => l.catCreate,
  ToolCategory.edit => l.catEdit,
  ToolCategory.sign => l.catSign,
  ToolCategory.organize => l.catOrganize,
  ToolCategory.optimize => l.catOptimize,
  ToolCategory.convert => l.catConvert,
  ToolCategory.security => l.catSecurity,
  ToolCategory.design => l.catDesign,
  ToolCategory.smart => l.catSmart,
};
