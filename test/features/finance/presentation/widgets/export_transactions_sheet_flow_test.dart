import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/share/file_sharer.dart';
import 'package:oboje_app/core/testing/fake_file_sharer.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/data/export_transactions_service.dart';
import 'package:oboje_app/features/finance/presentation/screens/spending_overview_screen.dart';

import '../../../../support/plus_test_support.dart';

void main() {
  late List<({String type, Map<String, Object?>? props, num? value})> events;
  late FakeFileSharer sharer;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
    sharer = getIt<FileSharer>() as FakeFileSharer;
    events = <({String type, Map<String, Object?>? props, num? value})>[];
    Analytics.debugRecorder = events.add;
  });

  tearDown(() async {
    Analytics.debugRecorder = null;
    await getIt<ExportTransactionsService>().pruneTempExports();
    await getIt.reset();
  });

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<void> pumpOverview(WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SpendingOverviewScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('overviewExportButton')));
    await tester.pumpAndSettle();
  }

  /// Taps a range and waits for the real file work behind it.
  Future<void> pick(WidgetTester tester, String range) async {
    final int before = sharer.shared.length;
    await tester.tap(find.byKey(Key('exportRange_$range')));
    await tester.pump();
    for (int i = 0; i < 100 && sharer.shared.length == before; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
    }
    await tester.pumpAndSettle();
  }

  List<Object?> finished(String key) => <Object?>[
    for (final e in events)
      if (e.type == AnalyticsEvent.exportFinished) e.props?[key],
  ];

  testWidgets('the header shows both the receipts and the export action', (
    tester,
  ) async {
    usePlus(plus: true);
    await pumpOverview(tester);
    expect(find.byKey(const Key('overviewReceiptsButton')), findsOneWidget);
    expect(find.byKey(const Key('overviewExportButton')), findsOneWidget);
    expect(find.byTooltip('Export transactions'), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('without Plus the export icon opens the paywall, not the sheet', (
    tester,
  ) async {
    usePlus(plus: false);
    await pumpOverview(tester);
    await openSheet(tester);

    expect(find.byKey(const Key('plusHeroTitle')), findsOneWidget);
    expect(find.byKey(const Key('exportRange_month')), findsNothing);
    expect(sharer.shared, isEmpty);
    expect(
      events.where((e) => e.type == AnalyticsEvent.exportStarted),
      isEmpty,
    );
    await tester.tap(find.byKey(const Key('plusCloseButton')));
    await tester.pumpAndSettle();
    await disposeTree(tester);
  });

  testWidgets('each option exports its own range and closes the sheet when '
      'shared', (tester) async {
    usePlus(plus: true);
    await pumpOverview(tester);

    for (final String range in <String>['month', 'quarter', 'year', 'all']) {
      await openSheet(tester);
      await pick(tester, range);
      expect(find.byKey(const Key('exportRange_month')), findsNothing);
    }

    expect(
      <Object?>[
        for (final e in events)
          if (e.type == AnalyticsEvent.exportStarted) e.props?['range'],
      ],
      <Object?>['month', 'quarter', 'year', 'all'],
    );
    expect(finished('outcome'), everyElement('shared'));
    expect(finished('rows'), everyElement('0'));
    expect(sharer.shared, hasLength(4));
    await disposeTree(tester);
  });

  testWidgets('cancelling the share sheet closes ours quietly and tracks '
      'cancelled', (tester) async {
    usePlus(plus: true);
    sharer.nextOutcome = FileShareOutcome.cancelled;
    await pumpOverview(tester);
    await openSheet(tester);
    await pick(tester, 'month');

    expect(find.byKey(const Key('exportRange_month')), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(finished('outcome'), <Object?>['cancelled']);
    await disposeTree(tester);
  });

  testWidgets('a failed export keeps the sheet open with a message and can '
      'be retried', (tester) async {
    usePlus(plus: true);
    sharer.nextOutcome = FileShareOutcome.failed;
    await pumpOverview(tester);
    await openSheet(tester);
    await pick(tester, 'year');

    expect(find.byKey(const Key('exportRange_year')), findsOneWidget);
    expect(
      find.text("Couldn't create the export file. Try again."),
      findsOneWidget,
    );
    expect(finished('outcome'), <Object?>['failed']);

    sharer.nextOutcome = FileShareOutcome.shared;
    await pick(tester, 'year');
    expect(find.byKey(const Key('exportRange_year')), findsNothing);
    expect(finished('outcome'), <Object?>['failed', 'shared']);
    await disposeTree(tester);
  });
}
