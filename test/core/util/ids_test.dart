import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/util/ids.dart';

void main() {
  group('deterministicId', () {
    test('same inputs always produce the same id', () {
      final a = deterministicId('rule-1', '2026-03-15');
      final b = deterministicId('rule-1', '2026-03-15');

      expect(a, b);
    });

    test('a different namespace seed produces a different id', () {
      final a = deterministicId('rule-1', '2026-03-15');
      final b = deterministicId('rule-2', '2026-03-15');

      expect(a, isNot(b));
    });

    test('a different name produces a different id', () {
      final a = deterministicId('rule-1', '2026-03-15');
      final b = deterministicId('rule-1', '2026-03-16');

      expect(a, isNot(b));
    });

    test('returns a valid v5 uuid string', () {
      final id = deterministicId('rule-1', '2026-03-15');

      expect(
        id,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-5[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
    });
  });
}
