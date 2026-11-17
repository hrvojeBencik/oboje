import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_pressable.dart';

/// A full-width row with a label and a switch, used inside the event
/// picker sheets (All day, Until, Pin countdown). The whole row toggles,
/// not just the small switch.
class EventSwitchRow extends StatelessWidget {
  const EventSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.switchKey,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Key? switchKey;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: AppPressable(
        onTap: () {
          AppHaptics.selection();
          onChanged(!value);
        },
        builder: (BuildContext context, AppPressState state) => Container(
          // A transparent fill so the whole row takes the tap.
          color: Colors.transparent,
          constraints: const BoxConstraints(minHeight: AppSizing.tapTarget),
          child: Row(
            spacing: AppSpacing.space3,
            children: [
              Expanded(child: Text(label, style: context.textStyles.label)),
              Switch(
                key: switchKey,
                value: value,
                activeTrackColor: context.colors.accent,
                onChanged: (bool v) {
                  AppHaptics.selection();
                  onChanged(v);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row showing a [label] and its current [value], opening a picker when
/// tapped (the "Last day" and "Until" rows).
class EventValueRow extends StatelessWidget {
  const EventValueRow({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: AppPressable(
        onTap: () {
          AppHaptics.selection();
          onTap();
        },
        builder: (BuildContext context, AppPressState state) => Container(
          // A transparent fill so the whole row takes the tap.
          color: Colors.transparent,
          constraints: const BoxConstraints(minHeight: AppSizing.tapTarget),
          child: Row(
            spacing: AppSpacing.space3,
            children: [
              Expanded(child: Text(label, style: context.textStyles.label)),
              Text(
                value,
                style: context.textStyles.label.copyWith(
                  color: context.colors.accentText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
