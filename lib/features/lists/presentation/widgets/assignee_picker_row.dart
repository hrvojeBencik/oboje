import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_chip.dart';

/// Assigned-to row matching `ItemDetail.dc.html`: three chips (Me /
/// Partner / Nobody) selecting `ListItem.assignedTo`, which stores a user
/// id (`CurrentPartnership.userId` / `.partnerId`) or `null`.
class AssigneePickerRow extends StatelessWidget {
  const AssigneePickerRow({
    super.key,
    required this.assignedTo,
    required this.onChanged,
  });

  final String? assignedTo;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CurrentPartnership current = getIt<CurrentPartnership>();
    final String? myId = current.userId;
    final String? partnerId = current.partnerId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.assignedTo,
          style: AppTextStyles.label.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSizes.s8),
        Wrap(
          spacing: AppSizes.s8,
          runSpacing: AppSizes.s8,
          children: [
            AppChip(
              label: l10n.assigneeMe,
              selected: assignedTo == myId,
              onTap: myId == null ? null : () => onChanged(myId),
            ),
            AppChip(
              label: l10n.assigneePartner,
              selected: assignedTo == partnerId,
              onTap: partnerId == null ? null : () => onChanged(partnerId),
            ),
            AppChip(
              label: l10n.assigneeNobody,
              selected: assignedTo == null,
              onTap: () => onChanged(null),
            ),
          ],
        ),
      ],
    );
  }
}
