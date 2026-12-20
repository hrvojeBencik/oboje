import 'phone_sync_models.dart';

/// Where "Add Oboje events to my calendar" stands on this phone, for
/// Settings and the Calendar tab.
class PhoneExportStatus {
  const PhoneExportStatus({
    this.enabled = false,
    this.calendarId,
    this.createdByApp = false,
    this.paused,
    this.lastSyncAt,
    this.running = false,
    this.plusActive = true,
    this.count = 0,
  });

  final bool enabled;
  final String? calendarId;
  final bool createdByApp;

  /// Why the sync paused itself; `null` while it runs.
  final PhoneSyncPauseReason? paused;
  final DateTime? lastSyncAt;

  /// A run is in progress.
  final bool running;

  /// Plus is active; without it the sync waits and leaves the copies be.
  final bool plusActive;

  /// How many of this space's events are in the phone, as of the last run.
  final int count;

  PhoneExportStatus copyWith({bool? running, bool? plusActive}) =>
      PhoneExportStatus(
        enabled: enabled,
        calendarId: calendarId,
        createdByApp: createdByApp,
        paused: paused,
        lastSyncAt: lastSyncAt,
        running: running ?? this.running,
        plusActive: plusActive ?? this.plusActive,
        count: count,
      );

  @override
  bool operator ==(Object other) =>
      other is PhoneExportStatus &&
      other.enabled == enabled &&
      other.calendarId == calendarId &&
      other.createdByApp == createdByApp &&
      other.paused == paused &&
      other.lastSyncAt == lastSyncAt &&
      other.running == running &&
      other.plusActive == plusActive &&
      other.count == count;

  @override
  int get hashCode => Object.hash(
    enabled,
    calendarId,
    createdByApp,
    paused,
    lastSyncAt,
    running,
    plusActive,
    count,
  );
}

/// An Oboje event deleted because its copy was deleted in the phone; the
/// app offers Undo.
class PhoneCalendarDeletion {
  const PhoneCalendarDeletion({required this.eventId, required this.title});

  final String eventId;
  final String title;
}

/// Where the exported events go: a new "Oboje" calendar, or one already on
/// the phone.
sealed class PhoneExportTarget {
  const PhoneExportTarget();
}

class NewObojeCalendar extends PhoneExportTarget {
  const NewObojeCalendar();
}

class ExistingCalendar extends PhoneExportTarget {
  const ExistingCalendar(this.calendarId);
  final String calendarId;
}

/// How turning the export on (or moving it) ended.
enum PhoneExportOutcome {
  done,

  /// Full calendar access is missing.
  permission,

  /// The new "Oboje" calendar could not be created (no iCloud or local
  /// account accepts one): pick an existing calendar instead.
  createFailed,

  /// The chosen calendar is gone or does not accept events.
  calendarUnavailable,

  /// Plus is not active: nothing was changed.
  needsPlus,
}
