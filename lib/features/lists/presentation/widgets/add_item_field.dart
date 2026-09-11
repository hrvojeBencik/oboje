import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../bloc/list_detail_cubit.dart';

/// Pinned add-item field at the bottom of `ListDetailScreen`, matching
/// the `.input` bar in `ListDetailSimple.dc.html`: a `+` leading icon,
/// submits on return, stays focused for rapid entry, and clears after
/// each submit. Sits above the keyboard and respects the bottom safe
/// area via the surrounding `Scaffold`/`SafeArea` (default
/// `resizeToAvoidBottomInset` already keeps it clear of the keyboard).
class AddItemField extends StatefulWidget {
  const AddItemField({super.key});

  @override
  State<AddItemField> createState() => _AddItemFieldState();
}

class _AddItemFieldState extends State<AddItemField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit(String value) {
    final String trimmed = value.trim();
    if (trimmed.isNotEmpty) {
      context.read<ListDetailCubit>().addItem(trimmed);
      _controller.clear();
    }
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.s16,
        0,
        AppSizes.s16,
        AppSizes.s24,
      ),
      child: AppTextField(
        controller: _controller,
        focusNode: _focusNode,
        hint: l10n.addItem,
        leading: const Icon(
          Icons.add,
          color: AppColors.accent,
          size: AppSizes.iconSm,
        ),
        textInputAction: TextInputAction.done,
        onSubmitted: _submit,
      ),
    );
  }
}
