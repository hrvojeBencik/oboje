import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../bloc/lists_cubit.dart';
import '../bloc/quick_add_item_cubit.dart';
import '../bloc/quick_add_item_state.dart';
import 'new_list_sheet.dart';

/// Opens [QuickAddItemSheet] from the FAB's "List item" row, matching
/// `AddItem.dc.html`.
Future<void> showQuickAddItemSheet(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: l10n.quickAddItemTitle,
    child: BlocProvider<QuickAddItemCubit>(
      create: (_) => getIt<QuickAddItemCubit>()..start(),
      child: const QuickAddItemSheet(),
    ),
  );
}

/// Sheet body: a horizontally-scrolling chip per list (most-recently-
/// updated first, the last-used one preselected), an autofocused text
/// field, and an Add button disabled until text is entered. When there
/// are no lists yet, offers to create one via [NewListSheet] instead.
class QuickAddItemSheet extends StatefulWidget {
  const QuickAddItemSheet({super.key});

  @override
  State<QuickAddItemSheet> createState() => _QuickAddItemSheetState();
}

class _QuickAddItemSheetState extends State<QuickAddItemSheet> {
  final TextEditingController _controller = TextEditingController();
  String _text = '';

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() => _text = _controller.text));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add(BuildContext context, QuickAddItemLoaded state) async {
    final String trimmed = _text.trim();
    final list = state.selectedList;
    if (trimmed.isEmpty || list == null) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    await context.read<QuickAddItemCubit>().add(trimmed);
    if (!context.mounted) return;
    AppHaptics.success();
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.itemAddedTo(list.name))),
    );
  }

  Future<void> _createListFirst(BuildContext context) async {
    final ListsCubit cubit = getIt<ListsCubit>();
    await showNewListSheet(context, cubit: cubit);
    await cubit.close();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuickAddItemCubit, QuickAddItemState>(
      builder: (BuildContext context, QuickAddItemState state) {
        return switch (state) {
          QuickAddItemLoading() => const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          ),
          QuickAddItemLoaded(:final lists) when lists.isEmpty => _NoListsYet(
            onCreate: () => _createListFirst(context),
          ),
          QuickAddItemLoaded() => _QuickAddForm(
            state: state,
            controller: _controller,
            canAdd: _text.trim().isNotEmpty,
            onAdd: () => _add(context, state),
          ),
        };
      },
    );
  }
}

/// The chips + text field + Add button, shown once at least one list
/// exists.
class _QuickAddForm extends StatelessWidget {
  const _QuickAddForm({
    required this.state,
    required this.controller,
    required this.canAdd,
    required this.onAdd,
  });

  final QuickAddItemLoaded state;
  final TextEditingController controller;
  final bool canAdd;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final QuickAddItemCubit cubit = context.read<QuickAddItemCubit>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: AppSizing.buttonSmall,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: state.lists.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: AppSpacing.space2),
            itemBuilder: (BuildContext context, int index) {
              final list = state.lists[index];
              return AppChip(
                label: list.name,
                selected: list.id == state.selectedId,
                onTap: () => cubit.select(list.id),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        AppTextField(
          controller: controller,
          hint: l10n.addItem,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onAdd(),
        ),
        const SizedBox(height: AppSpacing.space4),
        AppButton(
          label: l10n.add,
          onPressed: canAdd ? onAdd : null,
          haptic: false,
        ),
      ],
    );
  }
}

/// Shown instead of the form when there are no lists yet.
class _NoListsYet extends StatelessWidget {
  const _NoListsYet({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.createListFirst, style: context.textStyles.body),
        const SizedBox(height: AppSpacing.space4),
        AppButton(label: l10n.newList, onPressed: onCreate),
      ],
    );
  }
}
