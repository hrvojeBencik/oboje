import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/money.dart';
import '../../../pairing/domain/repositories/partnership_repository.dart';
import '../../../pairing/domain/usecases/set_partnership_monthly_budget_use_case.dart';
import '../../../session/presentation/bloc/session_cubit.dart';

/// UI state for [EditMonthlyBudgetCubit].
class EditMonthlyBudgetState {
  const EditMonthlyBudgetState({
    required this.amountInput,
    required this.hasExistingLimit,
    this.saving = false,
    this.removing = false,
    this.errorCode,
    this.done = false,
  });

  final String amountInput;
  final bool hasExistingLimit;
  final bool saving;
  final bool removing;

  /// `'offline'` when the device cannot reach the server, `'failed'` for any
  /// other RPC error, or `null` when there is no error.
  final String? errorCode;

  /// Set to `true` once save or remove succeeds, telling the sheet to pop.
  final bool done;

  bool get isBusy => saving || removing;

  EditMonthlyBudgetState copyWith({
    String? amountInput,
    bool? hasExistingLimit,
    bool? saving,
    bool? removing,
    String? errorCode,
    bool clearError = false,
    bool? done,
  }) {
    return EditMonthlyBudgetState(
      amountInput: amountInput ?? this.amountInput,
      hasExistingLimit: hasExistingLimit ?? this.hasExistingLimit,
      saving: saving ?? this.saving,
      removing: removing ?? this.removing,
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
      done: done ?? this.done,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EditMonthlyBudgetState &&
          other.amountInput == amountInput &&
          other.hasExistingLimit == hasExistingLimit &&
          other.saving == saving &&
          other.removing == removing &&
          other.errorCode == errorCode &&
          other.done == done;

  @override
  int get hashCode => Object.hash(
    amountInput,
    hasExistingLimit,
    saving,
    removing,
    errorCode,
    done,
  );
}

/// Drives `MonthlyBudgetSheet`: numpad-driven amount entry, saving a new
/// monthly spending limit, or removing the existing one. Needs the server
/// (matching `ChangeCurrencyCubit`), so offline attempts report `'offline'`.
@injectable
class EditMonthlyBudgetCubit extends Cubit<EditMonthlyBudgetState> {
  EditMonthlyBudgetCubit(this._setBudget, this._session, this._current)
    : super(
        EditMonthlyBudgetState(
          amountInput: _current.monthlyBudgetCents == null
              ? ''
              : amountInputFromMinor(
                  _current.monthlyBudgetCents!,
                  currency: _current.currency,
                ),
          hasExistingLimit: _current.monthlyBudgetCents != null,
        ),
      );

  final SetPartnershipMonthlyBudgetUseCase _setBudget;
  final SessionCubit _session;
  final CurrentPartnership _current;

  /// How long to wait for the server before giving the sheet back. Mutable
  /// only so tests can shorten it.
  static Duration requestTimeout = const Duration(seconds: 15);

  /// Parses [EditMonthlyBudgetState.amountInput] in the partnership's currency.
  int? get parsedAmount =>
      parseMoney(state.amountInput, currency: _current.currency);

  /// Whether Save can be tapped right now.
  bool get canSave {
    if (state.isBusy) return false;
    final int? amount = parsedAmount;
    return amount != null && amount > 0;
  }

  /// Numpad key handler matching `AddTransactionCubit.keyPressed`.
  void keyPressed(String key) {
    if (state.isBusy) return;
    final int decimals = currencyDigits(_current.currency ?? 'EUR');
    final String next = switch (key) {
      'clear' => '',
      ',' when state.amountInput.isEmpty && decimals > 0 => '0,',
      _ => applyNumpadKey(state.amountInput, key, decimals: decimals),
    };
    emit(state.copyWith(amountInput: next, clearError: true));
  }

  /// Saves the entered positive limit to the partnership.
  Future<void> save() async {
    final int? amount = parsedAmount;
    if (state.isBusy || amount == null || amount <= 0) return;
    if (_session.isOffline) {
      emit(state.copyWith(errorCode: 'offline'));
      return;
    }
    emit(state.copyWith(saving: true, clearError: true));
    try {
      await _setBudget(amount).timeout(requestTimeout);
      if (!isClosed) emit(state.copyWith(saving: false, done: true));
    } on PairingFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            saving: false,
            errorCode: failure.code == 'offline' ? 'offline' : 'failed',
          ),
        );
      }
    } on TimeoutException {
      if (!isClosed) {
        emit(state.copyWith(saving: false, errorCode: 'offline'));
      }
    } on Object {
      if (!isClosed) {
        emit(state.copyWith(saving: false, errorCode: 'failed'));
      }
    }
  }

  /// Clears the partnership's monthly spending limit (`null`).
  Future<void> remove() async {
    if (state.isBusy || !state.hasExistingLimit) return;
    if (_session.isOffline) {
      emit(state.copyWith(errorCode: 'offline'));
      return;
    }
    emit(state.copyWith(removing: true, clearError: true));
    try {
      await _setBudget(null).timeout(requestTimeout);
      if (!isClosed) emit(state.copyWith(removing: false, done: true));
    } on PairingFailure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            removing: false,
            errorCode: failure.code == 'offline' ? 'offline' : 'failed',
          ),
        );
      }
    } on TimeoutException {
      if (!isClosed) {
        emit(state.copyWith(removing: false, errorCode: 'offline'));
      }
    } on Object {
      if (!isClosed) {
        emit(state.copyWith(removing: false, errorCode: 'failed'));
      }
    }
  }
}
