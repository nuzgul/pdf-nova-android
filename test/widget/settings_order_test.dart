// Settings order (owner, round 9 #27): Account & Plan first, Appearance second, then Documents & Viewer, Scan & OCR,
// Storage, Cloud Drives & Sync, Processing / AI, Security & Privacy, Notifications / Quick Actions, Support, About.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';

import 'screen_harness.dart';

void main() {
  testWidgets('sections run Account & Plan → Appearance → Documents → Scan & OCR → Storage → Cloud → AI → Security → Notifications → Support → About', (t) async {
    await pumpScreen(t, const SettingsScreen(), size: const Size(412, 12000));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    double y(String s) => t.getTopLeft(find.textContaining(s, findRichText: true).first).dy;
    final order = [
      'ACCOUNT & PLAN',
      'APPEARANCE',
      'DOCUMENTS & VIEWER',
      'SCAN & OCR',
      'STORAGE',
      'CLOUD DRIVES & SYNC',
      'PROCESSING & AI',
      'SECURITY & PRIVACY',
      'NOTIFICATIONS & QUICK ACTIONS',
      'SUPPORT',
      'ABOUT',
    ];
    final ys = [for (final s in order) y(s)];
    for (var i = 1; i < ys.length; i++) {
      expect(ys[i], greaterThan(ys[i - 1]), reason: '${order[i]} comes after ${order[i - 1]}');
    }
    await closeScreen(t);
  });

  testWidgets('every setting kept its row, now inside its section', (t) async {
    await pumpScreen(t, const SettingsScreen(), size: const Size(412, 12000));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    // titles may break after two words ("Night reading / filter"): look for the beginning
    Finder at(String s) => find.textContaining(s, findRichText: true);
    double y(String s) => t.getTopLeft(at(s).first).dy;
    double section(String s) => y(s);
    // (row, section it lives in, next section): the row sits between its section's label and the next one
    final rows = <(String, String, String)>[
      ('Interface theme', 'APPEARANCE', 'DOCUMENTS & VIEWER'),
      ('Accent tint', 'APPEARANCE', 'DOCUMENTS & VIEWER'),
      ('Language', 'APPEARANCE', 'DOCUMENTS & VIEWER'),
      ('Night reading', 'DOCUMENTS & VIEWER', 'SCAN & OCR'), // round 19: under Keep screen awake
      ('Default viewer', 'DOCUMENTS & VIEWER', 'SCAN & OCR'),
      ('Smart categories', 'DOCUMENTS & VIEWER', 'SCAN & OCR'),
      ('Scan quality', 'SCAN & OCR', 'STORAGE'),
      ('OCR language', 'SCAN & OCR', 'STORAGE'),
      ('Default save', 'STORAGE', 'CLOUD DRIVES & SYNC'),
      ('Storage cleaner', 'STORAGE', 'CLOUD DRIVES & SYNC'),
      ('Connected Cloud', 'CLOUD DRIVES & SYNC', 'PROCESSING & AI'),
      ('Vault Sync', 'CLOUD DRIVES & SYNC', 'PROCESSING & AI'),
      ('Offline mode', 'PROCESSING & AI', 'SECURITY & PRIVACY'),
      ('Cloud processing', 'PROCESSING & AI', 'SECURITY & PRIVACY'),
      ('Biometric app', 'SECURITY & PRIVACY', 'NOTIFICATIONS & QUICK ACTIONS'),
      ('Cryptographic', 'SECURITY & PRIVACY', 'NOTIFICATIONS & QUICK ACTIONS'),
      ('Quick actions', 'NOTIFICATIONS & QUICK ACTIONS', 'SUPPORT'),
      ('Help & support', 'SUPPORT', 'ABOUT'),
      // Restore Purchases: signed-in accounts only (round 19, test/widget/round19_test.dart); this screen is a guest's.
    ];
    expect([for (final (row, _, _) in rows) if (at(row).evaluate().isEmpty) row], isEmpty, reason: 'every row is still on the screen');
    for (final (row, from, to) in rows) {
      expect(y(row), allOf(greaterThan(section(from)), lessThan(section(to))), reason: '$row sits in $from');
    }
    await closeScreen(t);
  });
}
