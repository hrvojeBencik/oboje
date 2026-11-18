import 'package:flutter/material.dart';

import '../../../../core/plus/plus_feature.dart';
import '../../../plus/presentation/plus_gate.dart';
import '../../../plus/presentation/widgets/plus_badge.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_numpad.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';

/// Opens the numpad sheet. Resolves to `(amount: n)` on Save, to
/// `(amount: null)` when the clear button is tapped (only offered when
/// [clearLabel] is given and [initial] is set), and to `null` on dismiss.
Future<({int? amount})?> showAmountEditorSheet(
  BuildContext context, {
  required String title,
  required int? initial,
  required String currency,
  String? clearLabel,
}) async {
  final int? result = await AppBottomSheet.show<int>(
    context,
    title: title,
    child: _CostEditor(
      initial: initial,
      currency: currency,
      clearLabel: initial == null ? null : clearLabel,
    ),
  );
  if (result == null) return null;
  return (amount: result == _clearResult ? null : result);
}

/// Estimated cost row matching `ItemDetail.dc.html`: a muted label and
/// the formatted amount (or "—"); tapping it opens a small sheet with
/// [AppAmountNumpad] and a live-formatted preview to edit it. Also used
/// for a list's budget: pass [label] and [onCleared] (which adds a
/// "Remove budget" button to the sheet while a value is set).
class EstimatedCostRow extends StatelessWidget {
  const EstimatedCostRow({
    super.key,
    required this.estimatedCost,
    required this.currency,
    required this.onChanged,
    this.label,
    this.onCleared,
    this.clearLabel,
    this.plusFeature,
  });

  final int? estimatedCost;
  final String currency;
  final ValueChanged<int> onChanged;
  final String? label;
  final VoidCallback? onCleared;
  final String? clearLabel;

  /// When set, editing is a Plus feature: free users see a Plus badge and
  /// the tap opens the paywall for it instead.
  final PlusFeature? plusFeature;

  Future<void> _open(BuildContext context) async {
    if (plusFeature != null && !await requirePlus(context, plusFeature!)) {
      return;
    }
    if (!context.mounted) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ({int? amount})? result = await showAmountEditorSheet(
      context,
      title: label ?? l10n.estimatedCost,
      initial: estimatedCost,
      currency: currency,
      clearLabel: onCleared == null ? null : clearLabel,
    );
    if (result == null) return;
    final int? amount = result.amount;
    if (amount == null) {
      onCleared?.call();
    } else {
      onChanged(amount);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _open(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizing.tapTarget),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              spacing: AppSpacing.space2,
              children: [
                Text(
                  label ?? l10n.estimatedCost,
                  style: context.textStyles.label.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
                if (plusFeature != null) const PlusBadge(),
              ],
            ),
            Text(
              estimatedCost == null
                  ? '—'
                  : formatMoney(estimatedCost!, currency: currency),
              style: context.textStyles.label,
            ),
          ],
        ),
      ),
    );
  }
}

/// Sheet body for [EstimatedCostRow]: live-formatted preview, numpad, and
/// a Save button disabled until [_input] parses to a valid amount.
/// Sentinel popped by the sheet's clear button (amounts are never negative).
const int _clearResult = -1;

class _CostEditor extends StatefulWidget {
  const _CostEditor({
    required this.initial,
    required this.currency,
    this.clearLabel,
  });

  final int? initial;
  final String currency;
  final String? clearLabel;

  @override
  State<_CostEditor> createState() => _CostEditorState();
}

class _CostEditorState extends State<_CostEditor> {
  late String _input = widget.initial == null
      ? ''
      : amountInputFromMinor(widget.initial!, currency: widget.currency);

  void _onKey(String key) {
    setState(() {
      _input = applyNumpadKey(
        _input,
        key,
        decimals: currencyDigits(widget.currency),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int? parsed = parseMoney(_input, currency: widget.currency);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: AppAmountText(
            parsed == null
                ? '—'
                : formatMoney(parsed, currency: widget.currency),
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        AppAmountNumpad(onKey: _onKey),
        const SizedBox(height: AppSpacing.space4),
        AppButton(
          label: l10n.save,
          haptic: false,
          onPressed: parsed == null
              ? null
              : () {
                  AppHaptics.success();
                  Navigator.of(context).pop(parsed);
                },
        ),
        if (widget.clearLabel != null)
          AppButton(
            label: widget.clearLabel!,
            variant: AppButtonVariant.ghost,
            onPressed: () => Navigator.of(context).pop(_clearResult),
          ),
      ],
    );
  }
}
