import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/db/converters.dart'
    show AttachmentParent, CategoryKind, Frequency, Payer, TransactionType;
import '../../../../core/db/date_only.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/plus/plus_access.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/calendar_days.dart';
import '../../../../core/util/clock.dart';
import '../../../../core/util/ids.dart';
import '../../../../core/util/money.dart';
import '../../../attachments/data/photo_picker.dart';
import '../../../attachments/domain/entities/attachment.dart';
import '../../../attachments/domain/repositories/attachments_repository.dart';
import '../../../receipts/data/warranty_reminder_scheduler.dart';
import '../../../receipts/domain/warranty_presets.dart';
import '../../../scan/domain/receipt_parser.dart';
import '../../../scan/domain/receipt_scan.dart';
import '../../../scan/domain/scan_fill.dart';
import '../../../scan/domain/text_recognizer.dart';
import '../../../scan/presentation/bloc/scan_list_cubit.dart'
    show deleteTempScanPhoto;
import '../../data/combine_latest.dart';
import '../../domain/entities/category.dart';
import '../../domain/category_budget.dart';
import '../../domain/category_hint_matcher.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/finance_failure.dart';
import '../../domain/monthly_budget.dart';
import '../../domain/usecases/add_transaction_use_case.dart';
import '../../domain/usecases/delete_transaction_use_case.dart';
import '../../domain/usecases/update_transaction_use_case.dart';
import '../../domain/usecases/watch_categories_use_case.dart';
import '../../domain/usecases/watch_fund_use_case.dart';
import '../../domain/usecases/watch_funds_use_case.dart';
import '../../domain/usecases/watch_transactions_use_case.dart';
import 'add_transaction_prefill.dart';
import 'add_transaction_state.dart';
import '../../../../core/util/first_name.dart';

typedef _CategoriesAndFunds = ({List<Category> categories, List<Fund> funds});
typedef _SheetData = ({
  List<Category> categories,
  List<Fund> funds,
  List<Transaction> txns,
});

/// Drives `AddTransactionSheet`: numpad-driven amount entry, category/fund
/// selection (most-used-first), payer, date, note and submit. [prefill]
/// is an optional `@factoryParam`, so this is resolved with
/// `getIt<AddTransactionCubit>(param1: prefill)`.
@injectable
class AddTransactionCubit extends Cubit<AddTransactionState> {
  AddTransactionCubit(
    @factoryParam this.prefill,
    this._watchCategories,
    this._watchFunds,
    this._watchFund,
    this._watchTransactions,
    this._addTransaction,
    this._updateTransaction,
    this._deleteTransaction,
    this._clock,
    this._current,
    this._db,
    this._attachments,
    this._picker,
    this._recognizer,
    this._plus,
  ) : super(
        AddTransactionState.editing(
          type: prefill?.initialType ?? AddTransactionType.expense,
          amountInput: prefill?.amountMinor == null
              ? ''
              : amountInputFromMinor(
                  prefill!.amountMinor!,
                  currency: _current.currency,
                ),
          categoryId: prefill?.categoryId,
          fundId: prefill?.fundId,
          payer:
              prefill?.payer ?? (_current.isUser1 ? Payer.user1 : Payer.user2),
          date: prefill?.occurredOn ?? _clock.now(),
          note: prefill?.note ?? '',
          warrantyUntil: prefill?.warrantyUntil,
        ),
      );

  final AddTransactionPrefill? prefill;
  final WatchCategoriesUseCase _watchCategories;
  final WatchFundsUseCase _watchFunds;
  final WatchFundUseCase _watchFund;
  final WatchTransactionsUseCase _watchTransactions;
  final AddTransactionUseCase _addTransaction;
  final UpdateTransactionUseCase _updateTransaction;
  final DeleteTransactionUseCase _deleteTransaction;
  final Clock _clock;
  final CurrentPartnership _current;
  final AppDatabase _db;
  final AttachmentsRepository _attachments;
  final PhotoPicker _picker;
  final TextRecognizer _recognizer;
  final PlusAccess _plus;

  /// How long `submit` waits for the use case call before giving up and
  /// surfacing `errorCode: 'timeout'` — a watchdog against a call that
  /// never resolves (e.g. a dropped connection), which used to leave the
  /// sheet spinning forever. A `static` field (not an instance one) so
  /// tests can shorten it without threading a constructor param through
  /// every call site / the DI graph.
  static Duration submitTimeout = const Duration(seconds: 15);

  StreamSubscription<_SheetData>? _subscription;
  _SheetData? _data;
  int? _baseSpent;
  Map<String, int>? _baseSpentByCategory;
  bool _listeningToBudget = false;
  StreamSubscription<List<Attachment>>? _receiptsSubscription;
  final List<_StagedReceipt> _stagedReceipts = <_StagedReceipt>[];
  bool _saved = false;
  WarrantyPreset? _warrantyPreset;

  /// The id receipts attach to when editing an existing transaction; on a
  /// new transaction receipts stay staged locally until `submit` succeeds.
  late final String receiptParentId = prefill?.editing?.id ?? newId();

  /// The `Payer` value representing the signed-in user.
  Payer get mePayer => _current.isUser1 ? Payer.user1 : Payer.user2;

  /// The `Payer` value representing the partner.
  Payer get partnerPayer => _current.isUser1 ? Payer.user2 : Payer.user1;

  /// Whether this sheet is editing an existing transaction (opened via
  /// `AddTransactionPrefill.existing`) rather than creating one.
  bool get isEditing => prefill?.editing != null;

  /// Whether the sheet offers a "Thanks" for this expense: an existing
  /// expense in a coupled space that the partner paid (or a shared expense
  /// the partner logged). Solo users never see it.
  bool get canThankPartner {
    final Transaction? editing = prefill?.editing;
    if (editing == null ||
        editing.type != TransactionType.expense ||
        _current.partnerId == null) {
      return false;
    }
    if (editing.paidBy == partnerPayer) return true;
    return editing.paidBy == Payer.shared &&
        _current.authorKind(editing.createdBy) == AuthorKind.partner;
  }

  /// Whether the sheet offers Repeat: only for a new expense, income or
  /// fund deposit, never an edit or a fund withdrawal.
  bool get canRepeat => !isEditing && !isWithdrawal;

  /// Whether the type segment is pinned (see `AddTransactionPrefill.
  /// fixedType`) and shouldn't respond to taps.
  bool get typeLocked => prefill?.fixedType != null;

  /// Subscribes to the live categories/funds/recent-transactions streams
  /// (the last 90 days, for the most-used-first ordering) and kicks off a
  /// one-shot load of the partner's display name. Safe to call again; the
  /// previous subscription is cancelled first.
  void start() {
    if (!_listeningToBudget) {
      _listeningToBudget = true;
      _current.monthlyBudgetCentsListenable.addListener(_onBudgetChanged);
      _plus.listenable.addListener(_onBudgetChanged);
    }
    unawaited(_subscription?.cancel());
    final DateTime since = _clock.now().subtract(const Duration(days: 90));
    _subscription =
        combineLatest(
          combineLatest(
            _watchCategories(),
            _watchFunds(),
            (List<Category> c, List<Fund> f) => (categories: c, funds: f),
          ),
          _watchTransactions(from: since),
          (_CategoriesAndFunds cf, List<Transaction> txns) =>
              (categories: cf.categories, funds: cf.funds, txns: txns),
        ).listen((_SheetData data) {
          final AddTransactionState current = state;
          if (current is! AddTransactionEditing) return;
          final List<Category> ordered = _orderedByUsage(
            data.categories,
            data.txns,
          );
          _data = (categories: ordered, funds: data.funds, txns: data.txns);
          final DateTime now = _clock.now();
          _baseSpent = computeMonthlyBaseSpent(
            transactions: data.txns,
            categories: data.categories,
            today: now,
            excludingTransactionId: prefill?.editing?.id,
          );
          _baseSpentByCategory = computeCategorySpendMap(
            transactions: data.txns,
            categories: data.categories,
            month: DateTime(now.year, now.month),
            excludingTransactionId: prefill?.editing?.id,
          );
          emit(
            _withBudgetPreview(
              _withDefaults(
                current.copyWith(categories: ordered, funds: data.funds),
              ),
            ),
          );
        });
    unawaited(_receiptsSubscription?.cancel());
    if (isEditing) {
      _receiptsSubscription = _attachments
          .watchForTransaction(receiptParentId)
          .listen((List<Attachment> receipts) {
            final AddTransactionState current = state;
            if (current is AddTransactionEditing) {
              emit(current.copyWith(receipts: receipts));
            }
          });
    }
    unawaited(_loadPartnerName());
    unawaited(_loadFundBalance());
  }

  List<Attachment> _stagedAttachments() => <Attachment>[
    for (int i = 0; i < _stagedReceipts.length; i++)
      _stagedReceipts[i].toAttachment(receiptParentId, i),
  ];

  bool _photoOpInFlight = false;
  int _scanEpoch = 0;

  /// Picks a receipt photo (camera or library). On an existing transaction
  /// (edit mode) it persists immediately; on a new transaction it stays
  /// staged locally until Save succeeds, and the temp file is deleted on
  /// discard, removal, or save.
  Future<void> addReceipt({required bool fromCamera}) async {
    final AddTransactionState initial = state;
    if (_photoOpInFlight ||
        initial is! AddTransactionEditing ||
        initial.submitting) {
      return;
    }
    _photoOpInFlight = true;
    try {
      XFile? picked;
      try {
        picked = await _picker.pick(
          fromCamera ? ImageSource.camera : ImageSource.gallery,
        );
      } catch (_) {
        final AddTransactionState current = state;
        if (!isClosed && current is AddTransactionEditing) {
          emit(current.copyWith(errorCode: 'unknown'));
        }
        return;
      }
      if (picked == null) return;
      final AddTransactionState afterPick = state;
      if (isClosed ||
          afterPick is! AddTransactionEditing ||
          afterPick.submitting) {
        await deleteTempScanPhoto(picked.path);
        return;
      }
      _touched = true;
      if (isEditing) {
        try {
          await _attachments.addFromFile(
            receiptParentId,
            picked,
            fromCamera: fromCamera,
            parentType: AttachmentParent.transaction,
          );
        } catch (_) {
          final AddTransactionState latest = state;
          if (!isClosed && latest is AddTransactionEditing) {
            emit(latest.copyWith(errorCode: 'unknown'));
          }
        } finally {
          await deleteTempScanPhoto(picked.path);
        }
        return;
      }
      _stagedReceipts.add(
        _StagedReceipt(id: newId(), file: picked, fromCamera: fromCamera),
      );
      emit(afterPick.copyWith(receipts: _stagedAttachments()));
    } finally {
      _photoOpInFlight = false;
    }
  }

  int _scanSerial = 0;
  int? _scannedAmount;
  DateTime? _scannedDate;

  /// Picks a receipt photo, reads it on the device and fills in the amount
  /// and date it shows (the user still reviews everything and saves as
  /// usual). The photo is staged locally until Save succeeds and deleted
  /// again if removed or dismissed unsaved. A recogniser failure only means
  /// nothing gets filled in.
  Future<void> scanReceipt({required bool fromCamera}) async {
    final AddTransactionState initial = state;
    if (_photoOpInFlight ||
        initial is! AddTransactionEditing ||
        initial.submitting ||
        initial.type != AddTransactionType.expense) {
      return;
    }
    _photoOpInFlight = true;
    final int epoch = _scanEpoch;
    try {
      XFile? picked;
      try {
        picked = await _picker.pick(
          fromCamera ? ImageSource.camera : ImageSource.gallery,
          forScan: true,
        );
      } catch (_) {
        final AddTransactionState current = state;
        if (!isClosed && current is AddTransactionEditing) {
          emit(current.copyWith(scanning: false, errorCode: 'unknown'));
        }
        return;
      }
      if (picked == null) return;
      final AddTransactionState afterPick = state;
      if (isClosed ||
          afterPick is! AddTransactionEditing ||
          afterPick.submitting ||
          afterPick.type != AddTransactionType.expense ||
          _scanEpoch != epoch) {
        await deleteTempScanPhoto(picked.path);
        return;
      }
      _touched = true;
      emit(afterPick.copyWith(scanning: true));
      Analytics.track(
        AnalyticsEvent.scanStarted,
        props: <String, Object?>{
          'kind': 'receipt',
          'source': fromCamera ? 'camera' : 'gallery',
        },
      );
      ReceiptScan scan = const ReceiptScan();
      bool failed = false;
      final int digits = currencyDigits(_current.currency ?? 'EUR');
      try {
        scan = ReceiptParser.parse(
          await _recognizer.recognize(picked.path),
          today: _clock.now(),
          currencyDigits: digits,
        );
      } catch (_) {
        failed = true;
        // Nothing readable: the photo is still kept as the receipt.
      }
      final int? minor = scan.totalMinor(digits);
      final bool foundAmount = minor != null && minor > 0;
      final bool foundDate = scan.date != null;
      final String outcome = failed
          ? 'failed'
          : (foundAmount && foundDate)
          ? 'found'
          : (foundAmount || foundDate)
          ? 'partial'
          : 'none';
      Analytics.track(
        AnalyticsEvent.scanFinished,
        props: <String, Object?>{'kind': 'receipt', 'outcome': outcome},
      );
      final AddTransactionState now = state;
      if (isClosed ||
          now is! AddTransactionEditing ||
          now.submitting ||
          now.type != AddTransactionType.expense ||
          _scanEpoch != epoch) {
        await deleteTempScanPhoto(picked.path);
        if (!isClosed && now is AddTransactionEditing && now.scanning) {
          emit(now.copyWith(scanning: false));
        }
        return;
      }
      if (isEditing) {
        try {
          await _attachments.addFromFile(
            receiptParentId,
            picked,
            fromCamera: fromCamera,
            parentType: AttachmentParent.transaction,
          );
        } catch (_) {
          final AddTransactionState latest = state;
          if (!isClosed && latest is AddTransactionEditing) {
            emit(latest.copyWith(scanning: false, errorCode: 'unknown'));
          }
          return;
        } finally {
          await deleteTempScanPhoto(picked.path);
        }
        final AddTransactionState latest = state;
        if (!isClosed && latest is AddTransactionEditing) {
          emit(_withScan(latest, scan));
        }
        return;
      }
      _stagedReceipts.add(
        _StagedReceipt(id: newId(), file: picked, fromCamera: fromCamera),
      );
      emit(_withScan(now.copyWith(receipts: _stagedAttachments()), scan));
    } finally {
      _photoOpInFlight = false;
    }
  }

  AddTransactionEditing _withScan(AddTransactionEditing s, ReceiptScan scan) {
    final int? minor = scan.totalMinor(
      currencyDigits(_current.currency ?? 'EUR'),
    );
    final bool fillAmount = minor != null && minor > 0;
    final bool fillDate = scan.date != null;
    _scannedAmount = fillAmount ? minor : null;
    _scannedDate = fillDate ? scan.date : null;
    if (fillDate) _warrantyPreset = null;
    return _withBudgetPreview(
      s.copyWith(
        scanning: false,
        amountInput: fillAmount
            ? amountInputFromMinor(minor, currency: _current.currency)
            : s.amountInput,
        date: fillDate ? scan.date! : s.date,
        scanFill: ScanFill(
          amount: fillAmount,
          date: fillDate,
          serial: ++_scanSerial,
        ),
      ),
    );
  }

  Future<void> removeReceipt(String id) async {
    if (!isEditing) {
      final int idx = _stagedReceipts.indexWhere(
        (_StagedReceipt r) => r.id == id,
      );
      if (idx == -1) return;
      final _StagedReceipt removed = _stagedReceipts.removeAt(idx);
      final AddTransactionState current = state;
      if (!isClosed && current is AddTransactionEditing) {
        emit(current.copyWith(receipts: _stagedAttachments()));
      }
      await deleteTempScanPhoto(removed.file.path);
      return;
    }
    await _attachments.remove(id);
  }

  Future<File?> receiptFile(Attachment attachment) {
    if (!isEditing) {
      for (final _StagedReceipt staged in _stagedReceipts) {
        if (staged.id == attachment.id) {
          return Future<File?>.value(File(staged.file.path));
        }
      }
      return Future<File?>.value(null);
    }
    return _attachments.fileFor(attachment);
  }

  bool _touched = false;

  /// Whether closing the sheet now would lose something the user did: a
  /// new transaction with an amount typed, or any field changed since the
  /// sheet opened. Asked by the sheet's dismiss guard.
  bool get isDirty {
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing || _saved) return false;
    if (_touched) return true;
    if (isEditing) return false;
    final int? amount = parseMoney(
      current.amountInput,
      currency: _current.currency,
    );
    return amount != null && amount > 0;
  }

  void typeChanged(AddTransactionType type) {
    if (typeLocked) return;
    _touched = true;
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    final bool changed = type != current.type;
    if (changed) {
      _scanEpoch++;
      _scannedAmount = null;
      _scannedDate = null;
      if (type != AddTransactionType.expense) {
        _warrantyPreset = null;
      }
    }
    emit(
      _withBudgetPreview(
        _withDefaults(
          current.copyWith(
            type: type,
            categoryId: null,
            fundId: null,
            warrantyUntil: type == AddTransactionType.expense
                ? current.warrantyUntil
                : null,
            scanning: changed ? false : current.scanning,
            scanFill: changed || type != AddTransactionType.expense
                ? null
                : current.scanFill,
          ),
        ),
      ),
    );
  }

  /// Fills in the category (or fund) a new transaction starts with: the one
  /// used by the most recently saved transaction of this kind, else the
  /// first (most-used) category; a fund only when there is exactly one.
  /// Never touches an edit, and never overrides a choice already made.
  AddTransactionEditing _withDefaults(AddTransactionEditing s) {
    final _SheetData? data = _data;
    if (isEditing || data == null) return s;
    if (s.type == AddTransactionType.fund) {
      if (s.fundId != null || data.funds.length != 1) return s;
      return s.copyWith(fundId: data.funds.single.id);
    }
    if (s.categoryId != null) return s;
    final CategoryKind kind = s.type == AddTransactionType.income
        ? CategoryKind.income
        : CategoryKind.expense;
    final TransactionType txType = s.type == AddTransactionType.income
        ? TransactionType.income
        : TransactionType.expense;
    final Set<String> offered = {
      for (final Category c in data.categories)
        if (c.kind == kind && !c.isSystem) c.id,
    };
    if (offered.isEmpty) return s;
    final String? hinted = kind == CategoryKind.expense
        ? matchCategoryByHints(<Category>[
            for (final Category c in data.categories)
              if (offered.contains(c.id)) c,
          ], prefill?.categoryHints ?? const <String>[])
        : null;
    if (hinted != null) return s.copyWith(categoryId: hinted);
    Transaction? last;
    for (final Transaction t in data.txns) {
      if (t.type != txType || !offered.contains(t.categoryId)) continue;
      if (last == null || t.updatedAt.isAfter(last.updatedAt)) last = t;
    }
    final String id =
        last?.categoryId ??
        data.categories
            .firstWhere((Category c) => c.kind == kind && !c.isSystem)
            .id;
    return s.copyWith(categoryId: id);
  }

  /// Numpad key handler: digits, `','` and `'backspace'`. Strips leading
  /// zeros (`'0'` then `'5'` -> `'5'`, not `'05'`), allows at most one
  /// comma, and ignores digits once two decimals have been typed.
  void keyPressed(String key) {
    _touched = true;
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    final int decimals = currencyDigits(_current.currency ?? 'EUR');
    final String next = switch (key) {
      'clear' => '',
      // A leading decimal separator reads as "0,".
      ',' when current.amountInput.isEmpty && decimals > 0 => '0,',
      _ => applyNumpadKey(current.amountInput, key, decimals: decimals),
    };
    emit(_withBudgetPreview(current.copyWith(amountInput: next)));
  }

  void selectCategory(String categoryId) {
    _touched = true;
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    emit(_withBudgetPreview(current.copyWith(categoryId: categoryId)));
  }

  void selectFund(String fundId) {
    _touched = true;
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    emit(current.copyWith(fundId: fundId));
  }

  void selectPayer(Payer payer) {
    _touched = true;
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    emit(current.copyWith(payer: payer));
  }

  void selectDate(DateTime date) {
    _touched = true;
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    // The preset was relative to the old expense date.
    _warrantyPreset = null;
    emit(_withBudgetPreview(current.copyWith(date: date)));
  }

  void selectRepeat(Frequency? repeat) {
    _touched = true;
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    emit(current.copyWith(repeat: repeat));
  }

  void selectWarranty(DateTime? warrantyUntil, {WarrantyPreset? preset}) {
    _touched = true;
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    final DateTime? normalized = warrantyUntil == null
        ? null
        : dateOnly(warrantyUntil);
    _warrantyPreset = normalized == null
        ? null
        : (preset ?? matchingWarrantyPreset(current.date, normalized));
    emit(current.copyWith(warrantyUntil: normalized));
  }

  void noteChanged(String note) {
    _touched = true;
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    emit(current.copyWith(note: note));
  }

  /// Whether [AddTransactionPrefill.fixedType] pins this sheet to a fund
  /// withdrawal (`FundActionButtons`' Withdraw button) — used by the
  /// sheet to guard Save against an amount over [AddTransactionEditing.
  /// fundBalance] and show the "Available: € x" caption.
  bool get isWithdrawal => prefill?.fixedType == TransactionType.fundWithdrawal;

  /// Clears a surfaced [AddTransactionEditing.errorCode] once the sheet
  /// has shown it (its `BlocListener` calls this right after the
  /// SnackBar), so the same failure can fire again on a second attempt —
  /// `BlocListener` only reacts to a *change*, so a code left in place
  /// would never re-trigger the listener for a repeat of the same error.
  void clearError() {
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing || current.errorCode == null) {
      return;
    }
    emit(current.copyWith(errorCode: null));
  }

  /// Validates, then either updates the transaction being edited
  /// ([isEditing]) or calls `addTransaction`: `fund` always maps to
  /// `fundDeposit` with `Payer.shared` (deposits are always shared)
  /// unless [AddTransactionPrefill.fixedType] pins a different type (e.g.
  /// Withdraw's `fundWithdrawal`, or an edit's original type). Does
  /// nothing (no state change) if the amount isn't a positive number, or
  /// a category/fund hasn't been chosen — the sheet's Save button is
  /// disabled in that case, so this is a defensive no-op, not the
  /// primary guard.
  ///
  /// The use case call is raced against [submitTimeout]: if it hasn't
  /// resolved by then, this gives up and surfaces `errorCode: 'timeout'`
  /// rather than leaving the sheet's Save button spinning forever with
  /// no way out. Any other failure — `FinanceFailure` (e.g. a partner's
  /// concurrent withdrawal made this one exceed the fund's balance after
  /// all, despite the sheet's own guard) or anything else thrown —
  /// resets [AddTransactionEditing.submitting] and sets [AddTransactionEditing.
  /// errorCode] on the *original* editing state instead of replacing it,
  /// so the amount/category/note/etc the user typed survive the failure.
  Future<void> submit() async {
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing ||
        current.submitting ||
        current.scanning) {
      return;
    }
    final int? amount = parseMoney(
      current.amountInput,
      currency: _current.currency,
    );
    if (amount == null || amount <= 0) return;
    final bool isFund = current.type == AddTransactionType.fund;
    if (isFund && current.fundId == null) return;
    if (!isFund && current.categoryId == null) return;

    emit(current.copyWith(submitting: true, errorCode: null));
    final TransactionType type =
        prefill?.fixedType ??
        switch (current.type) {
          AddTransactionType.expense => TransactionType.expense,
          AddTransactionType.income => TransactionType.income,
          AddTransactionType.fund => TransactionType.fundDeposit,
        };
    final String? categoryId = isFund ? null : current.categoryId;
    final String? fundId = isFund ? current.fundId : null;
    final Payer paidBy = isFund ? Payer.shared : current.payer;
    final String? note = current.note.trim().isEmpty
        ? null
        : current.note.trim();
    final DateTime? warrantyUntil = type == TransactionType.expense
        ? current.warrantyUntil
        : null;
    try {
      final Transaction? editing = prefill?.editing;
      if (editing != null) {
        final bool hadWarranty = editing.warrantyUntil != null;
        final bool clearWarranty = hadWarranty && warrantyUntil == null;
        await Future.any([
          _updateTransaction(
            editing.id,
            amount: amount,
            type: type,
            categoryId: categoryId,
            clearCategory: isFund,
            fundId: fundId,
            clearFund: !isFund,
            paidBy: paidBy,
            occurredOn: current.date,
            // The split is not editable any more; an edit keeps whatever
            // share is stored (5000 for everything saved from now on).
            user1ShareBps: editing.user1ShareBps,
            note: note,
            clearNote: note == null,
            warrantyUntil: warrantyUntil,
            clearWarranty: clearWarranty,
          ),
        ]).timeout(submitTimeout);
        _saved = true;
        _trackScanAppliedIfNeeded(current, amount);
        _trackWarrantyChange(
          previous: editing.warrantyUntil,
          next: warrantyUntil,
          expenseDate: current.date,
        );
        if (warrantyUntil != null &&
            (!hadWarranty ||
                !isSameCalendarDay(editing.warrantyUntil!, warrantyUntil))) {
          _requestWarrantyPermission();
        }
        if (!isClosed) {
          emit(
            AddTransactionState.saved(
              editing.copyWith(
                amount: amount,
                type: type,
                categoryId: categoryId,
                fundId: fundId,
                paidBy: paidBy,
                occurredOn: current.date,
                note: note,
                warrantyUntil: warrantyUntil,
              ),
            ),
          );
        }
        return;
      }
      final Transaction transaction = await Future.any([
        _addTransaction(
          amount: amount,
          type: type,
          categoryId: categoryId,
          fundId: fundId,
          paidBy: paidBy,
          occurredOn: current.date,
          note: note,
          sourceItemId: prefill?.sourceItemId,
          warrantyUntil: warrantyUntil,
          repeat: current.repeat,
        ),
      ]).timeout(submitTimeout);
      _saved = true;
      _trackScanAppliedIfNeeded(current, amount);
      _trackWarrantyChange(
        previous: null,
        next: warrantyUntil,
        expenseDate: current.date,
      );
      if (warrantyUntil != null) {
        _requestWarrantyPermission();
      }
      bool receiptAttachFailed = false;
      final List<_StagedReceipt> staged = List<_StagedReceipt>.of(
        _stagedReceipts,
      );
      _stagedReceipts.clear();
      for (final _StagedReceipt receipt in staged) {
        try {
          await _attachments.addFromFile(
            transaction.id,
            receipt.file,
            fromCamera: receipt.fromCamera,
            parentType: AttachmentParent.transaction,
          );
        } catch (_) {
          receiptAttachFailed = true;
        } finally {
          await deleteTempScanPhoto(receipt.file.path);
        }
      }
      if (!isClosed) {
        emit(
          AddTransactionState.saved(
            transaction,
            receiptAttachFailed: receiptAttachFailed,
          ),
        );
      }
    } on TimeoutException {
      if (!isClosed) {
        emit(current.copyWith(submitting: false, errorCode: 'timeout'));
      }
    } on FinanceFailure catch (e) {
      if (!isClosed) {
        emit(current.copyWith(submitting: false, errorCode: e.code));
      }
    } catch (_) {
      if (!isClosed) {
        emit(current.copyWith(submitting: false, errorCode: 'unknown'));
      }
    }
  }

  /// Deletes the transaction being edited ([isEditing]); the sheet asks
  /// for confirmation first. Emits `deleted`, or sets `errorCode` and keeps
  /// the sheet open when it fails.
  Future<void> delete() async {
    final AddTransactionState current = state;
    final Transaction? editing = prefill?.editing;
    if (current is! AddTransactionEditing || editing == null) return;
    emit(current.copyWith(submitting: true, errorCode: null));
    try {
      await _deleteTransaction(editing.id).timeout(submitTimeout);
      _saved = true;
      if (!isClosed) emit(const AddTransactionState.deleted());
    } on TimeoutException {
      if (!isClosed) {
        emit(current.copyWith(submitting: false, errorCode: 'timeout'));
      }
    } on FinanceFailure catch (e) {
      if (!isClosed) {
        emit(current.copyWith(submitting: false, errorCode: e.code));
      }
    } catch (_) {
      if (!isClosed) {
        emit(current.copyWith(submitting: false, errorCode: 'unknown'));
      }
    }
  }

  void _trackScanAppliedIfNeeded(AddTransactionEditing current, int amount) {
    if (_scannedAmount == null && _scannedDate == null) return;
    final DateTime? scannedDate = _scannedDate;
    final bool amountEdited =
        _scannedAmount != null && amount != _scannedAmount;
    final bool dateEdited =
        scannedDate != null &&
        (current.date.year != scannedDate.year ||
            current.date.month != scannedDate.month ||
            current.date.day != scannedDate.day);
    Analytics.track(
      AnalyticsEvent.scanApplied,
      props: <String, Object?>{
        'kind': 'receipt',
        'amountEdited': amountEdited,
        'dateEdited': dateEdited,
      },
    );
  }

  void _trackWarrantyChange({
    required DateTime? previous,
    required DateTime? next,
    required DateTime expenseDate,
  }) {
    if (previous != null && next == null) {
      Analytics.track(AnalyticsEvent.warrantyCleared);
      return;
    }
    if (next != null &&
        (previous == null || !isSameCalendarDay(previous, next))) {
      final WarrantyPreset preset =
          _warrantyPreset ?? matchingWarrantyPreset(expenseDate, next);
      Analytics.track(
        AnalyticsEvent.warrantySet,
        props: <String, Object?>{'preset': preset.analyticsValue},
      );
    }
  }

  void _requestWarrantyPermission() {
    if (getIt.isRegistered<WarrantyReminderScheduler>()) {
      unawaited(getIt<WarrantyReminderScheduler>().requestPermission());
    }
  }

  Future<void> _loadPartnerName() async {
    final String? partnerId = _current.partnerId;
    final ProfileRow? partner = partnerId == null
        ? null
        : await _db.partnershipDao.getProfile(partnerId);
    final AddTransactionState current = state;
    if (!isClosed && current is AddTransactionEditing) {
      emit(
        current.copyWith(partnerName: firstNameOrNull(partner?.displayName)),
      );
    }
  }

  /// One-shot load of the selected fund's balance, for the withdraw
  /// guard/caption. Deliberately a single snapshot (`.first`), not a
  /// live subscription like [_watchFunds] above: the guard is a UX
  /// nicety against the common case, not the source of truth — the
  /// repository itself re-checks the balance at submit time and still
  /// throws `FinanceFailure('insufficient_funds')` if a concurrent
  /// change (e.g. the partner withdrawing at the same time) made this
  /// no longer fit, which `submit`'s `catch` surfaces as usual.
  Future<void> _loadFundBalance() async {
    final String? fundId = prefill?.fundId;
    if (fundId == null) return;
    final Fund? fund = await _watchFund(fundId).first;
    final AddTransactionState current = state;
    if (!isClosed && current is AddTransactionEditing) {
      emit(current.copyWith(fundBalance: fund?.balance));
    }
  }

  static List<Category> _orderedByUsage(
    List<Category> categories,
    List<Transaction> transactions,
  ) {
    final Map<String, int> counts = {};
    for (final Transaction t in transactions) {
      final String? id = t.categoryId;
      if (id != null) counts[id] = (counts[id] ?? 0) + 1;
    }
    final List<Category> sorted = [...categories];
    sorted.sort((a, b) {
      final int diff = (counts[b.id] ?? 0) - (counts[a.id] ?? 0);
      return diff != 0 ? diff : a.name.compareTo(b.name);
    });
    return sorted;
  }

  void _onBudgetChanged() {
    final AddTransactionState current = state;
    if (current is AddTransactionEditing && !isClosed) {
      emit(_withBudgetPreview(current));
    }
  }

  AddTransactionEditing _withBudgetPreview(AddTransactionEditing s) {
    final TransactionType effectiveType =
        prefill?.fixedType ??
        switch (s.type) {
          AddTransactionType.expense => TransactionType.expense,
          AddTransactionType.income => TransactionType.income,
          AddTransactionType.fund => TransactionType.fundDeposit,
        };
    final bool excludedCategory =
        s.categoryId != null &&
        excludedSpendingCategoryIds(s.categories).contains(s.categoryId);
    final int? typedAmount = parseMoney(
      s.amountInput,
      currency: _current.currency,
    );
    final bool isExpense = effectiveType == TransactionType.expense;
    Category? selectedCategory;
    if (isExpense && s.categoryId != null) {
      for (final Category c in s.categories) {
        if (c.id == s.categoryId) {
          selectedCategory = c;
          break;
        }
      }
    }
    // Category budgets are a Plus feature; without Plus the one-line preview
    // falls back to the free monthly limit.
    final int? categoryBudget =
        selectedCategory != null &&
            !selectedCategory.isSystem &&
            _plus.allows(PlusFeature.budgets)
        ? selectedCategory.monthlyBudgetMinor
        : null;
    if (categoryBudget != null &&
        categoryBudget > 0 &&
        _baseSpentByCategory != null) {
      return s.copyWith(
        budgetPreview: computeMonthlyBudgetPreview(
          limit: categoryBudget,
          baseSpent: _baseSpentByCategory![selectedCategory!.id] ?? 0,
          typedAmount: typedAmount,
          isExpense: true,
          date: s.date,
          today: _clock.now(),
          categoryName: selectedCategory.name,
        ),
      );
    }
    return s.copyWith(
      budgetPreview: computeMonthlyBudgetPreview(
        limit: _current.monthlyBudgetCents,
        baseSpent: _baseSpent,
        typedAmount: typedAmount,
        isExpense: isExpense,
        date: s.date,
        today: _clock.now(),
        isExcludedCategory: excludedCategory,
      ),
    );
  }

  @override
  Future<void> close() async {
    if (_listeningToBudget) {
      _current.monthlyBudgetCentsListenable.removeListener(_onBudgetChanged);
      _plus.listenable.removeListener(_onBudgetChanged);
      _listeningToBudget = false;
    }
    await _subscription?.cancel();
    await _receiptsSubscription?.cancel();
    final List<_StagedReceipt> staged = List<_StagedReceipt>.of(
      _stagedReceipts,
    );
    _stagedReceipts.clear();
    for (final _StagedReceipt receipt in staged) {
      await deleteTempScanPhoto(receipt.file.path);
    }
    return super.close();
  }
}

/// A picked or scanned receipt photo held locally in [AddTransactionCubit]
/// until the new transaction is actually saved.
class _StagedReceipt {
  const _StagedReceipt({
    required this.id,
    required this.file,
    required this.fromCamera,
  });

  final String id;
  final XFile file;
  final bool fromCamera;

  Attachment toAttachment(String parentId, int position) => Attachment(
    id: id,
    parentType: AttachmentParent.transaction,
    parentId: parentId,
    localPath: file.path,
    width: 0,
    height: 0,
    position: position,
  );
}
