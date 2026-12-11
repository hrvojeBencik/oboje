import '../../../finance/domain/entities/transaction.dart';
import '../entities/receipt_entry.dart';

/// Contract for reading receipt photos and warranties for the active
/// partnership (`CurrentPartnership`).
abstract class ReceiptsRepository {
  /// Every live receipt photo paired with its live parent transaction and
  /// optional category, newest transaction first.
  Stream<List<ReceiptEntry>> watchReceiptPhotos();

  /// Every live expense that has a warranty end date, paired with its
  /// optional category, soonest-expiring first.
  Stream<List<WarrantyEntry>> watchWarranties();

  /// One-shot lookup of [transactionId], or `null` if deleted or missing.
  Future<Transaction?> getTransaction(String transactionId);
}
