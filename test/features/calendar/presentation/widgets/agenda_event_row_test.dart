import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/features/calendar/domain/entities/event.dart';
import 'package:twogether_app/features/calendar/presentation/widgets/agenda_event_row.dart';
import 'package:twogether_app/shared/widgets/app_amount_text.dart';
import 'package:twogether_app/shared/widgets/app_countdown_card.dart';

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
}
