import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/router/app_router.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/finance/domain/entities/fund.dart';
import 'package:twogether_app/features/finance/domain/repositories/finance_repository.dart';

/// A minimal two-route stack (Finance -> FundDetail) so the real
/// `context.router.push(FundDetailRoute(...))` in `FinanceFundsView`
/// (../../../presentation/widgets/finance_funds_view.dart) can be
/// exercised without booting all of `AppRouter`'s splash/session/shell
/// routes — mirrors `_TestRouter` in
/// `../../../../lists/presentation/screens/list_detail_screen_test.dart`.
class _TestRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: FinanceRoute.page, initial: true),
    AutoRoute(page: FundDetailRoute.page),
  ];
}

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

  testWidgets('tapping a fund card pushes FundDetailScreen', (tester) async {
    final FinanceRepository repository = getIt<FinanceRepository>();
    late Fund fund;
    await tester.runAsync(() async {
      fund = await repository.createFund(name: 'Italy trip', icon: '✈️');
    });

    final _TestRouter router = _TestRouter();
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router.config(),
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();

    // Land on the Funds segment.
    await tester.tap(find.text('Funds'));
    await tester.pumpAndSettle();

    expect(find.text(fund.name), findsOneWidget);

    await tester.tap(find.text(fund.name));
    await tester.pumpAndSettle();

    // Fund detail screen shows a Deposit/Withdraw pair that the Funds
    // list itself never renders — unambiguous evidence of navigation.
    expect(find.text('Deposit'), findsOneWidget);
    expect(find.text('Withdraw'), findsOneWidget);

    await disposeTree(tester);
  });
}
