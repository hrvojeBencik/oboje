import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/share/file_sharer.dart';
import 'package:oboje_app/core/testing/fake_file_sharer.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/data/export_transactions_service.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/presentation/screens/spending_overview_screen.dart';
import 'package:oboje_app/features/finance/presentation/widgets/export_transactions_sheet.dart';

import '../../../../support/plus_test_support.dart';

void main() {
  late List<({String type, Map<String, Object?>? props, num? value})> events;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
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

  testWidgets('overview share button exports CSV via fake sharer, retains '
      'file until next prune, and tracks started/finished events', (
    tester,
  ) async {
    usePlus(plus: true);
    await tester.runAsync(() async {
      final FinanceRepository repo = getIt<FinanceRepository>();
      final Category groceries = await repo.addCategory(
        name: 'Groceries',
        icon: 'cart',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
      await repo.addTransaction(
        amount: 4250,
        type: TransactionType.expense,
        categoryId: groceries.id,
        paidBy: Payer.user1,
        occurredOn: DateTime.now(),
        note: 'Supermarket',
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SpendingOverviewScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('overviewExportButton')));
    await tester.pumpAndSettle();

    expect(find.text('Export transactions'), findsOneWidget);
    expect(find.text('This month'), findsOneWidget);
    expect(find.text('Last 3 months'), findsOneWidget);
    expect(find.text('This year'), findsOneWidget);
    expect(find.text('Everything'), findsOneWidget);

    Future<void> waitForShare(int expectedCount) async {
      final FakeFileSharer s = getIt<FileSharer>() as FakeFileSharer;
      for (int i = 0; i < 100 && s.shared.length < expectedCount; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byKey(const Key('exportRange_month')));
    await tester.pump();
    await waitForShare(1);

    final FakeFileSharer sharer = getIt<FileSharer>() as FakeFileSharer;
    expect(sharer.shared, hasLength(1));
    expect(sharer.shared.single.mimeType, 'text/csv');
    expect(sharer.shared.single.path, contains('oboje-expenses-'));
    expect(sharer.shared.single.path, endsWith('.csv'));

    // File stays on disk until next export/prune (Android reads async).
    final File exportedFile = File(sharer.shared.single.path);
    late bool existsAfterShare;
    late List<int> bytes;
    await tester.runAsync(() async {
      existsAfterShare = await exportedFile.exists();
      bytes = await exportedFile.readAsBytes();
    });
    expect(existsAfterShare, isTrue);
    // UTF-8 BOM bytes: EF BB BF.
    expect(bytes.take(3).toList(), equals(<int>[0xEF, 0xBB, 0xBF]));
    final String content = utf8.decode(bytes);
    expect(content, contains('Supermarket'));
    expect(content, contains('42.50'));

    // Failure path shows SnackBar and tracks outcome: failed.
    sharer.nextOutcome = FileShareOutcome.failed;
    await tester.tap(find.byKey(const Key('overviewExportButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exportRange_all')));
    await tester.pump();
    await waitForShare(2);
    // Shown inline in the sheet (a SnackBar would hide behind it).
    expect(
      find.descendant(
        of: find.byType(ExportTransactionsSheet),
        matching: find.byKey(const Key('exportError')),
      ),
      findsOneWidget,
    );
    expect(
      find.text("Couldn't create the export file. Try again."),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsNothing);

    expect(
      events
          .where(
            (e) =>
                e.type == AnalyticsEvent.exportStarted ||
                e.type == AnalyticsEvent.exportFinished,
          )
          .map((e) => <String, Object?>{'type': e.type, 'props': e.props})
          .toList(),
      equals(<Map<String, Object?>>[
        <String, Object?>{
          'type': AnalyticsEvent.exportStarted,
          'props': <String, Object?>{'range': 'month'},
        },
        <String, Object?>{
          'type': AnalyticsEvent.exportFinished,
          'props': <String, Object?>{
            'range': 'month',
            'rows': '1-10',
            'outcome': 'shared',
          },
        },
        <String, Object?>{
          'type': AnalyticsEvent.exportStarted,
          'props': <String, Object?>{'range': 'all'},
        },
        <String, Object?>{
          'type': AnalyticsEvent.exportFinished,
          'props': <String, Object?>{
            'range': 'all',
            'rows': '1-10',
            'outcome': 'failed',
          },
        },
      ]),
    );

    // Pruning deletes the temporary export file.
    late bool existsAfterPrune;
    await tester.runAsync(() async {
      await getIt<ExportTransactionsService>().pruneTempExports();
      existsAfterPrune = await exportedFile.exists();
    });
    expect(existsAfterPrune, isFalse);

    await disposeTree(tester);
  });
}
