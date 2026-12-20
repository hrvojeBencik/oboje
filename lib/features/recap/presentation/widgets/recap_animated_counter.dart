import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';

/// Counts smoothly from `0` to [value] in tabular figures; jumps immediately
/// when the platform requests reduced motion.
class RecapAnimatedInt extends StatelessWidget {
  const RecapAnimatedInt({
    super.key,
    required this.value,
    required this.style,
    this.duration = const Duration(milliseconds: 650),
  });

  final int value;
  final TextStyle style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final Duration resolved = context.motion(duration);
    if (resolved == Duration.zero) {
      return AppTabularText('$value', style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: resolved,
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double v, _) =>
          AppTabularText('${v.round()}', style: style),
    );
  }
}

/// Counts smoothly from `0` to [minor] and formats with [formatMoney].
class RecapAnimatedMoney extends StatelessWidget {
  const RecapAnimatedMoney({
    super.key,
    required this.minor,
    required this.currency,
    required this.style,
    this.duration = const Duration(milliseconds: 700),
  });

  final int minor;
  final String currency;
  final TextStyle style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final Duration resolved = context.motion(duration);
    if (resolved == Duration.zero) {
      return AppTabularText(
        formatMoney(minor, currency: currency),
        style: style,
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: minor.toDouble()),
      duration: resolved,
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double v, _) => AppTabularText(
        formatMoney(v.round(), currency: currency),
        style: style,
      ),
    );
  }
}
