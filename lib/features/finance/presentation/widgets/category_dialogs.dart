import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/db/converters.dart' show CategoryKind;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_segmented_control.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../domain/entities/category.dart';
import '../bloc/categories_cubit.dart';
import 'finance_icon_picker.dart';

/// Opens the "+" add-category sheet (name, kind segment, icon picker),
/// calling `CategoriesCubit.addCategory` when confirmed.
///
/// This used to be a `showDialog`-based `AlertDialog` around the same
/// content. `AlertDialog` sizes itself by asking its content for
/// intrinsic dimensions, and `AppSegmentedControl`
/// (../../../../shared/widgets/app_segmented_control.dart) is built on a
/// `LayoutBuilder`, which cannot answer that ("LayoutBuilder does not
/// support returning intrinsic dimensions") — the dialog's layout threw
/// before painting anything, leaving just the scrim visible. Every other
/// form in this app (`FundFormSheet`, `RecurringFormSheet`) already uses
/// `AppBottomSheet`, which gives its content the viewport's bounded
/// width directly instead of measuring it, so switching this one to
/// match both fixes the crash and the inconsistency.
Future<void> showAddCategoryDialog(BuildContext context) async {
  final CategoriesCubit cubit = context.read<CategoriesCubit>();
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ({String name, String icon, CategoryKind kind})? result =
      await AppBottomSheet.show<
        ({String name, String icon, CategoryKind kind})
      >(context, title: l10n.newCategory, child: const _AddCategoryForm());
  if (result != null) {
    await cubit.addCategory(
      name: result.name,
      icon: result.icon,
      color: '#7A6F68',
      kind: result.kind,
    );
  }
}

/// Opens the inline rename dialog for [category], calling
/// `CategoriesCubit.renameCategory` when a non-empty, changed name is
/// confirmed.
Future<void> showRenameCategoryDialog(
  BuildContext context,
  Category category,
) async {
  final CategoriesCubit cubit = context.read<CategoriesCubit>();
  final AppLocalizations l10n = AppLocalizations.of(context);
  final TextEditingController controller = TextEditingController(
    text: category.name,
  );
  final String? name = await showDialog<String>(
    context: context,
    builder: (BuildContext dialogContext) => AlertDialog(
      title: Text(l10n.renameCategory),
      content: AppTextField(
        controller: controller,
        hint: l10n.categoryName,
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () =>
              Navigator.of(dialogContext).pop(controller.text.trim()),
          child: Text(l10n.save),
        ),
      ],
    ),
  );
  if (name != null && name.isNotEmpty && name != category.name) {
    await cubit.renameCategory(category.id, name);
  }
}

class _AddCategoryForm extends StatefulWidget {
  const _AddCategoryForm();

  @override
  State<_AddCategoryForm> createState() => _AddCategoryFormState();
}

class _AddCategoryFormState extends State<_AddCategoryForm> {
  final TextEditingController _controller = TextEditingController();
  CategoryKind _kind = CategoryKind.expense;
  String _icon = financeIconKeys.first;
  String _name = '';

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() => _name = _controller.text));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space4,
      children: [
        AppTextField(
          controller: _controller,
          hint: l10n.categoryName,
          autofocus: true,
        ),
        AppSegmentedControl(
          segments: [l10n.kindExpense, l10n.kindIncome],
          selectedIndex: _kind.index,
          onChanged: (int i) => setState(() => _kind = CategoryKind.values[i]),
        ),
        FinanceIconPicker(
          selected: _icon,
          onChanged: (String key) => setState(() => _icon = key),
        ),
        AppButton(
          label: l10n.save,
          haptic: false,
          onPressed: _name.trim().isEmpty
              ? null
              : () {
                  AppHaptics.success();
                  Navigator.of(context)
                      .pop((name: _name.trim(), icon: _icon, kind: _kind));
                },
        ),
      ],
    );
  }
}
