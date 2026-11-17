import 'package:flutter/material.dart';

import '../../core/haptics/app_haptics.dart';
import '../../core/theme/theme.dart';
import 'app_check_row_text.dart';

const double _checkSize = 24;

/// One item in a list (CheckRow README): a 24px box with `radius-xs` and
/// a 2px `text-muted` border that fills with `accent` and draws an
/// `on-accent` tick when checked, the main line in `body-lg` (struck
/// through left to right), an optional `caption` [subtitle] and [meta],
/// and a [trailing] slot. At least 56 high.
///
/// Check-off motion: the box pops (1.2 at the midpoint, `ease-spring`),
/// the tick draws and the text is struck through in `duration-base`, with
/// a light haptic. The box keeps a 44px touch area.
///
/// The checkbox always toggles via [onChanged]. The text/[meta] area also
/// toggles by default, unless [onTextTap] is given, in which case tapping
/// there calls it instead (used by complex list items, where tapping the
/// text opens the item detail sheet instead of checking the item off).
class AppCheckRow extends StatelessWidget {
  const AppCheckRow({
    super.key,
    required this.text,
    required this.checked,
    required this.onChanged,
    this.trailing,
    this.subtitle,
    this.meta,
    this.onTextTap,
  });

  final String text;
  final bool checked;
  final ValueChanged<bool> onChanged;
  final Widget? trailing;
  final String? subtitle;

  /// Extra widget rendered below the text (e.g. `ComplexItemMeta`), in
  /// addition to (and independent of) the plain-string [subtitle].
  final Widget? meta;

  /// Called when the text/[meta] area is tapped, instead of toggling.
  /// `null` preserves the default whole-row-toggles behavior.
  final VoidCallback? onTextTap;

  void _handleTap() {
    if (checked) {
      AppHaptics.selection();
    } else {
      AppHaptics.toggleOn();
    }
    onChanged(!checked);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: checked,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        // `passthrough` hands the 56px minimum on to the padded row, so the
        // row's centre-aligned children sit in the middle of the tile. The
        // default (`loose`) dropped the minimum, leaving the content at the
        // top with the spare height collected underneath.
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
              child: Row(
                children: [
                  AppCheckBox(checked: checked),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onTextTap ?? _handleTap,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppCheckRowText(text: text, checked: checked),
                          if (subtitle != null)
                            Text(subtitle!, style: context.textStyles.caption),
                          ?meta,
                        ],
                      ),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: AppSpacing.space2),
                    trailing!,
                  ],
                ],
              ),
            ),
            // The box's 44px touch area, laid over the row's left edge so
            // the box itself keeps the spec's 12px gap to the text.
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: AppSizing.tapTarget,
              child: GestureDetector(
                key: const Key('appCheckRowCheckbox'),
                behavior: HitTestBehavior.opaque,
                onTap: _handleTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The CheckRow box on its own: 24px, `radius-xs`, 2px `text-muted`
/// border; checked it fills with `accent`, pops, and draws the tick.
class AppCheckBox extends StatelessWidget {
  const AppCheckBox({super.key, required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final Duration fast = context.motion(AppMotion.durationFast);
    final Duration base = context.motion(AppMotion.durationBase);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: checked ? 1 : 0),
      duration: base,
      builder: (BuildContext context, double t, Widget? child) {
        // Pop: up to 1.2 at the midpoint of a check-off, back to 1.
        final double pop = checked ? 1 + 0.2 * (1 - (2 * t - 1).abs()) : 1;
        return Transform.scale(scale: pop, child: child);
      },
      child: AnimatedContainer(
        key: const Key('appCheckBox'),
        duration: fast,
        width: _checkSize,
        height: _checkSize,
        decoration: BoxDecoration(
          color: checked ? c.accent : c.accent.withValues(alpha: 0),
          border: Border.all(color: checked ? c.accent : c.textMuted, width: 2),
          borderRadius: BorderRadius.circular(AppRadius.radiusXs),
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: checked ? 1 : 0),
          duration: base,
          curve: AppMotion.easeStandard,
          builder: (BuildContext context, double progress, _) => CustomPaint(
            key: const Key('appCheckTick'),
            painter: _TickPainter(progress: progress, color: c.onAccent),
          ),
        ),
      ),
    );
  }
}

/// The tick from the preview (`M5 12.5l4.5 4.5L19 7.5` in a 24 box,
/// drawn 16px, stroke 2.6), revealed along its length by [progress].
class _TickPainter extends CustomPainter {
  _TickPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    // The 20px content box holds the 16px tick, centred.
    const double s = 16 / 24;
    final Offset o = Offset((size.width - 16) / 2, (size.height - 16) / 2);
    final Path path = Path()
      ..moveTo(o.dx + 5 * s, o.dy + 12.5 * s)
      ..lineTo(o.dx + 9.5 * s, o.dy + 17 * s)
      ..lineTo(o.dx + 19 * s, o.dy + 7.5 * s);
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Path visible = Path();
    for (final metric in path.computeMetrics()) {
      visible.addPath(
        metric.extractPath(0, metric.length * progress),
        Offset.zero,
      );
    }
    canvas.drawPath(visible, paint);
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.progress != progress || old.color != color;
}
