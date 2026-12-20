import 'dart:math' as math;

import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/db/date_only.dart';
import '../device_calendar_source.dart';
import '../entities/event.dart';
import 'phone_event_mapping.dart';
import 'phone_export_rules.dart';
import 'phone_sync_fields.dart';
import 'phone_sync_models.dart';

/// Whether deleting [vanished] of [checked] linked events in one pull is
/// still believable. Anything from max(3, 20 %) up looks like a wiped or
/// unsynced calendar, not a person deleting events, and pauses the sync.
bool phoneDeletionsAllowed(int vanished, int checked) =>
    vanished < math.max(3, checked * 0.2);

/// Plans one sync run. Pure: the caller reads the phone and Oboje, this
/// decides, the caller carries the actions out in order.
///
/// Rules, in short:
/// - Oboje is the shared truth: when both sides changed, Oboje wins.
/// - A phone edit reaches Oboje only for a one-off event this user may
///   edit, and only title, place and time.
/// - A repeating event only goes Oboje → phone; from the phone only the
///   deletion of the whole series comes back.
/// - A copy missing from the phone deletes the Oboje event only when the
///   calendar exists, the event has not ended, the copy is not found by id
///   or by its marker in any calendar, Oboje did not change it, and fewer
///   than max(3,
///   20 %) of the checked copies vanished. Anything else keeps the event.
PhoneSyncPlan planPhoneSync(PhoneSyncInput input) {
  if (!input.calendarExists) {
    return const PhoneSyncPlan.paused(PhoneSyncPauseReason.calendarMissing);
  }
  final Map<String, Event> byId = <String, Event>{
    for (final Event e in input.events) e.id: e,
  };
  final List<PhoneSyncAction> removals = <PhoneSyncAction>[];
  final List<PhoneSyncAction> links = <PhoneSyncAction>[];
  final List<PhoneSyncAction> pulls = <PhoneSyncAction>[];
  final List<DeleteFromPhone> deletions = <DeleteFromPhone>[];
  final List<PhoneSyncAction> pushes = <PhoneSyncAction>[];
  final Set<String> linked = <String>{};
  int checked = 0;

  for (final PhoneLink link in input.links) {
    if (link.partnershipId != input.partnershipId) {
      removals.add(DeletePhoneCopy(link));
      continue;
    }
    linked.add(link.eventId);
    final Event? event = byId[link.eventId];
    final PhoneExportState state = event == null
        ? PhoneExportState.excluded
        : phoneExportState(event, input.me, input.now);
    if (event == null || state == PhoneExportState.excluded) {
      removals.add(DeletePhoneCopy(link));
      continue;
    }
    if (state == PhoneExportState.agedOut) continue;

    final bool obojeChanged = obojeFingerprint(event) != link.obojeFp;
    if (!input.reads.containsKey(event.id)) {
      if (obojeChanged) {
        pushes.add(UpdatePhoneCopy(event, link, _mode(event, link, null)));
      }
      continue;
    }
    checked++;
    final _LinkStep step = _planLinked(input, event, link, obojeChanged);
    if (step.relinked != null) links.add(SavePhoneLink(step.relinked!));
    switch (step.action) {
      case final DeleteFromPhone delete:
        deletions.add(delete);
      case final ApplyPhoneEdit edit:
        pulls.add(edit);
      case final ForgetPhoneLink forget:
        pulls.add(forget);
      case final PhoneSyncAction push?:
        pushes.add(push);
      case null:
        break;
    }
  }

  if (deletions.isNotEmpty &&
      !phoneDeletionsAllowed(deletions.length, checked)) {
    return const PhoneSyncPlan.paused(PhoneSyncPauseReason.massDelete);
  }

  final List<PhoneSyncAction> creates = <PhoneSyncAction>[];
  for (final Event event in input.events) {
    if (linked.contains(event.id)) continue;
    if (phoneExportState(event, input.me, input.now) !=
        PhoneExportState.exported) {
      continue;
    }
    final DeviceEvent? stray = input.markerCopies[event.id];
    if (stray != null && stray.calendarId == input.calendarId) {
      // A copy from before a reinstall (or an interrupted run): adopt it
      // and let Oboje's version win.
      final PhoneLink adopted = PhoneLink(
        eventId: event.id,
        partnershipId: input.partnershipId,
        calendarId: stray.calendarId,
        deviceEventId: stray.eventId,
        obojeFp: '',
        deviceFp: deviceFingerprint(stray),
        syncedAt: input.now,
      );
      links.add(SavePhoneLink(adopted));
      pushes.add(
        UpdatePhoneCopy(
          event,
          adopted,
          _mode(event, adopted, stray),
          writeNotes: !hasObojeMarker(stray, event.id),
          notes: stray.description,
        ),
      );
      continue;
    }
    creates.add(CreatePhoneCopy(event));
  }

  return PhoneSyncPlan(<PhoneSyncAction>[
    ...removals,
    ...links,
    ...pulls,
    ...deletions,
    ...pushes,
    ...creates,
  ]);
}

class _LinkStep {
  const _LinkStep({this.relinked, this.action});
  final PhoneLink? relinked;
  final PhoneSyncAction? action;
}

/// Plans one linked event whose copy was read this run.
_LinkStep _planLinked(
  PhoneSyncInput input,
  Event event,
  PhoneLink link,
  bool obojeChanged,
) {
  DeviceEvent? copy = input.reads[event.id];
  if (copy != null && copy.isRecurring && copy.canceled) copy = null;
  copy ??= input.markerCopies[event.id];

  if (copy == null) {
    final bool keep =
        input.restoreMissing || obojeChanged || !event.isEditableBy(input.me);
    if (keep) return _LinkStep(action: RecreatePhoneCopy(event, link));
    // A copy of it in another calendar: not clearly deleted, keep it.
    if (input.foundElsewhere.contains(event.id)) return const _LinkStep();
    if (obojeHasEnded(event, input.now)) {
      return _LinkStep(action: ForgetPhoneLink(link));
    }
    return _LinkStep(action: DeleteFromPhone(event, link));
  }

  PhoneLink current = link;
  PhoneLink? relinked;
  if (copy.eventId != link.deviceEventId ||
      copy.calendarId != link.calendarId) {
    relinked = current = link.copyWith(
      deviceEventId: copy.eventId,
      calendarId: copy.calendarId,
    );
  }
  final bool lostMarker = !hasObojeMarker(copy, event.id);
  final bool repeats = event.repeatRule != RepeatRule.never;
  final String deviceFp = deviceFingerprint(copy);
  final bool phoneChanged = deviceFp != link.deviceFp;

  if (obojeChanged || (lostMarker && !phoneChanged)) {
    return _LinkStep(
      relinked: relinked,
      action: UpdatePhoneCopy(
        event,
        current,
        _mode(event, current, copy),
        writeNotes: lostMarker,
        notes: copy.description,
      ),
    );
  }
  if (!phoneChanged) return _LinkStep(relinked: relinked);
  // Oboje's version written back over the phone's, with the marker again
  // when it was lost (the user's other lines in the notes stay).
  final UpdatePhoneCopy pushBack = UpdatePhoneCopy(
    event,
    current,
    _mode(event, current, copy),
    writeNotes: lostMarker,
    notes: copy.description,
  );
  final PhoneSyncFields? last = PhoneSyncFields.decodeDevice(link.deviceFp);
  if (repeats || copy.isRecurring) {
    // One-way: the phone's series edits stay in the phone. But a copy that
    // lost its marker could not be told apart from the user's own events
    // again (Google does not sync the url), so then Oboje's series is
    // written back with the marker.
    final bool sameKind = repeats == copy.isRecurring;
    return _LinkStep(
      relinked: relinked,
      action: lostMarker && sameKind ? pushBack : null,
    );
  }
  if (last == null || !event.isEditableBy(input.me)) {
    return _LinkStep(relinked: relinked, action: pushBack);
  }
  final ObojePatch patch = obojePatchFromPhone(event, last, copy);
  // Nothing Oboje takes (an emptied title): the phone gets Oboje's back.
  if (patch.isEmpty) return _LinkStep(relinked: relinked, action: pushBack);
  final Event after = patch.applyTo(event);
  return _LinkStep(
    action: ApplyPhoneEdit(
      event,
      patch,
      current.copyWith(
        obojeFp: obojeFingerprint(after),
        deviceFp: deviceFp,
        syncedAt: input.now,
      ),
      writeNotes: lostMarker,
      notes: copy.description,
    ),
  );
}

PhoneUpdateMode _mode(Event event, PhoneLink link, DeviceEvent? copy) {
  final bool repeats = event.repeatRule != RepeatRule.never;
  final bool? copyRepeats =
      copy?.isRecurring ?? obojeFingerprintRepeats(link.obojeFp);
  if (copyRepeats == null || copyRepeats != repeats) {
    return PhoneUpdateMode.recreate;
  }
  return repeats ? PhoneUpdateMode.series : PhoneUpdateMode.oneOff;
}

/// The fields of the phone's one-off [copy] that changed since [last] (the
/// copy at the last sync), as a patch for [event].
///
/// The end follows the phone only when the phone's end changed; a timed
/// event without an end keeps having none while the phone shows the
/// default hour. An all-day end becomes the inclusive last day (`null` for
/// a one-day event).
ObojePatch obojePatchFromPhone(
  Event event,
  PhoneSyncFields last,
  DeviceEvent copy,
) {
  final PhoneSyncFields now = deviceSyncFields(copy);
  final String title = copy.title.trim();
  final bool titleChanged = now.title != last.title && title.isNotEmpty;
  final bool locationChanged = now.location != last.location;
  final bool allDayChanged = now.allDay != last.allDay;
  final bool startChanged = now.start != last.start;
  final bool endChanged = now.end != last.end;
  final bool timesChanged = allDayChanged || startChanged || endChanged;

  DateTime? startsAt;
  DateTime? endsAt = event.endsAt;
  if (timesChanged && copy.allDay) {
    startsAt = dateOnly(copy.start);
    final DateTime end = dateOnly(copy.end);
    final DateTime lastDay = DateTime(end.year, end.month, end.day - 1);
    endsAt = lastDay.isAfter(startsAt) ? lastDay : null;
  } else if (timesChanged) {
    startsAt = copy.start;
    // Without an end, Oboje's end follows the start: moving only the start
    // in the phone must keep the end the phone shows, so it counts as an
    // end change too.
    if (endChanged || allDayChanged || event.endsAt == null) {
      final Duration length = copy.end.difference(copy.start);
      final bool defaultHour =
          !event.allDay &&
          event.endsAt == null &&
          length == phoneDefaultDuration;
      endsAt = (defaultHour || !copy.end.isAfter(copy.start)) ? null : copy.end;
    } else if (endsAt != null && !endsAt.isAfter(startsAt)) {
      endsAt = null;
    }
  }
  return ObojePatch(
    title: titleChanged ? title : null,
    locationChanged: locationChanged,
    location: now.location,
    timesChanged: timesChanged,
    allDay: copy.allDay,
    startsAt: startsAt,
    endsAt: timesChanged ? endsAt : event.endsAt,
  );
}
