import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/db/date_only.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/clock.dart';
import '../../../../core/util/ids.dart';
import '../../domain/entities/event.dart';
import '../../domain/repositories/events_repository.dart';
import '../events_dao_x.dart';
import '../mappers/event_mappers.dart';

/// [EventsRepository] backed by Drift via [AppDatabase.eventsDao].
/// Read-before-write helpers: `EventsDaoX` (../events_dao_x.dart); row ↔
/// entity mapping: `../mappers/event_mappers.dart`.
@LazySingleton(as: EventsRepository)
class DriftEventsRepository implements EventsRepository {
  DriftEventsRepository(this._db, this._current, this._clock);

  final AppDatabase _db;
  final CurrentPartnership _current;
  final Clock _clock;

  @override
  Stream<List<Event>> watchUpcoming(DateTime from) {
    final partnershipId = _current.requirePartnershipId();
    return _db.eventsDao
        .watchUpcoming(partnershipId, from)
        .map((rows) => [for (final row in rows) row.toEntity()]);
  }

  @override
  Stream<List<Event>> watchAll() {
    final partnershipId = _current.requirePartnershipId();
    return _db.eventsDao
        .watchAll(partnershipId)
        .map((rows) => [for (final row in rows) row.toEntity()]);
  }

  @override
  Stream<List<Event>> watchPast(DateTime before, {int limit = 20}) {
    final partnershipId = _current.requirePartnershipId();
    return _db.eventsDao
        .watchPast(partnershipId, before, limit: limit)
        .map((rows) => [for (final row in rows) row.toEntity()]);
  }

  @override
  Stream<List<Event>> watchPinned() {
    final partnershipId = _current.requirePartnershipId();
    return _db.eventsDao
        .watchPinned(partnershipId)
        .map((rows) => [for (final row in rows) row.toEntity()]);
  }

  @override
  Stream<Event?> watchEvent(String eventId) =>
      _db.eventsDao.watchEvent(eventId).map((row) => row?.toEntity());

  @override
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
  }) async {
    final partnershipId = _current.requirePartnershipId();
    final now = _clock.now();
    final id = newId();
    await _db.eventsDao.upsertEvent(
      EventsCompanion.insert(
        id: id,
        partnershipId: partnershipId,
        createdBy: _current.userId!,
        createdAt: now,
        updatedAt: now,
        title: title,
        startsAt: allDay ? calendarDateToStorage(startsAt) : startsAt,
        endsAt: Value(
          endsAt == null
              ? null
              : (allDay ? calendarDateToStorage(endsAt) : endsAt),
        ),
        allDay: Value(allDay),
        location: Value(location),
        category: Value(category),
        reminderMinutes: Value(reminderMinutes),
        repeatRule: Value(repeatRule),
        repeatUntil: Value(
          repeatUntil == null ? null : calendarDateToStorage(repeatUntil),
        ),
        isPinned: Value(isPinned),
        isPersonal: Value(isPersonal),
      ),
    );
    return (await _db.eventsDao.getEvent(id))!.toEntity();
  }

  @override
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
  }) async {
    final EventRow row = await _db.eventsDao.requireEvent(eventId);
    final Event current = row.toEntity();
    final bool nextAllDay = allDay ?? current.allDay;
    final DateTime nextStartsAt = startsAt ?? current.startsAt;
    final DateTime? nextEndsAt = clearEndsAt
        ? null
        : (endsAt ?? current.endsAt);
    final DateTime? nextRepeatUntil = clearRepeatUntil
        ? null
        : (repeatUntil ?? current.repeatUntil);
    final DateTime storedStartsAt = nextAllDay
        ? calendarDateToStorage(nextStartsAt)
        : nextStartsAt;
    final DateTime? storedEndsAt = nextEndsAt == null
        ? null
        : (nextAllDay ? calendarDateToStorage(nextEndsAt) : nextEndsAt);
    final DateTime? storedRepeatUntil = nextRepeatUntil == null
        ? null
        : calendarDateToStorage(nextRepeatUntil);
    final updated = row.copyWith(
      title: title ?? row.title,
      startsAt: storedStartsAt,
      endsAt: Value(storedEndsAt),
      allDay: nextAllDay,
      location: clearLocation ? const Value(null) : optionalValue(location),
      category: clearCategory ? const Value(null) : optionalValue(category),
      reminderMinutes: clearReminderMinutes
          ? const Value(null)
          : optionalValue(reminderMinutes),
      repeatRule: repeatRule ?? row.repeatRule,
      repeatUntil: Value(storedRepeatUntil),
      isPinned: isPinned ?? row.isPinned,
      isPersonal: isPersonal ?? row.isPersonal,
      updatedAt: _clock.now(),
    );
    await _db.eventsDao.upsertEvent(updated.toCompanion(false));
  }

  @override
  Future<void> deleteEvent(String eventId) =>
      _db.eventsDao.softDeleteEvent(eventId, _clock.now());

  @override
  Future<void> restoreEvent(String eventId) =>
      _db.eventsDao.restoreEvent(eventId, _clock.now());

  @override
  Future<void> setPinned(String eventId, bool isPinned) =>
      updateEvent(eventId, isPinned: isPinned);
}
