import '../device_calendar_source.dart';
import '../entities/event.dart';

/// Which phone event mirrors which Oboje event, and what both looked like at
/// the last sync. Mirrors a `phone_calendar_links` row.
class PhoneLink {
  const PhoneLink({
    required this.eventId,
    required this.partnershipId,
    required this.calendarId,
    required this.deviceEventId,
    required this.obojeFp,
    required this.deviceFp,
    required this.syncedAt,
  });

  final String eventId;
  final String partnershipId;
  final String calendarId;

  /// The phone's event id (the series id for a repeating event).
  final String deviceEventId;

  /// Fingerprint of the Oboje event at the last sync; `''` forces a push.
  final String obojeFp;

  /// Fingerprint of the phone event at the last sync; `''` when unknown.
  final String deviceFp;
  final DateTime syncedAt;

  PhoneLink copyWith({
    String? calendarId,
    String? deviceEventId,
    String? obojeFp,
    String? deviceFp,
    DateTime? syncedAt,
  }) => PhoneLink(
    eventId: eventId,
    partnershipId: partnershipId,
    calendarId: calendarId ?? this.calendarId,
    deviceEventId: deviceEventId ?? this.deviceEventId,
    obojeFp: obojeFp ?? this.obojeFp,
    deviceFp: deviceFp ?? this.deviceFp,
    syncedAt: syncedAt ?? this.syncedAt,
  );
}

/// Why the sync stopped itself. Nothing is deleted while paused; the user
/// turns it on again from Settings or the Calendar tab.
enum PhoneSyncPauseReason {
  /// The target calendar is gone from the phone.
  calendarMissing,

  /// Too many Oboje events disappeared from the phone at once.
  massDelete,

  /// Calendar access was taken away.
  permission;

  /// The analytics value (`calendar_missing` | `mass_delete` |
  /// `permission`).
  String get analyticsName => switch (this) {
    calendarMissing => 'calendar_missing',
    massDelete => 'mass_delete',
    permission => 'permission',
  };

  static PhoneSyncPauseReason? fromName(String? name) {
    for (final PhoneSyncPauseReason r in values) {
      if (r.name == name) return r;
    }
    return null;
  }
}

/// The phone's version of a one-off event, to apply to Oboje. Fields left
/// `null` stay as they are.
class ObojePatch {
  const ObojePatch({
    this.title,
    this.locationChanged = false,
    this.location,
    this.timesChanged = false,
    this.allDay = false,
    this.startsAt,
    this.endsAt,
  });

  final String? title;
  final bool locationChanged;

  /// The new place (`null` clears it) when [locationChanged].
  final String? location;
  final bool timesChanged;

  /// With [timesChanged]: the new all-day flag, start and end (an all-day
  /// end is the inclusive last day, `null` for no end).
  final bool allDay;
  final DateTime? startsAt;
  final DateTime? endsAt;

  bool get isEmpty => title == null && !locationChanged && !timesChanged;

  /// [event] with this applied.
  Event applyTo(Event event) => event.copyWith(
    title: title ?? event.title,
    location: locationChanged ? location : event.location,
    allDay: timesChanged ? allDay : event.allDay,
    startsAt: timesChanged ? startsAt! : event.startsAt,
    endsAt: timesChanged ? endsAt : event.endsAt,
  );
}

/// How an existing phone copy is rewritten.
enum PhoneUpdateMode {
  /// A one-off event, in place.
  oneOff,

  /// Every occurrence of a series, in place.
  series,

  /// Deleted and created again (one-off ↔ repeating, or kind unknown).
  recreate,
}

/// One step of a sync run, in the order [PhoneSyncPlan.actions] lists them.
sealed class PhoneSyncAction {
  const PhoneSyncAction();
}

/// Adds a copy of [event] to the target calendar and links it.
class CreatePhoneCopy extends PhoneSyncAction {
  const CreatePhoneCopy(this.event);
  final Event event;
}

/// Rewrites the copy [link] points at to [event]. With [writeNotes] the
/// marker is written again into the copy's notes, keeping [notes] (what the
/// copy's notes say now); otherwise the notes are left alone.
class UpdatePhoneCopy extends PhoneSyncAction {
  const UpdatePhoneCopy(
    this.event,
    this.link,
    this.mode, {
    this.writeNotes = false,
    this.notes,
  });
  final Event event;
  final PhoneLink link;
  final PhoneUpdateMode mode;
  final bool writeNotes;
  final String? notes;
}

/// The copy is gone from the phone but Oboje keeps [event]: add it again
/// and point [link] at the new copy.
class RecreatePhoneCopy extends PhoneSyncAction {
  const RecreatePhoneCopy(this.event, this.link);
  final Event event;
  final PhoneLink link;
}

/// Removes the copy [link] points at from the phone, and the link.
class DeletePhoneCopy extends PhoneSyncAction {
  const DeletePhoneCopy(this.link);
  final PhoneLink link;
}

/// Drops [link] and leaves the phone alone (a past event the phone no
/// longer has).
class ForgetPhoneLink extends PhoneSyncAction {
  const ForgetPhoneLink(this.link);
  final PhoneLink link;
}

/// Saves [link] as it now is: the copy was found under another id or in
/// another calendar, or an unlinked copy was adopted.
class SavePhoneLink extends PhoneSyncAction {
  const SavePhoneLink(this.link);
  final PhoneLink link;
}

/// Brings the phone's edit of [event] into Oboje, then saves [link] with
/// the fingerprints of both sides after it. With [writeNotes] (the copy
/// lost its marker) the copy is written again as Oboje now has it, with
/// the marker added to [notes].
class ApplyPhoneEdit extends PhoneSyncAction {
  const ApplyPhoneEdit(
    this.event,
    this.patch,
    this.link, {
    this.writeNotes = false,
    this.notes,
  });
  final Event event;
  final ObojePatch patch;
  final PhoneLink link;
  final bool writeNotes;
  final String? notes;
}

/// The copy was deleted in the phone and every guard holds: delete
/// [event] in Oboje (for both partners) and drop [link].
class DeleteFromPhone extends PhoneSyncAction {
  const DeleteFromPhone(this.event, this.link);
  final Event event;
  final PhoneLink link;
}

/// The result of planning one run: either [pause] (and no actions) or the
/// [actions] to take.
class PhoneSyncPlan {
  const PhoneSyncPlan(this.actions) : pause = null;
  const PhoneSyncPlan.paused(PhoneSyncPauseReason this.pause)
    : actions = const <PhoneSyncAction>[];

  final List<PhoneSyncAction> actions;
  final PhoneSyncPauseReason? pause;

  bool get isEmpty => pause == null && actions.isEmpty;
}

/// What one run knows. [reads] holds, per Oboje event id, the copy read
/// back from the phone this run (`null` value: not found); an absent key
/// was not read (a push-only run, or the read failed). [markerCopies]
/// holds copies found by url or marker in the target calendar, by Oboje
/// event id; [foundElsewhere] the Oboje ids whose url or marker turned up
/// in another calendar (maybe the partner's copy in a shared calendar:
/// never adopted, but such an event is never deleted either).
class PhoneSyncInput {
  const PhoneSyncInput({
    required this.now,
    required this.me,
    required this.partnershipId,
    required this.calendarId,
    required this.events,
    required this.links,
    this.calendarExists = true,
    this.reads = const <String, DeviceEvent?>{},
    this.markerCopies = const <String, DeviceEvent>{},
    this.foundElsewhere = const <String>{},
    this.restoreMissing = false,
  });

  final DateTime now;
  final String? me;
  final String partnershipId;

  /// The target calendar for new copies.
  final String calendarId;
  final bool calendarExists;

  /// The live (not deleted) events of [partnershipId].
  final List<Event> events;

  /// Every link on this phone, of any partnership.
  final List<PhoneLink> links;
  final Map<String, DeviceEvent?> reads;
  final Map<String, DeviceEvent> markerCopies;
  final Set<String> foundElsewhere;

  /// After a pause: copies missing from the phone are added again, never
  /// deleted in Oboje.
  final bool restoreMissing;
}
