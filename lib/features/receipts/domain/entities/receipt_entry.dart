import 'package:flutter/foundation.dart' show immutable;

import '../../../attachments/domain/entities/attachment.dart';
import '../../../finance/domain/entities/category.dart';
import '../../../finance/domain/entities/transaction.dart';

/// One receipt photo in the archive, paired with its parent transaction and
/// optional category.
@immutable
class ReceiptEntry {
  const ReceiptEntry({
    required this.attachment,
    required this.transaction,
    this.category,
  });

  final Attachment attachment;
  final Transaction transaction;
  final Category? category;

  String displayTitle({required String fallback}) =>
      receiptDisplayTitle(transaction, category, fallback: fallback);

  @override
  bool operator ==(Object other) =>
      other is ReceiptEntry &&
      other.attachment == attachment &&
      other.transaction == transaction &&
      other.category == category;

  @override
  int get hashCode => Object.hash(attachment, transaction, category);
}

/// One expense with a warranty end date, paired with its optional category.
@immutable
class WarrantyEntry {
  const WarrantyEntry({required this.transaction, this.category});

  final Transaction transaction;
  final Category? category;

  DateTime get warrantyUntil => transaction.warrantyUntil!;

  String displayTitle({required String fallback}) =>
      receiptDisplayTitle(transaction, category, fallback: fallback);

  @override
  bool operator ==(Object other) =>
      other is WarrantyEntry &&
      other.transaction == transaction &&
      other.category == category;

  @override
  int get hashCode => Object.hash(transaction, category);
}

/// What the archive, viewer and warranty notifications call an expense: its
/// trimmed note if non-empty, else its category name, else [fallback].
String receiptDisplayTitle(
  Transaction transaction,
  Category? category, {
  required String fallback,
}) {
  final String note = transaction.note?.trim() ?? '';
  if (note.isNotEmpty) return note;
  final String categoryName = category?.name.trim() ?? '';
  if (categoryName.isNotEmpty) return categoryName;
  return fallback;
}
