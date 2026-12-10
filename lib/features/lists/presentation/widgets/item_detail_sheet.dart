import '../../../../core/session/currency_scope.dart';

import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/calendar_days.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_check_row.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_confirm_dialog.dart';
import '../../../attachments/presentation/widgets/attachment_gallery.dart';
import '../../domain/entities/list_item.dart';
import '../bloc/item_detail_cubit.dart';
import '../bloc/item_detail_state.dart';
import 'cost_editor_sheet.dart';
import 'item_detail_fields.dart';
import 'item_property_pickers.dart';

/// Opens the item editor for [itemId].
///
/// Marking an item purchased with a non-null estimated cost is handled
/// globally by `PurchaseToExpenseBridge`
/// (../../../finance/data/purchase_to_expense_bridge.dart), which listens
/// on `AppEventBus` for `ItemPurchased`
/// (../../domain/events/item_purchased.dart) regardless of whether this
/// sheet is open, so this function doesn't need a callback for it.
Future<void> showItemDetailSheet(BuildContext context, String itemId) {
  final ItemDetailCubit cubit = getIt<ItemDetailCubit>(param1: itemId)..start();
  return AppBottomSheet.show<void>(
    context,
    child: BlocProvider<ItemDetailCubit>.value(
      value: cubit,
      child: const ItemDetailSheet(),
    ),
  ).whenComplete(() => unawaited(cubit.close()));
}

/// The item editor, in the spirit of the add-expense screen: the item's
/// text large and borderless at the top with its checkbox on the left and
/// Delete on the right, one scrollable row of property chips (due date,
/// assignee, price, link, purchased), the notes as a plain growing field,
/// and a compact photo strip. Everything saves by itself (typing is
/// debounced in [ItemDetailCubit]); a quiet "Saved" confirms. Opening it
/// never raises the keyboard: nothing is focused until the user taps the
/// title or the notes. Pops itself once the item disappears.
class ItemDetailSheet extends StatelessWidget {
  const ItemDetailSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ItemDetailCubit, ItemDetailState>(
      listener: (context, state) {
        if (state is ItemDetailMissing) Navigator.of(context).maybePop();
      },
      builder: (context, state) {
        if (state is! ItemDetailLoaded) {
          return const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return _EditorBody(state: state);
      },
    );
  }
}

class _EditorBody extends StatelessWidget {
  const _EditorBody({required this.state});

  final ItemDetailLoaded state;

  Future<void> _confirmDelete(BuildContext context) async {
    final ItemDetailCubit cubit = context.read<ItemDetailCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool ok = await showAppConfirmDialog(
      context,
      title: l10n.deleteItemConfirmTitle,
      body: context.isSolo
          ? l10n.deleteConfirmBodySolo
          : l10n.deleteItemConfirmBody,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.delete,
    );
    if (ok) await cubit.delete();
  }

  @override
  Widget build(BuildContext context) {
    final ItemDetailCubit cubit = context.read<ItemDetailCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ListItem item = state.item;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CheckButton(
              checked: item.isChecked,
              onTap: () {
                if (item.isChecked) {
                  AppHaptics.selection();
                } else {
                  AppHaptics.toggleOn();
                }
                unawaited(cubit.toggleChecked());
              },
            ),
            const SizedBox(width: AppSpacing.space2),
            Expanded(
              child: ItemDetailTitleField(
                initialValue: item.text,
                onChanged: cubit.saveText,
              ),
            ),
            _SavedBadge(saves: cubit.saves),
            IconButton(
              key: const Key('itemDeleteButton'),
              tooltip: l10n.delete,
              onPressed: () => unawaited(_confirmDelete(context)),
              icon: Icon(
                Icons.delete_outline,
                color: context.colors.negative,
                size: AppSizing.icon,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space2),
        _ChipRow(state: state),
        const SizedBox(height: AppSpacing.space3),
        ItemDetailNotesField(
          initialValue: item.description ?? '',
          onChanged: cubit.saveDescription,
        ),
        const SizedBox(height: AppSpacing.space3),
        AttachmentGallery(
          attachments: state.attachments,
          fileFor: cubit.fileFor,
          onAddPhoto: (fromCamera) => cubit.addPhoto(fromCamera: fromCamera),
          onRemove: cubit.removePhoto,
        ),
      ],
    );
  }
}

/// The item's checkbox in a 44px touch area.
class _CheckButton extends StatelessWidget {
  const _CheckButton({required this.checked, required this.onTap});

  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: checked,
      child: GestureDetector(
        key: const Key('itemCheckButton'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: AppSizing.tapTarget,
          height: AppSizing.tapTarget,
          child: Center(child: AppCheckBox(checked: checked)),
        ),
      ),
    );
  }
}

/// A quiet "Saved" caption that fades in for a moment after every save.
class _SavedBadge extends StatefulWidget {
  const _SavedBadge({required this.saves});

  final ValueListenable<int> saves;

  @override
  State<_SavedBadge> createState() => _SavedBadgeState();
}

class _SavedBadgeState extends State<_SavedBadge> {
  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    widget.saves.addListener(_onSaved);
  }

  void _onSaved() {
    _timer?.cancel();
    setState(() => _visible = true);
    _timer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  void dispose() {
    widget.saves.removeListener(_onSaved);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.space3),
      child: AnimatedOpacity(
        key: const Key('itemSavedBadge'),
        opacity: _visible ? 1 : 0,
        duration: context.motion(AppMotion.durationBase),
        child: Text(
          AppLocalizations.of(context).itemSaved,
          style: context.textStyles.caption,
        ),
      ),
    );
  }
}

/// The property chips: each shows its value (filled) or a plain label
/// (empty) and opens a small picker.
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.state});

  final ItemDetailLoaded state;

  String? _assigneeLabel(AppLocalizations l10n) {
    final String? id = state.item.assignedTo;
    if (id == null) return null;
    return switch (getIt<CurrentPartnership>().authorKind(id)) {
      AuthorKind.me =>
        (state.myName == null || state.myName!.isEmpty)
            ? l10n.assigneeMe
            : state.myName!,
      AuthorKind.partner =>
        (state.partnerName == null || state.partnerName!.isEmpty)
            ? l10n.assigneePartner
            : state.partnerName!,
      _ => l10n.formerPartner,
    };
  }

  String _dueLabel(AppLocalizations l10n, DateTime due) {
    final DateTime d = due.toLocal();
    final int diff = calendarDaysBetween(DateTime.now(), d);
    if (diff == 0) return l10n.today;
    if (diff == 1) return l10n.dueTomorrow;
    return DateFormat('d MMM yyyy').format(d);
  }

  @override
  Widget build(BuildContext context) {
    final ItemDetailCubit cubit = context.read<ItemDetailCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ListItem item = state.item;
    final String currency = context.partnershipCurrency;
    final String? assignee = _assigneeLabel(l10n);
    final DateTime? due = item.dueDate;
    final String? cost = item.estimatedCost == null
        ? null
        : formatMoney(item.estimatedCost!, currency: currency);
    final bool hasLink = (item.url ?? '').isNotEmpty;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        spacing: AppSpacing.space2,
        children: [
          AppChip(
            key: const Key('dueChip'),
            icon: const Icon(Icons.calendar_today_outlined),
            label: due == null ? l10n.dueDate : _dueLabel(l10n, due),
            selected: due != null,
            onTap: () => unawaited(
              showDueDatePicker(
                context,
                current: due?.toLocal(),
                onChanged: cubit.setDueDate,
              ),
            ),
          ),
          // Assigning needs someone to assign to.
          if (!context.isSolo)
            AppChip(
              key: const Key('assigneeChip'),
              icon: const Icon(Icons.person_outline),
              label: assignee ?? l10n.chipAssignee,
              selected: assignee != null,
              onTap: () => unawaited(
                showAssigneePicker(
                  context,
                  assignedTo: item.assignedTo,
                  myName: state.myName,
                  partnerName: state.partnerName,
                  onChanged: cubit.setAssignee,
                ),
              ),
            ),
          AppChip(
            key: const Key('priceChip'),
            icon: const Icon(Icons.sell_outlined),
            label: cost ?? l10n.chipPrice,
            selected: cost != null,
            onTap: () => unawaited(_editPrice(context, cubit, item, currency)),
          ),
          AppChip(
            key: const Key('linkChip'),
            icon: const Icon(Icons.link),
            label: l10n.chipLink,
            selected: hasLink,
            onTap: () => unawaited(
              showLinkPicker(
                context,
                initial: item.url ?? '',
                onChanged: cubit.saveUrl,
              ),
            ),
          ),
          AppChip(
            key: const Key('purchasedChip'),
            icon: const Icon(Icons.shopping_bag_outlined),
            label: item.isPurchased ? l10n.purchased : l10n.markPurchased,
            selected: item.isPurchased,
            onTap: () => unawaited(cubit.togglePurchased()),
          ),
        ],
      ),
    );
  }

  Future<void> _editPrice(
    BuildContext context,
    ItemDetailCubit cubit,
    ListItem item,
    String currency,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ({int? amount})? result = await showAmountEditorSheet(
      context,
      title: l10n.estimatedCost,
      initial: item.estimatedCost,
      currency: currency,
      clearLabel: l10n.chipPriceRemove,
    );
    if (result != null) await cubit.setCost(result.amount);
  }
}
