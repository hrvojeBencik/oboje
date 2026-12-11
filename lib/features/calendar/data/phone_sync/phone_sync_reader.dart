import '../../domain/device_calendar_source.dart';
import '../../domain/entities/event.dart';
import '../../domain/phone_sync/phone_event_mapping.dart';
import '../../domain/phone_sync/phone_export_rules.dart';
import '../../domain/phone_sync/phone_sync_models.dart';
import 'phone_sync_executor.dart';
import 'phone_sync_reporting.dart';

/// What the phone said in one pull, ready for `PhoneSyncInput`.
class PhoneSyncReads {
  const PhoneSyncReads({
    this.reads = const <String, DeviceEvent?>{},
    this.markerCopies = const <String, DeviceEvent>{},
    this.foundElsewhere = const <String>{},
  });

  final Map<String, DeviceEvent?> reads;
  final Map<String, DeviceEvent> markerCopies;
  final Set<String> foundElsewhere;
}

/// How far a scan for Oboje copies looks.
const Duration _scanBack = Duration(days: 730);
const Duration _scanAhead = Duration(days: 730);
const Duration _elsewhereBack = Duration(days: 30);

/// Reads the phone for one run: each linked, exported copy by its id
/// ([pull]); then, when some are missing (or [scanTarget] asks for it, on
/// enabling), the target calendar two years back and ahead for copies by
/// url or marker; and, for copies still missing, the other calendars, so a
/// copy that moved is never taken for deleted.
Future<PhoneSyncReads> readPhone({
  required DeviceCalendarSource source,
  required List<PhoneLink> links,
  required List<Event> events,
  required String partnershipId,
  required String? me,
  required DateTime now,
  required String target,
  required List<DeviceCalendarInfo> calendars,
  required bool pull,
  required bool scanTarget,
  required PhoneSyncErrors errors,
}) async {
  final Map<String, Event> byId = <String, Event>{
    for (final Event e in events) e.id: e,
  };
  final Map<String, DeviceEvent?> reads = <String, DeviceEvent?>{};
  if (pull) {
    for (final PhoneLink link in links) {
      if (link.partnershipId != partnershipId) continue;
      final Event? event = byId[link.eventId];
      if (event == null ||
          phoneExportState(event, me, now) != PhoneExportState.exported) {
        continue;
      }
      try {
        reads[event.id] = await source.getEvent(link.deviceEventId);
      } on DeviceCalendarFailure catch (failure) {
        if (failure.kind == DeviceCalendarFailureKind.permission) {
          throw const PhoneSyncAbort(PhoneSyncPauseReason.permission);
        }
        errors.report('read', failure);
      }
    }
  }
  final Set<String> missing = <String>{
    for (final MapEntry<String, DeviceEvent?> r in reads.entries)
      if (r.value == null || (r.value!.isRecurring && r.value!.canceled)) r.key,
  };
  final Map<String, DeviceEvent> markerCopies = <String, DeviceEvent>{};
  if (scanTarget || missing.isNotEmpty) {
    for (final DeviceEvent d in await source.events(
      now.subtract(_scanBack),
      now.add(_scanAhead),
      <String>{target},
    )) {
      final String? id = obojeEventIdOf(d);
      if (id == null || !byId.containsKey(id) || d.canceled) continue;
      markerCopies.putIfAbsent(id, () => d);
    }
  }
  final Set<String> stillMissing = missing.difference(
    markerCopies.keys.toSet(),
  );
  final Set<String> elsewhere = <String>{};
  if (stillMissing.isNotEmpty) {
    final Set<String> others = <String>{
      for (final DeviceCalendarInfo c in calendars)
        if (c.id != target) c.id,
    };
    for (final DeviceEvent d in await source.events(
      now.subtract(_elsewhereBack),
      now.add(_scanAhead),
      others,
    )) {
      final String? id = obojeEventIdOf(d);
      if (id != null && stillMissing.contains(id)) elsewhere.add(id);
    }
  }
  return PhoneSyncReads(
    reads: reads,
    markerCopies: markerCopies,
    foundElsewhere: elsewhere,
  );
}
