import 'app_spacing.dart';

/// The old spacing, radius and control-size names, kept so code written
/// against them still compiles. Each maps to the token with the same
/// purpose (radii by what they were used for, so the old card radius is
/// now `radius-md`, 18).
@Deprecated('Use AppSpacing, AppRadius and AppSizing')
abstract final class AppSizes {
  @Deprecated('Use AppSpacing.space1')
  static const double s4 = AppSpacing.space1;
  @Deprecated('Use AppSpacing.space2')
  static const double s8 = AppSpacing.space2;
  @Deprecated('Use AppSpacing.space3')
  static const double s12 = AppSpacing.space3;
  @Deprecated('Use AppSpacing.space4')
  static const double s16 = AppSpacing.space4;
  @Deprecated('Use AppSpacing.space6')
  static const double s24 = AppSpacing.space6;
  @Deprecated('Use AppSpacing.space8')
  static const double s32 = AppSpacing.space8;
  @Deprecated('Use AppSpacing.space12')
  static const double s48 = AppSpacing.space12;
  @Deprecated('No token; use AppSpacing.space12 + AppSpacing.space4')
  static const double s64 = AppSpacing.space12 + AppSpacing.space4;

  /// Was the check box radius.
  @Deprecated('Use AppRadius.radiusXs')
  static const double radiusSm = AppRadius.radiusXs;

  /// Was buttons and inputs; buttons are pills now.
  @Deprecated(
    'Use AppRadius.radiusSm for inputs, AppRadius.radiusPill for buttons',
  )
  static const double radiusMd = AppRadius.radiusSm;

  /// Was cards.
  @Deprecated('Use AppRadius.radiusMd')
  static const double radiusLg = AppRadius.radiusMd;

  /// Was bottom sheets.
  @Deprecated('Use AppRadius.radiusXl')
  static const double radiusXl = AppRadius.radiusXl;
  @Deprecated('Use AppRadius.radiusPill')
  static const double radiusFull = AppRadius.radiusPill;

  @Deprecated('Use AppSizing.buttonLarge')
  static const double controlHeight = AppSizing.buttonLarge;
  @Deprecated('Use AppSizing.buttonSmall')
  static const double chipHeight = AppSizing.buttonSmall;
  @Deprecated('Use AppSizing.tapTarget')
  static const double tapTarget = AppSizing.tapTarget;
  @Deprecated('Use AppSizing.tabBar')
  static const double tabBarHeight = AppSizing.tabBar;
  @Deprecated('Use AppSizing.fab')
  static const double fabSize = AppSizing.fab;
  @Deprecated('Use AppSizing.avatar')
  static const double avatarMd = AppSizing.avatar;
  @Deprecated('Use AppSizing.avatarSmall')
  static const double avatarSm = AppSizing.avatarSmall;
  @Deprecated('Use AppSizing.icon')
  static const double iconMd = AppSizing.icon;
  @Deprecated('Use AppSizing.iconSmall')
  static const double iconSm = AppSizing.iconSmall;
}
