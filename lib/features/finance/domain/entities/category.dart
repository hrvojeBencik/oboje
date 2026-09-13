import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/db/converters.dart' show CategoryKind;

part 'category.freezed.dart';

/// A transaction category (e.g. Groceries, Rent). A default set is
/// inserted for the partnership on pairing (M1 `join_partnership`); the
/// couple can add, rename or hide their own on top of it.
@freezed
abstract class Category with _$Category {
  const Category._();

  const factory Category({
    required String id,
    required String name,
    required String icon,
    required String color,
    required CategoryKind kind,
  }) = _Category;

  /// Whether this is the system "Settle up" category `FinanceCubit
  /// .settleUp` finds-or-creates (spec §5.2) for settlement transactions,
  /// rather than one the couple created. There's no schema column for
  /// this — it's derived by name and icon, the same pair `settleUp` uses
  /// to find the row — so it's excluded from the add-transaction and
  /// recurring-form category chips, and from the Categories management
  /// list, without needing a migration.
  bool get isSystem => name == 'Settle up' && icon == 'wallet';
}
