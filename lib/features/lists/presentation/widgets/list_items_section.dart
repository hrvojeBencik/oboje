import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_swipe_to_delete.dart';
import '../../domain/entities/list_item.dart';
import 'list_item_row.dart';

/// Surface key of the item rows' one-time swipe-to-delete peek.
const String kItemsSwipePeekKey = 'swipe:items';

/// The unchecked items of a list: a `SliverReorderableList` (long-press
/// anywhere on a row to drag it; no separate handle icon), each row
/// swipe-to-delete. Checked items are rendered separately by
/// `DoneItemsSection`, which follows immediately after this in the same
/// card and is not draggable. A sliver of the screen's one scroll view, so
/// the drag's auto-scroll moves that view and nothing is nested.
class ListItemsSection extends StatelessWidget {
  const ListItemsSection({
    super.key,
    required this.items,
    required this.listType,
    required this.currency,
    required this.myName,
    required this.partnerName,
    required this.hasDone,
    required this.onToggle,
    required this.onDeleteItem,
    required this.onReorder,
    required this.onOpenDetail,
  });

  final List<ListItem> items;
  final ListType listType;
  final String currency;
  final String? myName;
  final String? partnerName;

  /// Whether a Done section follows: when `true`, even the last row here
  /// draws its bottom divider (it separates it from the Done caption).
  final bool hasDone;
  final ValueChanged<ListItem> onToggle;
  final ValueChanged<String> onDeleteItem;
  final void Function(int oldIndex, int newIndex) onReorder;
  final ValueChanged<ListItem> onOpenDetail;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    // The default proxy wraps the lifted row in a `Material`, which swaps
    // the ambient text style and paints its own elevation. This one keeps
    // the row exactly as it is (the list's own text style is carried over
    // into the overlay) and only adds a soft lift: a slight scale and the
    // sheet shadow on a surface-coloured backdrop.
    final TextStyle ambient = DefaultTextStyle.of(context).style;
    final AppColorTokens colors = context.colors;
    return SliverReorderableList(
      proxyDecorator: (Widget child, int index, Animation<double> animation) =>
          AnimatedBuilder(
            animation: animation,
            child: DefaultTextStyle(style: ambient, child: child),
            builder: (BuildContext context, Widget? child) {
              final double t = Curves.easeOut.transform(animation.value);
              return Transform.scale(
                scale: 1 + 0.02 * t,
                child: DecoratedBox(
                  key: const Key('reorderProxy'),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.radiusSm),
                    boxShadow: t > 0 ? colors.shadowSheet : null,
                  ),
                  child: child,
                ),
              );
            },
          ),
      onReorderItem: onReorder,
      itemCount: items.length,
      itemBuilder: (BuildContext context, int index) {
        final ListItem item = items[index];
        return ReorderableDelayedDragStartListener(
          key: ValueKey(item.id),
          index: index,
          child: AppSwipeToDelete(
            key: ValueKey('dismiss-${item.id}'),
            // The first row is the card's top; the last is its bottom only
            // when no Done section follows.
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(index == 0 ? AppRadius.radiusMd : 0),
              bottom: Radius.circular(
                !hasDone && index == items.length - 1 ? AppRadius.radiusMd : 0,
              ),
            ),
            peekKey: index == 0 ? kItemsSwipePeekKey : null,
            onDismissed: () => onDeleteItem(item.id),
            child: ListItemRow(
              item: item,
              listType: listType,
              currency: currency,
              myName: myName,
              partnerName: partnerName,
              onToggle: onToggle,
              onOpenDetail: onOpenDetail,
              showDivider: hasDone || index < items.length - 1,
            ),
          ),
        );
      },
    );
  }
}
