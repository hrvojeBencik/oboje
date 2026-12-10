import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/domain/repositories/events_repository.dart';
import 'package:oboje_app/features/calendar/presentation/screens/event_detail_screen.dart';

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

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<String> seedEvent(WidgetTester tester) async {
    final EventsRepository repository = getIt<EventsRepository>();
    late Event event;
    await tester.runAsync(() async {
      event = await repository.addEvent(
        title: 'Anniversary dinner',
        startsAt: DateTime.now().add(const Duration(days: 12)),
        location: 'Ambar',
      );
    });
    return event.id;
  }

  Future<void> pumpDetail(WidgetTester tester, String eventId) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: EventDetailScreen(eventId: eventId),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('own personal event: marked "Just you", still editable', (
    tester,
  ) async {
    late Event event;
    await tester.runAsync(() async {
      event = await getIt<EventsRepository>().addEvent(
        title: 'Padel',
        startsAt: DateTime.now().add(const Duration(days: 2)),
        isPersonal: true,
      );
    });
    await pumpDetail(tester, event.id);

    expect(find.text('Just you'), findsOneWidget);
    expect(find.text('Delete event'), findsOneWidget);
    expect(find.byType(Switch), findsOneWidget);
    expect(find.byType(PopupMenuButton<String>), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('partner personal event is read-only and named', (tester) async {
    final CurrentPartnership current = getIt<CurrentPartnership>();
    late Event event;
    await tester.runAsync(() async {
      await getIt<AppDatabase>().partnershipDao.applyRemoteProfile(
        ProfileRow(
          userId: 'u2',
          displayName: 'Mia Horvat',
          updatedAt: DateTime(2026, 1, 1),
        ),
      );
      // Created as the partner.
      current.set(
        partnershipId: 'p1',
        userId: 'u2',
        partnerId: 'u1',
        currency: 'EUR',
      );
      event = await getIt<EventsRepository>().addEvent(
        title: 'Dentist',
        startsAt: DateTime.now().add(const Duration(days: 2)),
        isPersonal: true,
      );
      current.set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    });
    await pumpDetail(tester, event.id);

    expect(find.text('Dentist'), findsOneWidget);
    expect(find.text('Just Mia'), findsOneWidget);
    expect(find.text('Delete event'), findsNothing);
    expect(find.byType(Switch), findsNothing);
    expect(find.byType(PopupMenuButton<String>), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('shows the event title, location and no pinned badge '
      'while unpinned', (tester) async {
    final String id = await seedEvent(tester);
    await pumpDetail(tester, id);

    expect(find.text('Anniversary dinner'), findsOneWidget);
    expect(find.text('Ambar'), findsOneWidget);
    expect(find.textContaining('PINNED'), findsNothing);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

    await disposeTree(tester);
  });

  testWidgets(
    'toggling "Show countdown on Home" pins the event and shows the badge',
    (tester) async {
      final String id = await seedEvent(tester);
      await pumpDetail(tester, id);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
      expect(find.textContaining('PINNED'), findsOneWidget);
      expect(find.textContaining('12 days'), findsOneWidget);

      await disposeTree(tester);
    },
  );

  testWidgets('a repeating event shows its rule and the delete confirm says '
      'the whole series goes', (tester) async {
    late Event event;
    await tester.runAsync(() async {
      event = await getIt<EventsRepository>().addEvent(
        title: 'Gym',
        startsAt: DateTime(2026, 3, 2, 18),
        endsAt: DateTime(2026, 3, 2, 19, 30),
        repeatRule: RepeatRule.weekly,
        repeatUntil: DateTime(2026, 12, 31),
      );
    });
    await pumpDetail(tester, event.id);
    expect(find.text('Weekly until 31 Dec 2026'), findsOneWidget);
    expect(find.text('18:00 – 19:30'), findsOneWidget);

    await tester.ensureVisible(find.text('Delete event'));
    await tester.tap(find.text('Delete event'));
    await tester.pumpAndSettle();
    expect(find.textContaining('all of its repeats'), findsOneWidget);
    expect(find.textContaining('whole series'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets(
    'pinned badge counts calendar days across spring-forward DST (2026-03-29)',
    (tester) async {
      getIt
        ..unregister<Clock>()
        ..registerSingleton<Clock>(FixedClock(DateTime(2026, 3, 28, 12)));
      late Event event;
      await tester.runAsync(() async {
        event = await getIt<EventsRepository>().addEvent(
          title: 'Concert',
          startsAt: DateTime(2026, 3, 30, 10),
          isPinned: true,
        );
      });

      await pumpDetail(tester, event.id);

      expect(find.textContaining('2 days'), findsOneWidget);

      await disposeTree(tester);
    },
  );

  testWidgets(
    'pinned badge for a repeating series counts down to the next occurrence',
    (tester) async {
      getIt
        ..unregister<Clock>()
        ..registerSingleton<Clock>(FixedClock(DateTime(2026, 3, 18, 12)));
      late Event event;
      await tester.runAsync(() async {
        event = await getIt<EventsRepository>().addEvent(
          title: 'Weekly run',
          startsAt: DateTime(2026, 3, 1, 10),
          repeatRule: RepeatRule.weekly,
          isPinned: true,
        );
      });

      await pumpDetail(tester, event.id);

      // Next Sunday after Wed 18 Mar is Sun 22 Mar (4 days away).
      expect(find.textContaining('4 days'), findsOneWidget);

      await disposeTree(tester);
    },
  );

  testWidgets(
    'pinned ongoing multi-day event shows Today instead of negative days',
    (tester) async {
      getIt
        ..unregister<Clock>()
        ..registerSingleton<Clock>(FixedClock(DateTime(2026, 12, 12, 10)));
      late Event event;
      await tester.runAsync(() async {
        event = await getIt<EventsRepository>().addEvent(
          title: 'Ski trip',
          startsAt: DateTime(2026, 12, 10),
          endsAt: DateTime(2026, 12, 14),
          allDay: true,
          isPinned: true,
        );
      });

      await pumpDetail(tester, event.id);

      expect(find.text('PINNED · Today'), findsOneWidget);
      expect(find.textContaining('-'), findsNothing);

      await disposeTree(tester);
    },
  );

  testWidgets(
    'pinned event happening today shows Today instead of 0 days',
    (tester) async {
      getIt
        ..unregister<Clock>()
        ..registerSingleton<Clock>(FixedClock(DateTime(2026, 12, 12, 10)));
      late Event event;
      await tester.runAsync(() async {
        event = await getIt<EventsRepository>().addEvent(
          title: 'Dinner',
          startsAt: DateTime(2026, 12, 12, 19),
          isPinned: true,
        );
      });

      await pumpDetail(tester, event.id);

      expect(find.text('PINNED · Today'), findsOneWidget);
      expect(find.textContaining('0 days'), findsNothing);

      await disposeTree(tester);
    },
  );

  testWidgets(
    'past pinned event hides the countdown badge',
    (tester) async {
      getIt
        ..unregister<Clock>()
        ..registerSingleton<Clock>(FixedClock(DateTime(2026, 12, 12, 10)));
      late Event event;
      await tester.runAsync(() async {
        event = await getIt<EventsRepository>().addEvent(
          title: 'Old party',
          startsAt: DateTime(2026, 12, 5, 19),
          isPinned: true,
        );
      });

      await pumpDetail(tester, event.id);

      expect(find.textContaining('PINNED'), findsNothing);

      await disposeTree(tester);
    },
  );
}
