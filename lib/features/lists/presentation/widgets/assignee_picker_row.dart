import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_chip.dart';

/// Assigned-to row matching `ItemDetail.dc.html`: three chips selecting
/// `ListItem.assignedTo`, which stores a user id
/// (`CurrentPartnership.userId` / `.partnerId`) or `null`. The first two
/// chips show [myName] / [partnerName] when known (a one-shot
/// `PartnershipDao.getProfile` read on the caller, e.g.
/// `ItemDetailCubit`), falling back to the generic "You" / "Partner"
/// labels otherwise.
class AssigneePickerRow extends StatelessWidget {
  const AssigneePickerRow({
    super.key,
    required this.assignedTo,
    required this.onChanged,
    this.myName,
    this.partnerName,
    this.showLabel = true,
  });

  final String? assignedTo;
  final ValueChanged<String?> onChanged;
  final String? myName;
  final String? partnerName;

  /// Whether to print the "Assigned to" label above the chips (off when
  /// the row sits in a sheet that already carries it as its title).
  final bool showLabel;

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
        if (showLabel) ...[
          Text(
            l10n.assignedTo,
            style: context.textStyles.label.copyWith(
              color: context.colors.textMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.space2),
        ],
        Wrap(
          spacing: AppSpacing.space2,
          runSpacing: AppSpacing.space2,
          children: [
            AppChip(
              label: myLabel,
              selected: assignedTo == myId,
              onTap: myId == null ? null : () => onChanged(myId),
            ),
            if (partnerId != null)
              AppChip(
                label: partnerLabel,
                selected: assignedTo == partnerId,
                onTap: () => onChanged(partnerId),
              ),
            if (assignedTo != null &&
                current.authorKind(assignedTo) == AuthorKind.former)
              // Keep the current value visible; it cannot be re-picked.
              AppChip(label: l10n.formerPartner, selected: true),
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
