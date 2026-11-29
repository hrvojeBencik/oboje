import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/domain/repositories/events_repository.dart';
import 'package:oboje_app/features/calendar/presentation/widgets/add_event_sheet.dart';
import 'package:oboje_app/shared/widgets/app_button.dart';
import 'package:oboje_app/shared/widgets/app_segmented_control.dart';

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
    // Pin the clock to today at 10:17, so "next full hour" never rolls
    // past midnight (these tests failed when run after 22:00).
    final DateTime now = DateTime.now();
    getIt
      ..unregister<Clock>()
      ..registerSingleton<Clock>(
        FixedClock(DateTime(now.year, now.month, now.day, 10, 17)),
      );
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

  Future<void> pumpSheetOpener(
    WidgetTester tester, {
    Event? editing,
    DateTime? initialDay,
    Size size = const Size(393, 852),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showAddEventSheet(
                  context,
                  editing: editing,
                  initialDay: initialDay,
                ),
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

  Future<List<Event>> allEvents(WidgetTester tester) async {
    List<Event> events = const <Event>[];
    await tester.runAsync(() async {
      events = await getIt<EventsRepository>().watchAll().first;
    });
    return events;
  }

  String summaryText(WidgetTester tester) => tester
      .widget<Text>(
        find.descendant(
          of: find.byKey(const Key('event-when-line')),
          matching: find.byType(Text),
        ),
      )
      .data!;

  bool saveEnabled(WidgetTester tester, String label) =>
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, label))
          .onPressed !=
      null;

  Future<void> tapChip(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pump();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Future<void> enterTitle(WidgetTester tester, String title) async {
    await tester.enterText(find.byKey(const Key('event-title-field')), title);
    await tester.pump();
  }

  testWidgets('defaults: today, next full hour, one hour; title focused', (
    tester,
  ) async {
    await pumpSheetOpener(tester);

    final EditableText field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('event-title-field')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.focusNode.hasFocus, isTrue);
    expect(find.text("What's happening?"), findsOneWidget);
    expect(summaryText(tester), matches(r'^Today · \d\d:00 – \d\d:00$'));
    expect(find.text('Repeat'), findsOneWidget);
    expect(find.text('Reminder'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('defaults to the selected calendar day', (tester) async {
    final DateTime day = DateTime.now().add(const Duration(days: 20));
    await pumpSheetOpener(tester, initialDay: day);

    expect(
      summaryText(tester),
      startsWith(DateFormat('EEE d MMM').format(day)),
    );

    await disposeTree(tester);
  });

  testWidgets('the title is required to add the event', (tester) async {
    await pumpSheetOpener(tester);

    expect(saveEnabled(tester, 'Add event'), isFalse);
    await enterTitle(tester, '   ');
    expect(saveEnabled(tester, 'Add event'), isFalse);
    await enterTitle(tester, 'Board games');
    expect(saveEnabled(tester, 'Add event'), isTrue);

    await tester.tap(find.text('Add event'));
    await tester.pumpAndSettle();

    final List<Event> events = await allEvents(tester);
    expect(events.single.title, 'Board games');
    expect(
      events.single.endsAt!.difference(events.single.startsAt),
      const Duration(hours: 1),
    );
    expect(find.byKey(const Key('event-title-field')), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('date quick picks apply and close the sheet', (tester) async {
    await pumpSheetOpener(tester);

    await tapChip(tester, 'dateChip');
    await tapChip(tester, 'date-quick-Tomorrow');

    expect(summaryText(tester), startsWith('Tomorrow · '));

    await disposeTree(tester);
  });

  testWidgets('time sheet: duration quick picks, no end, all-day toggle', (
    tester,
  ) async {
    await pumpSheetOpener(tester);

    await tapChip(tester, 'timeChip');
    await tapChip(tester, 'duration-120');
    final RegExpMatch m = RegExp(r'^Today · (\d\d):00 – (\d\d):00$')
        .firstMatch(summaryText(tester))!;
    expect((int.parse(m[2]!) - int.parse(m[1]!)) % 24, 2);

    await tapChip(tester, 'duration-none');
    expect(summaryText(tester), matches(r'^Today · \d\d:00$'));

    await tapChip(tester, 'all-day-toggle');
    expect(summaryText(tester), 'Today · All day');
    expect(find.byKey(const Key('last-day')), findsOneWidget);

    await tapChip(tester, 'all-day-toggle');
    expect(find.byKey(const Key('last-day')), findsNothing);
    expect(summaryText(tester), matches(r'^Today · \d\d:00 – \d\d:00$'));

    await disposeTree(tester);
  });

  testWidgets('repeat with until is saved', (tester) async {
    await pumpSheetOpener(tester);
    await enterTitle(tester, 'Gym');

    await tapChip(tester, 'repeatChip');
    expect(find.byKey(const Key('until-toggle')), findsNothing);
    await tapChip(tester, 'repeat-weekly');
    expect(find.byKey(const Key('until-date')), findsNothing);
    await tapChip(tester, 'until-toggle');
    expect(find.byKey(const Key('until-date')), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(summaryText(tester), contains('Every week · from '));
    expect(summaryText(tester), contains(' · until '));

    await tester.tap(find.text('Add event'));
    await tester.pumpAndSettle();

    final Event e = (await allEvents(tester)).single;
    expect(e.repeatRule, RepeatRule.weekly);
    expect(e.repeatUntil, isNotNull);

    await disposeTree(tester);
  });

  testWidgets('reminder picker applies and closes; More saves location and '
      'pin', (tester) async {
    await pumpSheetOpener(tester);
    await enterTitle(tester, 'Dinner');

    await tapChip(tester, 'reminderChip');
    await tapChip(tester, 'reminder-h1');
    expect(find.text('1 hour before'), findsOneWidget);

    await tapChip(tester, 'moreChip');
    await tester.enterText(find.byKey(const Key('location-field')), 'Ambar');
    await tapChip(tester, 'pin-toggle');
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Ambar'), findsOneWidget);

    await tester.tap(find.text('Add event'));
    await tester.pumpAndSettle();

    final Event e = (await allEvents(tester)).single;
    expect(e.reminderMinutes, 60);
    expect(e.location, 'Ambar');
    expect(e.isPinned, isTrue);

    await disposeTree(tester);
  });

  Future<Event> seed(
    WidgetTester tester, {
    RepeatRule rule = RepeatRule.never,
  }) async {
    late Event event;
    await tester.runAsync(() async {
      event = await getIt<EventsRepository>().addEvent(
        title: 'Dinner',
        startsAt: DateTime(2031, 3, 20, 19, 30),
        endsAt: DateTime(2031, 3, 20, 21),
        repeatRule: rule,
      );
    });
    return event;
  }

  testWidgets('edit pre-fills, saves changes and does not autofocus', (
    tester,
  ) async {
    final Event event = await seed(tester);
    await pumpSheetOpener(tester, editing: event);

    expect(find.text('Dinner'), findsOneWidget);
    expect(summaryText(tester), 'Thu 20 Mar 2031 · 19:30 – 21:00');
    final EditableText field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('event-title-field')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.focusNode.hasFocus, isFalse);

    await enterTitle(tester, 'Dinner with Ana');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    final Event saved = (await allEvents(tester)).single;
    expect(saved.title, 'Dinner with Ana');

    await disposeTree(tester);
  });

  testWidgets('Together is the default; Just me saves a personal event', (
    tester,
  ) async {
    await pumpSheetOpener(tester);

    expect(find.byKey(const Key('event-audience-control')), findsOneWidget);
    expect(find.text('Together'), findsOneWidget);
    final AppSegmentedControl control = tester.widget(
      find.byType(AppSegmentedControl),
    );
    expect(control.selectedIndex, 0);

    await enterTitle(tester, 'Padel');
    await tester.tap(find.text('Just me'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<AppSegmentedControl>(find.byType(AppSegmentedControl))
          .selectedIndex,
      1,
    );
    await tester.tap(find.text('Add event'));
    await tester.pumpAndSettle();

    final Event saved = (await allEvents(tester)).single;
    expect(saved.isPersonal, isTrue);

    await disposeTree(tester);
  });

  testWidgets('on their own there is no Together / Just me and the event is '
      'saved shared', (tester) async {
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: null,
      currency: 'EUR',
      user1Id: 'u1',
    );
    await pumpSheetOpener(tester);

    expect(find.byKey(const Key('event-audience-control')), findsNothing);
    expect(find.text('Just me'), findsNothing);

    await enterTitle(tester, 'Padel');
    await tester.tap(find.text('Add event'));
    await tester.pumpAndSettle();

    final Event saved = (await allEvents(tester)).single;
    expect(saved.isPersonal, isFalse);

    await disposeTree(tester);
  });

  testWidgets('delete confirms and removes the event', (tester) async {
    final Event event = await seed(tester);
    await pumpSheetOpener(tester, editing: event);

    await tester.tap(find.byKey(const Key('deleteEventButton')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Delete "Dinner"?'), findsOneWidget);
    await tester.tap(find.text('Delete event').last);
    await tester.pumpAndSettle();

    expect(await allEvents(tester), isEmpty);
    expect(find.byKey(const Key('event-title-field')), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('deleting a repeating event uses the whole-series wording', (
    tester,
  ) async {
    final Event event = await seed(tester, rule: RepeatRule.weekly);
    await pumpSheetOpener(tester, editing: event);

    await tester.tap(find.byKey(const Key('deleteEventButton')));
    await tester.pumpAndSettle();
    expect(find.textContaining('all of its repeats'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await allEvents(tester), hasLength(1));

    await disposeTree(tester);
  });

  testWidgets('no overflow at text scale 2 on 360x640', (tester) async {
    await pumpSheetOpener(tester, size: const Size(360, 640), textScale: 2);
    await enterTitle(tester, 'A rather long event title for a small screen');
    expect(tester.takeException(), isNull);

    for (final String chip in <String>[
      'dateChip',
      'timeChip',
      'repeatChip',
      'reminderChip',
      'moreChip',
    ]) {
      await tester.ensureVisible(find.byKey(Key(chip)));
      await tester.tap(find.byKey(Key(chip)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: chip);
      await tester.tapAt(const Offset(180, 20)); // scrim
      await tester.pumpAndSettle();
    }

    await disposeTree(tester);
  });
}
