import 'package:freezed_annotation/freezed_annotation.dart';

import '../../finance/domain/entities/transaction.dart';

part 'partner_activity.freezed.dart';

/// What the partner did. Check-offs are not here: list items record when
/// they were checked (`checkedAt`) but not who checked them.
enum PartnerActivityKind { itemsAdded, expenseLogged, eventAdded }

/// One row of Home's "Recent activity": a single partner action, or a
/// burst of item additions to one list collapsed into one ([count] > 1).
/// [at] is the (newest) creation time. [targetId] is the list, transaction
/// or event the row opens.
///
/// Only the fields of the row's [kind] are set: [listName] / [itemText]
/// for items, [amount] / [categoryName] / [transaction] for expenses,
/// [eventTitle] / [eventStartsAt] for events.
@freezed
abstract class PartnerActivity with _$PartnerActivity {
  const factory PartnerActivity({
    required PartnerActivityKind kind,
    required String targetId,
    required DateTime at,
    @Default(1) int count,
    String? listName,
    String? itemText,
    int? amount,
    String? categoryName,
    Transaction? transaction,
    String? eventTitle,
    DateTime? eventStartsAt,
  }) = _PartnerActivity;
}
