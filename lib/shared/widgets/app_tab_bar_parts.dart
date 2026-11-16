part of 'app_tab_bar.dart';

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final Color color = selected ? c.accentText : c.textMuted;
    final Duration duration = context.motion(AppMotion.durationFast);
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: 56,
            minHeight: AppSizing.tapTarget,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: color),
                duration: duration,
                builder: (BuildContext context, Color? value, _) =>
                    Icon(item.icon, size: AppSizing.icon, color: value),
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: duration,
                style: AppTypography.caption.copyWith(
                  fontSize: 10,
                  height: 12 / 10,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                child: Text(item.label, maxLines: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FabButton extends StatelessWidget {
  const _FabButton({
    required this.onPressed,
    required this.open,
    this.semanticLabel,
  });

  final VoidCallback onPressed;
  final bool open;
  final String? semanticLabel;

  void _handleTap() {
    HapticFeedback.lightImpact();
    onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: AppPressable(
        onTap: _handleTap,
        pressedScale: 0.93,
        curve: AppMotion.easeSpring,
        builder: (BuildContext context, AppPressState state) => Container(
          key: const Key('appTabBarFab'),
          width: AppSizing.fab,
          height: AppSizing.fab,
          decoration: BoxDecoration(
            color: state.pressed ? c.accentPressed : c.accent,
            shape: BoxShape.circle,
            boxShadow: c.shadowFloat,
          ),
          child: AnimatedRotation(
            turns: open ? 0.125 : 0,
            duration: context.motion(AppMotion.durationBase),
            curve: AppMotion.easeSpring,
            child: Icon(Icons.add, color: c.onAccent),
          ),
        ),
      ),
    );
  }
}
