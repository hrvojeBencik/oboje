import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/receipts/presentation/widgets/warranty_picker_sheet.dart';

void main() {
  test(
    'initial date stays inside the range when the expense moved earlier',
    () {
      // Warranty was picked far ahead, then the expense date moved back.
      final range = customWarrantyPickerRange(
        DateTime(2020, 3, 1),
        DateTime(2050, 6, 15),
      );
      expect(range.initial, DateTime(2050, 6, 15));
      expect(range.last.isBefore(range.initial), isFalse);
      expect(range.first.isAfter(range.initial), isFalse);
    },
  );

  test('initial date earlier than the expense stays selectable', () {
    final range = customWarrantyPickerRange(
      DateTime(2026, 12, 1, 14),
      DateTime(2026, 6, 1),
    );
    expect(range.first, DateTime(2026, 6, 1));
    expect(range.last, DateTime(2056, 12, 31));
  });

  test('defaults to two years after the expense', () {
    final range = customWarrantyPickerRange(DateTime(2026, 12, 11), null);
    expect(range.initial, DateTime(2028, 12, 11));
    expect(range.first, DateTime(2026, 12, 11));
  });
}
