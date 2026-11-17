import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/shared/widgets/app_large_title_scroll_view.dart';

const Key _blockKey = Key('appLargeTitleBlock');
const Key _barKey = Key('appLargeTitleBar');

Future<void> _pump(
  WidgetTester tester, {
  bool reduceMotion = false,
  TargetPlatform platform = TargetPlatform.android,
  double topInset = 0,
  VoidCallback? onAction,
  int rows = 60,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.of(Brightness.light).copyWith(platform: platform),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (BuildContext context, Widget? app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reduceMotion,
          padding: EdgeInsets.only(top: topInset),
        ),
        child: app!,
      ),
      home: Scaffold(
        body: AppLargeTitleScrollView(
          title: 'Lists',
          actions: [
            IconButton(
              key: const Key('action'),
              onPressed: onAction ?? () {},
              icon: const Icon(Icons.add),
            ),
          ],
          slivers: [
            SliverList.builder(
              itemCount: rows,
              itemBuilder: (_, int i) =>
                  SizedBox(height: 56, child: Text('Row $i')),
            ),
          ],
        ),
      ),
    ),
  );
}

double _opacityOf(WidgetTester tester, Finder of) => tester
    .widget<Opacity>(
      find.ancestor(of: of, matching: find.byType(Opacity)).first,
    )
    .opacity;

double _largeOpacity(WidgetTester tester) =>
    _opacityOf(tester, find.byKey(const Key('appLargeTitle')));

double _compactOpacity(WidgetTester tester) {
  final Finder compact = find.byKey(const Key('appCompactTitle'));
  return compact.evaluate().isEmpty ? 0 : _opacityOf(tester, compact);
}

double _hairlineAlpha(WidgetTester tester) {
  final DecoratedBox bar = tester.widget(find.byKey(_barKey));
  final Border border = (bar.decoration as BoxDecoration).border! as Border;
  return border.bottom.color.a;
}

Future<void> _scrollBy(WidgetTester tester, double dy) async {
  await tester.drag(find.byType(CustomScrollView), Offset(0, -dy));
  await tester.pump();
}

void main() {
  testWidgets('expanded: large title fully visible, no compact title', (
    WidgetTester tester,
  ) async {
    await _pump(tester);
    expect(_largeOpacity(tester), 1);
    expect(_compactOpacity(tester), 0);
    expect(find.text('Lists'), findsOneWidget);
    expect(_hairlineAlpha(tester), 0);
    // The first row sits directly under the large title.
    final double blockBottom = tester.getBottomLeft(find.byKey(_blockKey)).dy;
    expect(
      tester.getTopLeft(find.text('Row 0')).dy,
      greaterThanOrEqualTo(blockBottom - 1),
    );
  });

  testWidgets('collapsed: large title gone, compact title in, hairline shown', (
    WidgetTester tester,
  ) async {
    await _pump(tester);
    final double largeTop = tester.getTopLeft(find.byKey(_blockKey)).dy;
    await _scrollBy(tester, 400);

    expect(_largeOpacity(tester), 0);
    expect(_compactOpacity(tester), 1);
    // The large title scrolled up with the content.
    expect(tester.getTopLeft(find.byKey(_blockKey)).dy, lessThan(largeTop));
    expect(_hairlineAlpha(tester), 1);
    // The compact title is centred in the bar.
    final Offset centre = tester.getCenter(
      find.byKey(const Key('appCompactTitle')),
    );
    expect(
      centre.dx,
      closeTo(tester.getSize(find.byType(Scaffold)).width / 2, 1),
    );
  });

  testWidgets('midway the two titles cross-fade, eased', (
    WidgetTester tester,
  ) async {
    await _pump(tester);
    final double height = tester.getSize(find.byKey(_blockKey)).height;
    await _scrollBy(tester, height * 0.3);
    final double large = _largeOpacity(tester);
    expect(large, greaterThan(0));
    expect(large, lessThan(1));
    // ease-standard front-loads the change, so it is not the linear 0.5.
    expect(large, isNot(closeTo(0.5, 0.02)));
  });

  testWidgets('reduced motion: fade is linear in the scroll offset', (
    WidgetTester tester,
  ) async {
    await _pump(tester, reduceMotion: true);
    final double height = tester.getSize(find.byKey(_blockKey)).height;
    await _scrollBy(tester, height * 0.3);
    // The collapse still follows the scroll, with no easing.
    expect(_largeOpacity(tester), closeTo(0.5, 0.02));
    await _scrollBy(tester, 400);
    expect(_compactOpacity(tester), 1);
  });

  testWidgets('pinned actions stay tappable expanded and collapsed', (
    WidgetTester tester,
  ) async {
    int taps = 0;
    await _pump(tester, onAction: () => taps++);
    await tester.tap(find.byKey(const Key('action')));
    expect(taps, 1);
    await _scrollBy(tester, 400);
    await tester.tap(find.byKey(const Key('action')));
    expect(taps, 2);
  });

  testWidgets('the bar adds the top safe area', (WidgetTester tester) async {
    await _pump(tester, topInset: 47);
    expect(tester.getSize(find.byKey(_barKey)).height, 47 + 44);
    await _scrollBy(tester, 400);
    expect(tester.getSize(find.byKey(_barKey)).height, 47 + 44);
  });

  testWidgets('pulling down past the top stretches the large title', (
    WidgetTester tester,
  ) async {
    await _pump(tester, platform: TargetPlatform.iOS);
    double scaleOf() => tester
        .widget<Transform>(
          find.descendant(
            of: find.byKey(_blockKey),
            matching: find.byType(Transform),
          ),
        )
        .transform
        .getMaxScaleOnAxis();
    expect(scaleOf(), 1);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 120));
    await tester.pump();
    expect(scaleOf(), greaterThan(1));
    expect(scaleOf(), lessThan(1.12));
  });

  for (final TargetPlatform platform in [
    TargetPlatform.android,
    TargetPlatform.iOS,
  ]) {
    testWidgets('content that fits never collapses the title ($platform)', (
      WidgetTester tester,
    ) async {
      await _pump(tester, platform: platform, rows: 3);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(_largeOpacity(tester), 1);
      expect(_compactOpacity(tester), 0);
      expect(
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .pixels,
        0,
      );
    });
  }
}
