import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../bloc/list_detail_cubit.dart';
import 'item_add_bar.dart';

/// Pinned add-item field at the bottom of `ListDetailScreen`, matching
/// the `.input` bar in `ListDetailSimple.dc.html` plus suggestion chips
/// from the couple's history (see [ItemAddBar]). [existing] are the
/// list's unchecked item texts.
class AddItemField extends StatelessWidget {
  const AddItemField({
    super.key,
    this.existing = const <String>[],
    this.listId,
    this.listType,
    this.onScan,
  });

  final List<String> existing;
  final String? listId;
  final ListType? listType;
  final VoidCallback? onScan;

  @override
  Widget build(BuildContext context) {
    return ItemAddBar(
      existing: existing,
      listId: listId,
      listType: listType,
      onAdd: context.read<ListDetailCubit>().addItem,
      onScan: onScan,
    );
  }
}
