import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/calendar/domain/entities/event.dart';
import 'package:twogether_app/features/calendar/domain/repositories/events_repository.dart';
import 'package:twogether_app/features/calendar/presentation/screens/event_detail_screen.dart';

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
}
