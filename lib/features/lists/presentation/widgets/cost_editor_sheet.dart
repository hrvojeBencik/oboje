import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_numpad.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';

/// Estimated cost row matching `ItemDetail.dc.html`: a muted label and
/// the formatted amount (or "—"); tapping it opens a small sheet with
/// [AppAmountNumpad] and a live-formatted preview to edit it.
class EstimatedCostRow extends StatelessWidget {
  const EstimatedCostRow({
    super.key,
    required this.estimatedCost,
    required this.currency,
    required this.onChanged,
  });

  final int? estimatedCost;
  final String currency;
  final ValueChanged<int> onChanged;

  Future<void> _open(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int? result = await AppBottomSheet.show<int>(
      context,
      title: l10n.estimatedCost,
      child: _CostEditor(initial: estimatedCost, currency: currency),
    );
    if (result != null) onChanged(result);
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
            Text(
              l10n.estimatedCost,
              style: context.textStyles.label.copyWith(
                color: context.colors.textMuted,
              ),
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
class _CostEditor extends StatefulWidget {
  const _CostEditor({required this.initial, required this.currency});

  final int? initial;
  final String currency;

  @override
  State<_CostEditor> createState() => _CostEditorState();
}

class _CostEditorState extends State<_CostEditor> {
  late String _input = widget.initial == null
      ? ''
      : (widget.initial! / 100).toStringAsFixed(2).replaceAll('.', ',');

  void _onKey(String key) {
    setState(() {
      if (key == 'backspace') {
        if (_input.isNotEmpty) {
          _input = _input.substring(0, _input.length - 1);
        }
      } else if (key == ',') {
        if (_input.isNotEmpty && !_input.contains(',')) _input = '$_input,';
      } else {
        _input = '$_input$key';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int? parsed = parseMoney(_input);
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
          onPressed: parsed == null
              ? null
              : () => Navigator.of(context).pop(parsed),
        ),
      ],
    );
  }
}
