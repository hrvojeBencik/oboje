import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Phone events are read-only and private: they must never be stored,
/// synced, reminded or counted down. The code paths that do those things
/// must not even know about them, and nothing asks for the permission at
/// startup.
void main() {
  String read(String path) => File(path).readAsStringSync();

  test('reminders, Home countdown, sync and the database never mention '
      'phone events', () {
    final List<String> files = <String>[
      'lib/features/calendar/data/reminder_scheduler.dart',
      'lib/features/calendar/data/repositories/drift_events_repository.dart',
      'lib/features/calendar/domain/repositories/events_repository.dart',
      'lib/features/home/presentation/bloc/home_cubit.dart',
      'lib/core/db/app_database.dart',
      'lib/core/sync/sync_engine.dart',
      'lib/core/sync/sync_engine_remote.dart',
    ];
    for (final String path in files) {
      final String code = read(path);
      expect(code, isNot(contains('device_calendar')), reason: path);
      expect(code, isNot(contains('DeviceEvent')), reason: path);
      expect(code, isNot(contains('device_events')), reason: path);
    }
  });

  test('the app entry point never starts the phone calendar feature', () {
    final String main = read('lib/main.dart');
    expect(main, isNot(contains('DeviceCalendar')));
    expect(main, isNot(contains('device_calendar')));
  });
}
