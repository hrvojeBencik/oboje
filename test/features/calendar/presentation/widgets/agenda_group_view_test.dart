import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/features/calendar/domain/agenda_group.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/presentation/widgets/agenda_group_view.dart';
import 'package:oboje_app/shared/widgets/app_button.dart';
import 'package:oboje_app/shared/widgets/app_confirm_dialog.dart';

import '../../../../shared/widgets/theme_harness.dart';

Event _event(RepeatRule rule) => Event(
  id: 'e1',
  title: 'Yoga',
  startsAt: DateTime(2026, 11, 18, 19, 30),
  repeatRule: rule,
  createdBy: 'u1',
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

  Future<List<String>> pump(WidgetTester tester, RepeatRule rule) async {
    final List<String> deleted = <String>[];
    await pumpThemed(
      tester,
      SizedBox(
        width: 360,
        child: AgendaGroupView(
          group: AgendaGroup(
            section: AgendaSection.thisWeek,
            events: <Event>[_event(rule)],
          ),
          pinnedIds: const <String>{},
          onTap: (_) {},
          onDelete: deleted.add,
        ),
      ),
      brightness: Brightness.light,
    );
    return deleted;
  }

  Future<void> swipe(WidgetTester tester) async {
    await tester.drag(find.text('Yoga'), const Offset(-400, 0));
    await tester.pumpAndSettle();
  }

  testWidgets('a partner personal event cannot be swiped away, mine can', (
    WidgetTester tester,
  ) async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    getIt.registerSingleton<AppDatabase>(db);
    final List<String> deleted = <String>[];
    await pumpThemed(
      tester,
      SizedBox(
        width: 360,
        child: AgendaGroupView(
          group: AgendaGroup(
            section: AgendaSection.thisWeek,
            events: <Event>[
              _event(RepeatRule.never).copyWith(
                id: 'theirs',
                title: 'Dentist',
                createdBy: 'u2',
                isPersonal: true,
              ),
              _event(RepeatRule.never)
                  .copyWith(id: 'mine', title: 'Run', isPersonal: true),
            ],
          ),
          pinnedIds: const <String>{},
          onTap: (_) {},
          onDelete: deleted.add,
        ),
      ),
      brightness: Brightness.light,
    );
    await tester.drag(find.text('Dentist'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(deleted, isEmpty);
    await tester.drag(find.text('Run'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(deleted, <String>['mine']);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets(
    'partner repeating personal occurrences render without duplicate keys',
    (WidgetTester tester) async {
      final AppDatabase db = AppDatabase.forTesting();
      addTearDown(db.close);
      getIt.registerSingleton<AppDatabase>(db);
      final Event base = _event(RepeatRule.daily).copyWith(
        id: 'partner-repeat',
        title: 'Physio',
        createdBy: 'u2',
        isPersonal: true,
      );
      await pumpThemed(
        tester,
        SizedBox(
          width: 360,
          child: AgendaGroupView(
            group: AgendaGroup(
              section: AgendaSection.thisWeek,
              events: <Event>[
                base,
                base.copyWith(
                  startsAt: base.startsAt.add(const Duration(days: 1)),
                ),
              ],
            ),
            pinnedIds: const <String>{},
            onTap: (_) {},
            onDelete: (_) {},
          ),
        ),
        brightness: Brightness.light,
      );
      expect(find.text('Physio'), findsNWidgets(2));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );

  testWidgets('swiping a one-off deletes straight away, no dialog', (
    WidgetTester tester,
  ) async {
    final List<String> deleted = await pump(tester, RepeatRule.never);
    await swipe(tester);
    expect(find.byType(AppConfirmDialog), findsNothing);
    expect(deleted, <String>['e1']);
  });

  testWidgets('swiping a repeating row asks first; cancel keeps the series', (
    WidgetTester tester,
  ) async {
    final List<String> deleted = await pump(tester, RepeatRule.weekly);
    await swipe(tester);
    expect(find.byType(AppConfirmDialog), findsOneWidget);
    expect(find.textContaining('all of its repeats'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(deleted, isEmpty);
    expect(find.text('Yoga'), findsOneWidget);
  });

  testWidgets('confirming deletes the whole series', (
    WidgetTester tester,
  ) async {
    final List<String> deleted = await pump(tester, RepeatRule.weekly);
    await swipe(tester);
    await tester.tap(find.widgetWithText(AppButton, 'Delete event'));
    await tester.pumpAndSettle();
    expect(deleted, <String>['e1']);
  });
}
