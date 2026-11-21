import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

/// Create PDF: ten document categories, each in ten designed styles (100 templates). Classic, Minimal and Slate are
/// free in every category; the other seven are Pro. Atelier, Meridian and Folio are the premium layouts (hanging
/// headings, corporate info strip, two-column rail; all with a running footer and page numbers). A template is data
/// (fields + sample content) rendered by template_pdf.dart; the editor only changes field values, never the layout.
enum TemplateCategory { cv, business, invoice, letter, planner, report, forms, education, personal, checklist }

enum TemplateStyle { classic, minimal, modern, executive, elegant, bold, slate, atelier, meridian, folio }

const freeTemplateStyles = {TemplateStyle.classic, TemplateStyle.minimal, TemplateStyle.slate};

/// One line · paragraphs · one entry per line · rows of "Description | Qty | Price" (or "Label | Value").
enum FieldKind { line, text, list, rows }

class TemplateField {
  const TemplateField(this.key, [this.kind = FieldKind.line]);
  final String key;
  final FieldKind kind;
}

class DocTemplate {
  const DocTemplate(this.category, this.style);
  final TemplateCategory category;
  final TemplateStyle style;

  String get id => '${category.name}.${style.name}';
  bool get pro => !freeTemplateStyles.contains(style);
  List<TemplateField> get fields => templateFields[category]!;

  /// Accent colour: each style has a small palette, varied by category so the 100 templates don't look alike.
  int get accent {
    final p = _accents[style]!;
    return p[category.index % p.length];
  }
}

const _accents = {
  TemplateStyle.classic: [0xFF1F3A5F, 0xFF2F4858, 0xFF3B3561],
  TemplateStyle.minimal: [0xFF374151, 0xFF1F2937, 0xFF4B5563],
  TemplateStyle.modern: [0xFF4F46E5, 0xFF2563EB, 0xFF0E7490, 0xFF7C3AED],
  TemplateStyle.executive: [0xFF111827, 0xFF1E293B, 0xFF1C1917],
  TemplateStyle.elegant: [0xFF6D2E46, 0xFF5B3A6B, 0xFF7A4B2A],
  TemplateStyle.bold: [0xFF7C3AED, 0xFFDB2777, 0xFF0F766E, 0xFF2563EB],
  TemplateStyle.slate: [0xFF1D4ED8, 0xFF0F766E, 0xFF475569],
  TemplateStyle.atelier: [0xFF9C4221, 0xFF1E4D5C, 0xFF6B4E16],
  TemplateStyle.meridian: [0xFF0B2545, 0xFF0B3B2E, 0xFF2B1D3A], // dark header panels (highlight colours in template_pdf)
  TemplateStyle.folio: [0xFF3730A3, 0xFF9F1239, 0xFF065F46, 0xFFB45309],
};

final List<DocTemplate> allTemplates = [
  for (final c in TemplateCategory.values)
    for (final s in TemplateStyle.values) DocTemplate(c, s),
];

DocTemplate? templateById(String id) => allTemplates.where((t) => t.id == id).firstOrNull;

const templateFields = <TemplateCategory, List<TemplateField>>{
  TemplateCategory.cv: [
    TemplateField('name'),
    TemplateField('jobTitle'),
    TemplateField('email'),
    TemplateField('phone'),
    TemplateField('location'),
    TemplateField('profile', FieldKind.text),
    TemplateField('experience', FieldKind.text),
    TemplateField('education', FieldKind.text),
    TemplateField('skills', FieldKind.list),
    TemplateField('languages', FieldKind.list),
  ],
  TemplateCategory.business: [
    TemplateField('title'),
    TemplateField('company'),
    TemplateField('client'),
    TemplateField('date'),
    TemplateField('overview', FieldKind.text),
    TemplateField('scope', FieldKind.list),
    TemplateField('pricing', FieldKind.rows),
    TemplateField('currency'),
    TemplateField('terms', FieldKind.text),
    TemplateField('contact'),
  ],
  TemplateCategory.invoice: [
    TemplateField('company'),
    TemplateField('from', FieldKind.text),
    TemplateField('billTo', FieldKind.text),
    TemplateField('invoiceNo'),
    TemplateField('date'),
    TemplateField('dueDate'),
    TemplateField('currency'),
    TemplateField('items', FieldKind.rows),
    TemplateField('taxRate'),
    TemplateField('notes', FieldKind.text),
  ],
  TemplateCategory.letter: [
    TemplateField('from', FieldKind.text),
    TemplateField('to', FieldKind.text),
    TemplateField('date'),
    TemplateField('subject'),
    TemplateField('body', FieldKind.text),
    TemplateField('closing'),
    TemplateField('signature'),
  ],
  TemplateCategory.planner: [TemplateField('title'), TemplateField('period'), TemplateField('goals', FieldKind.list), TemplateField('tasks', FieldKind.list), TemplateField('notes', FieldKind.text)],
  TemplateCategory.report: [
    TemplateField('title'),
    TemplateField('subtitle'),
    TemplateField('author'),
    TemplateField('date'),
    TemplateField('summary', FieldKind.text),
    TemplateField('figures', FieldKind.rows),
    TemplateField('body', FieldKind.text),
    TemplateField('conclusion', FieldKind.text),
  ],
  TemplateCategory.forms: [
    TemplateField('title'),
    TemplateField('organization'),
    TemplateField('intro', FieldKind.text),
    TemplateField('formFields', FieldKind.list),
    TemplateField('consent', FieldKind.text),
  ],
  TemplateCategory.education: [
    TemplateField('title'),
    TemplateField('course'),
    TemplateField('grade'),
    TemplateField('teacher'),
    TemplateField('date'),
    TemplateField('objectives', FieldKind.list),
    TemplateField('questions', FieldKind.list),
    TemplateField('notes', FieldKind.text),
  ],
  TemplateCategory.personal: [
    TemplateField('title'),
    TemplateField('name'),
    TemplateField('date'),
    TemplateField('body', FieldKind.text),
    TemplateField('highlights', FieldKind.list),
    TemplateField('notes', FieldKind.text),
  ],
  TemplateCategory.checklist: [TemplateField('title'), TemplateField('owner'), TemplateField('date'), TemplateField('checklist', FieldKind.list), TemplateField('notes', FieldKind.text)],
};

/// Realistic sample content, shown in previews and pre-filled in the editor (the user replaces it).
const templateSamples = <TemplateCategory, Map<String, String>>{
  TemplateCategory.cv: {
    'name': 'Alex Morgan',
    'jobTitle': 'Product Designer',
    'email': 'alex.morgan@email.com',
    'phone': '+1 555 0142',
    'location': 'Boston, MA',
    'profile': 'Product designer with 7 years of experience turning complex workflows into clear, accessible interfaces. Comfortable leading research, prototyping and design systems.',
    'experience': 'Senior Product Designer — Northwind Apps (2022 – present)\nLed the redesign of the mobile workspace used by 2M people and raised task completion by 18%.\n\nProduct Designer — Brightline Studio (2018 – 2022)\nDesigned onboarding and billing flows for B2B clients and built the studio component library.',
    'education': 'B.A. Interaction Design — Rhode Island School of Design (2018)',
    'skills': 'User research\nPrototyping\nDesign systems\nFigma\nAccessibility (WCAG)',
    'languages': 'English — native\nFrench — professional',
  },
  TemplateCategory.business: {
    'title': 'Website Redesign Proposal',
    'company': 'Apex Horizon Studio',
    'client': 'Solflex Media Corp',
    'date': 'October 24, 2026',
    'overview': 'We propose a complete redesign of the Solflex website to make it faster, clearer and easier to update, delivered in three phases over eight weeks.',
    'scope': 'Discovery workshops and content audit\nNew visual identity and design system\nResponsive build on the existing CMS\nLaunch support and team training',
    'pricing': 'Discovery & research | 1 | 1800\nDesign system | 1 | 3200\nDevelopment | 1 | 4500',
    'currency': r'$',
    'terms': 'Valid for 30 days. 40% on signature, 60% on delivery.',
    'contact': 'hello@apexhorizon.design',
  },
  TemplateCategory.invoice: {
    'company': 'Apex Studio Inc.',
    'from': 'Apex Studio Inc.\n120 Harbor Street\nBoston, MA 02110',
    'billTo': 'Starlight Technologies Ltd.\n45 King Street\nToronto, ON M5H 1J8',
    'invoiceNo': 'INV-2026-0042',
    'date': 'Oct 24, 2026',
    'dueDate': 'Nov 07, 2026',
    'currency': r'$',
    'items': 'Mobile app UI/UX design system | 1 | 3200\nFlutter component handover & QA | 1 | 1800\nUsability testing sessions | 4 | 150',
    'taxRate': '8',
    'notes': 'Bank transfer to Chase Bank · Routing 021000021 · Account 4492-8810-21. Thank you for your business!',
  },
  TemplateCategory.letter: {
    'from': 'Alex Morgan\n24 Elm Street\nBoston, MA 02118',
    'to': 'Ms. Sarah Jenkins\nHiring Manager, Northwind Apps\n500 Market Street, San Francisco, CA',
    'date': 'October 24, 2026',
    'subject': 'Application for the Senior Product Designer role',
    'body': 'Dear Ms. Jenkins,\n\nI am writing to apply for the Senior Product Designer position at Northwind Apps. Over the past seven years I have designed products used by millions of people, and I would love to bring that experience to your team.\n\nIn my current role I led the redesign of our mobile workspace, working closely with engineering to ship a design system that cut delivery time by a third.\n\nThank you for your time and consideration. I look forward to hearing from you.',
    'closing': 'Sincerely,',
    'signature': 'Alex Morgan',
  },
  TemplateCategory.planner: {
    'title': 'Weekly Planner',
    'period': 'Week of October 26, 2026',
    'goals': 'Finish the Q4 report draft\nThree workouts\nCall the insurance office',
    'tasks': 'Book dentist appointment\nReview project budget\nPlan weekend trip\nBack up laptop',
    'notes': 'Keep Friday afternoon free for deep work.',
  },
  TemplateCategory.report: {
    'title': 'Q3 Operations Report',
    'subtitle': 'Logistics performance review',
    'author': 'Operations Team',
    'date': 'October 2026',
    'summary': 'Revenue grew 18% year over year while delivery times fell by a third. Carrier compliance reached a record high; fuel costs remain the main risk for Q4.',
    'figures':
        r'Revenue | $42.8M'
        '\nGrowth | +18.4%\nOn-time delivery | 97.2%',
    'body': 'Delivery performance\nAverage delivery time dropped from 14.2 to 9.8 days after the new cross-dock went live in the Western corridor.\n\nCosts\nFuel spending was \$840K over budget because of price volatility; hedging options are under review.',
    'conclusion': 'Operations are on track. Priorities for Q4: finalize fuel hedging, renegotiate the top three carrier contracts and extend the cross-dock model to the Eastern region.',
  },
  TemplateCategory.forms: {
    'title': 'Event Registration Form',
    'organization': 'City Arts Center',
    'intro': 'Please complete all fields in block letters and return the form to the front desk.',
    'formFields': 'Full name\nDate of birth\nEmail\nPhone\nAddress\nEmergency contact\nDietary requirements',
    'consent': 'I agree that the information above may be used to manage my registration.',
  },
  TemplateCategory.education: {
    'title': 'Photosynthesis Worksheet',
    'course': 'Biology',
    'grade': 'Grade 8',
    'teacher': 'Mr. Daniels',
    'date': 'October 2026',
    'objectives': 'Describe the inputs and outputs of photosynthesis\nExplain the role of chlorophyll\nConnect photosynthesis to the food chain',
    'questions': 'What gas do plants absorb during photosynthesis?\nWhere in the cell does photosynthesis take place?\nWhy are most leaves green?\nWrite the word equation for photosynthesis.',
    'notes': 'Bring your textbook (chapter 4) to the next lesson.',
  },
  TemplateCategory.personal: {
    'title': 'Travel Journal',
    'name': 'Alex Morgan',
    'date': 'Lisbon · May 2026',
    'body': 'The first morning started with coffee in Alfama and a slow walk up to the castle. The city looks golden in the early light.\n\nIn the afternoon we took the tram to Belém, tried the famous pastries and watched the boats on the Tagus.',
    'highlights': 'Sunset at Miradouro da Senhora do Monte\nFado evening in Mouraria\nDay trip to Sintra',
    'notes': 'Next time: stay longer in Porto.',
  },
  TemplateCategory.checklist: {
    'title': 'Moving Day Checklist',
    'owner': 'Alex Morgan',
    'date': 'November 2026',
    'checklist': 'Book the moving truck\nNotify utility companies\nChange address at the post office\nPack a first-night box\nDefrost the fridge\nTake meter readings\nHand over the keys',
    'notes': 'Movers arrive at 8:00 am.',
  },
};

IconData templateCategoryIcon(TemplateCategory c) => switch (c) {
  TemplateCategory.cv => Icons.badge_outlined,
  TemplateCategory.business => Icons.business_center_outlined,
  TemplateCategory.invoice => Icons.receipt_long_outlined,
  TemplateCategory.letter => Icons.mail_outline_rounded,
  TemplateCategory.planner => Icons.calendar_month_outlined,
  TemplateCategory.report => Icons.insert_chart_outlined_rounded,
  TemplateCategory.forms => Icons.assignment_outlined,
  TemplateCategory.education => Icons.school_outlined,
  TemplateCategory.personal => Icons.favorite_border_rounded,
  TemplateCategory.checklist => Icons.checklist_rounded,
};

String templateCategoryName(AppLocalizations l, TemplateCategory c) => switch (c) {
  TemplateCategory.cv => l.tplCatCv,
  TemplateCategory.business => l.tplCatBusiness,
  TemplateCategory.invoice => l.tplCatInvoice,
  TemplateCategory.letter => l.tplCatLetter,
  TemplateCategory.planner => l.tplCatPlanner,
  TemplateCategory.report => l.tplCatReport,
  TemplateCategory.forms => l.tplCatForms,
  TemplateCategory.education => l.tplCatEducation,
  TemplateCategory.personal => l.tplCatPersonal,
  TemplateCategory.checklist => l.tplCatChecklist,
};

/// Style series names: proper names, the same in every language (no adjective to agree with the category).
String templateStyleName(TemplateStyle s) => switch (s) {
  TemplateStyle.classic => 'Heritage',
  TemplateStyle.minimal => 'Air',
  TemplateStyle.modern => 'Nova',
  TemplateStyle.executive => 'Summit',
  TemplateStyle.elegant => 'Grace',
  TemplateStyle.bold => 'Pulse',
  TemplateStyle.slate => 'Slate',
  TemplateStyle.atelier => 'Atelier',
  TemplateStyle.meridian => 'Meridian',
  TemplateStyle.folio => 'Folio',
};

String templateName(AppLocalizations l, DocTemplate t) => '${templateCategoryName(l, t.category)} · ${templateStyleName(t.style)}';

String templateFieldLabel(AppLocalizations l, String key) => switch (key) {
  'name' => l.tplFieldName,
  'jobTitle' => l.tplFieldJobTitle,
  'email' => l.tplFieldEmail,
  'phone' => l.tplFieldPhone,
  'location' => l.tplFieldLocation,
  'profile' => l.tplFieldProfile,
  'summary' => l.tplFieldSummary,
  'experience' => l.tplFieldExperience,
  'education' => l.tplFieldEducation,
  'skills' => l.tplFieldSkills,
  'languages' => l.tplFieldLanguages,
  'title' => l.tplFieldTitle,
  'company' => l.tplFieldCompany,
  'client' => l.tplFieldClient,
  'date' => l.tplFieldDate,
  'overview' => l.tplFieldOverview,
  'scope' => l.tplFieldScope,
  'pricing' => l.tplFieldPricing,
  'currency' => l.tplFieldCurrency,
  'terms' => l.tplFieldTerms,
  'contact' => l.tplFieldContact,
  'from' => l.tplFieldFrom,
  'billTo' => l.tplFieldBillTo,
  'invoiceNo' => l.tplFieldInvoiceNo,
  'dueDate' => l.tplFieldDueDate,
  'items' => l.tplFieldItems,
  'taxRate' => l.tplFieldTaxRate,
  'notes' => l.tplFieldNotes,
  'to' => l.tplFieldTo,
  'subject' => l.tplFieldSubject,
  'body' => l.tplFieldBody,
  'closing' => l.tplFieldClosing,
  'signature' => l.tplFieldSignature,
  'period' => l.tplFieldPeriod,
  'goals' => l.tplFieldGoals,
  'tasks' => l.tplFieldTasks,
  'subtitle' => l.tplFieldSubtitle,
  'author' => l.tplFieldAuthor,
  'figures' => l.tplFieldFigures,
  'conclusion' => l.tplFieldConclusion,
  'organization' => l.tplFieldOrganization,
  'intro' => l.tplFieldIntro,
  'formFields' => l.tplFieldFormFields,
  'consent' => l.tplFieldConsent,
  'course' => l.tplFieldCourse,
  'grade' => l.tplFieldGrade,
  'teacher' => l.tplFieldTeacher,
  'objectives' => l.tplFieldObjectives,
  'questions' => l.tplFieldQuestions,
  'highlights' => l.tplFieldHighlights,
  'owner' => l.tplFieldOwner,
  'checklist' => l.tplFieldChecklist,
  _ => key,
};

/// Every word the PDF itself prints (headings, table columns, totals), in the user's language.
Map<String, String> templateLabels(AppLocalizations l, List<String> weekdays) => {
  for (final f in templateFields.values.expand((f) => f)) f.key: templateFieldLabel(l, f.key),
  'invoiceWord': l.tplInvoiceWord,
  'description': l.tplDescription,
  'qty': l.tplQty,
  'price': l.tplPrice,
  'amount': l.tplAmount,
  'subtotal': l.tplSubtotal,
  'tax': l.tplTax,
  'total': l.tplTotal,
  'preparedFor': l.tplPreparedFor,
  'days': weekdays.join(','),
};

/// A typed amount in either notation: "19,99", "1 234,50", "1.234,50" (decimal comma) and "19.99", "1,234.50"
/// (decimal point); null when it holds no number. With both marks the last one is the decimal mark; a mark that
/// repeats groups thousands; a lone comma followed by exactly three digits groups thousands ("1,234"); any other lone
/// mark is the decimal mark. One parser for the editor's totals and the exported PDF: they used to disagree, and the
/// PDF read "19,99" as 1999 (audit 2026-11-21).
double? parseAmount(String raw) {
  var s = raw.replaceAll(RegExp('[^0-9.,-]'), '');
  if (!s.contains(RegExp('[0-9]')) || s.lastIndexOf('-') > 0) return null;
  final negative = s.startsWith('-');
  if (negative) s = s.substring(1);
  final dot = s.lastIndexOf('.'), comma = s.lastIndexOf(',');
  var decimalAt = -1;
  if (dot >= 0 && comma >= 0) {
    decimalAt = dot > comma ? dot : comma;
  } else if (dot >= 0 || comma >= 0) {
    final at = dot >= 0 ? dot : comma;
    final repeats = s.indexOf(s[at]) != at;
    final thousands = comma >= 0 && s.length - at - 1 == 3 && at > 0;
    if (!repeats && !thousands) decimalAt = at;
  }
  final whole = (decimalAt < 0 ? s : s.substring(0, decimalAt)).replaceAll(RegExp('[.,]'), '');
  final fraction = decimalAt < 0 ? '' : s.substring(decimalAt + 1);
  final v = double.tryParse('${whole.isEmpty ? '0' : whole}.${fraction.isEmpty ? '0' : fraction}');
  return v == null ? null : (negative ? -v : v);
}
