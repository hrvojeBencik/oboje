import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/testing/fake_device_calendar_prefs_store.dart';
import 'package:twogether_app/core/testing/fake_device_calendar_source.dart';
import 'package:twogether_app/core/notifications/notification_gateway.dart';
import 'package:twogether_app/core/testing/fake_notification_gateway.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/calendar/data/device_calendar_prefs_store.dart';
import 'package:twogether_app/features/calendar/data/reminder_scheduler.dart';
import 'package:twogether_app/features/calendar/domain/device_calendar_source.dart';
import 'package:twogether_app/features/calendar/domain/repositories/events_repository.dart';
import 'package:twogether_app/features/calendar/presentation/screens/calendar_screen.dart';
import 'package:twogether_app/shared/widgets/app_swipe_to_delete.dart';

void main() {
  late FakeDeviceCalendarSource source;
  late DateTime now;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
    now = DateTime.now();
    source = getIt<DeviceCalendarSource>() as FakeDeviceCalendarSource;
    source
      ..currentAccess = DeviceCalendarAccess.granted
      ..phoneCalendars = const [
        DeviceCalendarInfo(id: 'work', name: 'Work', colorValue: 0xFF3366CC),
      ]
      ..phoneEvents = [
        DeviceEvent(
          id: 'holiday',
          calendarId: 'work',
          calendarName: 'Work',
          title: 'Phone holiday',
          start: DateTime(now.year, now.month, now.day),
          end: DateTime(now.year, now.month, now.day + 1),
          allDay: true,
          colorValue: 0xFF3366CC,
        ),
        DeviceEvent(
          id: 'dentist',
          calendarId: 'work',
          calendarName: 'Work',
          title: 'Phone dentist',
          start: DateTime(now.year, now.month, now.day + 1, 10),
          end: DateTime(now.year, now.month, now.day + 1, 11),
          colorValue: 0xFF3366CC,
        ),
      ];
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> pumpCalendar(WidgetTester tester) async {
    tester.view.physicalSize = const Size(393 * 3, 1400 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CalendarScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  void switchOn() {
    (getIt<DeviceCalendarPrefsStore>() as FakeDeviceCalendarPrefsStore).saved =
        const DeviceCalendarPrefs(enabled: true, selectedIds: {'work'});
  }

  testWidgets('opening the calendar never asks for calendar permission', (
    tester,
  ) async {
    source.currentAccess = DeviceCalendarAccess.notAsked;
    await pumpCalendar(tester);

    expect(source.requestCalls, 0);
    expect(source.eventsCalls, 0);
    expect(find.text('Phone holiday'), findsNothing);
    await disposeTree(tester);
  });

  testWidgets('with the feature on, phone events show in the agenda, '
      'distinct and read-only', (tester) async {
    switchOn();
    await pumpCalendar(tester);

    expect(find.text('Phone holiday'), findsOneWidget);
    expect(find.text('Phone dentist'), findsOneWidget);
    expect(find.byKey(const Key('agendaDeviceIcon')), findsNWidgets(2));
    expect(find.byKey(const Key('agendaDeviceBar')), findsNWidgets(2));
    // Calendar name in the caption.
    expect(find.textContaining('Work'), findsWidgets);
    // Announced as coming from the phone.
    expect(
      find.bySemanticsLabel(RegExp('Phone dentist.*From your phone')),
      findsOneWidget,
    );
    // No swipe-to-delete on them.
    expect(find.byType(AppSwipeToDelete), findsNothing);
    expect(source.requestCalls, 0);
    await disposeTree(tester);
  });

  testWidgets('the week strip counts phone events for the day', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    switchOn();
    await pumpCalendar(tester);

    expect(find.bySemanticsLabel(RegExp(r'1 event$')), findsWidgets);
    handle.dispose();
    await disposeTree(tester);
  });

  testWidgets('tapping a phone event opens a read-only sheet with title, '
      'time, calendar and Open in Calendar', (tester) async {
    switchOn();
    await pumpCalendar(tester);

    await tester.tap(find.text('Phone dentist'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('deviceEventTitle')), findsOneWidget);
    expect(find.text('10:00', findRichText: true), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(const Key('deviceEventWhen'))).data,
      contains('10:00 – 11:00'),
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('deviceEventCalendar'))).data,
      'Work',
    );
    expect(find.text('Open in Calendar'), findsOneWidget);
    // Nothing to edit or delete.
    expect(find.text('Delete'), findsNothing);
    expect(find.text('Edit'), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);

    await tester.tap(find.byKey(const Key('deviceEventOpen')));
    await tester.pump();
    expect(source.openedEventIds, ['dentist']);
    await disposeTree(tester);
  });

  testWidgets('phone events are never stored, remembered by reminders, or '
      'counted down', (tester) async {
    switchOn();
    await pumpCalendar(tester);
    expect(find.text('Phone dentist'), findsOneWidget);

    // Not in the shared events (so not synced, not on Home's countdown,
    // not pinned).
    final repository = getIt<EventsRepository>();
    final FakeNotificationGateway gateway =
        getIt<NotificationGateway>() as FakeNotificationGateway;
    await tester.runAsync(() async {
      expect(await repository.watchAll().first, isEmpty);
      expect(await repository.watchPinned().first, isEmpty);
      // No reminders are planned for them.
      await getIt<ReminderScheduler>().reschedule();
      expect(gateway.scheduled, isEmpty);
    });
    await disposeTree(tester);
  });
}
