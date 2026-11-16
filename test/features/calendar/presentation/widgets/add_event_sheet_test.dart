import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/db/converters.dart' show RepeatRule;
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/calendar/domain/entities/event.dart';
import 'package:twogether_app/features/calendar/domain/repositories/events_repository.dart';
import 'package:twogether_app/features/calendar/presentation/widgets/add_event_sheet.dart';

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

  // See `calendar_screen_test.dart`'s identical `disposeTree`.
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  // `AddEventSheet` is taller than flutter_test's default 800x600
  // surface, which leaves the Save button (and the pin toggle, below
  // the reminder chips) off-screen — `tester.tap` on an off-screen
  // widget silently misses. See `calendar_screen_test.dart`'s identical
  // `useTallSurface`.
  void useTallSurface(WidgetTester tester) {
    final Size originalSize = tester.view.physicalSize;
    final double originalRatio = tester.view.devicePixelRatio;
    tester.view.physicalSize = const Size(393 * 3, 2200 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.physicalSize = originalSize;
      tester.view.devicePixelRatio = originalRatio;
      tester.view.reset();
    });
  }

  Future<void> pumpSheetOpener(WidgetTester tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showAddEventSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('tapping the pin toggle flips it, and Save persists isPinned', (
    tester,
  ) async {
    await pumpSheetOpener(tester);

    await tester.enterText(find.byType(TextField).first, 'Board games');
    await tester.pump();

    final Finder pinSwitch = find.byKey(const Key('pin-toggle'));
    expect(pinSwitch, findsOneWidget);
    expect(tester.widget<Switch>(pinSwitch).value, isFalse);

    await tester.tap(pinSwitch);
    await tester.pump();

    expect(tester.widget<Switch>(pinSwitch).value, isTrue);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    List<Event> pinned = const <Event>[];
    await tester.runAsync(() async {
      pinned = await getIt<EventsRepository>().watchPinned().first;
    });

    expect(pinned, hasLength(1));
    expect(pinned.single.title, 'Board games');
    expect(pinned.single.isPinned, isTrue);

    await disposeTree(tester);
  });

  testWidgets('end defaults to start + 1h and Save persists end and repeat', (
    tester,
  ) async {
    await pumpSheetOpener(tester);
    await tester.enterText(find.byType(TextField).first, 'Gym');
    await tester.pump();

    expect(find.byKey(const Key('end-date')), findsNothing);
    await tester.tap(find.byKey(const Key('end-toggle')));
    await tester.pump();
    expect(find.byKey(const Key('end-date')), findsOneWidget);
    expect(find.byKey(const Key('end-time')), findsOneWidget);
    expect(find.byKey(const Key('until-toggle')), findsNothing);

    await tester.tap(find.text('Weekly'));
    await tester.pump();
    expect(find.byKey(const Key('until-toggle')), findsOneWidget);
    expect(find.byKey(const Key('until-date')), findsNothing);
    await tester.tap(find.byKey(const Key('until-toggle')));
    await tester.pump();
    expect(find.byKey(const Key('until-date')), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    List<Event> events = const <Event>[];
    await tester.runAsync(() async {
      events = await getIt<EventsRepository>().watchAll().first;
    });
    expect(events, hasLength(1));
    final Event e = events.single;
    expect(e.endsAt!.difference(e.startsAt), const Duration(hours: 1));
    expect(e.repeatRule, RepeatRule.weekly);
    expect(e.repeatUntil, isNotNull);

    await disposeTree(tester);
  });

  testWidgets('all-day hides the end time field; turning repeat off hides '
      'until', (tester) async {
    await pumpSheetOpener(tester);
    await tester.tap(find.byKey(const Key('end-toggle')));
    await tester.pump();
    expect(find.byKey(const Key('end-time')), findsOneWidget);

    await tester.tap(find.text('All day'));
    await tester.pump();
    expect(find.byKey(const Key('end-date')), findsOneWidget);
    expect(find.byKey(const Key('end-time')), findsNothing);

    await tester.tap(find.text('Daily'));
    await tester.pump();
    expect(find.byKey(const Key('until-toggle')), findsOneWidget);
    await tester.tap(find.text('Never'));
    await tester.pump();
    expect(find.byKey(const Key('until-toggle')), findsNothing);

    await disposeTree(tester);
  });
}
