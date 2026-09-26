import 'package:flutter/material.dart';

import '../../core/database/database.dart';
import '../../core/files/document_repository.dart';
import '../../l10n/generated/app_localizations.dart';

/// Files → Quick folders. Logical views over the library, not directories: a document is never copied to appear
/// in one. Category folders follow the document's category (smart categories or the user's choice); the others
/// follow where the document came from.
enum QuickFolder {
  receipts(Icons.receipt_long_outlined, Color(0xFF0E9F6E)),
  tax(Icons.account_balance_outlined, Color(0xFF2563EB)),
  contracts(Icons.gavel_rounded, Color(0xFF7C3AED)),
  scans(Icons.document_scanner_outlined, Color(0xFF0891B2), filter: DocFilter.scans),
  signed(Icons.draw_outlined, Color(0xFFEA7A20), filter: DocFilter.signed),
  converted(Icons.sync_alt_rounded, Color(0xFFDB2777), filter: DocFilter.converted);

  const QuickFolder(this.icon, this.color, {this.filter});
  final IconData icon;
  final Color color;

  /// The Files filter this folder is the same as (the filter chip and the folder stay in step), if any.
  final DocFilter? filter;

  String label(AppLocalizations l) => switch (this) {
    receipts => l.categoryReceipts,
    tax => l.categoryTax,
    contracts => l.categoryContracts,
    scans => l.filterScans,
    signed => l.filterSigned,
    converted => l.filterConverted,
  };

  bool contains(Document d) => switch (this) {
    receipts => d.category == 'receipts' || d.category == 'invoices',
    tax => d.category == 'tax',
    contracts => d.category == 'contracts',
    scans => d.sourceType == SourceType.scan.name,
    signed => d.sourceType == SourceType.signed.name,
    converted => d.sourceType == SourceType.converted.name || d.sourceType == SourceType.ocr.name,
  };
}
