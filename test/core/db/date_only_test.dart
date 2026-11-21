import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/db/date_only.dart';
import 'package:oboje_app/core/db/remote_json.dart';

void main() {
  group('date-only pure conversion', () {
    test('formats year/month/day as yyyy-MM-dd with zero padding', () {
      expect(formatDateOnly(2026, 3, 5), '2026-03-05');
      expect(formatDateOnly(2026, 12, 31), '2026-12-31');
      expect(formatDateOnly(987, 1, 2), '0987-01-02');
    });

    test('parses yyyy-MM-dd into parts, ignoring any time suffix', () {
      expect(parseDateOnly('2026-03-05'), (year: 2026, month: 3, day: 5));
      expect(parseDateOnly('2026-03-05T00:00:00+00:00'), (
        year: 2026,
        month: 3,
        day: 5,
      ));
    });

    // The process time zone cannot be changed from a Dart test, so the
    // conversion is a pure function of year/month/day: a user at UTC+13
    // and a user at UTC-11 with the same local calendar date produce the
    // same string and read back the same parts.
    for (final (name, y, m, d) in [
      ('east of UTC (UTC+13)', 2026, 3, 5),
      ('west of UTC (UTC-11)', 2026, 1, 1),
      ('year boundary', 2025, 12, 31),
    ]) {
      test('round trip is stable $name', () {
        final text = formatDateOnly(y, m, d);
        final parts = parseDateOnly(text);
        expect((parts.year, parts.month, parts.day), (y, m, d));
        expect(formatDateOnly(parts.year, parts.month, parts.day), text);
      });
    }

    test('a local-midnight DateTime serialises to its own calendar date', () {
      expect(dateOnlyToJson(DateTime(2026, 3, 5)), '2026-03-05');
      expect(dateOnlyToJson(DateTime(2026, 1, 1)), '2026-01-01');
      // Late evening local time still belongs to the same calendar day.
      expect(dateOnlyToJson(DateTime(2026, 3, 5, 23, 59)), '2026-03-05');
    });

    test('reading back yields local midnight of the same y/m/d', () {
      final value = dateOnlyFromJson('2026-03-05');
      expect(value.isUtc, isFalse);
      expect(value, DateTime(2026, 3, 5));
    });
  });

  group('remote JSON date-only columns', () {
    final stamp = DateTime.utc(2026, 3, 1, 12);

    test('transaction occurred_on round-trips and created_at stays UTC', () {
      final row = TransactionRow(
        id: 't1',
        partnershipId: 'p',
        createdBy: 'u',
        createdAt: stamp,
        updatedAt: stamp,
        amount: 100,
        type: TransactionType.expense,
        paidBy: Payer.shared,
        occurredOn: DateTime(2026, 3, 5),
        user1ShareBps: 5000,
      );
      final json = row.toRemoteJson();
      expect(json['occurred_on'], '2026-03-05');
      expect(json['created_at'], '2026-03-01T12:00:00.000Z');
      final back = RemoteJson.toTransactionRow(json);
      expect(back.occurredOn, DateTime(2026, 3, 5));
    });

    test('recurring rule next_run_on, fund deadline, item due_date', () {
      final rule = RecurringRuleRow(
        id: 'r',
        partnershipId: 'p',
        createdBy: 'u',
        createdAt: stamp,
        updatedAt: stamp,
        amount: 1,
        type: TransactionType.expense,
        paidBy: Payer.shared,
        frequency: Frequency.monthly,
        nextRunOn: DateTime(2026, 4, 1),
        isActive: true,
        isSubscription: false,
      );
      final ruleJson = rule.toRemoteJson();
      expect(ruleJson['next_run_on'], '2026-04-01');
      expect(
        RemoteJson.toRecurringRuleRow(ruleJson).nextRunOn,
        DateTime(2026, 4, 1),
      );

      final fund = FundRow(
        id: 'f',
        partnershipId: 'p',
        createdBy: 'u',
        createdAt: stamp,
        updatedAt: stamp,
        name: 'n',
        icon: 'i',
        deadline: DateTime(2026, 12, 31),
      );
      final fundJson = fund.toRemoteJson();
      expect(fundJson['deadline'], '2026-12-31');
      expect(RemoteJson.toFundRow(fundJson).deadline, DateTime(2026, 12, 31));

      final item = ListItemRow(
        id: 'i',
        partnershipId: 'p',
        createdBy: 'u',
        createdAt: stamp,
        updatedAt: stamp,
        listId: 'l',
        itemText: 't',
        isChecked: false,
        position: 0,
        dueDate: DateTime(2026, 1, 1),
        isPurchased: false,
      );
      final itemJson = item.toRemoteJson();
      expect(itemJson['due_date'], '2026-01-01');
      expect(RemoteJson.toListItemRow(itemJson).dueDate, DateTime(2026, 1, 1));
      expect(
        RemoteJson.toListItemRow({...itemJson, 'due_date': null}).dueDate,
        isNull,
      );
    });
  });
}
