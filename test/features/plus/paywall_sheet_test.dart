import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/features/plus/presentation/plus_gate.dart';
import 'package:oboje_app/features/plus/presentation/widgets/plus_benefit_list.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/links/link_opener.dart';
import 'package:oboje_app/core/plus/noop_purchase_service.dart';
import 'package:oboje_app/core/plus/plus_feature.dart';
import 'package:oboje_app/core/plus/purchase_service.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/plus/presentation/bloc/paywall_cubit.dart';
import 'package:oboje_app/features/plus/presentation/widgets/plus_paywall_sheet.dart';

class _FakeStore implements PurchaseService {
  _FakeStore({
    this.restoreOutcome = PurchaseOutcome.success,
    this.purchaseOutcome = PurchaseOutcome.success,
  });

  final PurchaseOutcome restoreOutcome;
  final PurchaseOutcome purchaseOutcome;
  final List<String> purchases = <String>[];
  int restores = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<List<PlusOffering>> offerings() async => const <PlusOffering>[
    PlusOffering(
      productId: PlusProducts.yearly,
      price: '€27.49',
      trialEligible: true,
    ),
    PlusOffering(productId: PlusProducts.monthly, price: '€3.49'),
  ];

  @override
  Future<PurchaseOutcome> purchase(String productId) async {
    purchases.add(productId);
    return purchaseOutcome;
  }

  @override
  Future<PurchaseOutcome> restore() async {
    restores++;
    return restoreOutcome;
  }
}

class _FakeOpener implements LinkOpener {
  final List<Uri> opened = <Uri>[];

  @override
  Future<bool> open(Uri url) async {
    opened.add(url);
    return true;
  }
}

void main() {
  Future<PaywallCubit> pumpPaywall(
    WidgetTester tester, {
    required PurchaseService service,
    PlusFeature? feature,
    LinkOpener? opener,
    bool disableAnimations = false,
  }) async {
    tester.view.physicalSize = const Size(393 * 2, 1000 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final PaywallCubit cubit = PaywallCubit(service, feature: feature);
    addTearDown(cubit.close);
    await cubit.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (BuildContext context, Widget? app) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: disableAnimations),
          child: app!,
        ),
        home: Scaffold(
          body: BlocProvider<PaywallCubit>.value(
            value: cubit,
            child: PlusPaywallSheet(feature: feature, linkOpener: opener),
          ),
        ),
      ),
    );
    return cubit;
  }

  double top(WidgetTester tester, PlusFeature f) =>
      tester.getTopLeft(find.byKey(Key('plusBenefit_${f.name}'))).dy;

  testWidgets('without a store: placeholders, "Coming soon", honest notice', (
    tester,
  ) async {
    await pumpPaywall(tester, service: NoopPurchaseService());
    await tester.pumpAndSettle();

    expect(find.text('Oboje Plus'), findsOneWidget);
    expect(find.text('for both of you'), findsOneWidget);
    expect(find.text('€29.99/year'), findsOneWidget);
    expect(find.text('€3.99/month'), findsOneWidget);
    expect(find.text('Save 37%'), findsOneWidget);
    expect(find.text('One subscription covers both partners'), findsOneWidget);
    for (final PlusFeature f in PlusFeature.values) {
      expect(
        find.byKey(Key('plusBenefit_${f.name}')),
        kUnreleasedPlusFeatures.contains(f) ? findsNothing : findsOneWidget,
      );
    }

    final AppButtonFinder start = AppButtonFinder(
      tester,
      'plusStartTrialButton',
    );
    expect(find.text('Start 7-day free trial'), findsNothing);
    expect(find.text('Coming soon'), findsOneWidget);
    expect(start.enabled, isFalse);

    await tester.tap(find.byKey(const Key('plusRestoreButton')));
    await tester.pumpAndSettle();
    expect(find.text('Purchases are not available yet.'), findsOneWidget);
  });

  testWidgets('the triggering feature is listed first', (tester) async {
    await pumpPaywall(
      tester,
      service: NoopPurchaseService(),
      feature: PlusFeature.widgets,
    );
    await tester.pumpAndSettle();

    final double first = top(tester, PlusFeature.widgets);
    for (final PlusFeature f in PlusFeature.values.where(
      (PlusFeature f) =>
          f != PlusFeature.widgets && !kUnreleasedPlusFeatures.contains(f),
    )) {
      expect(first, lessThan(top(tester, f)), reason: f.name);
    }
  });

  testWidgets('with a store: its prices, yearly preselected, purchase of the '
      'chosen plan closes the sheet', (tester) async {
    final _FakeStore store = _FakeStore();
    final PaywallCubit cubit = await pumpPaywall(tester, service: store);
    await tester.pumpAndSettle();

    expect(find.text('€27.49/year'), findsOneWidget);
    expect(find.text('€3.49/month'), findsOneWidget);
    expect(cubit.state.selected, PlusProducts.yearly);
    expect(find.text('Start 7-day free trial'), findsOneWidget);

    await tester.tap(find.byKey(const Key('plusPlanMonthly')));
    await tester.pumpAndSettle();
    expect(cubit.state.selected, PlusProducts.monthly);
    // No trial for the monthly plan for this buyer: plain "Subscribe".
    expect(find.text('Start 7-day free trial'), findsNothing);
    expect(find.text('Subscribe'), findsOneWidget);
    expect(find.text('Coming soon'), findsNothing);

    await tester.tap(find.byKey(const Key('plusStartTrialButton')));
    await tester.pumpAndSettle();
    expect(store.purchases, <String>[PlusProducts.monthly]);
    expect(cubit.state.purchased, isTrue);
  });

  testWidgets('purchase errors show a calm notice; cancelled is silent', (
    tester,
  ) async {
    const Map<PurchaseOutcome, String?> expected = <PurchaseOutcome, String?>{
      PurchaseOutcome.network:
          'No connection. Check your internet and try '
          'again.',
      PurchaseOutcome.notAllowed:
          'Purchases are not allowed on this device or account.',
      PurchaseOutcome.pending: 'Your purchase is waiting for approval.',
      PurchaseOutcome.failed: 'Something went wrong. Please try again.',
      PurchaseOutcome.cancelled: null,
    };
    for (final MapEntry<PurchaseOutcome, String?> e in expected.entries) {
      final PaywallCubit cubit = await pumpPaywall(
        tester,
        service: _FakeStore(purchaseOutcome: e.key),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('plusStartTrialButton')));
      await tester.pumpAndSettle();
      expect(cubit.state.purchased, isFalse, reason: e.key.name);
      if (e.value == null) {
        expect(find.byKey(const Key('plusNotice')), findsNothing);
      } else {
        expect(find.text(e.value!), findsOneWidget, reason: e.key.name);
      }
    }
  });

  testWidgets('restore reports success and nothing-to-restore', (tester) async {
    final _FakeStore store = _FakeStore();
    await pumpPaywall(tester, service: store);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plusRestoreButton')));
    await tester.pumpAndSettle();
    expect(store.restores, 1);
    expect(find.text('Purchases restored.'), findsOneWidget);

    final _FakeStore empty = _FakeStore(
      restoreOutcome: PurchaseOutcome.nothingToRestore,
    );
    await pumpPaywall(tester, service: empty);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plusRestoreButton')));
    await tester.pumpAndSettle();
    expect(find.text('Nothing to restore.'), findsOneWidget);
  });

  testWidgets('terms and privacy open through the link opener', (tester) async {
    final _FakeOpener opener = _FakeOpener();
    await pumpPaywall(tester, service: NoopPurchaseService(), opener: opener);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('renews automatically until you cancel'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('plusTermsLink')));
    await tester.tap(find.byKey(const Key('plusPrivacyLink')));
    await tester.pump();
    expect(opener.opened.map((Uri u) => u.path), <String>[
      '/terms',
      '/privacy',
    ]);
  });

  group('solo copy', () {
    late CurrentPartnership current;
    setUp(() {
      current = CurrentPartnership();
      getIt.registerSingleton<CurrentPartnership>(current);
    });
    tearDown(() => getIt.reset());

    void setSpace(String? partnerId) => current.set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: partnerId,
      currency: 'EUR',
    );

    testWidgets('solo: subtitle and reassurance speak of a partner joining', (
      tester,
    ) async {
      setSpace(null);
      await pumpPaywall(tester, service: NoopPurchaseService());
      await tester.pumpAndSettle();
      expect(
        find.text('for you, and your partner when they join'),
        findsOneWidget,
      );
      expect(
        find.text('When your partner joins, Plus covers them too'),
        findsOneWidget,
      );
      expect(find.text('for both of you'), findsNothing);
    });

    testWidgets('with a partner: the shared wording', (tester) async {
      setSpace('u2');
      await pumpPaywall(tester, service: NoopPurchaseService());
      await tester.pumpAndSettle();
      expect(find.text('for both of you'), findsOneWidget);
      expect(
        find.text('One subscription covers both partners'),
        findsOneWidget,
      );
    });
  });

  testWidgets('entrance is staggered, and instant with reduced motion', (
    tester,
  ) async {
    await pumpPaywall(tester, service: NoopPurchaseService());
    await tester.pump(const Duration(milliseconds: 16));
    double opacityOf(Key key) {
      final Finder fade = find.ancestor(
        of: find.byKey(key),
        matching: find.byType(FadeTransition),
      );
      return tester.widget<FadeTransition>(fade.first).opacity.value;
    }

    final double early = opacityOf(const Key('plusReassurance'));
    expect(early, lessThan(1));
    await tester.pumpAndSettle();
    expect(opacityOf(const Key('plusReassurance')), 1);

    await pumpPaywall(
      tester,
      service: NoopPurchaseService(),
      disableAnimations: true,
    );
    await tester.pump();
    expect(opacityOf(const Key('plusReassurance')), 1);
    expect(opacityOf(const Key('plusBenefit_photos')), 1);
  });

  group('purchase feature attribution', () {
    late List<AnalyticsRecord> records;

    setUp(() {
      records = <AnalyticsRecord>[];
      Analytics.debugRecorder = records.add;
    });

    tearDown(() {
      Analytics.debugRecorder = null;
    });

    testWidgets(
      'showPlusPaywall forwards feature to purchase_started and purchase_result',
      (tester) async {
        tester.view.physicalSize = const Size(393 * 2, 1000 * 2);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);

        final _FakeStore store = _FakeStore(
          purchaseOutcome: PurchaseOutcome.success,
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (BuildContext context) => TextButton(
                  onPressed: () => showPlusPaywall(
                    context,
                    feature: PlusFeature.scan,
                    purchaseService: store,
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('plusStartTrialButton')));
        await tester.pumpAndSettle();

        expect(
          records
              .singleWhere(
                (AnalyticsRecord r) => r.type == AnalyticsEvent.paywallViewed,
              )
              .props,
          <String, Object?>{'feature': 'scan'},
        );
        expect(
          records
              .singleWhere(
                (AnalyticsRecord r) => r.type == AnalyticsEvent.purchaseStarted,
              )
              .props,
          <String, Object?>{'product': PlusProducts.yearly, 'feature': 'scan'},
        );
        expect(
          records
              .singleWhere(
                (AnalyticsRecord r) => r.type == AnalyticsEvent.purchaseResult,
              )
              .props,
          <String, Object?>{
            'product': PlusProducts.yearly,
            'outcome': 'success',
            'feature': 'scan',
          },
        );
      },
    );

    testWidgets('general open reports feature=none on purchase events', (
      tester,
    ) async {
      final _FakeStore store = _FakeStore(
        purchaseOutcome: PurchaseOutcome.cancelled,
      );
      await pumpPaywall(tester, service: store);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('plusStartTrialButton')));
      await tester.pumpAndSettle();

      expect(
        records
            .singleWhere(
              (AnalyticsRecord r) => r.type == AnalyticsEvent.purchaseStarted,
            )
            .props,
        <String, Object?>{'product': PlusProducts.yearly, 'feature': 'none'},
      );
      expect(
        records
            .singleWhere(
              (AnalyticsRecord r) => r.type == AnalyticsEvent.purchaseResult,
            )
            .props,
        <String, Object?>{
          'product': PlusProducts.yearly,
          'outcome': 'cancelled',
          'feature': 'none',
        },
      );
    });
  });
}

/// Reads whether the [AppButton] under [key] has a tap handler.
class AppButtonFinder {
  AppButtonFinder(this.tester, String key) : _key = Key(key);

  final WidgetTester tester;
  final Key _key;

  bool get enabled {
    final Semantics s = tester.widget<Semantics>(
      find
          .descendant(of: find.byKey(_key), matching: find.byType(Semantics))
          .first,
    );
    return s.properties.enabled ?? false;
  }
}
