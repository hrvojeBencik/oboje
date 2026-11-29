import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/theme.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/presentation/widgets/agenda_event_row.dart';
import 'package:oboje_app/shared/widgets/app_amount_text.dart';
import 'package:oboje_app/shared/widgets/app_countdown_card.dart';

import '../../../../shared/widgets/theme_harness.dart';

Event _event(String createdBy) => Event(
  id: 'e1',
  title: 'Dinner at Noel',
  startsAt: DateTime(2026, 11, 18, 19, 30),
  createdBy: createdBy,
  updatedAt: DateTime(2026, 11, 16),
);

void main() {
  setUp(() {
    if (!getIt.isRegistered<CurrentPartnership>()) {
      getIt.registerSingleton<CurrentPartnership>(CurrentPartnership());
    }
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
    );
  });

  tearDown(() => getIt.reset());

  testBothThemes('owner bar is me or partner; bold body title; pin', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    Color bar() =>
        (tester
                    .widget<Container>(
                      find.byKey(const Key('agendaEventOwnerBar')),
                    )
                    .decoration!
                as BoxDecoration)
            .color!;

    final AppColorTokens c = await pumpThemed(
      tester,
      SizedBox(
        width: 360,
        child: AgendaEventRow(event: _event('u1'), isPinned: false),
      ),
      brightness: brightness,
    );
    expect(bar(), c.me);
    expect(
      tester.getSize(find.byKey(const Key('agendaEventOwnerBar'))).width,
      4,
    );
    final Text title = tester.widget(find.text('Dinner at Noel'));
    expect(title.style!.fontWeight, FontWeight.w700);
    expect(title.style!.fontSize, 15);
    expect(find.textContaining('19:30'), findsOneWidget);
    expect(find.byIcon(Icons.push_pin_outlined), findsNothing);

    await pumpThemed(
      tester,
      SizedBox(
        width: 360,
        child: AgendaEventRow(event: _event('u2'), isPinned: true),
      ),
      brightness: brightness,
    );
    expect(bar(), c.partner);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.push_pin_outlined)).color,
      c.accentText,
    );
  });

  testBothThemes('a personal event is marked "Just you" or by the partner', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    getIt.registerSingleton<AppDatabase>(db);
    await tester.runAsync(
      () => db.partnershipDao.applyRemoteProfile(
        ProfileRow(
          userId: 'u2',
          displayName: 'Mia Horvat',
          updatedAt: DateTime(2026, 1, 1),
        ),
      ),
    );

    Future<void> pumpRow(Event event) => pumpThemed(
      tester,
      SizedBox(
        width: 360,
        child: AgendaEventRow(event: event, isPinned: false),
      ),
      brightness: brightness,
    );

    await pumpRow(_event('u1'));
    expect(find.byKey(const Key('personalEventMarker')), findsNothing);

    await pumpRow(_event('u1').copyWith(isPersonal: true));
    expect(find.text('Just you'), findsOneWidget);

    await pumpRow(_event('u2').copyWith(isPersonal: true));
    await tester.pump();
    expect(find.text('Just Mia'), findsOneWidget);
    // Unmount so Drift's stream cleanup timer fires before the test ends.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testBothThemes('countdown card: surface with title count, or hero', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final DateTime now = DateTime(2026, 11, 15, 12);
    final AppColorTokens c = await pumpThemed(
      tester,
      AppCountdownCard(
        title: 'Anniversary',
        target: DateTime(2026, 11, 27, 12),
        now: now,
        subtitle: 'Fri 27 Nov',
      ),
      brightness: brightness,
    );
    expect(find.text('Pinned'), findsOneWidget);
    AppAmountText count = tester.widget(find.byType(AppAmountText));
    expect(count.text, '12 d');
    expect(count.style!.fontSize, 24);
    expect(tester.widget<Text>(find.text('Anniversary')).style!.color, c.text);

    await pumpThemed(
      tester,
      AppCountdownCard(
        title: 'Anniversary',
        target: DateTime(2026, 11, 16, 12),
        now: now,
        subtitle: 'Mon 16 Nov',
        hero: true,
      ),
      brightness: brightness,
    );
    final Container hero = tester.widget(
      find.byKey(const Key('appCountdownHero')),
    );
    expect((hero.decoration! as BoxDecoration).color, c.hero);
    expect(
      (hero.decoration! as BoxDecoration).borderRadius,
      BorderRadius.circular(AppRadius.radiusLg),
    );
    expect(
      tester.widget<Text>(find.text('Anniversary')).style!.color,
      c.onHero,
    );
  });

  testBothThemes('an unknown creator gets a neutral bar, not the partner one', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      SizedBox(
        width: 360,
        child: AgendaEventRow(event: _event('deleted-user'), isPinned: false),
      ),
      brightness: brightness,
    );
    final Color bar =
        (tester
                    .widget<Container>(
                      find.byKey(const Key('agendaEventOwnerBar')),
                    )
                    .decoration!
                as BoxDecoration)
            .color!;
    expect(bar, c.textMuted);
    expect(bar, isNot(c.partner));
    expect(bar, isNot(c.me));
  });

  testWidgets('captions show the end time, repeat rule and multi-day spans', (
    WidgetTester tester,
  ) async {
    Future<void> show(Event event) => pumpThemed(
      tester,
      SizedBox(
        width: 360,
        child: AgendaEventRow(event: event, isPinned: false),
      ),
      brightness: Brightness.light,
    );
    final DateTime start = DateTime(2026, 11, 18, 10);

    await show(
      _event('u1').copyWith(
        startsAt: start,
        endsAt: DateTime(2026, 11, 18, 11, 30),
        repeatRule: RepeatRule.everyTwoWeeks,
      ),
    );
    expect(find.text('Wed 18 · 10:00 – 11:30 · Every 2 weeks'), findsOneWidget);

    await show(
      _event('u1').copyWith(
        startsAt: DateTime(2026, 11, 18),
        endsAt: DateTime(2026, 11, 20),
        allDay: true,
      ),
    );
    expect(find.text('Wed 18 – Fri 20'), findsOneWidget);

    await show(
      _event('u1').copyWith(
        startsAt: DateTime(2026, 11, 18, 22),
        endsAt: DateTime(2026, 11, 19, 2),
      ),
    );
    expect(find.text('Wed 18 22:00 – Thu 19 02:00'), findsOneWidget);
  });
}
