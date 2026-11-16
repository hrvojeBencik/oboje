import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/core/theme/theme.dart';

/// Pumps [child] inside a [MaterialApp] themed for [brightness], with the
/// app's localizations, and returns the colour tokens of that theme.
Future<AppColorTokens> pumpThemed(
  WidgetTester tester,
  Widget child, {
  required Brightness brightness,
  bool disableAnimations = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.of(brightness),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (BuildContext context, Widget? app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: disableAnimations),
        child: app!,
      ),
      home: Scaffold(
        body: Center(
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
  );
  return AppColorTokens.of(brightness);
}

/// Runs [body] as one widget test per theme, named after [description].
void testBothThemes(
  String description,
  Future<void> Function(WidgetTester tester, Brightness brightness) body,
) {
  for (final Brightness brightness in Brightness.values) {
    testWidgets('$description (${brightness.name})', (WidgetTester tester) {
      return body(tester, brightness);
    });
  }
}

/// The colour of the first [DecoratedBox] / [Container] decoration that is
/// an ancestor-or-self of [finder] and has a colour.
Color? decorationColorOf(WidgetTester tester, Finder finder) {
  for (final Element element in finder.evaluate()) {
    Color? found;
    void visit(Element e) {
      final Widget w = e.widget;
      if (found == null && w is DecoratedBox) {
        final Decoration d = w.decoration;
        if (d is BoxDecoration && d.color != null) found = d.color;
        if (d is ShapeDecoration && d.color != null) found = d.color;
      }
    }

    visit(element);
    element.visitAncestorElements((Element a) {
      visit(a);
      return found == null;
    });
    if (found != null) return found;
  }
  return null;
}

/// The root style of the `AppTabularText` (a `Text.rich`) showing [text].
TextStyle tabularRootStyle(WidgetTester tester, String text) {
  final Text widget = tester.widget(find.text(text));
  return widget.textSpan!.style!;
}

/// Whether only the digit runs of the `AppTabularText` showing [text]
/// carry tabular figures.
bool onlyDigitsTabular(WidgetTester tester, String text) {
  final Text widget = tester.widget(find.text(text));
  final List<InlineSpan> runs = (widget.textSpan! as TextSpan).children!;
  return runs.every((InlineSpan s) {
    final TextSpan span = s as TextSpan;
    final bool digits = RegExp(r'^[0-9]+$').hasMatch(span.text!);
    final bool tnum =
        span.style?.fontFeatures?.contains(
          const FontFeature.tabularFigures(),
        ) ??
        false;
    return digits == tnum;
  });
}
