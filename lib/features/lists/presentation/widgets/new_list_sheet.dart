import '../../../../core/session/currency_scope.dart';

import 'package:flutter/material.dart';

import '../../../../core/plus/plus_feature.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../bloc/lists_cubit.dart';
import 'cost_editor_sheet.dart';

/// Opens [NewListSheet], carrying a [ListsCubit] across the modal route
/// boundary (bottom sheets are not descendants of the calling widget
/// tree, so `BlocProvider` must be re-established explicitly). Pass
/// [cubit] when the caller has no `ListsCubit` ancestor of its own (e.g.
/// the quick-add sheet, opened from the home shell); otherwise the
/// nearest ancestor `ListsCubit` is reused so the new list appears in the
/// caller's own list right away.
Future<void> showNewListSheet(BuildContext context, {ListsCubit? cubit}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ListsCubit resolved = cubit ?? context.read<ListsCubit>();
  return AppBottomSheet.show<void>(
    context,
    title: l10n.newList,
    child: BlocProvider<ListsCubit>.value(
      value: resolved,
      child: const NewListSheet(),
    ),
  );
}

/// Sheet body matching `NewList.dc.html`: a name field, two selectable
/// type cards, and a Create button disabled until a name is entered.
class NewListSheet extends StatefulWidget {
  const NewListSheet({super.key});

  @override
  State<NewListSheet> createState() => _NewListSheetState();
}

class _NewListSheetState extends State<NewListSheet> {
  final TextEditingController _nameController = TextEditingController();
  ListType _type = ListType.simple;
  int? _budget;
  String _name = '';

  @override
  void initState() {
    super.initState();
    _nameController.addListener(
      () => setState(() => _name = _nameController.text),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _create() {
    final String trimmed = _name.trim();
    if (trimmed.isEmpty) return;
    context.read<ListsCubit>().createList(
      trimmed,
      null,
      _type,
      budgetMinor: _type == ListType.complex ? _budget : null,
    );
    AppHaptics.success();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          controller: _nameController,
          hint: l10n.listName,
          autofocus: true,
        ),
        const SizedBox(height: AppSpacing.space4),
        Text(l10n.listTypeLabel, style: context.textStyles.label),
        const SizedBox(height: AppSpacing.space3),
        Row(
          children: [
            Expanded(
              child: _TypeCard(
                label: l10n.listTypeSimple,
                hint: l10n.listTypeSimpleHint,
                selected: _type == ListType.simple,
                onTap: () {
                  AppHaptics.selection();
                  setState(() => _type = ListType.simple);
                },
              ),
            ),
            const SizedBox(width: AppSpacing.space3),
            Expanded(
              child: _TypeCard(
                label: l10n.listTypeComplex,
                hint: l10n.listTypeComplexHint,
                selected: _type == ListType.complex,
                onTap: () {
                  AppHaptics.selection();
                  setState(() => _type = ListType.complex);
                },
              ),
            ),
          ],
        ),
        if (_type == ListType.complex) ...[
          const SizedBox(height: AppSpacing.space3),
          EstimatedCostRow(
            key: const Key('newListBudgetRow'),
            label: l10n.budgetOptional,
            clearLabel: l10n.budgetRemove,
            plusFeature: PlusFeature.budgets,
            estimatedCost: _budget,
            currency: context.partnershipCurrency,
            onChanged: (int v) => setState(() => _budget = v),
            onCleared: () => setState(() => _budget = null),
          ),
        ],
        const SizedBox(height: AppSpacing.space6),
        AppButton(
          label: l10n.create,
          onPressed: _name.trim().isEmpty ? null : _create,
          haptic: false,
        ),
      ],
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.label,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.space4),
        decoration: BoxDecoration(
          color: selected ? context.colors.surfaceAlt : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
          border: Border.all(
            color: selected ? context.colors.text : context.colors.line,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: context.textStyles.label),
            const SizedBox(height: AppSpacing.space1 + 2),
            Text(hint, style: context.textStyles.caption),
          ],
        ),
      ),
    );
  }
}
