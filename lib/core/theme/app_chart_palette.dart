import 'package:flutter/material.dart';

import 'app_color_tokens.dart';

/// Categorical colours for charts that compare unrelated things side by side
/// (spending by category). Each theme gets its own tuned set so every hue
/// keeps its contrast on [AppColorTokens.bg] and [AppColorTokens.surface].
///
/// The first hue is always the accent, so the biggest slice stays on brand.
/// The set avoids the exact `partner`, `positive` and `negative` hues so a
/// category is never read as a person or as good or bad news. Ranks past the
/// set fall back to a neutral grey.
abstract final class AppChartPalette {
  static const List<Color> dark = <Color>[
    Color(0xFF4463FF), // cobalt (accent)
    Color(0xFF2EC4B6), // teal
    Color(0xFFF7B538), // amber
    Color(0xFFB57BFF), // violet
    Color(0xFFFF6FA8), // pink
    Color(0xFF6FCF7F), // leaf
  ];

  static const List<Color> light = <Color>[
    Color(0xFF1F4BFF), // cobalt (accent)
    Color(0xFF0E9F94), // teal
    Color(0xFFA86B00), // amber
    Color(0xFF8B3FD6), // violet
    Color(0xFFE0457F), // pink
    Color(0xFF3E9E52), // leaf
  ];

  /// The categorical colour for [rank] (0 is the largest) under [c]'s
  /// theme. Ranks past the palette get `text-muted`.
  static Color forRank(AppColorTokens c, int rank) {
    final List<Color> set = c.bg.computeLuminance() < 0.5 ? dark : light;
    if (rank < 0) return set.first;
    return rank < set.length ? set[rank] : c.textMuted;
  }
}
