/// Extension methods that serialize each generated Drift row class to the
/// JSON shape the M1 sync engine sends to the remote store: snake_case
/// keys, matching the Postgres schema, and ISO-8601 UTC timestamps (`timestamptz`) and `yyyy-MM-dd` calendar dates
/// (`date`: due_date, deadline, occurred_on, next_run_on).
///
/// Task 6 (the sync engine) relies on this file and on these method names.
library;

import 'app_database.dart';
import 'converters.dart';
import 'date_only.dart';

String _iso(DateTime value) => value.toUtc().toIso8601String();

String? _isoOrNull(DateTime? value) => value == null ? null : _iso(value);

/// Serialises a Drift-stored all-day date (12:00 UTC of its calendar day) to
/// `yyyy-MM-ddT12:00:00.000Z` so it lands on the same calendar day across
/// time zones (and stays on that day on legacy 1.0 clients in UTC-11..UTC+11
/// while keeping Postgres `timestamptz` ordering).
String _allDayIso(DateTime stored) {
  final DateTime utc = stored.toUtc();
  return DateTime.utc(utc.year, utc.month, utc.day, 12).toIso8601String();
}

String? _allDayIsoOrNull(DateTime? value) =>
    value == null ? null : _allDayIso(value);

/// Reads an all-day `timestamptz` into Drift's storage shape: 12:00 UTC of its
/// calendar day.
///
/// 1.0.1+ clients encode all-day dates at exact 12:00:00.000Z, which maps to
/// that UTC calendar date in every time zone. Legacy 1.0.0 rows were stored as
/// the creator's local midnight in UTC (e.g. `22:00:00Z` in CEST), so anything
/// else falls back to its local calendar day at 12:00 UTC.
DateTime _parseAllDayDate(Map<String, Object?> json, String key) {
  final DateTime utc = _parseDate(json, key);
  if (utc.hour == 12 &&
      utc.minute == 0 &&
      utc.second == 0 &&
      utc.millisecond == 0 &&
      utc.microsecond == 0) {
    return DateTime.utc(utc.year, utc.month, utc.day, 12);
  }
  final DateTime local = utc.toLocal();
  return DateTime.utc(local.year, local.month, local.day, 12);
}

DateTime? _parseAllDayDateOrNull(Map<String, Object?> json, String key) =>
    json[key] == null ? null : _parseAllDayDate(json, key);

String _storedCalendarDateToJson(DateTime stored) {
  final DateTime utc = stored.toUtc();
  return formatDateOnly(utc.year, utc.month, utc.day);
}

DateTime _parseCalendarDateToStorage(String text) {
  final parts = parseDateOnly(text);
  return DateTime.utc(parts.year, parts.month, parts.day, 12);
}

/// Postgres `date` columns: calendar date, never converted through UTC.
String? _dateOrNull(DateTime? value) =>
    value == null ? null : dateOnlyToJson(value);

DateTime? _parseDateOnlyOrNull(Map<String, Object?> json, String key) {
  final value = json[key];
  return value == null ? null : dateOnlyFromJson(value as String);
}

DateTime _parseDate(Map<String, Object?> json, String key) =>
    DateTime.parse(json[key]! as String).toUtc();

DateTime? _parseDateOrNull(Map<String, Object?> json, String key) {
  final value = json[key];
  return value == null ? null : DateTime.parse(value as String).toUtc();
}

T _parseEnum<T extends Enum>(
  List<T> values,
  Map<String, Object?> json,
  String key,
) {
  return values.byName(snakeCaseToEnumName(json[key]! as String));
}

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
    'plus_until': _isoOrNull(plusUntil),
    'plus_source': plusSource,
    'monthly_budget_cents': monthlyBudgetCents,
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
    'budget_minor': budgetMinor,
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
    'checked_by': checkedBy,
    'position': position,
    'description': description,
    'url': url,
    'due_date': _dateOrNull(dueDate),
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
    'monthly_budget_minor': monthlyBudgetMinor,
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
    'deadline': _dateOrNull(deadline),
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
    'occurred_on': dateOnlyToJson(occurredOn),
    'note': note,
    'recurring_rule_id': recurringRuleId,
    'source_item_id': sourceItemId,
    'user1_share_bps': user1ShareBps,
    'warranty_until': _dateOrNull(warrantyUntil),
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
    'next_run_on': dateOnlyToJson(nextRunOn),
    'is_active': isActive,
    'is_subscription': isSubscription,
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
    'starts_at': allDay ? _allDayIso(startsAt) : _iso(startsAt),
    'ends_at': allDay ? _allDayIsoOrNull(endsAt) : _isoOrNull(endsAt),
    'all_day': allDay,
    'location': location,
    'category': category,
    'reminder_minutes': reminderMinutes,
    'repeat_rule': enumNameToSnakeCase(repeatRule.name),
    'repeat_until': repeatUntil == null
        ? null
        : _storedCalendarDateToJson(repeatUntil!),
    'is_pinned': isPinned,
    'is_personal': isPersonal,
  };
}

/// Extension on [ThanksRow].
extension ThanksRowRemoteJson on ThanksRow {
  Map<String, Object?> toRemoteJson() => {
    'id': id,
    'partnership_id': partnershipId,
    'created_by': createdBy,
    'created_at': _iso(createdAt),
    'updated_at': _iso(updatedAt),
    'deleted_at': _isoOrNull(deletedAt),
    'to_user': toUser,
    'target_kind': targetKind,
    'target_id': targetId,
    'target_label': targetLabel,
  };
}

/// Inverse of the `toRemoteJson()` extensions above: turns remote JSON
/// (snake_case keys, ISO-8601 UTC timestamps) back into the generated
/// Drift row class, for `SyncEngine.applyRemote`. One static method per
/// synced table that has an `applyRemote*` DAO method.
class RemoteJson {
  const RemoteJson._();

  static PartnershipRow toPartnershipRow(Map<String, Object?> json) =>
      PartnershipRow(
        id: json['id']! as String,
        user1Id: json['user1_id']! as String,
        user2Id: json['user2_id'] as String?,
        inviteCode: json['invite_code']! as String,
        inviteExpiresAt: _parseDate(json, 'invite_expires_at'),
        status: _parseEnum(PartnershipStatus.values, json, 'status'),
        currency: json['currency']! as String,
        connectedAt: _parseDateOrNull(json, 'connected_at'),
        archivedAt: _parseDateOrNull(json, 'archived_at'),
        plusUntil: _parseDateOrNull(json, 'plus_until'),
        plusSource: json['plus_source'] as String?,
        monthlyBudgetCents: (json['monthly_budget_cents'] as num?)?.toInt(),
        createdAt: _parseDate(json, 'created_at'),
        updatedAt: _parseDate(json, 'updated_at'),
      );

  static ListRow toListRow(Map<String, Object?> json) => ListRow(
    id: json['id']! as String,
    partnershipId: json['partnership_id']! as String,
    createdBy: json['created_by']! as String,
    createdAt: _parseDate(json, 'created_at'),
    updatedAt: _parseDate(json, 'updated_at'),
    deletedAt: _parseDateOrNull(json, 'deleted_at'),
    name: json['name']! as String,
    icon: json['icon'] as String?,
    type: _parseEnum(ListType.values, json, 'type'),
    position: json['position']! as int,
    budgetMinor: json['budget_minor'] as int?,
  );

  static ListItemRow toListItemRow(Map<String, Object?> json) => ListItemRow(
    id: json['id']! as String,
    partnershipId: json['partnership_id']! as String,
    createdBy: json['created_by']! as String,
    createdAt: _parseDate(json, 'created_at'),
    updatedAt: _parseDate(json, 'updated_at'),
    deletedAt: _parseDateOrNull(json, 'deleted_at'),
    listId: json['list_id']! as String,
    itemText: json['text']! as String,
    isChecked: json['is_checked']! as bool,
    checkedAt: _parseDateOrNull(json, 'checked_at'),
    checkedBy: json['checked_by'] as String?,
    position: json['position']! as int,
    description: json['description'] as String?,
    url: json['url'] as String?,
    dueDate: _parseDateOnlyOrNull(json, 'due_date'),
    estimatedCost: json['estimated_cost'] as int?,
    assignedTo: json['assigned_to'] as String?,
    isPurchased: json['is_purchased']! as bool,
    linkedTransactionId: json['linked_transaction_id'] as String?,
  );

  /// Inverse of [AttachmentRowRemoteJson.toRemoteJson]. `local_path` is
  /// never present in [json] (device-only, never synced), so it is always
  /// `null` here; callers that need to preserve an existing local path
  /// (`AttachmentsDao.applyRemote`) merge it back in themselves.
  static AttachmentRow toAttachmentRow(Map<String, Object?> json) =>
      AttachmentRow(
        id: json['id']! as String,
        partnershipId: json['partnership_id']! as String,
        createdBy: json['created_by']! as String,
        createdAt: _parseDate(json, 'created_at'),
        updatedAt: _parseDate(json, 'updated_at'),
        deletedAt: _parseDateOrNull(json, 'deleted_at'),
        parentType: _parseEnum(AttachmentParent.values, json, 'parent_type'),
        parentId: json['parent_id']! as String,
        storagePath: json['storage_path'] as String?,
        localPath: null,
        width: json['width']! as int,
        height: json['height']! as int,
        position: json['position']! as int,
      );

  static CategoryRow toCategoryRow(Map<String, Object?> json) => CategoryRow(
    id: json['id']! as String,
    partnershipId: json['partnership_id']! as String,
    createdBy: json['created_by']! as String,
    createdAt: _parseDate(json, 'created_at'),
    updatedAt: _parseDate(json, 'updated_at'),
    deletedAt: _parseDateOrNull(json, 'deleted_at'),
    name: json['name']! as String,
    icon: json['icon']! as String,
    color: json['color']! as String,
    kind: _parseEnum(CategoryKind.values, json, 'kind'),
    monthlyBudgetMinor: (json['monthly_budget_minor'] as num?)?.toInt(),
  );

  static FundRow toFundRow(Map<String, Object?> json) => FundRow(
    id: json['id']! as String,
    partnershipId: json['partnership_id']! as String,
    createdBy: json['created_by']! as String,
    createdAt: _parseDate(json, 'created_at'),
    updatedAt: _parseDate(json, 'updated_at'),
    deletedAt: _parseDateOrNull(json, 'deleted_at'),
    name: json['name']! as String,
    icon: json['icon']! as String,
    targetAmount: json['target_amount'] as int?,
    deadline: _parseDateOnlyOrNull(json, 'deadline'),
  );

  static TransactionRow toTransactionRow(Map<String, Object?> json) =>
      TransactionRow(
        id: json['id']! as String,
        partnershipId: json['partnership_id']! as String,
        createdBy: json['created_by']! as String,
        createdAt: _parseDate(json, 'created_at'),
        updatedAt: _parseDate(json, 'updated_at'),
        deletedAt: _parseDateOrNull(json, 'deleted_at'),
        amount: json['amount']! as int,
        type: _parseEnum(TransactionType.values, json, 'type'),
        categoryId: json['category_id'] as String?,
        fundId: json['fund_id'] as String?,
        paidBy: _parseEnum(Payer.values, json, 'paid_by'),
        occurredOn: dateOnlyFromJson(json['occurred_on']! as String),
        note: json['note'] as String?,
        recurringRuleId: json['recurring_rule_id'] as String?,
        sourceItemId: json['source_item_id'] as String?,
        user1ShareBps: (json['user1_share_bps'] as int?) ?? 5000,
        warrantyUntil: _parseDateOnlyOrNull(json, 'warranty_until'),
      );

  static RecurringRuleRow toRecurringRuleRow(Map<String, Object?> json) =>
      RecurringRuleRow(
        id: json['id']! as String,
        partnershipId: json['partnership_id']! as String,
        createdBy: json['created_by']! as String,
        createdAt: _parseDate(json, 'created_at'),
        updatedAt: _parseDate(json, 'updated_at'),
        deletedAt: _parseDateOrNull(json, 'deleted_at'),
        amount: json['amount']! as int,
        type: _parseEnum(TransactionType.values, json, 'type'),
        categoryId: json['category_id'] as String?,
        fundId: json['fund_id'] as String?,
        paidBy: _parseEnum(Payer.values, json, 'paid_by'),
        note: json['note'] as String?,
        frequency: _parseEnum(Frequency.values, json, 'frequency'),
        nextRunOn: dateOnlyFromJson(json['next_run_on']! as String),
        isActive: json['is_active']! as bool,
        // Absent on rows a 1.0 client created before the column existed.
        isSubscription: json['is_subscription'] as bool? ?? false,
      );

  static EventRow toEventRow(Map<String, Object?> json) {
    final bool allDay = json['all_day']! as bool;
    return EventRow(
      id: json['id']! as String,
      partnershipId: json['partnership_id']! as String,
      createdBy: json['created_by']! as String,
      createdAt: _parseDate(json, 'created_at'),
      updatedAt: _parseDate(json, 'updated_at'),
      deletedAt: _parseDateOrNull(json, 'deleted_at'),
      title: json['title']! as String,
      startsAt: allDay
          ? _parseAllDayDate(json, 'starts_at')
          : _parseDate(json, 'starts_at'),
      endsAt: allDay
          ? _parseAllDayDateOrNull(json, 'ends_at')
          : _parseDateOrNull(json, 'ends_at'),
      allDay: allDay,
      location: json['location'] as String?,
      category: json['category'] as String?,
      reminderMinutes: json['reminder_minutes'] as int?,
      repeatRule: json['repeat_rule'] == null
          ? RepeatRule.never
          : _parseEnum(RepeatRule.values, json, 'repeat_rule'),
      repeatUntil: json['repeat_until'] == null
          ? null
          : _parseCalendarDateToStorage(json['repeat_until']! as String),
      isPinned: json['is_pinned']! as bool,
      // Absent on rows a 1.0 client created before the column existed.
      isPersonal: json['is_personal'] as bool? ?? false,
    );
  }

  static ThanksRow toThanksRow(Map<String, Object?> json) => ThanksRow(
    id: json['id']! as String,
    partnershipId: json['partnership_id']! as String,
    createdBy: json['created_by']! as String,
    createdAt: _parseDate(json, 'created_at'),
    updatedAt: _parseDate(json, 'updated_at'),
    deletedAt: _parseDateOrNull(json, 'deleted_at'),
    toUser: json['to_user']! as String,
    targetKind: json['target_kind']! as String,
    targetId: json['target_id']! as String,
    targetLabel: json['target_label'] as String?,
  );
}
