import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/theme.dart';

/// Switches between two or three views of the same thing
/// (SegmentedControl README): a 44px `surface-alt` pill track with 4px
/// padding and a `surface` pill thumb that slides to the selected segment
/// in `duration-base` with `ease-standard`. Labels use `label`; the
/// unselected ones are `text-muted`.
///
/// Tap a segment, or drag along the track, to select; each change gives a
/// selection haptic.
class AppSegmentedControl extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> segments;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  static const double _padding = AppSpacing.space1;

  void _tap(int index) {
    if (index != selectedIndex) HapticFeedback.selectionClick();
    onChanged(index);
  }

  void _drag(int index) {
    if (index != selectedIndex) _tap(index);
  }

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final Duration fast = context.motion(AppMotion.durationFast);
    return Container(
      height: AppSizing.tapTarget,
      padding: const EdgeInsets.all(_padding),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double segmentWidth = constraints.maxWidth / segments.length;
          int indexAt(double dx) =>
              (dx / segmentWidth).floor().clamp(0, segments.length - 1);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: (DragUpdateDetails d) =>
                _drag(indexAt(d.localPosition.dx)),
            child: Stack(
              children: [
                AnimatedPositioned(
                  key: const Key('appSegmentedThumb'),
                  duration: context.motion(AppMotion.durationBase),
                  curve: AppMotion.easeStandard,
                  left: segmentWidth * selectedIndex,
                  width: segmentWidth,
                  top: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (int i = 0; i < segments.length; i++)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: i == selectedIndex,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _tap(i),
                            child: Center(
                              child: AnimatedDefaultTextStyle(
                                duration: fast,
                                style: context.textStyles.label.copyWith(
                                  color: i == selectedIndex
                                      ? c.text
                                      : c.textMuted,
                                ),
                                child: Text(
                                  segments[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
