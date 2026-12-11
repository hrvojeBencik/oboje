import '../../../../core/db/converters.dart' show RepeatRule;
import '../entities/event.dart';

/// Contract for reading and writing shared calendar events, scoped to the
/// caller's active partnership (`CurrentPartnership`). Implemented by
/// [DriftEventsRepository](../../data/repositories/drift_events_repository.dart);
/// tests may provide a fake.
abstract class EventsRepository {
  /// Events starting at or after [from], live, soonest first, excluding
  /// soft-deleted.
  Stream<List<Event>> watchUpcoming(DateTime from);

  /// Every live event, soonest start first (the calendar expands repeating
  /// and multi-day events itself).
  Stream<List<Event>> watchAll();

  /// Events starting before [before], live, most recent first, excluding
  /// soft-deleted, capped at [limit].
  Stream<List<Event>> watchPast(DateTime before, {int limit = 20});

  /// Pinned events, live, soonest first, excluding soft-deleted.
  Stream<List<Event>> watchPinned();

  /// The event with [eventId], live, or `null` once it doesn't exist or
  /// is soft-deleted.
  Stream<Event?> watchEvent(String eventId);

  Future<Event> addEvent({
    required String title,
    required DateTime startsAt,
    DateTime? endsAt,
    bool allDay = false,
    String? location,
    String? category,
    int? reminderMinutes,
    RepeatRule repeatRule = RepeatRule.never,
    DateTime? repeatUntil,
    bool isPinned = false,
    bool isPersonal = false,
  });

  Future<void> updateEvent(
    String eventId, {
    String? title,
    DateTime? startsAt,
    DateTime? endsAt,
    bool clearEndsAt = false,
    bool? allDay,
    String? location,
    bool clearLocation = false,
    String? category,
    bool clearCategory = false,
    int? reminderMinutes,
    bool clearReminderMinutes = false,
    RepeatRule? repeatRule,
    DateTime? repeatUntil,
    bool clearRepeatUntil = false,
    bool? isPinned,
    bool? isPersonal,
  });

  Future<void> deleteEvent(String eventId);

  /// Brings back a deleted event (for both partners): an undo.
  Future<void> restoreEvent(String eventId);

  Future<void> setPinned(String eventId, bool isPinned);
}
