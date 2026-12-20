import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// Washes [child] in the `accent-soft` tint for a moment whenever [trigger]
/// changes to a new non-zero value, then fades it out: "this just got
/// filled in for you". Nothing shows while [trigger] stays the same, and
/// the first build never flashes.
class AppFlashHighlight extends StatefulWidget {
  const AppFlashHighlight({
    super.key,
    required this.trigger,
    required this.child,
    this.radius = AppRadius.radiusMd,
    this.enabled = true,
  });

  final int trigger;
  final Widget child;
  final double radius;

  /// Lets a caller flash only part of the time (e.g. when one field of a
  /// result was filled and another not).
  final bool enabled;

  static const Duration duration = Duration(milliseconds: 1800);

  @override
  State<AppFlashHighlight> createState() => _AppFlashHighlightState();
}

class _AppFlashHighlightState extends State<AppFlashHighlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppFlashHighlight.duration,
    value: 1,
  );

  @override
  void didUpdateWidget(AppFlashHighlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled &&
        widget.trigger != 0 &&
        widget.trigger != oldWidget.trigger) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color tint = context.colors.accentSoft;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        // Holds the full tint for the first third, then fades out.
        final double t = _controller.value;
        final double alpha = t < 0.33 ? 1 : 1 - (t - 0.33) / 0.67;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: tint.withValues(alpha: tint.a * alpha.clamp(0, 1)),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
          child: child,
        );
      },
    );
  }
}
