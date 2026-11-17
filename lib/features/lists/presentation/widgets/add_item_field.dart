import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/list_detail_cubit.dart';
import 'item_add_bar.dart';

/// Pinned add-item field at the bottom of `ListDetailScreen`, matching
/// the `.input` bar in `ListDetailSimple.dc.html` plus suggestion chips
/// from the couple's history (see [ItemAddBar]). [existing] are the
/// list's unchecked item texts.
class AddItemField extends StatelessWidget {
  const AddItemField({super.key, this.existing = const <String>[]});

  final List<String> existing;

  @override
  Widget build(BuildContext context) {
    return ItemAddBar(
      existing: existing,
      onAdd: context.read<ListDetailCubit>().addItem,
    );
  }
}
