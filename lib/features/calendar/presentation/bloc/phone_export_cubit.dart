import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../data/phone_sync/phone_calendar_sync_service.dart';
import '../../domain/device_calendar_source.dart';
import '../../domain/phone_sync/phone_export_status.dart';
import 'device_calendar_cubit.dart';

/// What Settings shows for "Add Oboje events to my calendar".
class PhoneExportViewState {
  const PhoneExportViewState({
    this.status = const PhoneExportStatus(),
    this.calendarName,
    this.notInGoogle = false,
  });

  final PhoneExportStatus status;

  /// How many of this space's events are in the phone.
  int get count => status.count;

  /// The target calendar's name, once read.
  final String? calendarName;

  /// The events go to a calendar outside the phone's Google account (a new
  /// "Oboje" calendar lives in iCloud or only on the phone), so Google
  /// Calendar does not show them. Read with [calendarName].
  final bool notInGoogle;

  PhoneExportViewState copyWith({
    PhoneExportStatus? status,
    String? calendarName,
    bool? notInGoogle,
    bool clearCalendarName = false,
  }) => PhoneExportViewState(
    status: status ?? this.status,
    calendarName: clearCalendarName ? null : calendarName ?? this.calendarName,
    notInGoogle: clearCalendarName ? false : notInGoogle ?? this.notInGoogle,
  );
}

/// Drives the export rows in Settings: follows the sync service's status
/// and passes the user's choices on. Asks the phone for nothing until the
/// user acts (or the export is on and the calendar's name is wanted).
@injectable
class PhoneExportCubit extends Cubit<PhoneExportViewState> {
  PhoneExportCubit(this._sync, this._source, this._deviceCalendars)
    : super(PhoneExportViewState(status: _sync.status.value)) {
    _sync.status.addListener(_onStatus);
    _onStatus();
    unawaited(_sync.refreshStatus());
  }

  final PhoneCalendarSyncService _sync;
  final DeviceCalendarSource _source;
  final DeviceCalendarCubit _deviceCalendars;

  /// The calendar whose name [PhoneExportViewState.calendarName] holds (or
  /// was looked up with access granted).
  String? _namedId;

  /// The calendar whose name is being read.
  String? _readingId;

  void _onStatus() {
    if (isClosed) return;
    final PhoneExportStatus status = _sync.status.value;
    final String? id = status.calendarId;
    final String? wanted = status.enabled ? id : null;
    final bool stale = wanted != _namedId;
    if (stale) _namedId = null;
    // Another calendar's name is never shown for this one.
    emit(
      state.copyWith(
        status: status,
        clearCalendarName: stale && wanted != null,
      ),
    );
    // The calendar Oboje created is not offered as one to show.
    _deviceCalendars.setExportCalendar(
      status.enabled && status.createdByApp ? id : null,
    );
    if (wanted != null && stale && wanted != _readingId) {
      unawaited(_readName(wanted));
    }
  }

  /// Reads [id]'s name. Without calendar access it is tried again on the
  /// next status change (after access is granted and the sync resumes).
  Future<void> _readName(String id) async {
    _readingId = id;
    try {
      if (await _source.access() != DeviceCalendarAccess.granted) return;
      final List<DeviceCalendarInfo> calendars = await _source.calendars();
      final PhoneExportStatus now = _sync.status.value;
      if (isClosed || !now.enabled || now.calendarId != id) return;
      _namedId = id;
      final bool hasGoogle = googleExportCalendar(calendars) != null;
      for (final DeviceCalendarInfo c in calendars) {
        if (c.id != id) continue;
        emit(
          state.copyWith(
            calendarName: c.name,
            notInGoogle: hasGoogle && c.account != DeviceCalendarAccount.google,
          ),
        );
      }
    } finally {
      if (_readingId == id) _readingId = null;
    }
  }

  /// Full calendar access, asking once if it was never asked (or only
  /// write access was given). False when the user said no.
  Future<bool> ensureAccess() async {
    if (await _source.access() == DeviceCalendarAccess.granted) return true;
    return await _source.requestAccess() == DeviceCalendarAccess.granted;
  }

  /// The calendars that accept new events, for the picker.
  Future<List<DeviceCalendarInfo>> writableCalendars() async => [
    for (final DeviceCalendarInfo c in await _source.calendars())
      if (!c.readOnly) c,
  ];

  Future<PhoneExportOutcome> choose(PhoneExportTarget target) =>
      _sync.enable(target);

  Future<void> turnOff() => _sync.disable();

  Future<void> syncNow() => _sync.syncNow();

  Future<void> resume() => _sync.resume();

  Future<void> openSystemSettings() => _source.openSystemSettings();

  @override
  Future<void> close() {
    _sync.status.removeListener(_onStatus);
    return super.close();
  }
}
