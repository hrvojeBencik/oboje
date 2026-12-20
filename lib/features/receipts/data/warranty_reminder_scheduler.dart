import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/daos/attachments_dao.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/l10n/locale_cubit.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/notifications/notification_ids.dart';
import '../../../core/plus/plus_access.dart';
import '../../../core/session/current_partnership.dart';
import '../../../core/util/clock.dart';
import '../domain/warranty_notification.dart';
import '../domain/warranty_reminder_plan.dart';

const Duration _defaultDebounce = Duration(milliseconds: 300);

/// Keeps local warranty-expiry reminders scheduled for the active partnership
/// while Oboje Plus is active.
///
/// Re-plans whenever:
/// - transactions with warranties change (live Drift stream, debounced);
/// - the partnership is set, switched, or cleared;
/// - Oboje Plus turns on or lapses;
/// - the app resumes (`LifecycleSync` hook) or the language changes (`main.dart`).
///
/// Never asks for notification permission at startup; [requestPermission] is
/// called when the user explicitly saves an expense with a warranty.
/// Cancels only its own notification ids (`isWarrantyNotificationId`).
@lazySingleton
class WarrantyReminderScheduler {
  WarrantyReminderScheduler(
    this._db,
    this._gateway,
    this._plus,
    this._current,
    this._locale,
    this._clock, {
    @ignoreParam Duration debounce = _defaultDebounce,
  }) : _debounceDuration = debounce;

  final AppDatabase _db;
  final NotificationGateway _gateway;
  final PlusAccess _plus;
  final CurrentPartnership _current;
  final LocaleCubit _locale;
  final Clock _clock;
  final Duration _debounceDuration;

  bool _started = false;

  /// True after [stop]; in-flight and queued plans must not schedule anything.
  bool _stopped = false;
  String? _attachedPartnershipId;
  StreamSubscription<List<WarrantyTransactionRow>>? _sub;
  Timer? _debounceTimer;
  List<WarrantyTransactionRow>? _latestRows;
  Future<void>? _queue;

  /// Subscribes to partnership, Plus status, and live warranty rows. Idempotent.
  void start() {
    if (_started) return;
    _started = true;
    _stopped = false;
    _current.partnershipIdListenable.addListener(_onSessionChanged);
    _plus.listenable.addListener(_onPlusChanged);
    _onSessionChanged();
  }

  /// Detaches every listener/subscription and cancels scheduled warranty
  /// reminders (e.g. on sign-out or test teardown).
  Future<void> stop() async {
    _current.partnershipIdListenable.removeListener(_onSessionChanged);
    _plus.listenable.removeListener(_onPlusChanged);
    _started = false;
    _stopped = true;
    _detachStream();
    try {
      await _enqueue(_cancelOwn);
    } on Object catch (error) {
      debugPrint(
        'WarrantyReminderScheduler: cancelling reminders failed: $error',
      );
    }
  }

  void _onSessionChanged() {
    final String? partnershipId = _current.partnershipId;
    if (partnershipId == null) {
      _detachStream();
      unawaited(_enqueue(_cancelOwn));
      return;
    }
    if (_attachedPartnershipId != partnershipId) {
      _detachStream();
      _attachedPartnershipId = partnershipId;
      _sub = _db.attachmentsDao
          .watchWarrantyTransactions(partnershipId)
          .listen(
            (List<WarrantyTransactionRow> rows) {
              _latestRows = rows;
              _scheduleDebouncedPlan();
            },
            onError: (Object error) {
              debugPrint('WarrantyReminderScheduler: stream error: $error');
            },
          );
    }
    unawaited(reschedule());
  }

  void _onPlusChanged() => unawaited(reschedule());

  void _detachStream() {
    unawaited(_sub?.cancel());
    _sub = null;
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _attachedPartnershipId = null;
    _latestRows = null;
  }

  void _scheduleDebouncedPlan() {
    _debounceTimer?.cancel();
    if (_debounceDuration == Duration.zero) {
      unawaited(reschedule());
      return;
    }
    _debounceTimer = Timer(_debounceDuration, () => unawaited(reschedule()));
  }

  /// Requests OS notification permission (when the user sets a warranty) and
  /// re-plans reminders right away.
  Future<void> requestPermission() async {
    await _gateway.requestPermission();
    await reschedule();
  }

  /// Cancels and re-plans warranty reminders. Calls run serially so
  /// overlapping triggers never interleave with sign-out cancellation.
  Future<void> reschedule() => _enqueue(_plan);

  Future<void> _enqueue(Future<void> Function() job) {
    final Future<void>? previous = _queue;
    final Future<void> next = previous == null
        ? job()
        : previous.then((_) => job());
    final Future<void> tail = next.catchError((Object _) {});
    _queue = tail;
    unawaited(
      tail.whenComplete(() {
        if (identical(_queue, tail)) _queue = null;
      }),
    );
    return next;
  }

  Future<void> _plan() async {
    if (_stopped) return;
    await _cancelOwn();
    final String? partnershipId = _current.partnershipId;
    if (_stopped || partnershipId == null || !_plus.canUseReceipts) return;

    final List<WarrantyTransactionRow> rows =
        _latestRows ??
        await _db.attachmentsDao.getWarrantyTransactions(partnershipId);
    if (_stopped ||
        _current.partnershipId != partnershipId ||
        !_plus.canUseReceipts) {
      return;
    }

    final Locale locale = currentAppLocale(_locale.state);
    final AppLocalizations l10n = lookupAppLocalizations(locale);
    final List<WarrantyReminderCandidate> candidates =
        <WarrantyReminderCandidate>[
          for (final WarrantyTransactionRow row in rows)
            if (row.transaction.warrantyUntil != null)
              WarrantyReminderCandidate(
                transactionId: row.transaction.id,
                title: _titleFor(row, l10n),
                warrantyUntil: row.transaction.warrantyUntil!,
              ),
        ];

    final List<PlannedWarrantyReminder> planned = planWarrantyReminders(
      candidates,
      now: _clock.now(),
      limit: warrantyNotificationCount,
    );

    for (int i = 0; i < planned.length; i++) {
      if (_stopped ||
          _current.partnershipId != partnershipId ||
          !_plus.canUseReceipts) {
        await _cancelOwn();
        return;
      }
      final PlannedWarrantyReminder item = planned[i];
      final String formattedDate = _formatDate(item.warrantyUntil, locale);
      await _gateway.schedule(
        id: warrantyNotificationIdBase + i,
        title: l10n.warrantyNotificationTitle,
        body: l10n.warrantyNotificationBody(item.title, formattedDate),
        at: item.fireAt,
        payload: warrantyNotificationPayload(item.transactionId),
      );
    }
  }

  Future<void> _cancelOwn() async {
    for (final int id in await _gateway.pendingIds()) {
      if (isWarrantyNotificationId(id)) {
        await _gateway.cancel(id);
      }
    }
  }

  static String _titleFor(WarrantyTransactionRow row, AppLocalizations l10n) {
    final String note = row.transaction.note?.trim() ?? '';
    if (note.isNotEmpty) return note;
    final String category = row.category?.name.trim() ?? '';
    if (category.isNotEmpty) return category;
    return l10n.typeExpense;
  }

  static String _formatDate(DateTime date, Locale locale) {
    try {
      return DateFormat('d MMM yyyy', locale.languageCode).format(date);
    } catch (_) {
      return DateFormat('d MMM yyyy').format(date);
    }
  }
}
