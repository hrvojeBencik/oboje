import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/notifications/notification_gateway.dart';
import '../../../../core/prefs/budget_alert_prefs_store.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/money.dart';
import '../../domain/entities/category.dart';
import '../../domain/usecases/set_category_budget_use_case.dart';

/// UI state for [EditCategoryBudgetCubit].
class EditCategoryBudgetState {
  const EditCategoryBudgetState({
    required this.amountInput,
    required this.hasExistingLimit,
    this.saving = false,
    this.removing = false,
    this.failed = false,
    this.done = false,
  });

  final String amountInput;
  final bool hasExistingLimit;
  final bool saving;
  final bool removing;
  final bool failed;
  final bool done;

  bool get isBusy => saving || removing;

  EditCategoryBudgetState copyWith({
    String? amountInput,
    bool? hasExistingLimit,
    bool? saving,
    bool? removing,
    bool? failed,
    bool? done,
  }) => EditCategoryBudgetState(
    amountInput: amountInput ?? this.amountInput,
    hasExistingLimit: hasExistingLimit ?? this.hasExistingLimit,
    saving: saving ?? this.saving,
    removing: removing ?? this.removing,
    failed: failed ?? this.failed,
    done: done ?? this.done,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EditCategoryBudgetState &&
          other.amountInput == amountInput &&
          other.hasExistingLimit == hasExistingLimit &&
          other.saving == saving &&
          other.removing == removing &&
          other.failed == failed &&
          other.done == done;

  @override
  int get hashCode => Object.hash(
    amountInput,
    hasExistingLimit,
    saving,
    removing,
    failed,
    done,
  );
}

/// Drives `CategoryBudgetSheet`: numpad-driven amount entry, saving a
/// category's monthly budget or removing it. Local-first via Drift; asks for
/// notification permission when saving while budget alerts are enabled.
@injectable
class EditCategoryBudgetCubit extends Cubit<EditCategoryBudgetState> {
  EditCategoryBudgetCubit(
    @factoryParam this.category,
    this._setBudget,
    this._current,
    this._alertPrefs,
    this._notifications,
  ) : super(
        EditCategoryBudgetState(
          amountInput: category.monthlyBudgetMinor == null
              ? ''
              : amountInputFromMinor(
                  category.monthlyBudgetMinor!,
                  currency: _current.currency,
                ),
          hasExistingLimit: category.monthlyBudgetMinor != null,
        ),
      );

  final Category category;
  final SetCategoryBudgetUseCase _setBudget;
  final CurrentPartnership _current;
  final BudgetAlertPrefsStore _alertPrefs;
  final NotificationGateway _notifications;

  int? get parsedAmount =>
      parseMoney(state.amountInput, currency: _current.currency);

  bool get canSave {
    if (state.isBusy) return false;
    final int? amount = parsedAmount;
    return amount != null && amount > 0;
  }

  void keyPressed(String key) {
    if (state.isBusy) return;
    final int decimals = currencyDigits(_current.currency ?? 'EUR');
    final String next = switch (key) {
      'clear' => '',
      ',' when state.amountInput.isEmpty && decimals > 0 => '0,',
      _ => applyNumpadKey(state.amountInput, key, decimals: decimals),
    };
    emit(state.copyWith(amountInput: next, failed: false));
  }

  Future<void> save() async {
    final int? amount = parsedAmount;
    if (state.isBusy || amount == null || amount <= 0) return;
    emit(state.copyWith(saving: true, failed: false));
    try {
      await _setBudget(category.id, amount);
      if (await _alertPrefs.enabled()) {
        unawaited(_notifications.requestPermission());
      }
      if (!isClosed) emit(state.copyWith(saving: false, done: true));
    } on Object {
      if (!isClosed) emit(state.copyWith(saving: false, failed: true));
    }
  }

  Future<void> remove() async {
    if (state.isBusy || !state.hasExistingLimit) return;
    emit(state.copyWith(removing: true, failed: false));
    try {
      await _setBudget(category.id, null);
      if (!isClosed) emit(state.copyWith(removing: false, done: true));
    } on Object {
      if (!isClosed) emit(state.copyWith(removing: false, failed: true));
    }
  }
}
