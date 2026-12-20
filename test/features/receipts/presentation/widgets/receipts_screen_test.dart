import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/receipts/presentation/screens/receipts_screen.dart';

import '../../../../support/plus_test_support.dart';

const List<int> _kTestPng = <int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
];

void main() {
  late Directory tempDir;
  late File sampleImage;
  late List<AnalyticsRecord> events;
  final DateTime today = DateTime(2026, 12, 11, 10);

  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt.unregister<Clock>();
    getIt.registerSingleton<Clock>(FixedClock(today));
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
    usePlus(plus: true);
    tempDir = await Directory.systemTemp.createTemp('receipts_screen_test_');
    sampleImage = File('${tempDir.path}/r.png')..writeAsBytesSync(_kTestPng);
    events = <AnalyticsRecord>[];
    Analytics.debugRecorder = events.add;
  });

  tearDown(() async {
    Analytics.debugRecorder = null;
    await getIt.reset();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<void> pumpArchive(
    WidgetTester tester, {
    String source = 'money',
    String? initialTransactionId,
  }) async {
    tester.view.physicalSize = const Size(393, 852) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ReceiptsScreen(
          source: source,
          initialTransactionId: initialTransactionId,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> seedData(WidgetTester tester) async {
    await tester.runAsync(() async {
      final AppDatabase db = getIt<AppDatabase>();
      await db.financeDao.upsertCategory(
        CategoriesCompanion.insert(
          id: 'c-tech',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: today,
          updatedAt: today,
          name: 'Electronics',
          icon: 'devices',
          color: '#4463FF',
          kind: CategoryKind.expense,
        ),
      );
      await db.financeDao.upsertCategory(
        CategoriesCompanion.insert(
          id: 'c-home',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: today,
          updatedAt: today,
          name: 'Home',
          icon: 'home',
          color: '#3DD9A0',
          kind: CategoryKind.expense,
        ),
      );
      // Receipt 1: December 2026, Electronics, with expiring-soon warranty
      await db.financeDao.upsertTransaction(
        TransactionsCompanion.insert(
          id: 'tx-laptop',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: today,
          updatedAt: today,
          amount: 129900,
          type: TransactionType.expense,
          categoryId: const Value('c-tech'),
          paidBy: Payer.user1,
          occurredOn: DateTime(2026, 12, 5),
          note: const Value('Laptop'),
          warrantyUntil: Value(DateTime(2027, 1, 10)),
        ),
      );
      await db.attachmentsDao.insertLocal(
        AttachmentsCompanion.insert(
          id: 'att-laptop',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: today,
          updatedAt: today,
          parentType: AttachmentParent.transaction,
          parentId: 'tx-laptop',
          localPath: Value(sampleImage.path),
          width: 1,
          height: 1,
          position: 0,
        ),
      );
      // Receipt 2: November 2026, Home, no warranty
      await db.financeDao.upsertTransaction(
        TransactionsCompanion.insert(
          id: 'tx-lamp',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: today,
          updatedAt: today,
          amount: 4500,
          type: TransactionType.expense,
          categoryId: const Value('c-home'),
          paidBy: Payer.user2,
          occurredOn: DateTime(2026, 11, 12),
          note: const Value('Desk Lamp'),
        ),
      );
      await db.attachmentsDao.insertLocal(
        AttachmentsCompanion.insert(
          id: 'att-lamp',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: today,
          updatedAt: today,
          parentType: AttachmentParent.transaction,
          parentId: 'tx-lamp',
          localPath: Value(sampleImage.path),
          width: 1,
          height: 1,
          position: 0,
        ),
      );
      // Warranty-only expense (no photo): expired
      await db.financeDao.upsertTransaction(
        TransactionsCompanion.insert(
          id: 'tx-toaster',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: today,
          updatedAt: today,
          amount: 3900,
          type: TransactionType.expense,
          categoryId: const Value('c-home'),
          paidBy: Payer.shared,
          occurredOn: DateTime(2024, 1, 10),
          note: const Value('Toaster'),
          warrantyUntil: Value(DateTime(2026, 1, 10)),
        ),
      );
    });
  }

  testWidgets('shows friendly empty state when there are no receipts', (
    WidgetTester tester,
  ) async {
    await pumpArchive(tester, source: 'money');

    expect(find.text('No receipts yet'), findsOneWidget);
    expect(
      find.textContaining('Photos you attach to expenses'),
      findsOneWidget,
    );
    expect(
      events.singleWhere((e) => e.type == AnalyticsEvent.receiptsOpened).props,
      {'source': 'money'},
    );

    await disposeTree(tester);
  });

  testWidgets(
    'shows warranties strip, grouped grid, filters, search, viewer and Open expense',
    (WidgetTester tester) async {
      await seedData(tester);
      await pumpArchive(tester, source: 'overview');

      // Warranties strip shows expiring-soon Laptop and All warranties (2)
      expect(find.byKey(const Key('warrantiesStripCard')), findsOneWidget);
      expect(find.byKey(const Key('warrantyStrip_tx-laptop')), findsOneWidget);
      expect(find.text('30 days left'), findsOneWidget);
      expect(find.text('All warranties (2)'), findsOneWidget);

      // Month sticky headers & tiles
      expect(find.text('DECEMBER 2026'), findsOneWidget);
      expect(find.text('NOVEMBER 2026'), findsOneWidget);
      expect(find.byKey(const Key('receiptTile_att-laptop')), findsOneWidget);
      expect(find.byKey(const Key('receiptTile_att-lamp')), findsOneWidget);

      // Filter by category chip
      await tester.ensureVisible(
        find.byKey(const Key('receiptsCategory_c-home')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('receiptsCategory_c-home')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('receiptTile_att-lamp')), findsOneWidget);
      expect(find.byKey(const Key('receiptTile_att-laptop')), findsNothing);
      expect(
        events.where(
          (e) =>
              e.type == AnalyticsEvent.receiptsFiltered &&
              e.props?['by'] == 'category',
        ),
        hasLength(1),
      );

      // Reset to All category, then filter by month picker
      await tester.ensureVisible(
        find.byKey(const Key('receiptsCategoryAllChip')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('receiptsCategoryAllChip')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('receiptsMonthChip')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('receiptsMonthChip')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('receiptMonth_2026_12')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('receiptTile_att-laptop')), findsOneWidget);
      expect(find.byKey(const Key('receiptTile_att-lamp')), findsNothing);
      expect(
        events.where(
          (e) =>
              e.type == AnalyticsEvent.receiptsFiltered &&
              e.props?['by'] == 'month',
        ),
        hasLength(1),
      );

      // Reset month to All, then local search
      await tester.tap(find.byKey(const Key('receiptsMonthChip')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('receiptMonth_all')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('receiptsSearchField')),
        'Lamp',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('receiptTile_att-lamp')), findsOneWidget);
      expect(find.byKey(const Key('receiptTile_att-laptop')), findsNothing);
      expect(
        events.where((e) => e.type == AnalyticsEvent.receiptsSearched),
        hasLength(1),
      );

      // Clear search and tap Laptop receipt photo -> viewer + bottom bar
      await tester.tap(find.byKey(const Key('receiptsSearchClear')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('receiptTile_att-laptop')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('receiptViewerOpenExpense')), findsOneWidget);
      expect(find.text('Laptop'), findsWidgets);
      expect(find.textContaining('Electronics'), findsWidgets);
      expect(
        events.where((e) => e.type == AnalyticsEvent.receiptsPhotoOpened),
        hasLength(1),
      );

      // Tap "Open expense" -> opens AddTransactionSheet in edit mode
      await tester.tap(find.byKey(const Key('receiptViewerOpenExpense')));
      await tester.pumpAndSettle();
      expect(find.text('Save changes'), findsOneWidget);
      expect(
        events.where((e) => e.type == AnalyticsEvent.receiptsExpenseOpened),
        hasLength(1),
      );

      await disposeTree(tester);
    },
  );

  testWidgets(
    'All warranties sheet lists active warranties with days left and expired ones at bottom',
    (WidgetTester tester) async {
      await seedData(tester);
      await pumpArchive(tester);

      await tester.tap(find.byKey(const Key('allWarrantiesRow')));
      await tester.pumpAndSettle();

      expect(find.text('All warranties'), findsOneWidget);
      expect(find.byKey(const Key('allWarranty_tx-laptop')), findsOneWidget);
      expect(find.byKey(const Key('allWarranty_tx-toaster')), findsOneWidget);
      expect(find.text('Expired'), findsWidgets);

      // Active warranty sits above expired warranty
      final double activeY = tester
          .getTopLeft(find.byKey(const Key('allWarranty_tx-laptop')))
          .dy;
      final double expiredY = tester
          .getTopLeft(find.byKey(const Key('allWarranty_tx-toaster')))
          .dy;
      expect(activeY, lessThan(expiredY));

      // Tapping warranty-only item opens edit sheet
      await tester.tap(find.byKey(const Key('allWarranty_tx-toaster')));
      await tester.pumpAndSettle();
      expect(find.text('Save changes'), findsOneWidget);
      expect(
        events.where((e) => e.type == AnalyticsEvent.receiptsExpenseOpened),
        hasLength(1),
      );

      await disposeTree(tester);
    },
  );

  testWidgets(
    'focusing a warranty-only transaction id opens its edit sheet directly',
    (WidgetTester tester) async {
      await seedData(tester);
      await pumpArchive(
        tester,
        source: 'notification',
        initialTransactionId: 'tx-toaster',
      );

      expect(find.text('Save changes'), findsOneWidget);
      expect(
        events.where((e) => e.type == AnalyticsEvent.receiptsExpenseOpened),
        hasLength(1),
      );

      await disposeTree(tester);
    },
  );
}
