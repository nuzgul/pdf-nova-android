import 'package:flutter/material.dart';

/// Text that never breaks inside a word. Compact values and labels ("Unlimited", "Sur accord", "10 a day")
/// stay on [maxLines] lines: when the longest word (one line: the whole text) is wider than the space, the font
/// shrinks, at most down to [minScale] of its size; only past that does the text end with an ellipsis.
/// Wrapping, when [maxLines] > 1, happens between words.
class PaperlyFitText extends StatelessWidget {
  const PaperlyFitText(this.text, {super.key, required this.style, this.maxLines = 1, this.minScale = .78, this.textAlign});
  final String text;
  final TextStyle style;
  final int maxLines;
  final double minScale;
  final TextAlign? textAlign;

  /// Scale (≤ 1) at which [text] fits [maxWidth]: the whole text on one line, or its longest word.
  static double scaleFor(String text, TextStyle style, double maxWidth, {required int maxLines, required TextScaler scaler, required TextDirection direction}) {
    if (!maxWidth.isFinite || maxWidth <= 0) return 1;
    double width(String s) => (TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: direction,
      textScaler: scaler,
      maxLines: 1,
    )..layout()).width;
    final need = maxLines == 1 ? width(text) : text.split(RegExp(r'\s+')).map(width).fold(0.0, (a, b) => a > b ? a : b);
    // A 3 % margin: glyph advances round, so text scaled to exactly the width can still wrap.
    return need <= maxWidth ? 1 : maxWidth / need * .97;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Measured with what the text will really use: the inherited style fills in what [style] leaves out
      // (Material's body style adds letter spacing, for one).
      final effective = DefaultTextStyle.of(context).style.merge(style);
      final scale = scaleFor(text, effective, box.maxWidth - .5, maxLines: maxLines, scaler: MediaQuery.textScalerOf(context), direction: Directionality.of(context));
      final k = scale.clamp(minScale, 1.0);
      // Last resort: a word that doesn't fit even at minScale ends the text with an ellipsis instead of breaking.
      final wrap = maxLines > 1 && scale >= minScale;
      return Text(
        text,
        maxLines: wrap ? maxLines : 1,
        softWrap: wrap,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
        style: style.copyWith(fontSize: (effective.fontSize ?? 14) * k, letterSpacing: effective.letterSpacing == null ? null : effective.letterSpacing! * k),
      );
    },
  );
}
