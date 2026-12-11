import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/converters.dart' show AttachmentParent;
import '../../../core/session/current_partnership.dart';
import '../../../core/share/file_sharer.dart';
import '../../../core/util/clock.dart';
import '../../../core/util/first_name.dart';
import '../domain/csv_exporter.dart';
import '../domain/entities/category.dart';
import '../domain/entities/fund.dart';
import '../domain/entities/transaction.dart';
import 'mappers/finance_mappers.dart';

/// Resolves the temporary `<temp>/exports/` directory for CSV export files.
abstract interface class ExportDirectory {
  Future<Directory> dir();
}

@LazySingleton(as: ExportDirectory, env: [Environment.prod])
class TempExportDirectory implements ExportDirectory {
  @override
  Future<Directory> dir() async {
    final Directory temp = await getTemporaryDirectory();
    return Directory('${temp.path}/exports');
  }
}

/// Builds a CSV export file under `<temp>/exports/`, prunes older export
/// files before writing (and on app start), shares via [FileSharer], and
/// tracks `export.started` / `export.finished`.
///
/// Files are intentionally kept after the share sheet returns because Android
/// share targets often read the URI asynchronously after the sheet closes;
/// [pruneTempExports] cleans them up on the next export or next app launch.
@lazySingleton
class ExportTransactionsService {
  ExportTransactionsService(
    this._db,
    this._current,
    this._sharer,
    this._exportDir,
    this._clock,
  );

  final AppDatabase _db;
  final CurrentPartnership _current;
  final FileSharer _sharer;
  final ExportDirectory _exportDir;
  final Clock _clock;

  /// Removes previously generated CSV files in `<temp>/exports/`. Swallows
  /// IO errors so startup and exports never fail because of cleanup.
  Future<void> pruneTempExports() async {
    try {
      final Directory dir = await _exportDir.dir();
      if (!await dir.exists()) return;
      await for (final FileSystemEntity entity in dir.list()) {
        if (entity is File && entity.path.endsWith('.csv')) {
          try {
            await entity.delete();
          } on FileSystemException {
            // File may still be open by a share target.
          }
        }
      }
    } on Object {
      // Ignore cleanup failures.
    }
  }

  /// Exports transactions in [range], shares the resulting CSV file, and
  /// returns the [FileShareOutcome].
  Future<FileShareOutcome> export({
    required ExportRange range,
    required CsvExportLabels labels,
    Rect? shareOrigin,
  }) async {
    Analytics.track(
      AnalyticsEvent.exportStarted,
      props: <String, Object?>{'range': range.analyticsName},
    );

    int rowCount = 0;
    FileShareOutcome outcome = FileShareOutcome.failed;
    try {
      final String partnershipId = _current.requirePartnershipId();
      final DateTime today = _clock.now();
      final ({DateTime? from, DateTime? toExclusive}) bounds = range
          .queryBounds(today);

      final List<TransactionRow> txnRows = await _db.financeDao
          .getTransactionsInRange(
            partnershipId,
            from: bounds.from,
            toExclusive: bounds.toExclusive,
          );
      final List<CategoryRow> catRows = await _db.financeDao.getCategories(
        partnershipId,
      );
      final List<FundRow> fundRows = await _db.financeDao.getFunds(
        partnershipId,
      );
      final Set<String> receiptIds = await _db.attachmentsDao
          .getParentIdsWithAttachments(
            AttachmentParent.transaction,
            partnershipId,
          );

      final String? userId = _current.userId;
      final String? partnerId = _current.partnerId;
      final ProfileRow? me = userId == null
          ? null
          : await _db.partnershipDao.getProfile(userId);
      final ProfileRow? partner = partnerId == null
          ? null
          : await _db.partnershipDao.getProfile(partnerId);

      final String currency = _current.currency ?? 'EUR';
      final CsvExportResult built = CsvExporter.build(
        transactions: <Transaction>[for (final r in txnRows) r.toEntity()],
        categories: <Category>[for (final r in catRows) r.toEntity()],
        funds: <Fund>[for (final r in fundRows) r.toEntity()],
        receiptTransactionIds: receiptIds,
        currency: currency,
        labels: labels,
        isUser1: _current.isUser1,
        myName: firstNameOrNull(me?.displayName),
        partnerName: firstNameOrNull(partner?.displayName),
      );
      rowCount = built.rowCount;

      await pruneTempExports();
      final Directory dir = await _exportDir.dir();
      await dir.create(recursive: true);
      final String name = range.fileName(today, built.exported);
      final File file = File('${dir.path}/$name');
      await file.writeAsBytes(utf8.encode(built.csv), flush: true);

      outcome = await _sharer.shareFile(
        file.path,
        mimeType: 'text/csv',
        subject: name,
        origin: shareOrigin,
      );
    } on Object {
      outcome = FileShareOutcome.failed;
    }

    Analytics.track(
      AnalyticsEvent.exportFinished,
      props: <String, Object?>{
        'range': range.analyticsName,
        'rows': CsvExporter.rowBucket(rowCount),
        'outcome': outcome.name,
      },
    );
    return outcome;
  }
}
