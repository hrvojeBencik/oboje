import 'package:freezed_annotation/freezed_annotation.dart';

import '../../finance/domain/entities/transaction.dart';

part 'partner_activity.freezed.dart';

/// What the partner did.
enum PartnerActivityKind {
  itemsAdded,
  itemsChecked,
  expenseLogged,
  eventAdded,

  /// The partner thanked the signed-in user ([thanksLabel] says for what).
  thanked,
}

/// One row of Home's "Recent activity": a single partner action, or a
/// burst of item additions (or check-offs) to one list collapsed into one ([count] > 1).
/// [at] is the (newest) creation or check-off time. [targetId] is the list, transaction
/// or event the row opens.
///
/// Only the fields of the row's [kind] are set: [listName] / [itemText]
/// for items (added or checked), [amount] / [categoryName] / [transaction] for expenses,
/// [eventTitle] / [eventStartsAt] for events, [thanksLabel] for thank-yous.
/// [itemId] is the (newest) ticked item, the target of a thank-you for the
/// burst; [thanked] is whether the user already thanked for this row.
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
    String? itemId,
    String? thanksLabel,
    @Default(false) bool thanked,
  }) = _PartnerActivity;
}
