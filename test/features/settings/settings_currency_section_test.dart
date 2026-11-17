import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/currency_scope.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/testing/fake_partnership_repository.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/core/util/money.dart';
import 'package:twogether_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:twogether_app/features/settings/presentation/widgets/settings_currency_section.dart';

import '../../support/haptics_recorder.dart';

class _Amount extends StatelessWidget {
  const _Amount();

  @override
  Widget build(BuildContext context) => Text(
    formatMoney(1250, currency: context.partnershipCurrency),
    key: const Key('amount'),
  );
}

void main() {
  late FakePartnershipRepository repository;
  late CurrentPartnership current;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    repository = getIt<PartnershipRepository>() as FakePartnershipRepository;
    await repository.join('ABC123');
    current = getIt<CurrentPartnership>()
      ..set(
        partnershipId: 'test-partnership',
        userId: 'test-user',
        partnerId: 'other-user',
        currency: 'EUR',
      );
  });

  tearDown(() => getIt.reset());

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CurrencyScope(
          child: Scaffold(
            body: Column(
              children: [
                _Amount(),
                SettingsCurrencySection(currency: 'EUR'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> pickUsd(WidgetTester tester) async {
    await tester.tap(find.text('Currency'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('USD').last);
    await tester.pumpAndSettle();
  }

  testWidgets('an amount re-renders in the new currency without a restart', (
    tester,
  ) async {
    await pump(tester);
    expect(
      tester.widget<Text>(find.byKey(const Key('amount'))).data,
      contains('€'),
    );

    current.updateCurrency('USD');
    await tester.pump();

    expect(
      tester.widget<Text>(find.byKey(const Key('amount'))).data,
      contains(r'$'),
    );
  });

  testWidgets('cancel in the confirm dialog keeps the old currency', (
    tester,
  ) async {
    await pump(tester);
    await pickUsd(tester);

    expect(find.text('Change currency to USD?'), findsOneWidget);
    expect(
      find.text(
        'Both of you will see amounts in US Dollar. Existing amounts are not converted.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(repository.setCurrencyCalls, isEmpty);
    expect(current.currency, 'EUR');
  });

  testWidgets('confirming changes the currency and plays the success haptic', (
    tester,
  ) async {
    final List<String> haptics = recordHaptics(tester);
    await pump(tester);
    await pickUsd(tester);
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();

    expect(repository.setCurrencyCalls, ['USD']);
    expect(current.currency, 'USD');
    expect(
      tester.widget<Text>(find.byKey(const Key('amount'))).data,
      contains(r'$'),
    );
    expect(haptics, isNotEmpty);
  });
}
