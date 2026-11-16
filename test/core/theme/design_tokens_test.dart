import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';

/// Keeps the Dart tokens and `design-system/tokens.json` from drifting
/// apart: every value in the JSON must have an equal Dart counterpart,
/// and every Dart token must exist in the JSON.
void main() {
  final Map<String, dynamic> json = jsonDecode(
    File('design-system/tokens.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  List<Map<String, dynamic>> tokensOf(String group) =>
      ((json[group] as Map<String, dynamic>)['tokens'] as List<dynamic>)
          .cast<Map<String, dynamic>>();

  double px(Object? value) {
    final String s = value! as String;
    expect(s, endsWith('px'), reason: '$s is not a px value');
    return double.parse(s.substring(0, s.length - 2));
  }

  /// Parses `#RRGGBB` or `rgba(r,g,b,a)` into an ARGB int.
  int parseColor(String s) {
    final String v = s.trim();
    if (v.startsWith('#')) {
      expect(v.length, 7, reason: 'unexpected hex form $v');
      return 0xFF000000 | int.parse(v.substring(1), radix: 16);
    }
    final RegExpMatch? m = RegExp(
      r'^rgba\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*([\d.]+)\s*\)$',
    ).firstMatch(v);
    expect(m, isNotNull, reason: 'unexpected colour form $v');
    final int a = (double.parse(m!.group(4)!) * 255).round();
    return (a << 24) |
        (int.parse(m.group(1)!) << 16) |
        (int.parse(m.group(2)!) << 8) |
        int.parse(m.group(3)!);
  }

  group('colour tokens', () {
    final List<Map<String, dynamic>> tokens = tokensOf('color');
    final Map<String, AppColorTokens> themes = <String, AppColorTokens>{
      'dark': AppColorTokens.dark,
      'light': AppColorTokens.light,
    };

    String resolve(String themeId, String raw) {
      final RegExpMatch? ref = RegExp(r'^\{(.+)\}$').firstMatch(raw);
      if (ref == null) return raw;
      final Map<String, dynamic> target = tokens.firstWhere(
        (Map<String, dynamic> t) => t['name'] == ref.group(1),
      );
      return resolve(
        themeId,
        (target['value'] as Map<String, dynamic>)[themeId] as String,
      );
    }

    for (final MapEntry<String, AppColorTokens> theme in themes.entries) {
      test('${theme.key}: every JSON colour equals the Dart token', () {
        final Map<String, Color> dart = theme.value.byTokenName;
        for (final Map<String, dynamic> token in tokens) {
          final String name = token['name'] as String;
          final String raw =
              (token['value'] as Map<String, dynamic>)[theme.key] as String;
          expect(dart, contains(name), reason: 'missing Dart token $name');
          expect(
            dart[name]!.toARGB32(),
            parseColor(resolve(theme.key, raw)),
            reason: '$name (${theme.key})',
          );
        }
        expect(
          dart.keys.toSet(),
          tokens.map((Map<String, dynamic> t) => t['name']).toSet(),
          reason: 'Dart has colour tokens the JSON does not',
        );
      });

      test('${theme.key}: every JSON shadow equals the Dart token', () {
        final Map<String, List<BoxShadow>> dart =
            theme.value.shadowsByTokenName;
        final List<Map<String, dynamic>> shadows = tokensOf('shadow');
        expect(dart.keys.toSet(), shadows.map((t) => t['name']).toSet());
        for (final Map<String, dynamic> token in shadows) {
          final String raw =
              (token['value'] as Map<String, dynamic>)[theme.key] as String;
          final RegExpMatch m = RegExp(
            r'^(-?[\d.]+)(?:px)? (-?[\d.]+)px ([\d.]+)px (rgba\(.+\))$',
          ).firstMatch(raw)!;
          final BoxShadow shadow = dart[token['name']]!.single;
          expect(shadow.offset.dx, double.parse(m.group(1)!));
          expect(shadow.offset.dy, double.parse(m.group(2)!));
          expect(shadow.blurRadius, double.parse(m.group(3)!));
          expect(shadow.color.toARGB32(), parseColor(m.group(4)!));
        }
      });
    }

    test('me is the accent and partner is never the accent', () {
      for (final AppColorTokens c in themes.values) {
        expect(c.me, c.accent);
        expect(c.onMe, c.onAccent);
        expect(c.partner, isNot(c.accent));
      }
    });
  });

  group('type tokens', () {
    final Map<String, dynamic> type = json['type'] as Map<String, dynamic>;
    final List<Map<String, dynamic>> styles = <Map<String, dynamic>>[
      for (final dynamic group in type['groups'] as List<dynamic>)
        ...((group as Map<String, dynamic>)['styles'] as List<dynamic>)
            .cast<Map<String, dynamic>>(),
    ];

    test('the one family is Schibsted Grotesk', () {
      final Map<String, dynamic> families =
          type['families'] as Map<String, dynamic>;
      expect(families.keys, <String>['sans']);
      expect(families['sans'], startsWith('"Schibsted Grotesk"'));
      expect(AppTypography.fontFamily, 'SchibstedGrotesk');
    });

    test('every JSON style equals the Dart style', () {
      final Map<String, TextStyle> dart = AppTypography.byTokenName;
      expect(
        dart.keys.toSet(),
        styles.map((Map<String, dynamic> s) => s['name']).toSet(),
      );
      for (final Map<String, dynamic> style in styles) {
        final String name = style['name'] as String;
        final TextStyle d = dart[name]!;
        final double size = px(style['fontSize']);
        expect(d.fontFamily, AppTypography.fontFamily, reason: name);
        expect(d.fontSize, size, reason: '$name fontSize');
        expect(
          d.fontSize! * d.height!,
          closeTo(px(style['lineHeight']), 1e-9),
          reason: '$name lineHeight',
        );
        expect(d.fontWeight!.value, style['fontWeight'], reason: name);
        final String? spacing = style['letterSpacing'] as String?;
        final double em = spacing == null
            ? 0
            : double.parse(spacing.substring(0, spacing.length - 2));
        expect(
          d.letterSpacing ?? 0,
          closeTo(em * size, 1e-9),
          reason: '$name letterSpacing',
        );
        final bool tabular = (style['usage'] as String).contains(
          'Tabular figures',
        );
        expect(
          d.fontFeatures?.contains(const FontFeature.tabularFigures()) ?? false,
          tabular,
          reason: '$name tabular figures',
        );
      }
    });
  });

  void expectScale(String group, Map<String, double> dart) {
    final List<Map<String, dynamic>> tokens = tokensOf(group);
    expect(dart.keys.toSet(), tokens.map((t) => t['name']).toSet());
    for (final Map<String, dynamic> token in tokens) {
      expect(
        dart[token['name']],
        px(token['value']),
        reason: token['name'] as String,
      );
    }
  }

  test('spacing tokens', () => expectScale('spacing', AppSpacing.byTokenName));
  test('radius tokens', () => expectScale('radius', AppRadius.byTokenName));
  test('size tokens', () => expectScale('size', AppSizing.byTokenName));

  test('duration tokens', () {
    final List<Map<String, dynamic>> tokens = tokensOf('duration');
    expect(
      AppMotion.durationsByTokenName.keys.toSet(),
      tokens.map((t) => t['name']).toSet(),
    );
    for (final Map<String, dynamic> token in tokens) {
      final String v = token['value'] as String;
      expect(v, endsWith('ms'));
      expect(
        AppMotion.durationsByTokenName[token['name']],
        Duration(milliseconds: int.parse(v.substring(0, v.length - 2))),
      );
    }
  });

  test('easing tokens', () {
    final List<Map<String, dynamic>> tokens = tokensOf('easing');
    expect(
      AppMotion.easingsByTokenName.keys.toSet(),
      tokens.map((t) => t['name']).toSet(),
    );
    for (final Map<String, dynamic> token in tokens) {
      final RegExpMatch m = RegExp(
        r'^cubic-bezier\(([^,]+),([^,]+),([^,]+),([^)]+)\)$',
      ).firstMatch(token['value'] as String)!;
      final Cubic c = AppMotion.easingsByTokenName[token['name']]!;
      expect(
        <double>[c.a, c.b, c.c, c.d],
        <double>[for (int i = 1; i <= 4; i++) double.parse(m.group(i)!)],
      );
    }
  });
}
