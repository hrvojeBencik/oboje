import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_color_tokens.dart';
import 'app_motion.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Builds the app's [ThemeData] for dark and light from the design tokens
/// in `design-system/tokens.json`. Shapes, heights and radii follow the
/// component READMEs under `design-system/components/`.
///
/// Both themes carry [AppColorTokens] as an extension, so widgets read
/// colours with `context.colors` and they animate on theme change.
abstract final class AppTheme {
  /// The lead theme.
  static final ThemeData dark = build(AppColorTokens.dark, Brightness.dark);

  /// The light theme, equal to [dark] in standing.
  static final ThemeData light = build(AppColorTokens.light, Brightness.light);

  /// The theme for [brightness].
  static ThemeData of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// Builds a theme from [c].
  static ThemeData build(AppColorTokens c, Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    // The snackbar is an inverted surface (`text` fill, `bg` text), so its
    // action uses the other theme's accent-text to stay readable on it.
    final AppColorTokens inverse = isDark
        ? AppColorTokens.light
        : AppColorTokens.dark;

    final ColorScheme scheme = ColorScheme(
      brightness: brightness,
      primary: c.accent,
      onPrimary: c.onAccent,
      primaryContainer: c.accentSoft,
      onPrimaryContainer: c.accentText,
      // The brand has one accent; `me`/`partner` are reserved for people
      // and never stand in for a secondary colour.
      secondary: c.accent,
      onSecondary: c.onAccent,
      secondaryContainer: c.accentSoft,
      onSecondaryContainer: c.accentText,
      tertiary: c.positive,
      onTertiary: c.bg,
      tertiaryContainer: c.positiveSoft,
      onTertiaryContainer: c.positive,
      error: c.negative,
      onError: isDark ? c.bg : c.onAccent,
      errorContainer: c.negativeSoft,
      onErrorContainer: c.negative,
      surface: c.surface,
      onSurface: c.text,
      onSurfaceVariant: c.textMuted,
      surfaceDim: c.bg,
      surfaceBright: c.surface,
      surfaceContainerLowest: c.bg,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surface,
      surfaceContainerHighest: c.surfaceAlt,
      outline: c.line,
      outlineVariant: c.line,
      shadow: const Color(0xFF000000),
      scrim: c.scrim,
      inverseSurface: c.text,
      onInverseSurface: c.bg,
      inversePrimary: inverse.accentText,
      surfaceTint: const Color(0x00000000),
    );

    TextStyle colored(TextStyle s, [Color? color]) =>
        s.copyWith(color: color ?? c.text);

    final TextTheme textTheme = TextTheme(
      displayLarge: colored(AppTypography.amountXl),
      displayMedium: colored(AppTypography.amountXl),
      displaySmall: colored(AppTypography.display),
      headlineLarge: colored(AppTypography.display),
      headlineMedium: colored(AppTypography.title),
      headlineSmall: colored(AppTypography.title),
      titleLarge: colored(AppTypography.title),
      titleMedium: colored(AppTypography.heading),
      titleSmall: colored(AppTypography.label),
      bodyLarge: colored(AppTypography.bodyLg),
      bodyMedium: colored(AppTypography.body),
      bodySmall: colored(AppTypography.caption, c.textMuted),
      labelLarge: colored(AppTypography.label),
      labelMedium: colored(AppTypography.caption),
      labelSmall: colored(AppTypography.overline, c.textMuted),
    );

    const StadiumBorder pill = StadiumBorder();
    RoundedRectangleBorder rounded(double r) =>
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));
    OutlineInputBorder inputBorder(Color color, double width) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.radiusSm),
          borderSide: BorderSide(color: color, width: width),
        );
    final Color disabledFill = c.surfaceAlt;
    final Color disabledText = c.textMuted;
    const Size buttonSize = Size(64, AppSizing.tapTarget);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppTypography.fontFamily,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      cardColor: c.surface,
      dividerColor: c.line,
      disabledColor: c.textMuted,
      hintColor: c.textMuted,
      splashFactory: InkSparkle.splashFactory,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: <ThemeExtension<dynamic>>[c],
      iconTheme: IconThemeData(color: c.text, size: AppSizing.icon),
      primaryIconTheme: IconThemeData(color: c.text, size: AppSizing.icon),
      appBarTheme: AppBarTheme(
        backgroundColor: c.bg,
        foregroundColor: c.text,
        surfaceTintColor: const Color(0x00000000),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: c.text, size: AppSizing.icon),
        actionsIconTheme: IconThemeData(color: c.text, size: AppSizing.icon),
        titleTextStyle: colored(AppTypography.heading),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      // Button README: pills, `label` style, default 44px high.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: c.onAccent,
          disabledBackgroundColor: disabledFill,
          disabledForegroundColor: disabledText,
          minimumSize: buttonSize,
          shape: pill,
          textStyle: AppTypography.label,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: c.onAccent,
          disabledBackgroundColor: disabledFill,
          disabledForegroundColor: disabledText,
          elevation: 0,
          minimumSize: buttonSize,
          shape: pill,
          textStyle: AppTypography.label,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space6),
        ),
      ),
      // Secondary: `surface-alt` fill.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: c.surfaceAlt,
          foregroundColor: c.text,
          disabledForegroundColor: disabledText,
          side: BorderSide.none,
          minimumSize: buttonSize,
          shape: pill,
          textStyle: AppTypography.label,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space6),
        ),
      ),
      // Ghost: `accent-text`, no fill.
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.accentText,
          disabledForegroundColor: disabledText,
          minimumSize: buttonSize,
          shape: pill,
          textStyle: AppTypography.label,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: c.text,
          minimumSize: const Size.square(AppSizing.tapTarget),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: const CircleBorder(),
      ),
      // TextField README: `surface` fill, `radius-sm`, `body-lg` text,
      // `text-muted` placeholder, label in `caption`; focus is a 2px
      // `accent-text` outline, error a 2px `negative` outline.
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: c.surface,
        hintStyle: colored(AppTypography.bodyLg, c.textMuted),
        labelStyle: colored(AppTypography.caption, c.textMuted),
        floatingLabelStyle: colored(AppTypography.caption, c.textMuted),
        helperStyle: colored(AppTypography.caption, c.textMuted),
        errorStyle: colored(AppTypography.caption, c.negative),
        prefixIconColor: c.textMuted,
        suffixIconColor: c.textMuted,
        border: inputBorder(c.line, AppSizing.hairline),
        enabledBorder: inputBorder(c.line, AppSizing.hairline),
        disabledBorder: inputBorder(c.line, AppSizing.hairline),
        focusedBorder: inputBorder(c.accentText, 2),
        errorBorder: inputBorder(c.negative, 2),
        focusedErrorBorder: inputBorder(c.negative, 2),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accent,
        selectionColor: c.accent.withValues(alpha: 0.32),
        selectionHandleColor: c.accent,
      ),
      // Chip README: unselected `surface-alt` with `text`; selected
      // `accent` with `on-accent`; pills in `label`.
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceAlt,
        selectedColor: c.accent,
        disabledColor: c.surfaceAlt,
        checkmarkColor: c.onAccent,
        deleteIconColor: c.textMuted,
        labelStyle: colored(AppTypography.label),
        secondaryLabelStyle: colored(AppTypography.label, c.onAccent),
        side: BorderSide.none,
        shape: pill,
        showCheckmark: false,
        iconTheme: IconThemeData(color: c.text, size: AppSizing.iconSmall),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space2),
      ),
      // ConfirmDialog README, Android: a Material 3 dialog with the tokens.
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: const Color(0x00000000),
        elevation: 0,
        shape: rounded(AppRadius.radiusLg),
        titleTextStyle: colored(AppTypography.title),
        contentTextStyle: colored(AppTypography.body),
        barrierColor: c.scrim,
      ),
      // BottomSheet README: `surface`, `radius-xl` top corners, `scrim`
      // behind it, a 36 by 5 grabber in `line`.
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        surfaceTintColor: const Color(0x00000000),
        modalBarrierColor: c.scrim,
        elevation: 0,
        modalElevation: 0,
        dragHandleColor: c.line,
        dragHandleSize: const Size(36, 5),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.radiusXl),
          ),
        ),
      ),
      // Snackbar README: inverted surface (`text` fill, `bg` text),
      // `radius-md`, floating.
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.text,
        contentTextStyle: colored(AppTypography.body, c.bg),
        actionTextColor: inverse.accentText,
        closeIconColor: c.bg,
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        shape: rounded(AppRadius.radiusMd),
      ),
      dividerTheme: DividerThemeData(
        color: c.line,
        thickness: AppSizing.hairline,
        space: AppSizing.hairline,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        surfaceTintColor: const Color(0x00000000),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: rounded(AppRadius.radiusMd),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.textMuted,
        textColor: c.text,
        titleTextStyle: colored(AppTypography.bodyLg),
        subtitleTextStyle: colored(AppTypography.caption, c.textMuted),
        minVerticalPadding: AppSpacing.space3,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: const Color(0x00000000),
        elevation: 8,
        shape: rounded(AppRadius.radiusSm),
        textStyle: colored(AppTypography.body),
        labelTextStyle: WidgetStatePropertyAll<TextStyle>(
          colored(AppTypography.body),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) =>
              s.contains(WidgetState.selected) ? c.onAccent : c.textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) =>
              s.contains(WidgetState.selected) ? c.accent : c.surfaceAlt,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) => s.contains(WidgetState.selected)
              ? const Color(0x00000000)
              : c.line,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) => s.contains(WidgetState.selected)
              ? c.accent
              : const Color(0x00000000),
        ),
        checkColor: WidgetStatePropertyAll<Color>(c.onAccent),
        side: BorderSide(color: c.line, width: 2),
        shape: rounded(AppRadius.radiusXs),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) =>
              s.contains(WidgetState.selected) ? c.accent : c.textMuted,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.accent,
        linearTrackColor: c.surfaceAlt,
        circularTrackColor: const Color(0x00000000),
        refreshBackgroundColor: c.surface,
      ),
      // TabBar README, Android: `surface` bar, active icon `accent-text`
      // on an `accent-soft` pill.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: const Color(0x00000000),
        indicatorColor: c.accentSoft,
        indicatorShape: pill,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? c.accentText
                : c.textMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) => colored(
            AppTypography.caption,
            s.contains(WidgetState.selected) ? c.text : c.textMuted,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: c.surfaceAlt,
          foregroundColor: c.textMuted,
          selectedBackgroundColor: c.surface,
          selectedForegroundColor: c.text,
          side: BorderSide.none,
          shape: pill,
          textStyle: AppTypography.label,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.text,
          borderRadius: BorderRadius.circular(AppRadius.radiusSm),
        ),
        textStyle: colored(AppTypography.caption, c.bg),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: const Color(0x00000000),
        headerForegroundColor: c.text,
        shape: rounded(AppRadius.radiusLg),
        dayForegroundColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) =>
              s.contains(WidgetState.selected) ? c.onAccent : c.text,
        ),
        dayBackgroundColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) => s.contains(WidgetState.selected)
              ? c.accent
              : const Color(0x00000000),
        ),
        todayForegroundColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) =>
              s.contains(WidgetState.selected) ? c.onAccent : c.accentText,
        ),
        todayBorder: BorderSide(color: c.accentText),
        rangeSelectionBackgroundColor: c.accentSoft,
        cancelButtonStyle: TextButton.styleFrom(foregroundColor: c.accentText),
        confirmButtonStyle: TextButton.styleFrom(foregroundColor: c.accentText),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: c.surface,
        shape: rounded(AppRadius.radiusLg),
        hourMinuteColor: c.surfaceAlt,
        hourMinuteTextColor: c.text,
        dialBackgroundColor: c.surfaceAlt,
        dialHandColor: c.accent,
        dialTextColor: c.text,
        dayPeriodColor: c.accentSoft,
        dayPeriodTextColor: c.text,
        entryModeIconColor: c.textMuted,
        cancelButtonStyle: TextButton.styleFrom(foregroundColor: c.accentText),
        confirmButtonStyle: TextButton.styleFrom(foregroundColor: c.accentText),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  /// The duration of the colour cross-fade when the theme changes
  /// (`MaterialApp.themeAnimationDuration`).
  static const Duration themeAnimationDuration = AppMotion.durationBase;

  /// The curve of that cross-fade.
  static const Curve themeAnimationCurve = AppMotion.easeStandard;
}
