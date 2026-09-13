import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_chip.dart';

/// Assigned-to row matching `ItemDetail.dc.html`: three chips selecting
/// `ListItem.assignedTo`, which stores a user id
/// (`CurrentPartnership.userId` / `.partnerId`) or `null`. The first two
/// chips show [myName] / [partnerName] when known (a one-shot
/// `PartnershipDao.getProfile` read on the caller, e.g.
/// `ItemDetailCubit`), falling back to the generic "Me" / "Partner"
/// labels otherwise.
class AssigneePickerRow extends StatelessWidget {
  const AssigneePickerRow({
    super.key,
    required this.assignedTo,
    required this.onChanged,
    this.myName,
    this.partnerName,
  });

  final String? assignedTo;
  final ValueChanged<String?> onChanged;
  final String? myName;
  final String? partnerName;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CurrentPartnership current = getIt<CurrentPartnership>();
    final String? myId = current.userId;
    final String? partnerId = current.partnerId;
    final String myLabel = (myName == null || myName!.isEmpty)
        ? l10n.assigneeMe
        : myName!;
    final String partnerLabel = (partnerName == null || partnerName!.isEmpty)
        ? l10n.assigneePartner
        : partnerName!;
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
              label: myLabel,
              selected: assignedTo == myId,
              onTap: myId == null ? null : () => onChanged(myId),
            ),
            AppChip(
              label: partnerLabel,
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
