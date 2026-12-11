import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../finance/domain/entities/category.dart';
import '../../domain/entities/receipt_entry.dart';
import '../../domain/receipt_month_group.dart';

part 'receipts_state.freezed.dart';

/// UI state for `ReceiptsCubit`.
@freezed
sealed class ReceiptsState with _$ReceiptsState {
  const factory ReceiptsState.loading() = ReceiptsLoading;

  const factory ReceiptsState.loaded({
    required List<ReceiptEntry> allPhotos,
    required List<ReceiptMonthGroup> groups,
    required List<Category> categories,
    required List<DateTime> months,
    required List<WarrantyEntry> allWarranties,
    required List<WarrantyEntry> expiringSoon,
    required List<WarrantyEntry> activeWarranties,
    required List<WarrantyEntry> expiredWarranties,
    required DateTime today,
    String? selectedCategoryId,
    DateTime? selectedMonth,
    @Default('') String query,
  }) = ReceiptsLoaded;
}

extension ReceiptsLoadedX on ReceiptsLoaded {
  bool get hasActiveFilters =>
      selectedCategoryId != null ||
      selectedMonth != null ||
      query.trim().isNotEmpty;
}
