import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/prefs/checkin_prefs_store.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/l10n/locale_cubit.dart';
import 'package:oboje_app/core/testing/fake_locale_store.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_notification_gateway.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/checkin/data/weekly_checkin_scheduler.dart';
import 'package:oboje_app/features/checkin/domain/checkin_notification.dart';

void main() {
  late FakeNotificationGateway gateway;
  late MemoryCheckinPrefsStore prefs;
  late CurrentPartnership current;
  late WeeklyCheckinScheduler scheduler;

  // Thursday 2026-12-03.
  final DateTime now = DateTime(2026, 12, 3, 9);

  void join({String? partner = 'u2'}) => current.set(
    partnershipId: 'p1',
    userId: 'u1',
    partnerId: partner,
    currency: 'EUR',
  );

  setUp(() {
    gateway = FakeNotificationGateway();
    prefs = MemoryCheckinPrefsStore();
    current = CurrentPartnership();
    scheduler = WeeklyCheckinScheduler(
      gateway,
      prefs,
      FixedClock(now),
      current,
      LocaleCubit(FakeLocaleStore()),
    );
  });

  tearDown(() => scheduler.stop());

  test(
    'schedules the next four Sundays at 19:00 with the check-in payload',
    () async {
      join();
      await scheduler.reschedule();

      expect(gateway.scheduled.map((s) => s.at), [
        DateTime(2026, 12, 6, 19),
        DateTime(2026, 12, 13, 19),
        DateTime(2026, 12, 20, 19),
        DateTime(2026, 12, 27, 19),
      ]);
      expect(
        gateway.scheduled.every((s) => isCheckinNotificationId(s.id)),
        isTrue,
      );
      expect(gateway.scheduled.map((s) => s.id).toSet(), hasLength(4));
      expect(
        gateway.scheduled.every((s) => s.payload == checkinNotificationPayload),
        isTrue,
      );
      expect(gateway.scheduled.first.title, 'Your week together is ready');
      // Never asks for permission by itself.
      expect(gateway.requestPermissionCallCount, 0);
    },
  );

  test('is idempotent', () async {
    join();
    await scheduler.reschedule();
    await scheduler.reschedule();
    await Future.wait([scheduler.reschedule(), scheduler.reschedule()]);
    expect(gateway.scheduled, hasLength(4));
  });

  test('uses solo wording without a partner', () async {
    join(partner: null);
    await scheduler.reschedule();
    expect(gateway.scheduled.first.title, 'Your week is ready');
  });

  test('does nothing without a partnership', () async {
    await scheduler.reschedule();
    expect(gateway.scheduled, isEmpty);
  });

  test('switching it off cancels everything, on schedules again and asks permission', () async {
    join();
    await scheduler.reschedule();
    await scheduler.setEnabled(false);
    expect(gateway.scheduled, isEmpty);
    expect(await prefs.notificationEnabled(), isFalse);
    expect(gateway.requestPermissionCallCount, 0);

    await scheduler.setEnabled(true);
    expect(gateway.scheduled, hasLength(4));
    expect(gateway.requestPermissionCallCount, 1);
  });

  test('does not touch event reminders when cancelling', () async {
    join();
    await gateway.schedule(
      id: 42,
      title: 'Dinner',
      body: 'soon',
      at: DateTime(2026, 12, 4, 18),
      payload: 'event-1',
    );
    await scheduler.reschedule();
    await scheduler.setEnabled(false);
    expect(gateway.scheduled.map((s) => s.id), [42]);
  });

  test(
    'a finished week skips its Sunday reminder and marks the week',
    () async {
      join();
      await scheduler.reschedule();
      final int before = scheduler.doneChanges.value;

      await scheduler.weekDone('2026-11-30', askPermission: true);

      expect(await prefs.doneWeekKey(), '2026-11-30');
      expect(scheduler.doneChanges.value, before + 1);
      expect(gateway.requestPermissionCallCount, 1);
      expect(gateway.scheduled.map((s) => s.at), [
        DateTime(2026, 12, 13, 19),
        DateTime(2026, 12, 20, 19),
        DateTime(2026, 12, 27, 19),
      ]);
    },
  );

  test('a dismissed card does not ask for permission', () async {
    join();
    await scheduler.weekDone('2026-11-30');
    expect(gateway.requestPermissionCallCount, 0);
  });

  test(
    'start() re-plans when the partnership appears or the partner joins',
    () async {
      scheduler.start();
      await Future<void>.delayed(Duration.zero);
      expect(gateway.scheduled, isEmpty);

      join(partner: null);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(gateway.scheduled.first.title, 'Your week is ready');

      join();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(gateway.scheduled.first.title, 'Your week together is ready');

      current.clear();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(gateway.scheduled, isEmpty);
    },
  );

  test(
    'is written in the language chosen in Settings, before any frame',
    () async {
      final LocaleCubit locale = LocaleCubit(FakeLocaleStore());
      await locale.select(const Locale('hr'));
      join();
      await WeeklyCheckinScheduler(
        gateway,
        prefs,
        FixedClock(now),
        current,
        locale,
      ).reschedule();
      expect(
        gateway.scheduled.first.title,
        lookupAppLocalizations(const Locale('hr')).checkinNotificationTitle,
      );
    },
  );
}
