import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/session/current_partnership.dart';
import '../../data/combine_latest.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/usecases/delete_fund_use_case.dart';
import '../../domain/usecases/watch_fund_use_case.dart';
import '../../domain/usecases/watch_transactions_use_case.dart';
import 'fund_detail_state.dart';
import '../../../../core/util/first_name.dart';

/// Drives `FundDetailScreen`: the live fund + its transaction history
/// (`watchTransactions(fundId:)`), and delete. Deposit/Withdraw and Edit
/// are handled by `AddTransactionSheet`/`FundFormSheet` directly, not by
/// this cubit. `fundId` is a `@factoryParam`, so this is resolved with
/// `getIt<FundDetailCubit>(param1: fundId)`.
@injectable
class FundDetailCubit extends Cubit<FundDetailState> {
  FundDetailCubit(
    @factoryParam this.fundId,
    this._watchFund,
    this._watchTransactions,
    this._deleteFund,
    this._current,
    this._db,
  ) : super(const FundDetailState.loading());

  final String fundId;
  final WatchFundUseCase _watchFund;
  final WatchTransactionsUseCase _watchTransactions;
  final DeleteFundUseCase _deleteFund;
  final CurrentPartnership _current;
  final AppDatabase _db;

  StreamSubscription<({Fund? fund, List<Transaction> history})>? _subscription;
  String? _myName;
  String? _partnerName;

  /// Subscribes to the live fund + history streams. Safe to call again;
  /// the previous subscription is cancelled first.
  void start() {
    unawaited(_subscription?.cancel());
    _subscription =
        combineLatest(
          _watchFund(fundId),
          _watchTransactions(fundId: fundId),
          (Fund? fund, List<Transaction> history) =>
              (fund: fund, history: history),
        ).listen((data) {
          emit(
            data.fund == null
                ? const FundDetailState.missing()
                : FundDetailState.loaded(
                    data.fund!,
                    data.history,
                    myName: _myName,
                    partnerName: _partnerName,
                  ),
          );
        });
    unawaited(_loadNames());
  }

  /// Throws `FinanceFailure('fund_not_empty')`
  /// (../../domain/finance_failure.dart) when the fund's balance isn't
  /// zero, or `FinanceFailure('fund_in_use')` when a recurring rule still
  /// references the fund; the caller (`FundDetailMenu`) shows either as a
  /// SnackBar.
  Future<void> deleteFund() => _deleteFund(fundId);

  Future<void> _loadNames() async {
    final String? userId = _current.userId;
    final String? partnerId = _current.partnerId;
    final ProfileRow? me = userId == null
        ? null
        : await _db.partnershipDao.getProfile(userId);
    final ProfileRow? partner = partnerId == null
        ? null
        : await _db.partnershipDao.getProfile(partnerId);
    _myName = firstNameOrNull(me?.displayName);
    _partnerName = firstNameOrNull(partner?.displayName);
    final FundDetailState current = state;
    if (current is FundDetailLoaded) {
      emit(
        FundDetailState.loaded(
          current.fund,
          current.history,
          myName: _myName,
          partnerName: _partnerName,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
