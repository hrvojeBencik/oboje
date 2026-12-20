import 'package:flutter/foundation.dart' show immutable;

import '../../../core/db/date_only.dart';
import '../../../core/notifications/notification_ids.dart';
import '../../../core/util/calendar_days.dart';

/// One expense eligible for a warranty reminder, stripped down to what the
/// pure planner needs.
@immutable
class WarrantyReminderCandidate {
  const WarrantyReminderCandidate({
    required this.transactionId,
    required this.title,
    required this.warrantyUntil,
  });

  final String transactionId;
  final String title;
  final DateTime warrantyUntil;
}

/// A concrete local notification to schedule for one warranty.
@immutable
class PlannedWarrantyReminder {
  const PlannedWarrantyReminder({
    required this.transactionId,
    required this.title,
    required this.warrantyUntil,
    required this.fireAt,
  });

  final String transactionId;
  final String title;
  final DateTime warrantyUntil;
  final DateTime fireAt;

  @override
  bool operator ==(Object other) =>
      other is PlannedWarrantyReminder &&
      other.transactionId == transactionId &&
      other.title == title &&
      other.warrantyUntil == warrantyUntil &&
      other.fireAt == fireAt;

  @override
  int get hashCode => Object.hash(transactionId, title, warrantyUntil, fireAt);
}

/// When to remind the user about a warranty ending on [warrantyUntil], given
/// the current local time [now]:
///
/// - 09:00 local, 30 days before the end date;
/// - if that moment is already past (or equal to [now]) but 7 days before at
///   09:00 local is still ahead, use 7 days before;
/// - otherwise `null` (too close or already expired).
DateTime? warrantyReminderTime(DateTime warrantyUntil, DateTime now) {
  final DateTime localNow = now.toLocal();
  final DateTime endDay = dateOnly(warrantyUntil);

  final DateTime thirtyDaysBefore = addCalendarDays(endDay, -30);
  final DateTime at30 = DateTime(
    thirtyDaysBefore.year,
    thirtyDaysBefore.month,
    thirtyDaysBefore.day,
    9,
  );
  if (at30.isAfter(localNow)) return at30;

  final DateTime sevenDaysBefore = addCalendarDays(endDay, -7);
  final DateTime at7 = DateTime(
    sevenDaysBefore.year,
    sevenDaysBefore.month,
    sevenDaysBefore.day,
    9,
  );
  if (at7.isAfter(localNow)) return at7;

  return null;
}

/// Plans at most [limit] upcoming warranty reminders, keeping the soonest to
/// fire. Deterministic tie-breaking by end date, then transaction id.
List<PlannedWarrantyReminder> planWarrantyReminders(
  Iterable<WarrantyReminderCandidate> candidates, {
  required DateTime now,
  int limit = warrantyNotificationCount,
}) {
  final List<PlannedWarrantyReminder> planned = <PlannedWarrantyReminder>[];
  for (final WarrantyReminderCandidate candidate in candidates) {
    final DateTime? fireAt = warrantyReminderTime(candidate.warrantyUntil, now);
    if (fireAt == null) continue;
    planned.add(
      PlannedWarrantyReminder(
        transactionId: candidate.transactionId,
        title: candidate.title,
        warrantyUntil: dateOnly(candidate.warrantyUntil),
        fireAt: fireAt,
      ),
    );
  }
  planned.sort((PlannedWarrantyReminder a, PlannedWarrantyReminder b) {
    final int byFire = a.fireAt.compareTo(b.fireAt);
    if (byFire != 0) return byFire;
    final int byEnd = a.warrantyUntil.compareTo(b.warrantyUntil);
    if (byEnd != 0) return byEnd;
    return a.transactionId.compareTo(b.transactionId);
  });
  return planned.take(limit).toList(growable: false);
}
