import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// An amount whose digits roll when they change (motion.md, "Money
/// moves"): each digit slides up into place in `duration-slow` with
/// `ease-standard`, while commas, points and the currency symbol stay
/// still. With Reduce Motion the digits simply swap.
///
/// The whole amount is exposed as one semantics label; tests find it with
/// `find.bySemanticsLabel` or `find.byType(AppAmountText)`.
///
/// [style] defaults to `amount-xl` (tabular digits), the style of the
/// amount being typed on the numpad.
class AppAmountText extends StatelessWidget {
  const AppAmountText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  static bool _isDigit(String ch) =>
      ch.codeUnitAt(0) >= 48 && ch.codeUnitAt(0) <= 57;

  @override
  Widget build(BuildContext context) {
    final TextStyle base = (style ?? context.textStyles.amountXl).copyWith(
      fontFeatures: AppTypography.tabularFigures,
    );
    final Duration duration = context.motion(AppMotion.durationSlow);
    final List<String> chars = text.characters.toList();
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (int i = 0; i < chars.length; i++)
            if (_isDigit(chars[i]))
              ClipRect(
                child: AnimatedSwitcher(
                  duration: duration,
                  switchInCurve: AppMotion.easeStandard,
                  switchOutCurve: AppMotion.easeExit,
                  transitionBuilder: _roll,
                  layoutBuilder: (Widget? current, List<Widget> previous) =>
                      Stack(
                        alignment: Alignment.center,
                        children: <Widget>[...previous, ?current],
                      ),
                  child: _Glyph(
                    chars[i],
                    key: ValueKey<String>('$i:${chars[i]}'),
                    style: base,
                  ),
                ),
              )
            else
              _Glyph(chars[i], style: base),
        ],
      ),
    );
  }

  static Widget _roll(Widget child, Animation<double> animation) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.6),
        end: Offset.zero,
      ).animate(animation),
      child: FadeTransition(opacity: animation, child: child),
    );
  }
}

/// One character of the amount. A [RichText] rather than a [Text], so the
/// single characters do not read as separate labels (the whole amount is
/// one semantics label) and do not collide with `find.text` for keys.
class _Glyph extends StatelessWidget {
  const _Glyph(this.char, {super.key, required this.style});

  final String char;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => RichText(
    textScaler: MediaQuery.textScalerOf(context),
    text: TextSpan(text: char, style: style),
  );
}
