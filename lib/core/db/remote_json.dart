/// Extension methods that serialize each generated Drift row class to the
/// JSON shape the M1 sync engine sends to the remote store: snake_case
/// keys, matching the Postgres schema, and ISO-8601 UTC timestamps.
///
/// Task 6 (the sync engine) relies on this file and on these method names.
library;

import 'app_database.dart';
import 'converters.dart';

String _iso(DateTime value) => value.toUtc().toIso8601String();

String? _isoOrNull(DateTime? value) => value == null ? null : _iso(value);

/// Extension on [ProfileRow].
extension ProfileRowRemoteJson on ProfileRow {
  Map<String, Object?> toRemoteJson() => {
    'user_id': userId,
    'display_name': displayName,
    'avatar_url': avatarUrl,
    'current_partnership_id': currentPartnershipId,
    'updated_at': _iso(updatedAt),
  };
}

/// Extension on [PartnershipRow].
extension PartnershipRowRemoteJson on PartnershipRow {
  Map<String, Object?> toRemoteJson() => {
    'id': id,
    'user1_id': user1Id,
    'user2_id': user2Id,
    'invite_code': inviteCode,
    'invite_expires_at': _iso(inviteExpiresAt),
    'status': enumNameToSnakeCase(status.name),
    'currency': currency,
    'connected_at': _isoOrNull(connectedAt),
    'archived_at': _isoOrNull(archivedAt),
    'created_at': _iso(createdAt),
    'updated_at': _iso(updatedAt),
  };
}

/// Extension on [ListRow].
extension ListRowRemoteJson on ListRow {
  Map<String, Object?> toRemoteJson() => {
    'id': id,
    'partnership_id': partnershipId,
    'created_by': createdBy,
    'created_at': _iso(createdAt),
    'updated_at': _iso(updatedAt),
    'deleted_at': _isoOrNull(deletedAt),
    'name': name,
    'icon': icon,
    'type': enumNameToSnakeCase(type.name),
    'position': position,
  };
}

/// Extension on [ListItemRow].
extension ListItemRowRemoteJson on ListItemRow {
  Map<String, Object?> toRemoteJson() => {
    'id': id,
    'partnership_id': partnershipId,
    'created_by': createdBy,
    'created_at': _iso(createdAt),
    'updated_at': _iso(updatedAt),
    'deleted_at': _isoOrNull(deletedAt),
    'list_id': listId,
    'text': itemText,
    'is_checked': isChecked,
    'checked_at': _isoOrNull(checkedAt),
    'position': position,
    'description': description,
    'url': url,
    'due_date': _isoOrNull(dueDate),
    'estimated_cost': estimatedCost,
    'assigned_to': assignedTo,
    'is_purchased': isPurchased,
    'linked_transaction_id': linkedTransactionId,
  };
}

/// Extension on [AttachmentRow]. `local_path` is device-only and is
/// intentionally excluded — it is never synced.
extension AttachmentRowRemoteJson on AttachmentRow {
  Map<String, Object?> toRemoteJson() => {
    'id': id,
    'partnership_id': partnershipId,
    'created_by': createdBy,
    'created_at': _iso(createdAt),
    'updated_at': _iso(updatedAt),
    'deleted_at': _isoOrNull(deletedAt),
    'parent_type': enumNameToSnakeCase(parentType.name),
    'parent_id': parentId,
    'storage_path': storagePath,
    'width': width,
    'height': height,
    'position': position,
  };
}

/// Extension on [CategoryRow].
extension CategoryRowRemoteJson on CategoryRow {
  Map<String, Object?> toRemoteJson() => {
    'id': id,
    'partnership_id': partnershipId,
    'created_by': createdBy,
    'created_at': _iso(createdAt),
    'updated_at': _iso(updatedAt),
    'deleted_at': _isoOrNull(deletedAt),
    'name': name,
    'icon': icon,
    'color': color,
    'kind': enumNameToSnakeCase(kind.name),
  };
}

/// Extension on [FundRow].
extension FundRowRemoteJson on FundRow {
  Map<String, Object?> toRemoteJson() => {
    'id': id,
    'partnership_id': partnershipId,
    'created_by': createdBy,
    'created_at': _iso(createdAt),
    'updated_at': _iso(updatedAt),
    'deleted_at': _isoOrNull(deletedAt),
    'name': name,
    'icon': icon,
    'target_amount': targetAmount,
    'deadline': _isoOrNull(deadline),
  };
}

/// Extension on [TransactionRow].
extension TransactionRowRemoteJson on TransactionRow {
  Map<String, Object?> toRemoteJson() => {
    'id': id,
    'partnership_id': partnershipId,
    'created_by': createdBy,
    'created_at': _iso(createdAt),
    'updated_at': _iso(updatedAt),
    'deleted_at': _isoOrNull(deletedAt),
    'amount': amount,
    'type': enumNameToSnakeCase(type.name),
    'category_id': categoryId,
    'fund_id': fundId,
    'paid_by': enumNameToSnakeCase(paidBy.name),
    'occurred_on': _iso(occurredOn),
    'note': note,
    'recurring_rule_id': recurringRuleId,
    'source_item_id': sourceItemId,
  };
}

/// Extension on [RecurringRuleRow].
extension RecurringRuleRowRemoteJson on RecurringRuleRow {
  Map<String, Object?> toRemoteJson() => {
    'id': id,
    'partnership_id': partnershipId,
    'created_by': createdBy,
    'created_at': _iso(createdAt),
    'updated_at': _iso(updatedAt),
    'deleted_at': _isoOrNull(deletedAt),
    'amount': amount,
    'type': enumNameToSnakeCase(type.name),
    'category_id': categoryId,
    'fund_id': fundId,
    'paid_by': enumNameToSnakeCase(paidBy.name),
    'note': note,
    'frequency': enumNameToSnakeCase(frequency.name),
    'next_run_on': _iso(nextRunOn),
    'is_active': isActive,
  };
}

/// Extension on [EventRow].
extension EventRowRemoteJson on EventRow {
  Map<String, Object?> toRemoteJson() => {
    'id': id,
    'partnership_id': partnershipId,
    'created_by': createdBy,
    'created_at': _iso(createdAt),
    'updated_at': _iso(updatedAt),
    'deleted_at': _isoOrNull(deletedAt),
    'title': title,
    'starts_at': _iso(startsAt),
    'ends_at': _isoOrNull(endsAt),
    'all_day': allDay,
    'location': location,
    'category': category,
    'reminder_minutes': reminderMinutes,
    'is_pinned': isPinned,
  };
}
