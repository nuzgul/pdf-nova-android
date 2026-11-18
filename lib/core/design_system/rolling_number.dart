import 'package:flutter/material.dart';

import 'tokens.dart';

/// Rolling number (M3): when [value] changes, every changed digit rolls like an odometer strip to its new digit —
/// upward when the number grows, downward when it shrinks — the right-most digit first, the next ones 100 ms apart,
/// each settling with a slight overshoot. Tabular figures, so the width never jitters. No roll on first build; with
/// reduced motion the new number shows at once.
class PdfNovaRollingNumber extends StatefulWidget {
  const PdfNovaRollingNumber(this.value, {super.key, this.style, this.inline = false});
  final int value;
  final TextStyle? style;

  /// Inside a [WidgetSpan] the text already scales the widget: draw unscaled there.
  final bool inline;

  @override
  State<PdfNovaRollingNumber> createState() => _PdfNovaRollingNumberState();
}

class _PdfNovaRollingNumberState extends State<PdfNovaRollingNumber> with SingleTickerProviderStateMixin {
  late final _roll = AnimationController(vsync: this, value: 1);
  late int _from = widget.value;

  @override
  void didUpdateWidget(PdfNovaRollingNumber old) {
    super.didUpdateWidget(old);
    if (old.value == widget.value) return;
    _from = old.value;
    if (MediaQuery.disableAnimationsOf(context)) {
      _roll.value = 1;
      return;
    }
    final n = widget.value.abs().toString().length;
    _roll.duration = PMotion.digitRoll + PMotion.digitStagger * (n - 1);
    _roll.forward(from: 0);
  }

  @override
  void dispose() {
    _roll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(widget.style).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final scaler = widget.inline ? TextScaler.noScaling : MediaQuery.textScalerOf(context);
    final cell = (TextPainter(text: TextSpan(text: '0', style: style), textScaler: scaler, textDirection: TextDirection.ltr)..layout()).size;
    final to = widget.value.abs().toString();
    var from = _from.abs().toString().padLeft(to.length, '0');
    from = from.substring(from.length - to.length);
    final up = widget.value >= _from;
    final n = to.length;
    final total = _roll.duration?.inMilliseconds ?? 1;
    Widget digit(String d) => Text(d, style: style, textScaler: scaler);
    return Semantics(
      label: '${widget.value}',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          children: [
            if (widget.value < 0) digit('-'),
            for (var i = 0; i < n; i++)
              AnimatedBuilder(
                animation: _roll,
                builder: (_, _) {
                  final a = int.parse(from[i]), b = int.parse(to[i]);
                  if (a == b || _roll.isCompleted) return SizedBox.fromSize(size: cell, child: digit(to[i]));
                  final start = (n - 1 - i) * PMotion.digitStagger.inMilliseconds / total;
                  final t = Interval(start, (start + PMotion.digitRoll.inMilliseconds / total).clamp(0.0, 1.0), curve: Curves.easeOutBack).transform(_roll.value);
                  if (t == 0) return SizedBox.fromSize(size: cell, child: digit(from[i])); // waits its turn
                  final target = up ? (b >= a ? b : b + 10) : (b <= a ? b : b - 10);
                  final pos = a + (target - a) * t; // e.g. 8 → 12 rolls 8, 9, 0, 1, 2 upward
                  final low = pos.floor(), frac = pos - low;
                  return SizedBox.fromSize(
                    size: cell,
                    child: ClipRect(
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(left: 0, right: 0, top: -frac * cell.height, child: digit('${low % 10}')),
                          Positioned(left: 0, right: 0, top: (1 - frac) * cell.height, child: digit('${(low + 1) % 10}')),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// A localized sentence whose count rolls (M3), e.g. "3 of 12 selected": the first occurrence of [value]'s digits in
/// [text] becomes a [PdfNovaRollingNumber]; plain text when the digits aren't found.
// ponytail: first occurrence only — fine for our six languages, where the count leads its sentence.
class PdfNovaRollingText extends StatelessWidget {
  const PdfNovaRollingText(this.text, {super.key, required this.value, this.style});
  final String text;
  final int value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final at = text.indexOf('$value');
    if (at < 0) return Text(text, style: style);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, at)),
          WidgetSpan(alignment: PlaceholderAlignment.middle, child: PdfNovaRollingNumber(value, style: style, inline: true)),
          TextSpan(text: text.substring(at + '$value'.length)),
        ],
      ),
      style: style,
    );
  }
}
