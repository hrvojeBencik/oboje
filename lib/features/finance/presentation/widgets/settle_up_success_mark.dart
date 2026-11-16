import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';

/// The settle-up confirmation mark (motion.md, "Settle up"): the two
/// person colours slide together into one disc ([merge] 0 to 1), then a
/// tick draws in `positive` ([check] 0 to 1) while the disc turns to
/// `positive-soft`. Pass completed animations for the settled state with
/// no movement (Reduce Motion).
class SettleUpSuccessMark extends StatelessWidget {
  const SettleUpSuccessMark({
    super.key,
    required this.merge,
    required this.check,
  });

  final Animation<double> merge;
  final Animation<double> check;

  /// Disc diameter; the mark sits in a box as high as the large button it
  /// replaces.
  static const double diameter = 44;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return SizedBox(
      height: AppSizing.buttonLarge,
      child: Center(
        child: Semantics(
          label: AppLocalizations.of(context).balanceAllSquare,
          child: ExcludeSemantics(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: Listenable.merge([merge, check]),
                builder: (BuildContext context, Widget? _) => CustomPaint(
                  key: const Key('settleUpSuccessMark'),
                  size: const Size.square(diameter),
                  painter: _MarkPainter(
                    merge: merge.value,
                    check: check.value,
                    me: c.me,
                    partner: c.partner,
                    settled: c.positiveSoft,
                    tick: c.positive,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({
    required this.merge,
    required this.check,
    required this.me,
    required this.partner,
    required this.settled,
    required this.tick,
  });

  final double merge;
  final double check;
  final Color me;
  final Color partner;
  final Color settled;
  final Color tick;

  /// How far apart the two halves start, each side of the centre.
  static const double _gap = 16;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect disc = Offset.zero & size;
    final double slide = (1 - merge) * _gap;
    final Paint left = Paint()
      ..color = Color.lerp(me, settled, check)!
      ..isAntiAlias = true;
    final Paint right = Paint()
      ..color = Color.lerp(partner, settled, check)!
      ..isAntiAlias = true;
    // Left half: from the bottom, clockwise via the left to the top. Right
    // half: from the top, clockwise via the right to the bottom.
    canvas
      ..drawArc(disc.shift(Offset(-slide, 0)), math.pi / 2, math.pi, true, left)
      ..drawArc(
        disc.shift(Offset(slide, 0)),
        -math.pi / 2,
        math.pi,
        true,
        right,
      );

    if (check <= 0) return;
    final Path path = Path()
      ..moveTo(size.width * 0.29, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.67)
      ..lineTo(size.width * 0.72, size.height * 0.36);
    final Path drawn = Path();
    for (final metric in path.computeMetrics()) {
      drawn.addPath(metric.extractPath(0, metric.length * check), Offset.zero);
    }
    canvas.drawPath(
      drawn,
      Paint()
        ..color = tick
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.merge != merge ||
      old.check != check ||
      old.me != me ||
      old.partner != partner ||
      old.settled != settled ||
      old.tick != tick;
}
