import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/sync/supabase_remote_store.dart';

void main() {
  group('remoteChangeFromRow', () {
    test('parses updated_at to UTC, keeps the row, uses row[id]', () {
      final row = <String, Object?>{
        'id': 'l1',
        'partnership_id': 'p1',
        'name': 'Groceries',
        'updated_at': '2026-09-11T10:30:00+00:00',
      };

      final change = remoteChangeFromRow('lists', row);

      expect(change.tableName, 'lists');
      expect(change.rowId, 'l1');
      expect(change.row, same(row));
      expect(change.updatedAt, DateTime.utc(2026, 9, 11, 10, 30));
      expect(change.updatedAt.isUtc, isTrue);
    });

    test('converts a non-UTC offset to UTC', () {
      final row = <String, Object?>{
        'id': 't1',
        'partnership_id': 'p1',
        'updated_at': '2026-09-11T12:00:00+02:00',
      };

      final change = remoteChangeFromRow('transactions', row);

      expect(change.updatedAt, DateTime.utc(2026, 9, 11, 10));
    });
  });

  group('isRejectedCode', () {
    test('42501 (RLS denied) is rejected', () {
      expect(isRejectedCode('42501'), isTrue);
    });

    test('42703 (undefined column) is rejected', () {
      expect(isRejectedCode('42703'), isTrue);
    });

    test('23503 (foreign key violation) is rejected', () {
      expect(isRejectedCode('23503'), isTrue);
    });

    test('23505 (unique violation) is rejected', () {
      expect(isRejectedCode('23505'), isTrue);
    });

    test('22P02 (invalid input syntax, a data exception) is rejected', () {
      expect(isRejectedCode('22P02'), isTrue);
    });

    test('null code is not rejected', () {
      expect(isRejectedCode(null), isFalse);
    });

    test('PGRST301 (JWT expired) is not rejected', () {
      expect(isRejectedCode('PGRST301'), isFalse);
    });

    test('08006 (connection failure) is not rejected', () {
      expect(isRejectedCode('08006'), isFalse);
    });

    test('57014 (statement timeout, operator-intervention class) is not '
        'rejected', () {
      expect(isRejectedCode('57014'), isFalse);
    });
  });
}
