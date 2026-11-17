import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/finance/domain/entities/fund.dart';
import 'package:twogether_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:twogether_app/features/finance/presentation/widgets/fund_emoji.dart';
import 'package:twogether_app/features/finance/presentation/widgets/fund_form_sheet.dart';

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

  Future<void> pumpSheet(WidgetTester tester, {Fund? fund}) async {
    tester.view.physicalSize = const Size(393 * 3, 1800 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(child: FundFormSheet(fund: fund)),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> tapKeys(WidgetTester tester, List<String> keys) async {
    for (final String key in keys) {
      await tester.tap(find.text(key).last);
      await tester.pump();
    }
  }

  Future<List<Fund>> funds(WidgetTester tester) async {
    late List<Fund> result;
    await tester.runAsync(() async {
      result = await getIt<FinanceRepository>().watchFunds().first;
    });
    return result;
  }

  testWidgets('a new fund saves the chosen emoji and goal amount', (
    WidgetTester tester,
  ) async {
    await pumpSheet(tester);
    expect(find.byType(FundEmojiPicker), findsOneWidget);
    expect(fundEmojis, hasLength(24));

    await tester.enterText(find.byType(TextField), 'Lisbon');
    await tester.tap(find.byKey(const Key('fundEmoji-🏖️')));
    await tester.pump();
    await tapKeys(tester, ['3', '0', '0', '0']);
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    final Fund saved = (await funds(tester)).single;
    expect(saved.name, 'Lisbon');
    expect(saved.icon, '🏖️');
    expect(saved.targetAmount, 300000);
    expect(saved.deadline, isNull);
  });

  testWidgets('goal and date are optional: a plain fund saves with none', (
    WidgetTester tester,
  ) async {
    await pumpSheet(tester);
    await tester.enterText(find.byType(TextField), 'Rainy day');
    await tester.pump();
    expect(find.byKey(const Key('fundClearGoal')), findsNothing);
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    final Fund saved = (await funds(tester)).single;
    expect(saved.icon, defaultFundEmoji);
    expect(saved.targetAmount, isNull);
    expect(saved.deadline, isNull);
  });

  testWidgets('Clear removes the goal from an existing fund', (
    WidgetTester tester,
  ) async {
    late Fund existing;
    await tester.runAsync(() async {
      existing = await getIt<FinanceRepository>().createFund(
        name: 'Car',
        icon: '🚗',
        targetAmount: 800000,
        deadline: DateTime(2027, 5, 1),
      );
    });
    await pumpSheet(tester, fund: existing);
    expect(find.textContaining('By 1 May 2027'), findsOneWidget);

    await tester.tap(find.byKey(const Key('fundClearGoal')));
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    final Fund saved = (await funds(tester)).single;
    expect(saved.targetAmount, isNull);
    expect(saved.deadline, isNull);
    expect(saved.icon, '🚗');
  });
}
