import '../../../../core/session/currency_scope.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../plus/presentation/plus_gate.dart';
import '../../domain/entities/fund.dart';
import '../../domain/goal_access.dart';
import '../../domain/usecases/count_goals_use_case.dart';
import 'fund_emoji.dart';
import 'fund_form_actions.dart';
import 'fund_form_fields.dart';

/// Opens [FundFormSheet] to create a new fund, or edit [fund] when one is
/// passed.
Future<void> showFundFormSheet(BuildContext context, {Fund? fund}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: fund == null ? l10n.newFund : l10n.editFund,
    child: FundFormSheet(fund: fund),
  );
}

/// Name, icon, target amount and deadline (spec §4.1); rendered by
/// [FundFormFields] and saved via `saveFund` (fund_form_actions.dart).
/// Opened from two places (`FinanceScreen`'s "New fund" and
/// `FundDetailScreen`'s Edit), so it isn't tied to either cubit.
class FundFormSheet extends StatefulWidget {
  const FundFormSheet({super.key, this.fund});

  final Fund? fund;

  @override
  State<FundFormSheet> createState() => _FundFormSheetState();
}

class _FundFormSheetState extends State<FundFormSheet> {
  late final TextEditingController _nameController = TextEditingController(
    text: widget.fund?.name ?? '',
  );
  late String _icon = widget.fund?.icon ?? defaultFundEmoji;
  late String _amountInput = widget.fund?.targetAmount == null
      ? ''
      : amountInputFromMinor(widget.fund!.targetAmount!, currency: _currency);
  String get _currency => context.partnershipCurrency;

  late DateTime? _deadline = widget.fund?.deadline;
  String _name = '';
  bool _saving = false;

  /// How many other funds already have a savings goal.
  int _otherGoals = 0;

  /// The free tier's one goal is taken by another fund, and this fund has
  /// none of its own: the goal rows lead to the paywall instead.
  bool get _goalLocked =>
      widget.fund?.targetAmount == null &&
      !canCreateGoal(existingGoals: _otherGoals);

  @override
  void initState() {
    super.initState();
    unawaited(_loadGoalCount());
    _name = _nameController.text;
    _nameController.addListener(
      () => setState(() => _name = _nameController.text),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadGoalCount() async {
    final int others = await getIt<CountGoalsUseCase>()(
      excludingFundId: widget.fund?.id,
    );
    if (mounted) setState(() => _otherGoals = others);
  }

  Future<void> _pickDeadline() async {
    final int year = DateTime.now().year;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now(),
      firstDate: DateTime(year - 1),
      lastDate: DateTime(year + 10),
    );
    if (picked != null) {
      AppHaptics.selection();
      setState(() => _deadline = picked);
    }
  }

  int? get _targetAmount {
    final int? parsed = parseMoney(_amountInput, currency: _currency);
    return parsed == null || parsed <= 0 ? null : parsed;
  }

  void _clearGoal() => setState(() {
    _amountInput = '';
    _deadline = null;
  });

  Future<void> _save() async {
    final String name = _name.trim();
    if (name.isEmpty || _saving) return;
    setState(() => _saving = true);
    await saveFund(
      existing: widget.fund,
      name: name,
      icon: _icon,
      targetAmount: _targetAmount,
      deadline: _deadline,
      goalAllowed: !_goalLocked,
    );
    if (!mounted) return;
    AppHaptics.success();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return FundFormFields(
      nameController: _nameController,
      isNewFund: widget.fund == null,
      icon: _icon,
      onIconChanged: (String key) => setState(() => _icon = key),
      amountInput: _amountInput,
      onAmountKey: (String key) => setState(
        () => _amountInput = applyNumpadKey(
          _amountInput,
          key,
          decimals: currencyDigits(_currency),
        ),
      ),
      deadline: _deadline,
      onPickDeadline: _pickDeadline,
      onClearGoal: _clearGoal,
      goalLocked: _goalLocked,
      onLockedGoalTap: () =>
          unawaited(showPlusPaywall(context, feature: PlusFeature.goals)),
      canSave: _name.trim().isNotEmpty && !_saving,
      onSave: _save,
    );
  }
}
