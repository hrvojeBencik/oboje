import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_pressable.dart';

/// A small thumbs-up "Thanks" pill. One tap: a haptic, the thumb pops and a few
/// small thumbs float up, and the pill turns into "Thanked". It is only a
/// view: [thanked] comes from the caller (live from the database), [onThanks]
/// does the work, and the pill flips at once on tap so it never waits for
/// the write.
class ThanksButton extends StatefulWidget {
  const ThanksButton({
    super.key,
    required this.thanked,
    required this.onThanks,
  });

  final bool thanked;
  final VoidCallback onThanks;

  @override
  State<ThanksButton> createState() => _ThanksButtonState();
}

class _ThanksButtonState extends State<ThanksButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  /// Flips on tap before [ThanksButton.thanked] catches up.
  bool _tapped = false;

  bool get _done => widget.thanked || _tapped;

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  void _tap() {
    if (_done) return;
    AppHaptics.success();
    setState(() => _tapped = true);
    if (!AppMotion.reduceMotion(context)) unawaited(_burst.forward(from: 0));
    widget.onThanks();
  }

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Duration fast = context.motion(AppMotion.durationFast);
    final Color background = _done ? c.accentSoft : c.surfaceAlt;
    final Color foreground = _done ? c.accentText : c.text;
    final String label = _done ? l10n.thanksDone : l10n.thanksAction;

    return Semantics(
      button: true,
      enabled: !_done,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        height: AppSizing.tapTarget,
        child: AppPressable(
          onTap: _done ? null : _tap,
          pressedScale: 0.94,
          builder: (BuildContext context, AppPressState state) => Center(
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                AnimatedContainer(
                  key: const Key('thanksButton'),
                  duration: fast,
                  curve: AppMotion.easeStandard,
                  height: AppSizing.buttonSmall,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space3,
                  ),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                    border: state.focused
                        ? Border.all(color: c.accentText, width: 2)
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      _PoppingThumb(controller: _burst, filled: _done),
                      AnimatedSwitcher(
                        duration: fast,
                        child: Text(
                          label,
                          key: ValueKey<bool>(_done),
                          style: context.textStyles.caption.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: _FloatingThumbs(
                      controller: _burst,
                      color: c.accentText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The thumb in the pill: outline before, filled after, with a pop (grow
/// and settle) while the burst plays.
class _PoppingThumb extends StatelessWidget {
  const _PoppingThumb({required this.controller, required this.filled});

  final Animation<double> controller;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final Animation<double> scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1,
          end: 1.5,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.5,
          end: 1,
        ).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 65,
      ),
    ]).animate(controller);
    return ScaleTransition(
      scale: scale,
      child: Icon(
        filled ? Icons.thumb_up_alt : Icons.thumb_up_alt_outlined,
        size: AppSizing.iconSmall,
        color: filled ? c.accentText : c.textMuted,
      ),
    );
  }
}

/// Three small thumbs that drift up and fade out over the pill.
class _FloatingThumbs extends StatelessWidget {
  const _FloatingThumbs({required this.controller, required this.color});

  final Animation<double> controller;
  final Color color;

  static const List<({double dx, double delay, double size})> _thumbs = [
    (dx: -14, delay: 0, size: 10),
    (dx: 4, delay: 0.12, size: 13),
    (dx: 16, delay: 0.24, size: 9),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, Widget? _) {
        final double t = controller.value;
        if (t == 0 || t == 1) return const SizedBox.shrink();
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final h in _thumbs)
              Builder(
                builder: (BuildContext context) {
                  final double p = ((t - h.delay) / (1 - h.delay)).clamp(0, 1);
                  final double eased = Curves.easeOut.transform(p);
                  return Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: Transform.translate(
                      offset: Offset(h.dx, -6 - 26 * eased),
                      child: Opacity(
                        opacity: math.max(0, 1 - p * p),
                        child: Icon(
                          Icons.thumb_up_alt,
                          size: h.size,
                          color: color,
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
