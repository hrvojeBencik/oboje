import '../../../../core/session/currency_scope.dart';

import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/db/converters.dart'
    show Frequency, Payer, TransactionType;
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/recurring_rule.dart';
import '../bloc/add_transaction_state.dart' show AddTransactionType;
import 'recurring_form_actions.dart';
import 'recurring_form_fields.dart';

/// Opens [RecurringFormSheet] to create a new rule, or edit [rule] when
/// one is passed. [categories]/[funds]/[partnerName] come from the
/// caller's already-loaded `RecurringState` (`RecurringScreen`), so this
/// sheet doesn't need its own live subscription.
Future<void> showRecurringFormSheet(
  BuildContext context, {
  required List<Category> categories,
  required List<Fund> funds,
  String? partnerName,
  RecurringRule? rule,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: rule == null ? l10n.newRecurring : l10n.editRecurring,
    child: RecurringFormSheet(
      categories: categories,
      funds: funds,
      partnerName: partnerName,
      rule: rule,
    ),
  );
}

/// Amount, type, category/fund, payer, frequency, first run and note
/// (spec Task 4); rendered by [RecurringFormFields] and saved via
/// [saveRule] (recurring_form_actions.dart).
class RecurringFormSheet extends StatefulWidget {
  const RecurringFormSheet({
    super.key,
    required this.categories,
    required this.funds,
    this.partnerName,
    this.rule,
  });

  final List<Category> categories;
  final List<Fund> funds;
  final String? partnerName;
  final RecurringRule? rule;

  @override
  State<RecurringFormSheet> createState() => _RecurringFormSheetState();
}

class _RecurringFormSheetState extends State<RecurringFormSheet> {
  late AddTransactionType _type = _typeFor(widget.rule?.type);
  late String _amountInput = widget.rule == null
      ? ''
      : amountInputFromMinor(widget.rule!.amount, currency: _currency);
  String? _categoryId;
  String? _fundId;
  late Payer _payer = widget.rule?.paidBy ?? _mePayer;
  late Frequency _frequency = widget.rule?.frequency ?? Frequency.monthly;
  late DateTime _firstRun = widget.rule?.nextRunOn ?? DateTime.now();
  late String _note = widget.rule?.note ?? '';
  late bool _isSubscription = widget.rule?.isSubscription ?? false;
  bool _saving = false;

  String get _currency => context.partnershipCurrency;

  Payer get _mePayer =>
      getIt<CurrentPartnership>().isUser1 ? Payer.user1 : Payer.user2;
  Payer get _partnerPayer =>
      getIt<CurrentPartnership>().isUser1 ? Payer.user2 : Payer.user1;

  // `settlement` never appears here — there are no settlement recurring
  // rules — but the switch must stay exhaustive over `TransactionType`.
  static AddTransactionType _typeFor(TransactionType? type) => switch (type) {
    TransactionType.income => AddTransactionType.income,
    TransactionType.fundDeposit ||
    TransactionType.fundWithdrawal => AddTransactionType.fund,
    TransactionType.expense ||
    TransactionType.settlement ||
    null => AddTransactionType.expense,
  };

  @override
  void initState() {
    super.initState();
    _categoryId = widget.rule?.categoryId;
    _fundId = widget.rule?.fundId;
  }

  Future<void> _save() async {
    final int? amount = parseMoney(_amountInput, currency: _currency);
    if (amount == null || amount <= 0 || _saving) return;
    final bool isFund = _type == AddTransactionType.fund;
    if (isFund && _fundId == null) return;
    if (!isFund && _categoryId == null) return;

    setState(() => _saving = true);
    await saveRule(
      existing: widget.rule,
      amount: amount,
      type: switch (_type) {
        AddTransactionType.income => TransactionType.income,
        AddTransactionType.fund => TransactionType.fundDeposit,
        AddTransactionType.expense => TransactionType.expense,
      },
      isFund: isFund,
      categoryId: isFund ? null : _categoryId,
      fundId: isFund ? _fundId : null,
      paidBy: isFund ? Payer.shared : _payer,
      note: _note.trim().isEmpty ? null : _note.trim(),
      frequency: _frequency,
      nextRunOn: _firstRun,
      // Only an expense can be a subscription.
      isSubscription: _type == AddTransactionType.expense && _isSubscription,
    );
    if (!mounted) return;
    AppHaptics.success();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final int? amount = parseMoney(_amountInput, currency: _currency);
    final bool isFund = _type == AddTransactionType.fund;
    final bool canSave =
        amount != null &&
        amount > 0 &&
        (isFund ? _fundId != null : _categoryId != null) &&
        !_saving;

    return RecurringFormFields(
      type: _type,
      onTypeChanged: (AddTransactionType t) => setState(() {
        _type = t;
        _categoryId = null;
        _fundId = null;
      }),
      amountInput: _amountInput,
      onAmountKey: (String key) => setState(
        () => _amountInput = applyNumpadKey(
          _amountInput,
          key,
          decimals: currencyDigits(_currency),
        ),
      ),
      categories: widget.categories,
      funds: widget.funds,
      categoryId: _categoryId,
      fundId: _fundId,
      onSelectCategory: (String id) => setState(() => _categoryId = id),
      onSelectFund: (String id) => setState(() => _fundId = id),
      payer: _payer,
      mePayer: _mePayer,
      partnerPayer: _partnerPayer,
      partnerName:
          widget.partnerName ?? AppLocalizations.of(context).formerPartner,
      onPayerChanged: (Payer p) => setState(() => _payer = p),
      frequency: _frequency,
      onFrequencyChanged: (Frequency f) => setState(() => _frequency = f),
      firstRun: _firstRun,
      onFirstRunChanged: (DateTime d) => setState(() => _firstRun = d),
      note: _note,
      onNoteChanged: (String n) => setState(() => _note = n),
      isSubscription: _isSubscription,
      onSubscriptionChanged: (bool v) => setState(() => _isSubscription = v),
      canSave: canSave,
      onSave: _save,
    );
  }
}
