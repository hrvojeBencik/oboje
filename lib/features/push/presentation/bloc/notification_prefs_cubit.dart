import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../data/push_registrar.dart';
import '../../domain/notification_prefs.dart';
import '../../domain/notification_prefs_repository.dart';
import '../../domain/push_message.dart';
import '../../../../core/analytics/analytics.dart';

class NotificationPrefsState {
  const NotificationPrefsState({
    this.prefs = const NotificationPrefs(),
    this.loaded = false,
    this.systemDenied = false,
  });

  final NotificationPrefs prefs;

  /// Whether [prefs] were read from the server yet.
  final bool loaded;

  /// The OS refused notifications, so the master switch cannot turn them on
  /// until the user allows them in the phone's settings.
  final bool systemDenied;

  NotificationPrefsState copyWith({
    NotificationPrefs? prefs,
    bool? loaded,
    bool? systemDenied,
  }) => NotificationPrefsState(
    prefs: prefs ?? this.prefs,
    loaded: loaded ?? this.loaded,
    systemDenied: systemDenied ?? this.systemDenied,
  );

  @override
  bool operator ==(Object other) =>
      other is NotificationPrefsState &&
      other.prefs == prefs &&
      other.loaded == loaded &&
      other.systemDenied == systemDenied;

  @override
  int get hashCode => Object.hash(prefs, loaded, systemDenied);
}

/// Drives the Settings "Notifications" group. The choices live server-side
/// (`notification_prefs`) so `notify-partner` can respect them; a failed
/// save keeps the choice for this session and is simply retried the next
/// time the user changes something.
@injectable
class NotificationPrefsCubit extends Cubit<NotificationPrefsState> {
  NotificationPrefsCubit(this._repository, this._registrar)
    : super(const NotificationPrefsState());

  final NotificationPrefsRepository _repository;
  final PushRegistrar _registrar;

  Future<void> load() async {
    NotificationPrefs prefs = const NotificationPrefs();
    try {
      prefs = await _repository.load();
    } catch (error) {
      debugPrint('NotificationPrefsCubit: load failed: $error');
    }
    final PushPermission permission = await _registrar.permission();
    if (isClosed) return;
    emit(
      NotificationPrefsState(
        prefs: prefs,
        loaded: true,
        systemDenied: permission == PushPermission.denied,
      ),
    );
  }

  /// The master switch. Turning it on makes sure the OS allows
  /// notifications (asking if it has not been asked yet) and registers this
  /// device; if the OS says no, the switch stays off and
  /// [NotificationPrefsState.systemDenied] explains why.
  Future<void> setEnabled(bool on) async {
    if (on) {
      final bool allowed = await _allowedByOs();
      if (isClosed) return;
      if (!allowed) {
        Analytics.track(
          AnalyticsEvent.notificationsToggled,
          props: const <String, Object?>{'enabled': true, 'osAllowed': false},
        );
        emit(state.copyWith(systemDenied: true));
        return;
      }
      emit(state.copyWith(systemDenied: false));
    }
    Analytics.track(
      AnalyticsEvent.notificationsToggled,
      props: <String, Object?>{'enabled': on, 'osAllowed': true},
    );
    await _update(state.prefs.copyWith(enabled: on));
  }

  Future<bool> _allowedByOs() async {
    switch (await _registrar.permission()) {
      case PushPermission.granted:
        await _registrar.registerIfPermitted();
        return true;
      case PushPermission.notDetermined:
        return _registrar.requestAndRegister();
      case PushPermission.denied:
        return false;
    }
  }

  Future<void> setLists(bool on) {
    _trackCategory('lists', on);
    return _update(state.prefs.copyWith(lists: on));
  }

  Future<void> setExpenses(bool on) {
    _trackCategory('expenses', on);
    return _update(state.prefs.copyWith(expenses: on));
  }

  Future<void> setCalendar(bool on) {
    _trackCategory('calendar', on);
    return _update(state.prefs.copyWith(calendar: on));
  }

  Future<void> setThanks(bool on) {
    _trackCategory('thanks', on);
    return _update(state.prefs.copyWith(thanks: on));
  }

  static void _trackCategory(String category, bool on) => Analytics.track(
    AnalyticsEvent.notificationCategoryToggled,
    props: <String, Object?>{'category': category, 'enabled': on},
  );

  Future<void> setQuietStart(int minutes) =>
      _update(state.prefs.copyWith(quietStartMinutes: minutes));

  Future<void> setQuietEnd(int minutes) =>
      _update(state.prefs.copyWith(quietEndMinutes: minutes));

  Future<void> _update(NotificationPrefs next) async {
    emit(state.copyWith(prefs: next));
    try {
      await _repository.save(next);
    } catch (error) {
      debugPrint('NotificationPrefsCubit: save failed: $error');
    }
  }
}
