import 'dart:ui' show Locale;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/l10n/locale_cubit.dart';
import 'package:oboje_app/core/notifications/notification_ids.dart';
import 'package:oboje_app/core/plus/plus_access.dart';
import 'package:oboje_app/core/plus/store_entitlement.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_locale_store.dart';
import 'package:oboje_app/core/testing/fake_notification_gateway.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/checkin/domain/checkin_notification.dart';
import 'package:oboje_app/features/receipts/data/warranty_reminder_scheduler.dart';
import 'package:oboje_app/features/receipts/domain/warranty_notification.dart';

void main() {
  late AppDatabase db;
  late FakeNotificationGateway gateway;
  late CurrentPartnership current;
  late StoreEntitlement store;
  late PlusAccess plus;
  late LocaleCubit locale;
  late WarrantyReminderScheduler scheduler;

  final DateTime now = DateTime(2026, 12, 1, 8, 0);

  void setSession({bool hasPlus = true, String partnershipId = 'p1'}) {
    current.set(
      partnershipId: partnershipId,
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
      plusUntil: hasPlus ? now.add(const Duration(days: 30)) : null,
    );
  }

  Future<void> insertCategory(String id, String name) =>
      db.financeDao.upsertCategory(
        CategoriesCompanion.insert(
          id: id,
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: now,
          updatedAt: now,
          name: name,
          icon: 'tag',
          color: '#4463FF',
          kind: CategoryKind.expense,
        ),
      );

  Future<void> insertExpense(
    String id, {
    required DateTime warrantyUntil,
    String? note,
    String? categoryId,
  }) => db.financeDao.upsertTransaction(
    TransactionsCompanion.insert(
      id: id,
      partnershipId: 'p1',
      createdBy: 'u1',
      createdAt: now,
      updatedAt: now,
      amount: 10000,
      type: TransactionType.expense,
      categoryId: Value(categoryId),
      paidBy: Payer.user1,
      occurredOn: DateTime(2025, 12, 1),
      note: Value(note),
      warrantyUntil: Value(warrantyUntil),
    ),
  );

  setUpAll(() async {
    await initializeDateFormatting();
  });

  setUp(() {
    db = AppDatabase.forTesting();
    gateway = FakeNotificationGateway();
    current = CurrentPartnership();
    store = StoreEntitlement();
    plus = PlusAccess(current, FixedClock(now), store);
    locale = LocaleCubit(FakeLocaleStore());
    scheduler = WarrantyReminderScheduler(
      db,
      gateway,
      plus,
      current,
      locale,
      FixedClock(now),
      debounce: Duration.zero,
    );
  });

  tearDown(() async {
    await scheduler.stop();
    await db.close();
  });

  test('schedules 30/7-day reminders at 09:00 with note or category title '
      'and never asks permission at launch', () async {
    setSession();
    await insertCategory('c1', 'Appliances');
    // 30 days before = 1 Dec 09:00 (1 hour ahead of now)
    await insertExpense(
      'tx-30',
      warrantyUntil: DateTime(2026, 12, 31),
      note: 'Coffee Maker',
      categoryId: 'c1',
    );
    // 30 days before is past, 7 days before = 13 Dec 09:00
    await insertExpense(
      'tx-7',
      warrantyUntil: DateTime(2026, 12, 20),
      categoryId: 'c1',
    );
    // 7 days before is also past -> omitted
    await insertExpense(
      'tx-skip',
      warrantyUntil: DateTime(2026, 12, 5),
      note: 'Too late',
    );

    await scheduler.reschedule();

    expect(gateway.requestPermissionCallCount, 0);
    expect(gateway.scheduled, hasLength(2));

    expect(gateway.scheduled[0].id, warrantyNotificationIdBase);
    expect(gateway.scheduled[0].at, DateTime(2026, 12, 1, 9));
    expect(
      gateway.scheduled[0].body,
      'Warranty for Coffee Maker ends on 31 Dec 2026',
    );
    expect(gateway.scheduled[0].payload, warrantyNotificationPayload('tx-30'));

    expect(gateway.scheduled[1].id, warrantyNotificationIdBase + 1);
    expect(gateway.scheduled[1].at, DateTime(2026, 12, 13, 9));
    expect(
      gateway.scheduled[1].body,
      'Warranty for Appliances ends on 20 Dec 2026',
    );
    expect(gateway.scheduled[1].payload, warrantyNotificationPayload('tx-7'));
  });

  test('keeps only the 16 soonest warranty notifications', () async {
    setSession();
    for (int i = 1; i <= 20; i++) {
      await insertExpense(
        'tx-$i',
        warrantyUntil: DateTime(2027, 1, i),
        note: 'Item $i',
      );
    }

    await scheduler.reschedule();

    expect(gateway.scheduled, hasLength(16));
    expect(
      gateway.scheduled.every((s) => isWarrantyNotificationId(s.id)),
      isTrue,
    );
    expect(
      gateway.scheduled.first.payload,
      warrantyNotificationPayload('tx-1'),
    );
    expect(
      gateway.scheduled.last.payload,
      warrantyNotificationPayload('tx-16'),
    );
  });

  test('Plus off or lapse cancels warranty reminders and leaves other '
      'notifications untouched', () async {
    await gateway.schedule(
      id: 42,
      title: 'Dinner',
      body: 'Event',
      at: DateTime(2026, 12, 2, 18),
      payload: 'event-1',
    );
    await gateway.schedule(
      id: checkinNotificationIdBase,
      title: 'Check-in',
      body: 'Weekly',
      at: DateTime(2026, 12, 6, 19),
      payload: checkinNotificationPayload,
    );

    setSession(hasPlus: true);
    await insertExpense(
      'tx-1',
      warrantyUntil: DateTime(2027, 2, 1),
      note: 'TV',
    );
    scheduler.start();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(
      gateway.scheduled.where((s) => isWarrantyNotificationId(s.id)),
      hasLength(1),
    );

    // Plus lapses
    setSession(hasPlus: false);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(
      gateway.scheduled.where((s) => isWarrantyNotificationId(s.id)),
      isEmpty,
    );
    // Event reminder & check-in remain untouched
    expect(gateway.scheduled.map((s) => s.id).toSet(), {
      42,
      checkinNotificationIdBase,
    });
  });

  test('clearing partnership (sign-out) cancels warranty reminders', () async {
    setSession(hasPlus: true);
    await insertExpense(
      'tx-1',
      warrantyUntil: DateTime(2027, 2, 1),
      note: 'TV',
    );
    scheduler.start();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(gateway.scheduled, hasLength(1));

    current.clear();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(gateway.scheduled, isEmpty);
  });

  test('formats notification copy in the selected app language', () async {
    await locale.select(const Locale('hr'));
    setSession(hasPlus: true);
    await insertExpense(
      'tx-hr',
      warrantyUntil: DateTime(2027, 3, 15),
      note: 'Laptop',
    );

    await scheduler.reschedule();

    final AppLocalizations hr = lookupAppLocalizations(const Locale('hr'));
    expect(gateway.scheduled.single.title, hr.warrantyNotificationTitle);
    expect(gateway.scheduled.single.body, contains('Garancija za Laptop'));
  });

  test('requestPermission asks OS permission and reschedules', () async {
    setSession(hasPlus: true);
    await insertExpense(
      'tx-p',
      warrantyUntil: DateTime(2027, 3, 15),
      note: 'Phone',
    );

    await scheduler.requestPermission();

    expect(gateway.requestPermissionCallCount, 1);
    expect(gateway.scheduled, hasLength(1));
  });

  test(
    'after stop() a reschedule (resume/locale hook) schedules nothing',
    () async {
      setSession();
      await insertExpense(
        'tx-stop',
        warrantyUntil: DateTime(2027, 3, 15),
        note: 'Phone',
      );
      scheduler.start();
      await scheduler.reschedule();
      expect(gateway.scheduled, hasLength(1));

      await scheduler.stop();
      expect(gateway.scheduled, isEmpty);
      await scheduler.reschedule();

      expect(gateway.scheduled, isEmpty);
    },
  );
}
