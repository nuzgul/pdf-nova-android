// Round 23 accessibility audit: every text colour of the design system, on every surface it is drawn on, meets WCAG AA
// for normal text (4.5:1), in both themes and every accent. Measured on the specified colours (the pixel-sampling
// `textContrastGuideline` misreads antialiased small text and icon placeholders in widget tests). Before: light
// textTertiary 3.9–4.3:1 on the grey containers; the dark accent "strong" red used as text 2.6–4.0:1.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + .05) / (math.min(la, lb) + .05);
}

void main() {
  for (final accent in PdfNovaAccent.values) {
    for (final (name, base) in [('light', PdfNovaColors.light), ('dark', PdfNovaColors.dark)]) {
      test('$name · ${accent.name}: text colours ≥ 4.5:1 on every surface; white labels on filled accents ≥ 4.5:1', () {
        final c = base.withAccent(accent);
        final surfaces = {'canvas': c.canvas, 'card': c.card, 'container': c.container, 'containerHigh': c.containerHigh, 'surfaceContainer': c.surfaceContainer, 'pageBackdrop': c.pageBackdrop};
        final texts = {'textPrimary': c.textPrimary, 'textSecondary': c.textSecondary, 'textTertiary': c.textTertiary, 'brandInk': c.brandInk};
        final low = [
          for (final t in texts.entries)
            for (final s in surfaces.entries)
              if (_contrast(t.value, s.value) < 4.5) '${t.key} on ${s.key}: ${_contrast(t.value, s.value).toStringAsFixed(2)}',
        ];
        expect(low, isEmpty);
        expect(_contrast(c.brandOn, c.brandStrong), greaterThanOrEqualTo(4.5), reason: 'white label on a filled CTA');
      });
    }
  }
}
