import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/prefs/hint_store.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/shared/widgets/app_swipe_to_delete.dart';

Widget _app(Widget child, {bool reduceMotion = false}) => MaterialApp(
  theme: AppTheme.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (BuildContext context, Widget? app) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: app!,
  ),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

Widget _row(
  String id, {
  String? peekKey,
  HintStore? store,
  BorderRadius radius = BorderRadius.zero,
  VoidCallback? onDismissed,
}) => AppSwipeToDelete(
  key: ValueKey<String>(id),
  peekKey: peekKey,
  hintStore: store,
  borderRadius: radius,
  onDismissed: onDismissed,
  child: Container(
    key: Key('tile-$id'),
    height: 56,
    color: Colors.white,
    alignment: Alignment.centerLeft,
    child: Text(id),
  ),
);

void main() {
  testWidgets('clips the moving tile and the red background to the radius', (
    WidgetTester tester,
  ) async {
    const BorderRadius radius = BorderRadius.vertical(top: Radius.circular(18));
    await tester.pumpWidget(_app(_row('a', radius: radius)));

    await tester.drag(find.byKey(const Key('tile-a')), const Offset(-120, 0));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byKey(const Key('swipeDeleteBackground')), findsOneWidget);
    final List<ClipRRect> clips = tester
        .widgetList<ClipRRect>(find.byType(ClipRRect))
        .toList();
    // One around the row + background, one around the moving tile.
    expect(clips.length, greaterThanOrEqualTo(2));
    for (final ClipRRect clip in clips) {
      expect(clip.borderRadius, radius);
    }
    // The clip around the row also encloses the background.
    expect(
      find.descendant(
        of: find.byType(ClipRRect).first,
        matching: find.byKey(const Key('swipeDeleteBackground')),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a middle row (zero radius) adds no clip', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(_row('a')));
    final List<ClipRRect> clips = tester
        .widgetList<ClipRRect>(find.byType(ClipRRect))
        .toList();
    expect(clips.length, 1);
    expect(clips.single.borderRadius, BorderRadius.zero);
  });

  testWidgets('peeks once per surface key and springs back', (
    WidgetTester tester,
  ) async {
    final MemoryHintStore store = MemoryHintStore();
    await tester.pumpWidget(
      _app(_row('a', peekKey: 'swipe:test', store: store)),
    );
    final double restX = tester.getTopLeft(find.byKey(const Key('tile-a'))).dx;

    await tester.pump(kSwipePeekDelay + const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    final double peekX = tester.getTopLeft(find.byKey(const Key('tile-a'))).dx;
    expect(restX - peekX, closeTo(kSwipePeekDistance, 1));
    expect(find.byKey(const Key('swipeDeleteBackground')), findsOneWidget);

    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(const Key('tile-a'))).dx, restX);
    expect(store.seen, contains('swipe:test'));

    // The same surface again: nothing moves.
    await tester.pumpWidget(
      _app(_row('b', peekKey: 'swipe:test', store: store)),
    );
    await tester.pump(kSwipePeekDelay + const Duration(milliseconds: 600));
    expect(tester.getTopLeft(find.byKey(const Key('tile-b'))).dx, restX);
    expect(find.byKey(const Key('swipeDeleteBackground')), findsNothing);
  });

  testWidgets('a different surface key peeks on its own', (
    WidgetTester tester,
  ) async {
    final MemoryHintStore store = MemoryHintStore()..seen.add('swipe:other');
    await tester.pumpWidget(
      _app(_row('a', peekKey: 'swipe:test', store: store)),
    );
    await tester.pump(kSwipePeekDelay + const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('swipeDeleteBackground')), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('with Reduce Motion there is no peek, only a caption', (
    WidgetTester tester,
  ) async {
    final MemoryHintStore store = MemoryHintStore();
    await tester.pumpWidget(
      _app(_row('a', peekKey: 'swipe:test', store: store), reduceMotion: true),
    );
    final double restX = tester.getTopLeft(find.byKey(const Key('tile-a'))).dx;
    await tester.pump(kSwipePeekDelay + const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.getTopLeft(find.byKey(const Key('tile-a'))).dx, restX);
    expect(find.byKey(const Key('swipeDeleteBackground')), findsNothing);
    expect(find.byKey(const Key('swipeDeleteCaption')), findsOneWidget);
    expect(find.text('Swipe left to delete'), findsOneWidget);
  });

  testWidgets('without a peekKey nothing is scheduled', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(_row('a')));
    await tester.pump(kSwipePeekDelay + const Duration(seconds: 2));
    expect(find.byKey(const Key('swipeDeleteBackground')), findsNothing);
  });

  testWidgets('delete is reachable through a semantics action', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    int deleted = 0;
    await tester.pumpWidget(_app(_row('a', onDismissed: () => deleted++)));

    final SemanticsNode node = tester.getSemantics(
      find.byKey(const Key('tile-a')),
    );
    SemanticsNode? withAction;
    void visit(SemanticsNode n) {
      final int id = CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Delete'),
      );
      if (n.getSemanticsData().customSemanticsActionIds?.contains(id) ??
          false) {
        withAction = n;
      }
      n.visitChildren((SemanticsNode c) {
        visit(c);
        return true;
      });
    }

    SemanticsNode root = node;
    while (root.parent != null) {
      root = root.parent!;
    }
    visit(root);
    expect(withAction, isNotNull);

    // ignore: deprecated_member_use
    tester.binding.pipelineOwner.semanticsOwner!.performAction(
      withAction!.id,
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Delete'),
      ),
    );
    await tester.pump();
    expect(deleted, 1);
    handle.dispose();
  });
}
