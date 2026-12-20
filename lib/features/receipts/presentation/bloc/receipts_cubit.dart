import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/db/date_only.dart';
import '../../../../core/util/clock.dart';
import '../../../attachments/domain/entities/attachment.dart';
import '../../../attachments/domain/repositories/attachments_repository.dart';
import '../../../finance/data/combine_latest.dart';
import '../../../finance/domain/entities/category.dart';
import '../../../finance/domain/entities/transaction.dart';
import '../../domain/entities/receipt_entry.dart';
import '../../domain/receipt_month_group.dart';
import '../../domain/repositories/receipts_repository.dart';
import 'receipts_state.dart';

typedef _ArchiveData = ({
  List<ReceiptEntry> photos,
  List<WarrantyEntry> warranties,
});

/// Drives `ReceiptsScreen`: watches live receipt photos and warranties,
/// applies local category/month/search filters, and memoizes attachment file
/// futures so scrolling the grid never starts a download storm.
@injectable
class ReceiptsCubit extends Cubit<ReceiptsState> {
  ReceiptsCubit(this._receipts, this._attachments, this._clock)
    : super(const ReceiptsState.loading());

  final ReceiptsRepository _receipts;
  final AttachmentsRepository _attachments;
  final Clock _clock;

  StreamSubscription<_ArchiveData>? _sub;
  final Map<String, Future<File?>> _fileCache = <String, Future<File?>>{};

  List<ReceiptEntry>? _allPhotos;
  List<WarrantyEntry>? _allWarranties;
  String? _categoryId;
  DateTime? _month;
  String _query = '';
  bool _searchedTracked = false;

  /// Subscribes to live receipt photos and warranties and records the
  /// `receipts.opened` signal for [source] (`money` | `overview` | `notification`).
  void start({required String source}) {
    Analytics.track(
      AnalyticsEvent.receiptsOpened,
      props: <String, Object?>{'source': source},
    );
    unawaited(_sub?.cancel());
    _sub =
        combineLatest(
          _receipts.watchReceiptPhotos(),
          _receipts.watchWarranties(),
          (List<ReceiptEntry> photos, List<WarrantyEntry> warranties) =>
              (photos: photos, warranties: warranties),
        ).listen((_ArchiveData data) {
          _allPhotos = data.photos;
          _allWarranties = data.warranties;
          _emitLoaded();
        });
  }

  /// Filters the grid to [categoryId] (`null` = All).
  void setCategoryFilter(String? categoryId) {
    if (_categoryId == categoryId) return;
    _categoryId = categoryId;
    Analytics.track(
      AnalyticsEvent.receiptsFiltered,
      props: const <String, Object?>{'by': 'category'},
    );
    _emitLoaded();
  }

  /// Filters the grid to [month]'s calendar month (`null` = All months).
  void setMonthFilter(DateTime? month) {
    final DateTime? bucket = month == null ? null : monthBucket(month);
    if (_month == bucket) return;
    _month = bucket;
    Analytics.track(
      AnalyticsEvent.receiptsFiltered,
      props: const <String, Object?>{'by': 'month'},
    );
    _emitLoaded();
  }

  /// Filters the grid locally by note and category name. Tracks
  /// `receipts.searched` once per visit when a non-empty query is entered.
  void setQuery(String query) {
    if (_query == query) return;
    _query = query;
    if (!_searchedTracked && query.trim().isNotEmpty) {
      _searchedTracked = true;
      Analytics.track(AnalyticsEvent.receiptsSearched);
    }
    _emitLoaded();
  }

  /// Resets every active filter and the search query.
  void clearFilters() {
    _categoryId = null;
    _month = null;
    _query = '';
    _emitLoaded();
  }

  /// Memoised file resolution per attachment so scrolling tiles never
  /// re-triggers downloads or recreates futures.
  ///
  /// Never throws: a failed download (offline) resolves to `null` and is
  /// evicted from the cache so the next visit or tap retries.
  Future<File?> fileFor(Attachment attachment) {
    final String key =
        '${attachment.id}|${attachment.localPath ?? ''}|${attachment.storagePath ?? ''}';
    return _fileCache.putIfAbsent(key, () async {
      try {
        final File? file = await _attachments.fileFor(attachment);
        if (file == null) unawaited(_fileCache.remove(key));
        return file;
      } on Object catch (error) {
        debugPrint('ReceiptsCubit: loading receipt photo failed: $error');
        unawaited(_fileCache.remove(key));
        return null;
      }
    });
  }

  /// One-shot transaction lookup for opening an expense from a warranty deep
  /// link when it has no receipt photo.
  Future<Transaction?> getTransaction(String transactionId) =>
      _receipts.getTransaction(transactionId);

  void _emitLoaded() {
    final List<ReceiptEntry>? photos = _allPhotos;
    final List<WarrantyEntry>? warranties = _allWarranties;
    if (photos == null || warranties == null || isClosed) return;

    // Photos can disappear while a filter is active (deleted, or moved to
    // another category or month); drop selections nothing matches any more so
    // the filter bar never gets stuck without a way back.
    final List<Category> categories = usedReceiptCategories(photos);
    final List<DateTime> months = availableReceiptMonths(photos);
    if (photos.isEmpty) {
      _categoryId = null;
      _month = null;
      _query = '';
    } else {
      if (_categoryId != null &&
          !categories.any((Category c) => c.id == _categoryId)) {
        _categoryId = null;
      }
      if (_month != null && !months.contains(_month)) _month = null;
    }

    final DateTime today = dateOnly(_clock.now());
    final List<ReceiptEntry> filtered = filterReceipts(
      photos,
      categoryId: _categoryId,
      month: _month,
      query: _query,
    );
    final ({
      List<WarrantyEntry> active,
      List<WarrantyEntry> expiringSoon,
      List<WarrantyEntry> expired,
    })
    partitioned = partitionWarranties(warranties, today);

    emit(
      ReceiptsState.loaded(
        allPhotos: photos,
        groups: groupReceiptsByMonth(filtered),
        categories: categories,
        months: months,
        allWarranties: warranties,
        expiringSoon: partitioned.expiringSoon,
        activeWarranties: partitioned.active,
        expiredWarranties: partitioned.expired,
        today: today,
        selectedCategoryId: _categoryId,
        selectedMonth: _month,
        query: _query,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
