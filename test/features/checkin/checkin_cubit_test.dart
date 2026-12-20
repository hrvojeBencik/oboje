import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/prefs/checkin_prefs_store.dart';
import 'package:oboje_app/core/l10n/locale_cubit.dart';
import 'package:oboje_app/core/testing/fake_locale_store.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_notification_gateway.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/checkin/data/weekly_checkin_scheduler.dart';
import 'package:oboje_app/features/checkin/domain/week_inputs_source.dart';
import 'package:oboje_app/features/checkin/domain/week_summary.dart';
import 'package:oboje_app/features/checkin/presentation/bloc/checkin_cubit.dart';

class _FakeSource implements WeekInputsSource {
  _FakeSource(this.handler);

  final Future<WeekInputs> Function(DateTime now) handler;

  @override
  Future<WeekInputs> load(DateTime now) => handler(now);
}

void main() {
  final DateTime sunday = DateTime(2026, 12, 6, 19);
  late FakeNotificationGateway gateway;
  late MemoryCheckinPrefsStore prefs;
  late CurrentPartnership current;
  late WeeklyCheckinScheduler scheduler;

  setUp(() {
    gateway = FakeNotificationGateway();
    prefs = MemoryCheckinPrefsStore();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
      );
    scheduler = WeeklyCheckinScheduler(
      gateway,
      prefs,
      FixedClock(sunday),
      current,
      LocaleCubit(FakeLocaleStore()),
    );
  });

  test(
    'load emits CheckinLoading then CheckinReady with the computed summary',
    () async {
      final CheckinCubit cubit = CheckinCubit(
        _FakeSource(
          (_) async => WeekInputs(
            events: [
              Event(
                id: 'e1',
                title: 'Dinner',
                startsAt: DateTime(2026, 12, 3, 20),
                createdBy: 'u1',
                updatedAt: sunday,
              ),
            ],
            myUserId: 'u1',
            partnerUserId: 'u2',
          ),
        ),
        FixedClock(sunday),
        scheduler,
      );

      expect(cubit.state, isA<CheckinLoading>());
      final List<CheckinState> states = <CheckinState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.load();
      await pumpEventQueue();
      await sub.cancel();

      expect(states, hasLength(2));
      expect(states.first, isA<CheckinLoading>());
      expect(states.last, isA<CheckinReady>());
      final WeekSummary summary = (states.last as CheckinReady).summary;
      expect(summary.week.key, '2026-11-30');
      expect(summary.dateTitles, ['Dinner']);

      await cubit.close();
    },
  );

  test('load emits CheckinFailed when the source throws', () async {
    final CheckinCubit cubit = CheckinCubit(
      _FakeSource((_) async => throw StateError('boom')),
      FixedClock(sunday),
      scheduler,
    );

    await cubit.load();
    expect(cubit.state, isA<CheckinFailed>());

    // Finishing when not ready is a safe no-op.
    await cubit.finish();
    expect(await prefs.doneWeekKey(), isNull);
    expect(gateway.requestPermissionCallCount, 0);

    await cubit.close();
  });

  test('finish records the week as done, requests notification permission, and tracks checkin.completed once', () async {
    final List<AnalyticsRecord> records = <AnalyticsRecord>[];
    Analytics.debugRecorder = records.add;
    addTearDown(() => Analytics.debugRecorder = null);

    final CheckinCubit cubit = CheckinCubit(
      _FakeSource((_) async => const WeekInputs()),
      FixedClock(sunday),
      scheduler,
    );

    await cubit.load();
    await cubit.finish();
    await cubit.finish();

    expect(await prefs.doneWeekKey(), '2026-11-30');
    expect(gateway.requestPermissionCallCount, 1);
    expect(
      records.where(
        (AnalyticsRecord r) => r.type == AnalyticsEvent.checkinCompleted,
      ),
      hasLength(1),
    );

    await cubit.close();
  });
}
