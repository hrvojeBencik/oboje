import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// Builds the visual of an [AppPressable] for its current state.
typedef AppPressableBuilder = Widget Function(
  BuildContext context,
  AppPressState state,
);

/// The interaction state an [AppPressable] hands to its builder.
@immutable
class AppPressState {
  const AppPressState({
    required this.pressed,
    required this.focused,
    required this.enabled,
  });

  final bool pressed;
  final bool focused;
  final bool enabled;
}

/// The press behaviour shared by the design-system controls (Button, Chip,
/// numpad keys, the plus button): no ink ripple, the control scales to
/// [pressedScale] while held (`duration-fast`, [curve]), and the builder
/// sees `pressed` / `focused` so it can swap to the pressed colour and draw
/// the 2px `accent-text` focus outline.
///
/// Disabled controls (null [onTap]) do not move. With Reduce Motion the
/// scale is skipped and only the colour change remains.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.onTap,
    required this.builder,
    this.pressedScale = 0.97,
    this.curve = AppMotion.easeStandard,
    this.onLongPress,
  });

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final AppPressableBuilder builder;
  final double pressedScale;
  final Curve curve;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onTap != null;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  void didUpdateWidget(AppPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) _pressed = false;
  }

  @override
  Widget build(BuildContext context) {
    final bool reduce = AppMotion.reduceMotion(context);
    final bool down = _pressed && _enabled;
    return AnimatedScale(
      scale: down && !reduce ? widget.pressedScale : 1,
      duration: context.motion(AppMotion.durationFast),
      curve: widget.curve,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          onHighlightChanged: _setPressed,
          onFocusChange: (bool f) => setState(() => _focused = f),
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          overlayColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
          child: widget.builder(
            context,
            AppPressState(pressed: down, focused: _focused, enabled: _enabled),
          ),
        ),
      ),
    );
  }
}
