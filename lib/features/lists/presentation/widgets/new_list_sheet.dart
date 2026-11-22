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
import '../../domain/list_templates.dart';
import '../bloc/lists_cubit.dart';
import 'cost_editor_sheet.dart';
import 'new_list_templates.dart';
import '../../../../core/analytics/analytics.dart';

/// Opens [NewListSheet], carrying a [ListsCubit] across the modal route
/// boundary (bottom sheets are not descendants of the calling widget
/// tree, so `BlocProvider` must be re-established explicitly). Pass
/// [cubit] when the caller has no `ListsCubit` ancestor of its own (e.g.
/// the quick-add sheet, opened from the home shell); otherwise the
/// nearest ancestor `ListsCubit` is reused so the new list appears in the
/// caller's own list right away.
Future<void> showNewListSheet(
  BuildContext context, {
  ListsCubit? cubit,
  ListTemplate? initialTemplate,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ListsCubit resolved = cubit ?? context.read<ListsCubit>();
  return AppBottomSheet.show<void>(
    context,
    title: l10n.newList,
    child: BlocProvider<ListsCubit>.value(
      value: resolved,
      child: NewListSheet(initialTemplate: initialTemplate),
    ),
  );
}

/// Sheet body matching `NewList.dc.html`: an optional template row, a
/// name field, two selectable type cards, and a Create button disabled
/// until a name is entered. Picking a template fills the name and type
/// and previews the items it will add; tapping it again undoes that.
class NewListSheet extends StatefulWidget {
  const NewListSheet({super.key, this.initialTemplate});

  /// Picked as the sheet opens (store screenshots).
  final ListTemplate? initialTemplate;

  @override
  State<NewListSheet> createState() => _NewListSheetState();
}

class _NewListSheetState extends State<NewListSheet> {
  final TextEditingController _nameController = TextEditingController();
  ListType _type = ListType.simple;
  int? _budget;
  String _name = '';
  ListTemplate? _template;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(
      () => setState(() => _name = _nameController.text),
    );
    final ListTemplate? initial = widget.initialTemplate;
    if (initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pickTemplate(initial);
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _pickTemplate(ListTemplate template) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    AppHaptics.selection();
    final ListTemplate? previous = _template;
    final bool nameIsUntouched =
        _name.trim().isEmpty ||
        (previous != null && _name == previous.title(l10n));
    setState(() {
      if (previous == template) {
        _template = null;
        if (_name == template.title(l10n)) _setName('');
        return;
      }
      _template = template;
      _type = template.type;
      if (nameIsUntouched) _setName(template.title(l10n));
    });
    // The name is filled in, so the keyboard would only hide the preview
    // and the Create button.
    FocusScope.of(context).unfocus();
  }

  void _setName(String name) {
    _nameController.value = TextEditingValue(
      text: name,
      selection: TextSelection.collapsed(offset: name.length),
    );
  }

  void _create() {
    final String trimmed = _name.trim();
    if (trimmed.isEmpty) return;
    context.read<ListsCubit>().createList(
      trimmed,
      null,
      _type,
      budgetMinor: _type == ListType.complex ? _budget : null,
      items: _template?.items(AppLocalizations.of(context)) ?? const [],
    );
    final ListTemplate? template = _template;
    if (template != null) {
      Analytics.track(
        AnalyticsEvent.listTemplateUsed,
        props: <String, Object?>{'template': template.name},
      );
    }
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
        NewListTemplateRow(selected: _template, onPick: _pickTemplate),
        const SizedBox(height: AppSpacing.space4),
        AppTextField(
          controller: _nameController,
          hint: l10n.listName,
          autofocus: widget.initialTemplate == null,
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
        NewListTemplatePreview(template: _template),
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
