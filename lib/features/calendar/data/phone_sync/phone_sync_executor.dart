import '../../domain/device_calendar_source.dart';
import '../../domain/entities/event.dart';
import '../../domain/phone_sync/phone_event_mapping.dart';
import '../../domain/phone_sync/phone_export_status.dart';
import '../../domain/phone_sync/phone_sync_fields.dart';
import '../../domain/phone_sync/phone_sync_models.dart';
import '../../domain/repositories/events_repository.dart';
import 'phone_calendar_link_store.dart';
import 'phone_sync_reporting.dart';

/// Thrown to stop a run: calendar access was lost, or the target calendar
/// vanished while writing. The service pauses with [reason].
class PhoneSyncAbort implements Exception {
  const PhoneSyncAbort(this.reason);
  final PhoneSyncPauseReason reason;
}

/// Carries out the actions of one plan, in order. Every phone write is
/// followed by its link in the same step, with the fingerprints of what
/// was written (read back from the phone), so the next run sees no change;
/// a change brought into Oboje stores the new Oboje fingerprint for the
/// same reason.
class PhoneSyncExecutor {
  PhoneSyncExecutor({
    required this.source,
    required this.links,
    required this.events,
    required this.calendarId,
    required this.partnershipId,
    required this.now,
    required this.me,
    required this.errors,
    required this.onDeleted,
  });

  final DeviceCalendarSource source;
  final PhoneCalendarLinkStore links;
  final EventsRepository events;

  /// The target calendar for new copies.
  final String calendarId;

  /// The space new links belong to.
  final String partnershipId;
  final DateTime now;
  final String? me;
  final PhoneSyncErrors errors;
  final void Function(PhoneCalendarDeletion deletion) onDeleted;
  final PhoneSyncCounts counts = PhoneSyncCounts();

  Future<void> run(List<PhoneSyncAction> actions) async {
    for (final PhoneSyncAction action in actions) {
      await _one(action);
    }
  }

  Future<void> _one(PhoneSyncAction action) async {
    switch (action) {
      case DeletePhoneCopy(:final PhoneLink link):
        if (await deleteCopy(link, stage: 'delete')) {
          await links.remove(link.eventId);
          counts.deleted++;
        }
      case ForgetPhoneLink(:final PhoneLink link):
        await links.remove(link.eventId);
      case SavePhoneLink(:final PhoneLink link):
        await links.save(link);
      case ApplyPhoneEdit():
        await _applyEdit(action);
      case DeleteFromPhone(:final Event event, :final PhoneLink link):
        await _deleteInOboje(event, link);
      case UpdatePhoneCopy():
        if (await _update(action)) counts.updated++;
      case RecreatePhoneCopy(:final Event event, :final PhoneLink link):
        if (await _recreate(event, link, stage: 'delete')) counts.created++;
      case CreatePhoneCopy(:final Event event):
        if (await _create(event)) counts.created++;
    }
  }

  /// Turns a failure into a stop (permission, missing calendar) or a
  /// reported error.
  void _fail(DeviceCalendarFailure failure, String stage) {
    if (failure.kind == DeviceCalendarFailureKind.permission) {
      throw const PhoneSyncAbort(PhoneSyncPauseReason.permission);
    }
    errors.report(stage, failure);
  }

  /// Deletes the copy [link] points at (a series as a whole). True when it
  /// is gone from the phone afterwards.
  Future<bool> deleteCopy(PhoneLink link, {required String stage}) async =>
      (await _deleteCopy(link, stage: stage)).gone;

  /// [deleteCopy], also handing back the copy's notes as they were.
  Future<({bool gone, String? notes})> _deleteCopy(
    PhoneLink link, {
    required String stage,
  }) async {
    String? notes;
    try {
      final DeviceEvent? copy = await source.getEvent(link.deviceEventId);
      if (copy == null) return (gone: true, notes: null);
      notes = copy.description;
      await source.deleteEvent(copy.eventId, recurring: copy.isRecurring);
      return (gone: true, notes: notes);
    } on DeviceCalendarFailure catch (failure) {
      if (failure.kind == DeviceCalendarFailureKind.notFound) {
        return (gone: true, notes: notes);
      }
      _fail(failure, stage);
      return (gone: false, notes: notes);
    }
  }

  /// Writes [event] as a new copy in place of the one [link] points at,
  /// keeping the user's lines in its notes ([notes] when the old copy has
  /// none to read). When the old copy cannot be deleted nothing is created
  /// (it would stay behind as a duplicate) and the link is kept for the
  /// next run.
  Future<bool> _recreate(
    Event event,
    PhoneLink link, {
    required String stage,
    String? notes,
  }) async {
    final ({bool gone, String? notes}) old = await _deleteCopy(
      link,
      stage: stage,
    );
    if (!old.gone) return false;
    return _create(event, notes: old.notes ?? notes);
  }

  /// The fingerprint of the copy [deviceEventId] as the phone now has it,
  /// or of [draft] when it cannot be read back.
  Future<String> _writtenFp(
    String deviceEventId,
    DeviceEventDraft draft,
  ) async {
    try {
      final DeviceEvent? back = await source.getEvent(deviceEventId);
      if (back != null) return deviceFingerprint(back);
    } on DeviceCalendarFailure {
      // Fall back to what was written.
    }
    return deviceFingerprint(
      DeviceEvent(
        id: deviceEventId,
        calendarId: calendarId,
        calendarName: '',
        title: draft.title,
        start: draft.start,
        end: draft.end,
        allDay: draft.allDay,
        location: draft.location,
      ),
    );
  }

  Future<bool> _create(Event event, {String? notes}) async {
    final DeviceEventDraft draft = deviceDraftFor(event, notes: notes);
    try {
      final String id = await source.createEvent(calendarId, draft);
      await links.save(
        PhoneLink(
          eventId: event.id,
          partnershipId: partnershipId,
          calendarId: calendarId,
          deviceEventId: id,
          obojeFp: obojeFingerprint(event),
          deviceFp: await _writtenFp(id, draft),
          syncedAt: now,
        ),
      );
      return true;
    } on DeviceCalendarFailure catch (failure) {
      if (failure.kind == DeviceCalendarFailureKind.notFound ||
          failure.kind == DeviceCalendarFailureKind.readOnly) {
        throw const PhoneSyncAbort(PhoneSyncPauseReason.calendarMissing);
      }
      _fail(failure, 'create');
      return false;
    }
  }

  /// Rewrites the copy; true when the phone has [action]'s version now.
  Future<bool> _update(UpdatePhoneCopy action) async {
    final Event event = action.event;
    final PhoneLink link = action.link;
    final DeviceEventDraft full = deviceDraftFor(event, notes: action.notes);
    final DeviceEventDraft draft = action.writeNotes
        ? full
        : DeviceEventDraft(
            title: full.title,
            start: full.start,
            end: full.end,
            allDay: full.allDay,
            location: full.location,
            repeat: full.repeat,
          );
    if (action.mode == PhoneUpdateMode.recreate) {
      return _recreate(event, link, stage: 'update', notes: action.notes);
    }
    try {
      if (action.mode == PhoneUpdateMode.series) {
        await source.updateSeries(link.deviceEventId, draft);
      } else {
        await source.updateEvent(link.deviceEventId, draft);
      }
    } on DeviceCalendarFailure catch (failure) {
      if (failure.kind == DeviceCalendarFailureKind.notFound ||
          failure.kind == DeviceCalendarFailureKind.invalid) {
        // Gone, or a change the phone cannot make in place: Oboje wins,
        // the copy is written again.
        return _recreate(event, link, stage: 'update', notes: action.notes);
      }
      _fail(failure, 'update');
      return false;
    }
    await links.save(
      link.copyWith(
        obojeFp: obojeFingerprint(event),
        deviceFp: await _writtenFp(link.deviceEventId, draft),
        syncedAt: now,
      ),
    );
    return true;
  }

  Future<void> _applyEdit(ApplyPhoneEdit action) async {
    final Event event = action.event;
    if (!event.isEditableBy(me)) return;
    final ObojePatch p = action.patch;
    try {
      await events.updateEvent(
        event.id,
        title: p.title,
        location: p.locationChanged ? p.location : null,
        clearLocation: p.locationChanged && p.location == null,
        allDay: p.timesChanged ? p.allDay : null,
        startsAt: p.timesChanged ? p.startsAt : null,
        endsAt: p.timesChanged ? p.endsAt : null,
        clearEndsAt: p.timesChanged && p.endsAt == null,
      );
    } on StateError {
      return; // Deleted in Oboje meanwhile: the next run removes the copy.
    }
    counts.edits++;
    if (action.writeNotes) {
      // The copy lost its marker: written again as Oboje now has it (the
      // same fields the phone shows) with the marker back in its notes.
      final bool written = await _update(
        UpdatePhoneCopy(
          p.applyTo(event),
          action.link,
          PhoneUpdateMode.oneOff,
          writeNotes: true,
          notes: action.notes,
        ),
      );
      if (written) return;
    }
    await links.save(action.link);
  }

  Future<void> _deleteInOboje(Event event, PhoneLink link) async {
    if (!event.isEditableBy(me)) return;
    try {
      await events.deleteEvent(event.id);
    } on StateError {
      return;
    }
    await links.remove(link.eventId);
    counts.deletes++;
    onDeleted(PhoneCalendarDeletion(eventId: event.id, title: event.title));
  }
}
