import '../../../../core/analytics/analytics.dart';
import '../../domain/device_calendar_source.dart';

/// A count as the coarse bucket analytics may carry: `0` | `1-5` | `6-20`
/// | `21+`.
String phoneSyncBucket(int n) {
  if (n <= 0) return '0';
  if (n <= 5) return '1-5';
  if (n <= 20) return '6-20';
  return '21+';
}

/// The `account` value of `phone_calendar.target_chosen`.
String phoneAccountName(DeviceCalendarAccount account) => account.name;

/// What one run (or several, until they are reported) changed.
class PhoneSyncCounts {
  int created = 0;
  int updated = 0;
  int deleted = 0;
  int edits = 0;
  int deletes = 0;

  bool get pushedAny => created + updated + deleted > 0;
  bool get pulledAny => edits + deletes > 0;

  void addPushes(PhoneSyncCounts other) {
    created += other.created;
    updated += other.updated;
    deleted += other.deleted;
  }

  void resetPushes() => created = updated = deleted = 0;
}

/// Sends `phone_calendar.error` at most once per stage per run.
class PhoneSyncErrors {
  final Set<String> _sent = <String>{};

  void report(String stage, Object error) {
    if (!_sent.add(stage)) return;
    Analytics.track(
      AnalyticsEvent.phoneCalendarError,
      props: <String, Object?>{'stage': stage},
    );
  }
}

void trackPhoneSyncPushed(PhoneSyncCounts counts) => Analytics.track(
  AnalyticsEvent.phoneCalendarPushed,
  props: <String, Object?>{
    'created': phoneSyncBucket(counts.created),
    'updated': phoneSyncBucket(counts.updated),
    'deleted': phoneSyncBucket(counts.deleted),
  },
);

void trackPhoneSyncPulled(PhoneSyncCounts counts) => Analytics.track(
  AnalyticsEvent.phoneCalendarPulled,
  props: <String, Object?>{
    'edits': phoneSyncBucket(counts.edits),
    'deletes': phoneSyncBucket(counts.deletes),
  },
);
