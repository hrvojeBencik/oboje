import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/session/current_partnership.dart';
import '../../data/phone_sync/phone_calendar_link_store.dart';
import '../../data/phone_sync/phone_calendar_sync_service.dart';
import '../../domain/device_calendar_source.dart';
import '../../domain/phone_sync/phone_export_status.dart';
import 'device_calendar_cubit.dart';

/// What Settings shows for "Add Oboje events to my calendar".
class PhoneExportViewState {
  const PhoneExportViewState({
    this.status = const PhoneExportStatus(),
    this.count = 0,
    this.calendarName,
  });

  final PhoneExportStatus status;

  /// How many of this space's events are in the phone.
  final int count;

  /// The target calendar's name, once read.
  final String? calendarName;

  PhoneExportViewState copyWith({
    PhoneExportStatus? status,
    int? count,
    String? calendarName,
  }) => PhoneExportViewState(
    status: status ?? this.status,
    count: count ?? this.count,
    calendarName: calendarName ?? this.calendarName,
  );
}

/// Drives the export rows in Settings: follows the sync service's status
/// and the number of linked events, and passes the user's choices on.
/// Asks the phone for nothing until the user acts.
@injectable
class PhoneExportCubit extends Cubit<PhoneExportViewState> {
  PhoneExportCubit(
    this._sync,
    this._links,
    this._source,
    this._current,
    this._deviceCalendars,
  ) : super(PhoneExportViewState(status: _sync.status.value)) {
    _sync.status.addListener(_onStatus);
    final String? space = _current.partnershipId;
    if (space != null) {
      _countSub = _links.watchCount(space).listen((int n) {
        if (!isClosed) emit(state.copyWith(count: n));
      });
    }
    _onStatus();
    unawaited(_sync.refreshStatus());
  }

  final PhoneCalendarSyncService _sync;
  final PhoneCalendarLinkStore _links;
  final DeviceCalendarSource _source;
  final CurrentPartnership _current;
  final DeviceCalendarCubit _deviceCalendars;
  StreamSubscription<int>? _countSub;
  String? _namedId;

  void _onStatus() {
    if (isClosed) return;
    final PhoneExportStatus status = _sync.status.value;
    emit(state.copyWith(status: status));
    final String? id = status.calendarId;
    // The calendar Oboje created is not offered as one to show.
    _deviceCalendars.setExportCalendar(
      status.enabled && status.createdByApp ? id : null,
    );
    if (status.enabled && id != null && id != _namedId) {
      _namedId = id;
      unawaited(_readName(id));
    }
  }

  Future<void> _readName(String id) async {
    if (await _source.access() != DeviceCalendarAccess.granted) return;
    for (final DeviceCalendarInfo c in await _source.calendars()) {
      if (c.id == id && !isClosed) emit(state.copyWith(calendarName: c.name));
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
  Future<void> close() async {
    _sync.status.removeListener(_onStatus);
    await _countSub?.cancel();
    return super.close();
  }
}
