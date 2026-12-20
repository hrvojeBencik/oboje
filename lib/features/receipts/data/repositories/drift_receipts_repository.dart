import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/converters.dart';
import '../../../../core/db/daos/attachments_dao.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../attachments/data/mappers/attachment_mappers.dart';
import '../../../finance/data/mappers/finance_mappers.dart';
import '../../../finance/domain/entities/transaction.dart';
import '../../domain/entities/receipt_entry.dart';
import '../../domain/repositories/receipts_repository.dart';

/// Drift-backed [ReceiptsRepository] reading joined receipt photos and
/// warranties from [AttachmentsDao] and [FinanceDao].
@LazySingleton(as: ReceiptsRepository)
class DriftReceiptsRepository implements ReceiptsRepository {
  DriftReceiptsRepository(this._db, this._current);

  final AppDatabase _db;
  final CurrentPartnership _current;

  @override
  Stream<List<ReceiptEntry>> watchReceiptPhotos() {
    final String partnershipId = _current.requirePartnershipId();
    return _db.attachmentsDao
        .watchTransactionReceipts(partnershipId)
        .map(
          (List<ReceiptAttachmentRow> rows) => <ReceiptEntry>[
            for (final ReceiptAttachmentRow row in rows)
              ReceiptEntry(
                attachment: row.attachment.toEntity(),
                transaction: row.transaction.toEntity(),
                category: row.category?.toEntity(),
              ),
          ],
        );
  }

  @override
  Stream<List<WarrantyEntry>> watchWarranties() {
    final String partnershipId = _current.requirePartnershipId();
    return _db.attachmentsDao
        .watchWarrantyTransactions(partnershipId)
        .map(
          (List<WarrantyTransactionRow> rows) => <WarrantyEntry>[
            for (final WarrantyTransactionRow row in rows)
              WarrantyEntry(
                transaction: row.transaction.toEntity(),
                category: row.category?.toEntity(),
              ),
          ],
        );
  }

  @override
  Future<Transaction?> getTransaction(String transactionId) async {
    final TransactionRow? row = await _db.financeDao.getTransaction(
      transactionId,
    );
    if (row == null ||
        row.partnershipId != _current.partnershipId ||
        row.type == TransactionType.settlement) {
      return null;
    }
    return row.toEntity();
  }
}
