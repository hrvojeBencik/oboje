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
    final Color color = selected
        ? context.colors.text
        : context.colors.textMuted;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.icon, size: AppSizing.icon, color: color),
            const SizedBox(height: AppSpacing.space1),
            Text(
              item.label,
              style: context.textStyles.caption.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FabButton extends StatelessWidget {
  const _FabButton({required this.onPressed});

  final VoidCallback onPressed;

  void _handleTap() {
    HapticFeedback.lightImpact();
    onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizing.fab,
      height: AppSizing.fab,
      decoration: BoxDecoration(
        color: context.colors.accent,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: context.colors.accent.withValues(alpha: 0.45),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: _handleTap,
          child: Icon(Icons.add, color: context.colors.onAccent),
        ),
      ),
    );
  }
}
