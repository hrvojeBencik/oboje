import 'package:flutter/material.dart';

/// The "Cobalt" colour tokens from `design-system/tokens.json`, one field
/// per token (`surface-alt` becomes [surfaceAlt]) plus the two shadow
/// tokens.
///
/// Registered on both themes as a [ThemeExtension], so widgets read it
/// with `context.colors` (see `theme_context.dart`) and every colour
/// animates when the theme changes. Never hard-code a colour in a widget;
/// pick the token whose usage note fits.
///
/// `test/core/theme/design_tokens_test.dart` checks [dark] and [light]
/// against the JSON, so edit the JSON first and mirror it here.
@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  const AppColorTokens({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.line,
    required this.text,
    required this.textMuted,
    required this.accent,
    required this.accentPressed,
    required this.onAccent,
    required this.accentText,
    required this.accentSoft,
    required this.me,
    required this.onMe,
    required this.partner,
    required this.onPartner,
    required this.partnerSoft,
    required this.positive,
    required this.positiveSoft,
    required this.negative,
    required this.negativeSoft,
    required this.warning,
    required this.hero,
    required this.onHero,
    required this.scrim,
    required this.shadowSheet,
    required this.shadowFloat,
  });

  /// Screen background. Flat, never a gradient.
  final Color bg;

  /// Cards, sheets, inputs, list groups on [bg].
  final Color surface;

  /// Unselected chips, segmented track, progress track, numpad keys on a
  /// sheet.
  final Color surfaceAlt;

  /// Hairline dividers and input outlines. 1px only.
  final Color line;

  /// Primary text and icons on [bg], [surface] and [surfaceAlt].
  final Color text;

  /// Secondary text, captions, placeholders on [bg], [surface] and
  /// [surfaceAlt].
  final Color textMuted;

  /// Primary buttons, selected chips, checked boxes, progress fill, the
  /// plus button. Fill only; for text use [accentText].
  final Color accent;

  /// Pressed state of [accent] fills.
  final Color accentPressed;

  /// Text and icons on [accent] and [accentPressed].
  final Color onAccent;

  /// Links, inline actions and active tab icon on [bg] and [surface].
  final Color accentText;

  /// Tinted background for accent badges and the selected day range; pair
  /// with [accentText].
  final Color accentSoft;

  /// The signed-in partner: their avatar, their share in charts, their
  /// assignee dot. Always equal to [accent].
  final Color me;

  /// Initials on a [me] avatar.
  final Color onMe;

  /// The other partner: avatar, their share, their assignee dot, events
  /// they created. Never used for anything but a person.
  final Color partner;

  /// Initials on a [partner] avatar.
  final Color onPartner;

  /// Tinted background for partner activity rows and badges; pair with
  /// [text].
  final Color partnerSoft;

  /// Money owed to you, income, synced state, success ticks. Text or icon
  /// on [bg] and [surface].
  final Color positive;

  /// Background of success badges; pair with [positive].
  final Color positiveSoft;

  /// Money you owe, destructive actions, over budget, sync errors. Text or
  /// icon on [bg] and [surface].
  final Color negative;

  /// Background of error badges and destructive confirmations; pair with
  /// [negative].
  final Color negativeSoft;

  /// Waiting to sync, nearing budget, expiring invite. Text or icon on
  /// [bg] and [surface].
  final Color warning;

  /// The one hero card per screen: running balance, pinned countdown.
  /// Cobalt in dark, ink in light.
  final Color hero;

  /// Text and the inverted button on [hero].
  final Color onHero;

  /// Dimmed layer behind sheets and dialogs.
  final Color scrim;

  /// `shadow-sheet`: bottom sheets and dialogs. Cards carry no shadow.
  final List<BoxShadow> shadowSheet;

  /// `shadow-float`: floating elements only (the plus button, toasts, the
  /// Android tab bar).
  final List<BoxShadow> shadowFloat;

  /// The lead theme.
  static const AppColorTokens dark = AppColorTokens(
    bg: Color(0xFF070A14),
    surface: Color(0xFF121727),
    surfaceAlt: Color(0xFF1C2338),
    line: Color(0xFF232B42),
    text: Color(0xFFF3F5FA),
    textMuted: Color(0xFF8D97B0),
    accent: Color(0xFF4463FF),
    accentPressed: Color(0xFF3650E0),
    onAccent: Color(0xFFFFFFFF),
    accentText: Color(0xFF8FA6FF),
    accentSoft: Color(0xFF18224A),
    me: Color(0xFF4463FF),
    onMe: Color(0xFFFFFFFF),
    partner: Color(0xFFFFA05C),
    onPartner: Color(0xFF2A1200),
    partnerSoft: Color(0xFF3A2414),
    positive: Color(0xFF3DD9A0),
    positiveSoft: Color(0xFF0F2E25),
    negative: Color(0xFFFF6B70),
    negativeSoft: Color(0xFF3A161A),
    warning: Color(0xFFFFC857),
    hero: Color(0xFF1F4BFF),
    onHero: Color(0xFFFFFFFF),
    // rgba(4,6,14,0.64): alpha round(0.64 * 255) = 163 = 0xA3.
    scrim: Color(0xA304060E),
    shadowSheet: <BoxShadow>[
      // 0 -8px 40px rgba(0,0,0,0.5)
      BoxShadow(
        color: Color(0x80000000),
        offset: Offset(0, -8),
        blurRadius: 40,
      ),
    ],
    shadowFloat: <BoxShadow>[
      // 0 8px 24px rgba(0,0,0,0.45)
      BoxShadow(color: Color(0x73000000), offset: Offset(0, 8), blurRadius: 24),
    ],
  );

  /// The light theme, equal to [dark] in standing.
  static const AppColorTokens light = AppColorTokens(
    bg: Color(0xFFF3F5FA),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFE7EBF4),
    line: Color(0xFFDCE1EC),
    text: Color(0xFF0A0F1F),
    textMuted: Color(0xFF5F6B85),
    accent: Color(0xFF1F4BFF),
    accentPressed: Color(0xFF173BD6),
    onAccent: Color(0xFFFFFFFF),
    accentText: Color(0xFF1F4BFF),
    accentSoft: Color(0xFFE6ECFF),
    me: Color(0xFF1F4BFF),
    onMe: Color(0xFFFFFFFF),
    partner: Color(0xFFFF8A3D),
    onPartner: Color(0xFF2A1200),
    partnerSoft: Color(0xFFFFEEDF),
    positive: Color(0xFF0A7F57),
    positiveSoft: Color(0xFFE0F5EC),
    negative: Color(0xFFD4353B),
    negativeSoft: Color(0xFFFCE8E8),
    warning: Color(0xFF9A6700),
    hero: Color(0xFF0A0F1F),
    onHero: Color(0xFFFFFFFF),
    // rgba(10,15,31,0.44): alpha round(0.44 * 255) = 112 = 0x70.
    scrim: Color(0x700A0F1F),
    shadowSheet: <BoxShadow>[
      // 0 -8px 40px rgba(10,15,31,0.12)
      BoxShadow(
        color: Color(0x1F0A0F1F),
        offset: Offset(0, -8),
        blurRadius: 40,
      ),
    ],
    shadowFloat: <BoxShadow>[
      // 0 8px 24px rgba(10,15,31,0.14)
      BoxShadow(color: Color(0x240A0F1F), offset: Offset(0, 8), blurRadius: 24),
    ],
  );

  /// The tokens for [brightness].
  static AppColorTokens of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// Every colour by its token name, for tests and tooling.
  Map<String, Color> get byTokenName => <String, Color>{
    'bg': bg,
    'surface': surface,
    'surface-alt': surfaceAlt,
    'line': line,
    'text': text,
    'text-muted': textMuted,
    'accent': accent,
    'accent-pressed': accentPressed,
    'on-accent': onAccent,
    'accent-text': accentText,
    'accent-soft': accentSoft,
    'me': me,
    'on-me': onMe,
    'partner': partner,
    'on-partner': onPartner,
    'partner-soft': partnerSoft,
    'positive': positive,
    'positive-soft': positiveSoft,
    'negative': negative,
    'negative-soft': negativeSoft,
    'warning': warning,
    'hero': hero,
    'on-hero': onHero,
    'scrim': scrim,
  };

  /// Every shadow by its token name, for tests and tooling.
  Map<String, List<BoxShadow>> get shadowsByTokenName =>
      <String, List<BoxShadow>>{
        'shadow-sheet': shadowSheet,
        'shadow-float': shadowFloat,
      };

  @override
  AppColorTokens copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceAlt,
    Color? line,
    Color? text,
    Color? textMuted,
    Color? accent,
    Color? accentPressed,
    Color? onAccent,
    Color? accentText,
    Color? accentSoft,
    Color? me,
    Color? onMe,
    Color? partner,
    Color? onPartner,
    Color? partnerSoft,
    Color? positive,
    Color? positiveSoft,
    Color? negative,
    Color? negativeSoft,
    Color? warning,
    Color? hero,
    Color? onHero,
    Color? scrim,
    List<BoxShadow>? shadowSheet,
    List<BoxShadow>? shadowFloat,
  }) {
    return AppColorTokens(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      line: line ?? this.line,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentPressed: accentPressed ?? this.accentPressed,
      onAccent: onAccent ?? this.onAccent,
      accentText: accentText ?? this.accentText,
      accentSoft: accentSoft ?? this.accentSoft,
      me: me ?? this.me,
      onMe: onMe ?? this.onMe,
      partner: partner ?? this.partner,
      onPartner: onPartner ?? this.onPartner,
      partnerSoft: partnerSoft ?? this.partnerSoft,
      positive: positive ?? this.positive,
      positiveSoft: positiveSoft ?? this.positiveSoft,
      negative: negative ?? this.negative,
      negativeSoft: negativeSoft ?? this.negativeSoft,
      warning: warning ?? this.warning,
      hero: hero ?? this.hero,
      onHero: onHero ?? this.onHero,
      scrim: scrim ?? this.scrim,
      shadowSheet: shadowSheet ?? this.shadowSheet,
      shadowFloat: shadowFloat ?? this.shadowFloat,
    );
  }

  @override
  AppColorTokens lerp(covariant AppColorTokens? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColorTokens(
      bg: c(bg, other.bg),
      surface: c(surface, other.surface),
      surfaceAlt: c(surfaceAlt, other.surfaceAlt),
      line: c(line, other.line),
      text: c(text, other.text),
      textMuted: c(textMuted, other.textMuted),
      accent: c(accent, other.accent),
      accentPressed: c(accentPressed, other.accentPressed),
      onAccent: c(onAccent, other.onAccent),
      accentText: c(accentText, other.accentText),
      accentSoft: c(accentSoft, other.accentSoft),
      me: c(me, other.me),
      onMe: c(onMe, other.onMe),
      partner: c(partner, other.partner),
      onPartner: c(onPartner, other.onPartner),
      partnerSoft: c(partnerSoft, other.partnerSoft),
      positive: c(positive, other.positive),
      positiveSoft: c(positiveSoft, other.positiveSoft),
      negative: c(negative, other.negative),
      negativeSoft: c(negativeSoft, other.negativeSoft),
      warning: c(warning, other.warning),
      hero: c(hero, other.hero),
      onHero: c(onHero, other.onHero),
      scrim: c(scrim, other.scrim),
      shadowSheet: BoxShadow.lerpList(shadowSheet, other.shadowSheet, t)!,
      shadowFloat: BoxShadow.lerpList(shadowFloat, other.shadowFloat, t)!,
    );
  }
}
