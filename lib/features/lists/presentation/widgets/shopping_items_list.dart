import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../domain/entities/list_item.dart';
import 'shopping_item_row.dart';

enum _Kind { complete, item, cartHeader }

class _Entry {
  const _Entry(this.kind, [this.item]);

  final _Kind kind;
  final ListItem? item;

  /// Checking an item changes its key, so it leaves one section and enters
  /// the other (animated) instead of morphing in place.
  String get key => switch (kind) {
    _Kind.complete => 'complete',
    _Kind.cartHeader => 'cart',
    _Kind.item => '${item!.id}:${item!.isChecked}',
  };
}

/// The shopping-mode list: unchecked items, then (when something is
/// checked) an "In the cart" caption and the checked items, dimmed. A
/// calm "All done" block tops the list once nothing is left. Rows move
/// between sections through [AnimatedList] with `AppMotion` durations;
/// with reduced motion the durations are zero, so rows just jump.
class ShoppingItemsList extends StatefulWidget {
  const ShoppingItemsList({
    super.key,
    required this.items,
    required this.listType,
    required this.currency,
    required this.onToggle,
  });

  /// Unchecked items first, then checked, as the list stream delivers them.
  final List<ListItem> items;
  final ListType listType;
  final String currency;
  final ValueChanged<ListItem> onToggle;

  @override
  State<ShoppingItemsList> createState() => _ShoppingItemsListState();
}

class _ShoppingItemsListState extends State<ShoppingItemsList> {
  GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  late List<_Entry> _entries = _build(widget.items);

  static List<_Entry> _build(List<ListItem> items) {
    final List<ListItem> open = <ListItem>[
      for (final ListItem i in items)
        if (!i.isChecked) i,
    ];
    final List<ListItem> cart = <ListItem>[
      for (final ListItem i in items)
        if (i.isChecked) i,
    ];
    return <_Entry>[
      if (open.isEmpty && cart.isNotEmpty) const _Entry(_Kind.complete),
      for (final ListItem i in open) _Entry(_Kind.item, i),
      if (cart.isNotEmpty) const _Entry(_Kind.cartHeader),
      for (final ListItem i in cart) _Entry(_Kind.item, i),
    ];
  }

  @override
  void didUpdateWidget(ShoppingItemsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.items, widget.items)) _sync(_build(widget.items));
  }

  void _sync(List<_Entry> next) {
    final List<String> oldKeys = <String>[
      for (final _Entry e in _entries) e.key,
    ];
    final List<String> nextKeys = <String>[for (final _Entry e in next) e.key];
    final Set<String> oldSet = oldKeys.toSet();
    final Set<String> nextSet = nextKeys.toSet();
    final AnimatedListState? list = _listKey.currentState;
    final bool sameOrder = listEquals(
      <String>[
        for (final String k in oldKeys)
          if (nextSet.contains(k)) k,
      ],
      <String>[
        for (final String k in nextKeys)
          if (oldSet.contains(k)) k,
      ],
    );
    if (list == null || !sameOrder) {
      // Partner reordered rows: no sensible move animation, start fresh.
      setState(() {
        _entries = next;
        _listKey = GlobalKey<AnimatedListState>();
      });
      return;
    }
    final Duration duration = context.motion(AppMotion.durationBase);
    for (int i = oldKeys.length - 1; i >= 0; i--) {
      if (nextSet.contains(oldKeys[i])) continue;
      final _Entry removed = _entries.removeAt(i);
      list.removeItem(
        i,
        (BuildContext context, Animation<double> animation) =>
            _animated(context, removed, animation),
        duration: duration,
      );
    }
    for (int j = 0; j < next.length; j++) {
      if (j < _entries.length && _entries[j].key == nextKeys[j]) {
        _entries[j] = next[j];
      } else {
        _entries.insert(j, next[j]);
        list.insertItem(j, duration: duration);
      }
    }
    setState(() {});
  }

  Widget _animated(BuildContext context, _Entry entry, Animation<double> a) {
    final Animation<double> curved = CurvedAnimation(
      parent: a,
      curve: AppMotion.easeStandard,
    );
    return SizeTransition(
      sizeFactor: curved,
      child: FadeTransition(opacity: curved, child: _content(context, entry)),
    );
  }

  Widget _content(BuildContext context, _Entry entry) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return switch (entry.kind) {
      _Kind.complete => const _AllDone(),
      _Kind.cartHeader => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space6,
          AppSpacing.space4,
          AppSpacing.space1,
        ),
        child: Text(
          l10n.shoppingInCart,
          key: const Key('shoppingCartHeader'),
          style: context.textStyles.overline,
        ),
      ),
      _Kind.item => ShoppingItemRow(
        key: ValueKey<String>(entry.key),
        item: entry.item!,
        listType: widget.listType,
        currency: widget.currency,
        onToggle: widget.onToggle,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedList(
      key: _listKey,
      initialItemCount: _entries.length,
      padding: const EdgeInsets.only(bottom: AppSpacing.space4),
      itemBuilder: (
        BuildContext context,
        int index,
        Animation<double> animation,
      ) => _animated(context, _entries[index], animation),
    );
  }
}

class _AllDone extends StatelessWidget {
  const _AllDone();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return Padding(
      key: const Key('shoppingAllDone'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: AppSpacing.space6,
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: c.positiveSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, size: 36, color: c.positive),
          ),
          const SizedBox(height: AppSpacing.space3),
          Text(l10n.shoppingAllDone, style: context.textStyles.heading),
          const SizedBox(height: AppSpacing.space1),
          Text(l10n.shoppingAllDoneBody, style: context.textStyles.caption),
        ],
      ),
    );
  }
}
