/// Spacing, radius and size tokens from `design-system/tokens.json`.
///
/// Names follow the tokens: `space-4` is [AppSpacing.space4], `radius-md`
/// is [AppRadius.radiusMd], `tap-target` is [AppSizing.tapTarget].
library;

/// The 4px spacing scale.
abstract final class AppSpacing {
  /// 4: icon to label; between stacked caption lines.
  static const double space1 = 4;

  /// 8: between chips; inner gap of a row.
  static const double space2 = 8;

  /// 12: between cards in a stack; compact card padding.
  static const double space3 = 12;

  /// 16: screen side gutter; default card padding.
  static const double space4 = 16;

  /// 20: hero card padding.
  static const double space5 = 20;

  /// 24: between sections on a screen; sheet padding.
  static const double space6 = 24;

  /// 32: above a screen title; around empty states.
  static const double space8 = 32;

  /// 48: top of onboarding and pairing screens.
  static const double space12 = 48;

  /// Every token by its token name, for tests and tooling.
  static const Map<String, double> byTokenName = <String, double>{
    'space-1': space1,
    'space-2': space2,
    'space-3': space3,
    'space-4': space4,
    'space-5': space5,
    'space-6': space6,
    'space-8': space8,
    'space-12': space12,
  };
}

/// Corner radii. Controls are pills; containers are rounded rectangles.
abstract final class AppRadius {
  /// 8: checkboxes, small thumbnails.
  static const double radiusXs = 8;

  /// 12: numpad keys, inputs, day cells.
  static const double radiusSm = 12;

  /// 18: cards and list groups.
  static const double radiusMd = 18;

  /// 24: hero cards, photo tiles.
  static const double radiusLg = 24;

  /// 32: top corners of bottom sheets.
  static const double radiusXl = 32;

  /// 999: buttons, chips, segmented controls, avatars, the tab bar.
  static const double radiusPill = 999;

  /// Every token by its token name, for tests and tooling.
  static const Map<String, double> byTokenName = <String, double>{
    'radius-xs': radiusXs,
    'radius-sm': radiusSm,
    'radius-md': radiusMd,
    'radius-lg': radiusLg,
    'radius-xl': radiusXl,
    'radius-pill': radiusPill,
  };
}

/// Size tokens, plus the component sizes the component READMEs state that
/// have no token of their own (marked "not a token").
abstract final class AppSizing {
  /// 44: minimum touch area of any control; also the default button
  /// height.
  static const double tapTarget = 44;

  /// 24: default icon box.
  static const double icon = 24;

  /// 36: default avatar.
  static const double avatar = 36;

  /// 1: dividers and outlines.
  static const double hairline = 1;

  /// Every token by its token name, for tests and tooling.
  static const Map<String, double> byTokenName = <String, double>{
    'tap-target': tapTarget,
    'icon': icon,
    'avatar': avatar,
    'hairline': hairline,
  };

  /// Not a token: icons inside chips (`icon` usage note).
  static const double iconSmall = 20;

  /// Not a token: avatars in rows (`avatar` usage note).
  static const double avatarSmall = 24;

  /// Not a token: avatars in the partner strip (`avatar` usage note).
  static const double avatarLarge = 56;

  /// Not a token: large full-width button at the bottom of sheets
  /// (Button README).
  static const double buttonLarge = 52;

  /// Not a token: small button inside rows (Button README); also the
  /// chip height.
  static const double buttonSmall = 36;

  /// Not a token: text field height (TextField README).
  static const double field = 48;

  /// Not a token: the floating plus button.
  static const double fab = 56;

  /// Not a token: the height of the app-drawn tab bar.
  static const double tabBar = 84;
}
