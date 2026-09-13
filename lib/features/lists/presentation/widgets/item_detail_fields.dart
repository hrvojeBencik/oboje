import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../domain/entities/list_item.dart';
import '../bloc/item_detail_cubit.dart';

/// The editable heading, description and URL fields at the top of
/// `ItemDetailSheet`, matching `ItemDetail.dc.html`. Each field owns its
/// `TextEditingController`, seeded once from [item] when this widget is
/// first built; later rebuilds (a partner's edit, or this sheet's own
/// save round-trip) never overwrite it, so in-progress typing is never
/// clobbered. Every change calls straight through to `ItemDetailCubit`'s
/// debounced save methods. Long-pressing the URL field copies it and
/// shows a "Copied" SnackBar.
class ItemDetailFields extends StatefulWidget {
  const ItemDetailFields({super.key, required this.item});

  final ListItem item;

  @override
  State<ItemDetailFields> createState() => _ItemDetailFieldsState();
}

class _ItemDetailFieldsState extends State<ItemDetailFields> {
  late final TextEditingController _text = TextEditingController(
    text: widget.item.text,
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.item.description ?? '',
  );
  late final TextEditingController _url = TextEditingController(
    text: widget.item.url ?? '',
  );

  @override
  void dispose() {
    _text.dispose();
    _description.dispose();
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ItemDetailCubit cubit = context.read<ItemDetailCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _text,
          style: AppTextStyles.heading,
          decoration: const InputDecoration(
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
          onChanged: cubit.saveText,
        ),
        const SizedBox(height: AppSizes.s16),
        AppTextField(
          controller: _description,
          hint: l10n.descriptionHint,
          maxLines: 3,
          onChanged: cubit.saveDescription,
        ),
        const SizedBox(height: AppSizes.s16),
        GestureDetector(
          onLongPress: () {
            if (_url.text.isEmpty) return;
            unawaited(Clipboard.setData(ClipboardData(text: _url.text)));
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l10n.copied)));
          },
          child: AppTextField(
            controller: _url,
            hint: l10n.linkHint,
            leading: const Icon(
              Icons.link,
              color: AppColors.finance,
              size: AppSizes.iconSm,
            ),
            onChanged: cubit.saveUrl,
          ),
        ),
      ],
    );
  }
}
