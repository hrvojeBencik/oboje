import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/db/converters.dart' show CategoryKind;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../shared/widgets/app_segmented_control.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../domain/entities/category.dart';
import '../bloc/categories_cubit.dart';
import 'finance_icon_picker.dart';

/// Opens the "+" add-category dialog (name, kind segment, icon picker),
/// calling `CategoriesCubit.addCategory` when confirmed.
Future<void> showAddCategoryDialog(BuildContext context) async {
  final CategoriesCubit cubit = context.read<CategoriesCubit>();
  final ({String name, String icon, CategoryKind kind})? result =
      await showDialog<({String name, String icon, CategoryKind kind})>(
        context: context,
        builder: (_) => const _AddCategoryDialog(),
      );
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

class _AddCategoryDialog extends StatefulWidget {
  const _AddCategoryDialog();

  @override
  State<_AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<_AddCategoryDialog> {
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
    return AlertDialog(
      title: Text(l10n.newCategory),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSizes.s12,
          children: [
            AppTextField(
              controller: _controller,
              hint: l10n.categoryName,
              autofocus: true,
            ),
            AppSegmentedControl(
              segments: [l10n.kindExpense, l10n.kindIncome],
              selectedIndex: _kind.index,
              onChanged: (int i) =>
                  setState(() => _kind = CategoryKind.values[i]),
            ),
            FinanceIconPicker(
              selected: _icon,
              onChanged: (String key) => setState(() => _icon = key),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: _name.trim().isEmpty
              ? null
              : () =>
                    Navigator.of(context)
                        .pop((name: _name.trim(), icon: _icon, kind: _kind)),
          child: Text(l10n.add),
        ),
      ],
    );
  }
}
