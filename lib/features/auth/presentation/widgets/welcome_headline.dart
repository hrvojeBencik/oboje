import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';

/// The welcome screen's headline, as large as [text] allows: it shrinks
/// until its longest word fits on a line (small phones, large text, long
/// words), and its lines are kept about equally long, so no short word is
/// left alone on the last one.
class WelcomeHeadline extends StatelessWidget {
  const WelcomeHeadline(this.text, {super.key, required this.gutter});

  final String text;

  /// The space the screen keeps free on each side. The width comes from the
  /// screen because the welcome screen measures its own height, which rules
  /// out a [LayoutBuilder] here.
  final double gutter;

  static const double _step = 8;

  @override
  Widget build(BuildContext context) {
    final double available = MediaQuery.sizeOf(context).width - 2 * gutter;
    final TextPainter painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
    TextStyle style = DefaultTextStyle.of(context).style
        .merge(context.textStyles.amountXl);

    painter.text = TextSpan(text: text, style: style);
    painter.layout();
    // The widest word, which is the narrowest the text can be.
    final double word = painter.minIntrinsicWidth;
    if (word > available) {
      final double shrink = available / word * 0.98;
      style = style.copyWith(
        fontSize: style.fontSize! * shrink,
        letterSpacing: style.letterSpacing! * shrink,
      );
      painter.text = TextSpan(text: text, style: style);
    }

    int linesAt(double width) {
      painter.layout(maxWidth: width);
      return painter.computeLineMetrics().length;
    }

    double width = available;
    final int lines = linesAt(width);
    final double narrowest = painter.minIntrinsicWidth;
    while (width - _step >= narrowest && linesAt(width - _step) == lines) {
      width -= _step;
    }
    painter.dispose();
    return Padding(
      padding: EdgeInsetsDirectional.only(end: available - width),
      child: Text(text, style: style),
    );
  }
}
