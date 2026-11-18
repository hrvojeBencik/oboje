import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_list_tile_icon.dart';
import '../../../../core/util/locale_case.dart';

/// 40x40 (by default) `radius-sm` initials tile for a category or fund
/// (`.tile` in the TransactionRow preview), e.g. "GR" for Groceries.
/// [background] / [foreground] default to `surface-alt` / `text`. Mirrors
/// `ListCard._monogram` (../../../lists/presentation/widgets/list_card.dart)
/// so the same name always yields the same initials across the app.
class CategoryMonogram extends StatelessWidget {
  const CategoryMonogram({
    super.key,
    required this.name,
    this.size = AppListTileIcon.size,
    this.background,
    this.foreground,
  });

  final String name;
  final double size;
  final Color? background;
  final Color? foreground;

  String get _monogram {
    final List<String> words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '';
    if (words.length == 1) {
      final String w = words.first;
      return upperCase(w.length >= 2 ? w.substring(0, 2) : w);
    }
    return upperCase(words[0][0] + words[1][0]);
  }

  @override
  Widget build(BuildContext context) {
    return AppListTileIcon(
      monogram: _monogram,
      background: background,
      foreground: foreground,
      dimension: size,
    );
  }
}
