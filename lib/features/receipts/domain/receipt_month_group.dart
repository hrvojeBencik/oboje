import 'package:flutter/foundation.dart' show immutable;

import '../../../core/util/locale_case.dart';
import '../../finance/domain/entities/category.dart';
import 'entities/receipt_entry.dart';
import 'warranty_presets.dart';

/// Receipt photos grouped under one calendar month (represented as the first
/// day of that month at local midnight).
@immutable
class ReceiptMonthGroup {
  const ReceiptMonthGroup({required this.month, required this.entries});

  final DateTime month;
  final List<ReceiptEntry> entries;

  @override
  bool operator ==(Object other) =>
      other is ReceiptMonthGroup &&
      other.month == month &&
      _listEquals(other.entries, entries);

  @override
  int get hashCode => Object.hash(month, Object.hashAll(entries));
}

/// First day of [date]'s local calendar month.
DateTime monthBucket(DateTime date) => DateTime(date.year, date.month);

/// Distinct categories referenced by [entries], sorted alphabetically.
List<Category> usedReceiptCategories(List<ReceiptEntry> entries) {
  final Map<String, Category> byId = <String, Category>{};
  for (final ReceiptEntry entry in entries) {
    final Category? category = entry.category;
    if (category != null) byId[category.id] = category;
  }
  final List<Category> result = byId.values.toList()
    ..sort((Category a, Category b) => a.name.compareTo(b.name));
  return result;
}

/// Distinct calendar months present in [entries], newest first.
List<DateTime> availableReceiptMonths(List<ReceiptEntry> entries) {
  final Set<DateTime> months = <DateTime>{};
  for (final ReceiptEntry entry in entries) {
    months.add(monthBucket(entry.transaction.occurredOn));
  }
  final List<DateTime> result = months.toList()
    ..sort((DateTime a, DateTime b) => b.compareTo(a));
  return result;
}

/// Filters [entries] by optional [categoryId], [month] and local [query]
/// (case- and accent-insensitive match against note and category name).
List<ReceiptEntry> filterReceipts(
  List<ReceiptEntry> entries, {
  String? categoryId,
  DateTime? month,
  String query = '',
}) {
  final String normalized = foldAccents(query.trim());
  final DateTime? targetMonth = month == null ? null : monthBucket(month);
  return <ReceiptEntry>[
    for (final ReceiptEntry entry in entries)
      if (_matches(entry, categoryId, targetMonth, normalized)) entry,
  ];
}

bool _matches(
  ReceiptEntry entry,
  String? categoryId,
  DateTime? targetMonth,
  String normalizedQuery,
) {
  if (categoryId != null && entry.transaction.categoryId != categoryId) {
    return false;
  }
  if (targetMonth != null &&
      monthBucket(entry.transaction.occurredOn) != targetMonth) {
    return false;
  }
  if (normalizedQuery.isNotEmpty) {
    final String note = foldAccents(entry.transaction.note ?? '');
    final String category = foldAccents(entry.category?.name ?? '');
    if (!note.contains(normalizedQuery) &&
        !category.contains(normalizedQuery)) {
      return false;
    }
  }
  return true;
}

/// Groups [entries] (already newest-first) by calendar month, newest month
/// first.
List<ReceiptMonthGroup> groupReceiptsByMonth(List<ReceiptEntry> entries) {
  final Map<DateTime, List<ReceiptEntry>> buckets =
      <DateTime, List<ReceiptEntry>>{};
  for (final ReceiptEntry entry in entries) {
    final DateTime key = monthBucket(entry.transaction.occurredOn);
    buckets.putIfAbsent(key, () => <ReceiptEntry>[]).add(entry);
  }
  final List<DateTime> months = buckets.keys.toList()
    ..sort((DateTime a, DateTime b) => b.compareTo(a));
  return <ReceiptMonthGroup>[
    for (final DateTime m in months)
      ReceiptMonthGroup(month: m, entries: List.unmodifiable(buckets[m]!)),
  ];
}

/// Splits [warranties] into active (soonest-expiring first, including today),
/// expiring-within-60-days subset, and expired (most-recently-expired first).
({
  List<WarrantyEntry> active,
  List<WarrantyEntry> expiringSoon,
  List<WarrantyEntry> expired,
})
partitionWarranties(List<WarrantyEntry> warranties, DateTime today) {
  final List<WarrantyEntry> active = <WarrantyEntry>[];
  final List<WarrantyEntry> expiringSoon = <WarrantyEntry>[];
  final List<WarrantyEntry> expired = <WarrantyEntry>[];
  for (final WarrantyEntry entry in warranties) {
    final int days = warrantyDaysLeft(entry.warrantyUntil, today);
    if (days < 0) {
      expired.add(entry);
    } else {
      active.add(entry);
      if (days <= kWarrantyExpiringSoonDays) {
        expiringSoon.add(entry);
      }
    }
  }
  active.sort(
    (WarrantyEntry a, WarrantyEntry b) =>
        a.warrantyUntil.compareTo(b.warrantyUntil),
  );
  expiringSoon.sort(
    (WarrantyEntry a, WarrantyEntry b) =>
        a.warrantyUntil.compareTo(b.warrantyUntil),
  );
  expired.sort(
    (WarrantyEntry a, WarrantyEntry b) =>
        b.warrantyUntil.compareTo(a.warrantyUntil),
  );
  return (active: active, expiringSoon: expiringSoon, expired: expired);
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
