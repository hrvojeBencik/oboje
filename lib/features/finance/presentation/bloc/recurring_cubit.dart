import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/util/undo_snackbar.dart';
import '../../../../core/session/current_partnership.dart';
import '../../data/combine_latest.dart';
import '../../data/recurring_materializer.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/recurring_rule.dart';
import '../../domain/usecases/delete_rule_use_case.dart';
import '../../domain/usecases/set_rule_active_use_case.dart';
import '../../domain/usecases/watch_categories_use_case.dart';
import '../../domain/usecases/watch_funds_use_case.dart';
import '../../domain/usecases/watch_rules_use_case.dart';
import 'recurring_state.dart';
import '../../../../core/util/first_name.dart';

typedef _RulesAndCategories = ({
  List<RecurringRule> rules,
  List<Category> categories,
});
typedef _AllData = ({
  List<RecurringRule> rules,
  List<Category> categories,
  List<Fund> funds,
});

/// Drives `RecurringScreen`: the live rules/categories/funds streams,
/// the active `Switch` on each row, and delete-with-undo (same pattern
/// as `FinanceCubit.deleteTransaction`,
/// ../../../finance/presentation/bloc/finance_cubit.dart).
@injectable
class RecurringCubit extends Cubit<RecurringState> {
  RecurringCubit(
    this._watchRules,
    this._watchCategories,
    this._watchFunds,
    this._setRuleActive,
    this._deleteRule,
    this._current,
    this._db,
    this._materializer,
  ) : super(const RecurringState.loading());

  final WatchRulesUseCase _watchRules;
  final WatchCategoriesUseCase _watchCategories;
  final WatchFundsUseCase _watchFunds;
  final SetRuleActiveUseCase _setRuleActive;
  final DeleteRuleUseCase _deleteRule;
  final CurrentPartnership _current;
  final AppDatabase _db;
  final RecurringMaterializer _materializer;

  /// Delay before a pending delete is actually sent to the repository.
  /// See `ListsCubit.undoDelay` for why this is mutable.
  static Duration undoDelay = kUndoDelay;

  StreamSubscription<_AllData>? _subscription;
  _AllData? _lastData;
  String? _partnerName;
  Timer? _undoTimer;
  RecurringRule? _pendingDelete;

  /// Subscribes to the live streams. Safe to call again; the previous
  /// subscription is cancelled first.
  void start() {
    unawaited(_subscription?.cancel());
    _subscription =
        combineLatest(
          combineLatest(
            _watchRules(),
            _watchCategories(),
            (List<RecurringRule> r, List<Category> c) =>
                (rules: r, categories: c),
          ),
          _watchFunds(),
          (_RulesAndCategories rc, List<Fund> funds) =>
              (rules: rc.rules, categories: rc.categories, funds: funds),
        ).listen(
          (_AllData data) {
            _lastData = data;
            _emitBuilt();
          },
          onError: (Object _, StackTrace _) =>
              emit(const RecurringState.error()),
        );
    unawaited(_loadPartnerName());
  }

  /// Activates/deactivates the rule. Activating one whose first run is
  /// today (or earlier) must materialise its transaction immediately
  /// rather than waiting for the next app launch/resume — see
  /// `RecurringMaterializer` for the pull side of that contract.
  Future<void> setRuleActive(String ruleId, bool isActive) async {
    await _setRuleActive(ruleId, isActive);
    if (isActive) {
      await _materializer.run();
    }
  }

  /// Removes the rule with [id] from view immediately and schedules its
  /// repository deletion after [undoDelay] unless [undoDelete] cancels
  /// it first, mirroring `FinanceCubit.deleteTransaction`.
  void deleteRule(String id) {
    final _AllData? data = _lastData;
    if (data == null) return;
    RecurringRule? target;
    for (final RecurringRule r in data.rules) {
      if (r.id == id) target = r;
    }
    if (target == null) return;
    unawaited(_flushPendingDelete());
    _pendingDelete = target;
    _emitBuilt();
    _undoTimer = Timer(undoDelay, () {
      _pendingDelete = null;
      unawaited(_deleteRule(id));
    });
  }

  void undoDelete() {
    _undoTimer?.cancel();
    _undoTimer = null;
    _pendingDelete = null;
    _emitBuilt();
  }

  void _emitBuilt() {
    final _AllData? data = _lastData;
    if (data == null) return;
    final RecurringRule? pending = _pendingDelete;
    final List<RecurringRule> visible = pending == null
        ? data.rules
        : [
            for (final RecurringRule r in data.rules)
              if (r.id != pending.id) r,
          ];
    emit(
      RecurringState.loaded(
        rules: visible,
        categories: data.categories,
        funds: data.funds,
        pendingDelete: pending,
        partnerName: _partnerName,
      ),
    );
  }

  Future<void> _loadPartnerName() async {
    final String? partnerId = _current.partnerId;
    final ProfileRow? partner = partnerId == null
        ? null
        : await _db.partnershipDao.getProfile(partnerId);
    _partnerName = firstNameOrNull(partner?.displayName);
    _emitBuilt();
  }

  Future<void> _flushPendingDelete() async {
    final RecurringRule? pending = _pendingDelete;
    if (pending == null) return;
    _undoTimer?.cancel();
    _undoTimer = null;
    _pendingDelete = null;
    await _deleteRule(pending.id);
  }

  @override
  Future<void> close() async {
    await _flushPendingDelete();
    await _subscription?.cancel();
    return super.close();
  }
}
