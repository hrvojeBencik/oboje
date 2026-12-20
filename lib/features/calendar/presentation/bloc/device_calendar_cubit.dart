import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../data/device_calendar_prefs_store.dart';
import '../../domain/device_calendar_selection.dart';
import '../../domain/device_calendar_source.dart';
import '../../../../core/analytics/analytics.dart';

const Object _keepExport = Object();

/// State of the "Phone calendars" setting.
///
/// [enabled] is the user's switch; [access] what the phone currently
/// allows. Events show only when both say yes ([active]). [generation]
/// goes up on every change that should make the calendar re-read the phone
/// (switch, selection, app resumed).
@immutable
class DeviceCalendarState {
  const DeviceCalendarState({
    this.enabled = false,
    this.access = DeviceCalendarAccess.notAsked,
    this.calendars = const <DeviceCalendarInfo>[],
    this.selectedIds = const <String>{},
    this.busy = false,
    this.generation = 0,
    this.exportCalendarId,
  });

  final bool enabled;
  final DeviceCalendarAccess access;
  final List<DeviceCalendarInfo> calendars;
  final Set<String> selectedIds;

  /// Waiting for the permission prompt or the calendar list.
  final bool busy;
  final int generation;

  /// The calendar Oboje created for its own events (the export): never
  /// offered here and never read into the agenda, its events are Oboje's
  /// already. An existing calendar the user picked as the target stays
  /// listed (it has their own events too); the agenda leaves out only
  /// Oboje's copies in it, by their link or marker.
  final String? exportCalendarId;

  /// [calendars] without the export target.
  List<DeviceCalendarInfo> get visibleCalendars => <DeviceCalendarInfo>[
    for (final DeviceCalendarInfo c in calendars)
      if (c.id != exportCalendarId) c,
  ];

  /// The calendars the agenda reads: [selectedIds] without the export
  /// target.
  Set<String> get shownIds => <String>{
    for (final String id in selectedIds)
      if (id != exportCalendarId) id,
  };

  bool get active => enabled && access == DeviceCalendarAccess.granted;

  /// The user turned it on (or it is on) but the phone says no. Write-only
  /// access counts: it lets nothing be read, and once the upgrade to full
  /// access was declined only the system settings can give it.
  bool get blocked =>
      access == DeviceCalendarAccess.denied ||
      access == DeviceCalendarAccess.writeOnly;

  DeviceCalendarState copyWith({
    bool? enabled,
    DeviceCalendarAccess? access,
    List<DeviceCalendarInfo>? calendars,
    Set<String>? selectedIds,
    bool? busy,
    int? generation,
    Object? exportCalendarId = _keepExport,
  }) => DeviceCalendarState(
    enabled: enabled ?? this.enabled,
    access: access ?? this.access,
    calendars: calendars ?? this.calendars,
    selectedIds: selectedIds ?? this.selectedIds,
    busy: busy ?? this.busy,
    generation: generation ?? this.generation,
    exportCalendarId: identical(exportCalendarId, _keepExport)
        ? this.exportCalendarId
        : exportCalendarId as String?,
  );
}

/// Drives Settings > Phone calendars and tells the calendar tab what to
/// read. The permission prompt appears only from [setEnabled]`(true)`,
/// never from [load] or a refresh.
@lazySingleton
class DeviceCalendarCubit extends Cubit<DeviceCalendarState>
    with WidgetsBindingObserver {
  DeviceCalendarCubit(this._source, this._store)
    : super(const DeviceCalendarState());

  final DeviceCalendarSource _source;
  final DeviceCalendarPrefsStore _store;

  bool _loaded = false;
  Future<void>? _loading;

  /// Restores the saved choice and, if the feature is on, checks (without
  /// asking) that the phone still allows it. Safe to call again.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    final DeviceCalendarPrefs prefs = await _store.read();
    if (isClosed) return;
    emit(
      state.copyWith(
        exportCalendarId:
            prefs.exportEnabled && prefs.exportCalendarCreatedByApp
            ? prefs.exportCalendarId
            : null,
      ),
    );
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addObserver(this);
    }
    if (!prefs.enabled) {
      emit(
        state.copyWith(
          enabled: false,
          selectedIds: prefs.selectedIds ?? const <String>{},
          generation: state.generation + 1,
        ),
      );
      return;
    }
    await _sync(enabled: true, saved: prefs.selectedIds);
  }

  /// Reads the phone's permission and calendars (never prompts) and emits.
  Future<void> _sync({required bool enabled, Set<String>? saved}) async {
    final DeviceCalendarAccess access = await _source.access();
    List<DeviceCalendarInfo> calendars = const <DeviceCalendarInfo>[];
    Set<String> selected = saved ?? state.selectedIds;
    if (enabled && access == DeviceCalendarAccess.granted) {
      calendars = await _source.calendars();
      if (saved == null) {
        selected = defaultDeviceCalendarSelection(calendars);
        unawaited(_save(enabled: enabled, selected: selected));
      }
    }
    if (isClosed) return;
    emit(
      state.copyWith(
        enabled: enabled,
        access: access,
        calendars: calendars,
        selectedIds: selected,
        busy: false,
        generation: state.generation + 1,
      ),
    );
  }

  /// Turns the feature on or off. Turning it on asks the phone for
  /// permission; if that is refused the switch stays off and [state]
  /// reports [DeviceCalendarState.blocked].
  Future<void> setEnabled(bool enabled) async {
    if (state.busy) return;
    if (!enabled) {
      Analytics.track(
        AnalyticsEvent.deviceCalendarToggled,
        props: const <String, Object?>{'enabled': false},
      );
      emit(state.copyWith(enabled: false, generation: state.generation + 1));
      await _save(enabled: false, selected: state.selectedIds);
      return;
    }
    emit(state.copyWith(busy: true));
    final DeviceCalendarAccess access = await _source.requestAccess();
    Analytics.track(
      AnalyticsEvent.deviceCalendarToggled,
      props: <String, Object?>{'enabled': true, 'access': access.name},
    );
    if (isClosed) return;
    if (access != DeviceCalendarAccess.granted) {
      emit(
        state.copyWith(
          enabled: false,
          access: access,
          busy: false,
          generation: state.generation + 1,
        ),
      );
      return;
    }
    final List<DeviceCalendarInfo> calendars = await _source.calendars();
    if (isClosed) return;
    final Set<String>? saved = (await _store.read()).selectedIds;
    final Set<String> selected =
        saved ?? defaultDeviceCalendarSelection(calendars);
    emit(
      state.copyWith(
        enabled: true,
        access: access,
        calendars: calendars,
        selectedIds: selected,
        busy: false,
        generation: state.generation + 1,
      ),
    );
    await _save(enabled: true, selected: selected);
  }

  /// Ticks or unticks the calendar [id].
  Future<void> toggleCalendar(String id) async {
    final Set<String> selected = <String>{...state.selectedIds};
    if (!selected.remove(id)) selected.add(id);
    emit(
      state.copyWith(selectedIds: selected, generation: state.generation + 1),
    );
    await _save(enabled: state.enabled, selected: selected);
  }

  Future<void> openSystemSettings() => _source.openSystemSettings();

  /// The export now writes to [calendarId], a calendar Oboje created
  /// (`null`: export off, or into a calendar of the user's): hides it from
  /// the list and the agenda.
  void setExportCalendar(String? calendarId) {
    if (isClosed || calendarId == state.exportCalendarId) return;
    emit(
      state.copyWith(
        exportCalendarId: calendarId,
        generation: state.generation + 1,
      ),
    );
  }

  Future<void> _save({
    required bool enabled,
    required Set<String> selected,
  }) async {
    try {
      await _store.update(
        (DeviceCalendarPrefs p) =>
            p.copyWith(enabled: enabled, selectedIds: selected),
      );
    } catch (error) {
      debugPrint('DeviceCalendarCubit: saving failed: $error');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the system settings, or just back: re-check quietly so the
    // calendar re-reads the phone.
    if (state == AppLifecycleState.resumed && this.state.enabled) {
      unawaited(_sync(enabled: true, saved: this.state.selectedIds));
    }
  }

  @override
  Future<void> close() {
    if (_loaded) WidgetsBinding.instance.removeObserver(this);
    return super.close();
  }
}
