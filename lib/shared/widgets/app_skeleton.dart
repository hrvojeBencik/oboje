import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// One skeleton block (Skeleton README): `surface-alt`, `radius-xs`, with
/// a soft `line` highlight sweeping left to right every 1.4 seconds. With
/// Reduce Motion it is a still block.
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({super.key, this.width, required this.height});

  final double? width;
  final double height;

  /// The sweep period from the preview (not a motion token).
  static const Duration period = Duration(milliseconds: 1400);

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppSkeleton.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduceMotion(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) {
        // background-position 200% → -200% over a 200%-wide gradient.
        final double shift = 2 - 4 * _controller.value;
        return Container(
          key: const Key('appSkeletonBlock'),
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.radiusXs),
            color: _controller.isAnimating ? null : c.surfaceAlt,
            gradient: _controller.isAnimating
                ? LinearGradient(
                    begin: Alignment(-1 + shift, 0),
                    end: Alignment(1 + shift, 0),
                    colors: <Color>[c.surfaceAlt, c.line, c.surfaceAlt],
                    stops: const <double>[0.25, 0.5, 0.75],
                  )
                : null,
          ),
        );
      },
    );
  }
}

/// A card of [rows] skeleton rows laid out like list and money rows: a
/// 40px tile, two text lines and a trailing value (Skeleton preview).
/// Used as a screen's first-load state.
class AppSkeletonList extends StatelessWidget {
  const AppSkeletonList({super.key, this.rows = 3});

  final int rows;

  static const List<(double, double)> _widths = <(double, double)>[
    (0.6, 0.35),
    (0.45, 0.5),
    (0.55, 0.3),
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.radiusMd),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double textWidth = constraints.maxWidth - 40 - 56 - 24;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < rows; i++) ...[
                      if (i > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.space3,
                          ),
                          child: Divider(height: 1, color: context.colors.line),
                        ),
                      Row(
                        children: [
                          const AppSkeleton(width: 40, height: 40),
                          const SizedBox(width: AppSpacing.space3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppSkeleton(
                                  width: textWidth * _widths[i % 3].$1,
                                  height: 14,
                                ),
                                const SizedBox(height: 6),
                                AppSkeleton(
                                  width: textWidth * _widths[i % 3].$2,
                                  height: 10,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.space3),
                          const AppSkeleton(width: 56, height: 14),
                        ],
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
