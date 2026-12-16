import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/calendar/domain/repositories/events_repository.dart';
import 'package:oboje_app/features/calendar/presentation/screens/calendar_screen.dart';

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  // See `lists_screen_test.dart` for why the tree is disposed explicitly
  // (drift's own cleanup `Timer` on stream cancellation).
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  // `AddEventSheet` (title, date/time, all-day, location, reminder chips
  // and pin toggle) is taller than flutter_test's default 800x600
  // surface, which leaves Save off-screen — `tester.tap` on an
  // off-screen widget silently misses. See
  // `add_transaction_sheet_test.dart`'s identical `useTallSurface`.
  void useTallSurface(WidgetTester tester) {
    final Size originalSize = tester.view.physicalSize;
    final double originalRatio = tester.view.devicePixelRatio;
    tester.view.physicalSize = const Size(393 * 3, 1400 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.physicalSize = originalSize;
      tester.view.devicePixelRatio = originalRatio;
      tester.view.reset();
    });
  }

  Future<void> pumpCalendar(WidgetTester tester) async {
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

  testWidgets('empty state offers New event', (tester) async {
    await pumpCalendar(tester);

    expect(find.text('Nothing planned'), findsOneWidget);
    expect(find.text('New event'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('groups seeded events into TODAY / THIS WEEK / LATER sections', (
    tester,
  ) async {
    final EventsRepository repository = getIt<EventsRepository>();
    final DateTime now = DateTime.now();
    await tester.runAsync(() async {
      await repository.addEvent(title: 'Groceries run', startsAt: now);
      await repository.addEvent(
        title: "Dinner at Ana's",
        startsAt: now.add(const Duration(days: 3)),
      );
      await repository.addEvent(
        title: 'Flight to Rome',
        startsAt: now.add(const Duration(days: 30)),
      );
    });

    await pumpCalendar(tester);

    expect(find.text('TODAY'), findsOneWidget);
    expect(find.text('THIS WEEK'), findsOneWidget);
    expect(find.text('LATER'), findsOneWidget);
    expect(find.text('Groceries run'), findsOneWidget);
    expect(find.text("Dinner at Ana's"), findsOneWidget);
    expect(find.text('Flight to Rome'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('adding an event via + shows a new row', (tester) async {
    useTallSurface(tester);
    await pumpCalendar(tester);

    // The header plus (the empty state's button carries one too).
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Board games night');
    await tester.tap(find.text('Add event'));
    await tester.pumpAndSettle();

    expect(find.text('Board games night'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('the sync button opens the phone calendar settings, with '
      'both the calendars to show and "Add Oboje events"', (tester) async {
    useTallSurface(tester);
    await pumpCalendar(tester);

    expect(find.byKey(const Key('calendarSyncButton')), findsOneWidget);
    expect(find.byIcon(Icons.sync_disabled), findsOneWidget);
    await tester.tap(find.byKey(const Key('calendarSyncButton')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('phoneCalendarsSheet')), findsOneWidget);
    expect(find.text('Calendar sync'), findsOneWidget);
    expect(
      find.byKey(const Key('settingsPhoneCalendarsSwitch')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('phoneExportSwitch')), findsOneWidget);

    await disposeTree(tester);
  });

  Key dayKey(DateTime d) => Key('weekStripDay-${d.year}-${d.month}-${d.day}');

  testWidgets('month toggle expands the strip; tapping a day filters the '
      'agenda to it; Today resets', (tester) async {
    useTallSurface(tester);
    final EventsRepository repository = getIt<EventsRepository>();
    final DateTime now = DateTime.now();
    final DateTime tomorrow = DateTime(now.year, now.month, now.day + 1, 10);
    await tester.runAsync(() async {
      await repository.addEvent(
        title: 'Dentist',
        startsAt: tomorrow,
        endsAt: tomorrow.add(const Duration(minutes: 90)),
      );
      await repository.addEvent(title: 'Soon', startsAt: now);
    });
    await pumpCalendar(tester);

    expect(find.byKey(const Key('weekStripBody')), findsOneWidget);
    final double week = tester
        .getSize(find.byKey(const Key('weekStripBody')))
        .height;
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byKey(const Key('weekStripBody'))).height,
      week * 6,
    );

    await tester.tap(find.byKey(dayKey(tomorrow)));
    await tester.pumpAndSettle();
    expect(find.text('Dentist'), findsOneWidget);
    expect(find.text('Soon'), findsNothing);
    expect(find.textContaining('10:00 – 11:30'), findsOneWidget);
    expect(
      find.textContaining(RegExp(r'^[A-Z]+ \d+ [A-Z]+ · 1$')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('calendarTodayButton')));
    await tester.pumpAndSettle();
    expect(find.text('Soon'), findsOneWidget);
    expect(find.text('TODAY'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('a day with no events says so', (tester) async {
    useTallSurface(tester);
    final EventsRepository repository = getIt<EventsRepository>();
    await tester.runAsync(() async {
      await repository.addEvent(title: 'Soon', startsAt: DateTime.now());
    });
    await pumpCalendar(tester);
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    final DateTime now = DateTime.now();
    await tester.tap(
      find.byKey(dayKey(DateTime(now.year, now.month, now.day + 2))),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nothing planned this day'), findsOneWidget);

    await disposeTree(tester);
  });
}
