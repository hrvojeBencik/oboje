import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../domain/entities/list_item.dart';

/// Cost, due date and assignee avatar for a complex list item, matching
/// the caption + small-avatar meta row under the label in
/// `ListDetailComplex.dc.html`. Renders nothing when the item has none of
/// these set.
class ComplexItemMeta extends StatelessWidget {
  const ComplexItemMeta({
    super.key,
    required this.item,
    required this.currency,
    required this.myName,
    required this.partnerName,
  });

  final ListItem item;
  final String currency;

  /// The signed-in user's display name, or `null` until loaded/unknown.
  final String? myName;

  /// The partner's display name, or `null` until loaded/unknown.
  final String? partnerName;

  String? _caption(AppLocalizations l10n) {
    final List<String> parts = [
      if (item.estimatedCost != null)
        formatMoney(item.estimatedCost!, currency: currency),
      if (item.dueDate != null)
        l10n.dueLabel(DateFormat('d MMM').format(item.dueDate!.toLocal())),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  ({String initials, AppAvatarTone tone})? _assignee() {
    final String? assignedTo = item.assignedTo;
    if (assignedTo == null) return null;
    final AuthorKind kind = getIt<CurrentPartnership>().authorKind(assignedTo);
    if (kind == AuthorKind.former) {
      // Assigned to someone who is no longer in the partnership.
      return (initials: '?', tone: AppAvatarTone.neutral);
    }
    final String? name = kind == AuthorKind.me ? myName : partnerName;
    if (name == null || name.isEmpty) return null;
    return (
      initials: name[0].toUpperCase(),
      tone: kind == AuthorKind.me ? AppAvatarTone.me : AppAvatarTone.partner,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? caption = _caption(l10n);
    final ({String initials, AppAvatarTone tone})? assignee = _assignee();
    if (caption == null && assignee == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.space1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (caption != null) Text(caption, style: context.textStyles.caption),
          if (assignee != null) ...[
            const SizedBox(width: AppSpacing.space2),
            AppAvatar(
              initials: assignee.initials,
              tone: assignee.tone,
              size: AppSizing.avatarSmall,
            ),
          ],
        ],
      ),
    );
  }
}
