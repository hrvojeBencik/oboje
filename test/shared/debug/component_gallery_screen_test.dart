import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/debug/component_gallery_screen.dart';

import '../widgets/theme_harness.dart';

void main() {
  setUp(() {
    if (!getIt.isRegistered<CurrentPartnership>()) {
      getIt.registerSingleton<CurrentPartnership>(CurrentPartnership());
    }
  });
  tearDown(() => getIt.reset());

  testWidgets('the gallery renders and switches between dark and light', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpThemed(
      tester,
      const SizedBox(height: 800, child: ComponentGalleryScreen()),
      brightness: Brightness.light,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    final Scaffold dark = tester.widget(find.byType(Scaffold).last);
    expect(dark.backgroundColor, AppColorTokens.dark.bg);

    await tester.tap(find.byKey(const Key('galleryThemeToggle')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final Scaffold light = tester.widget(find.byType(Scaffold).last);
    expect(light.backgroundColor, AppColorTokens.light.bg);
    expect(tester.takeException(), isNull);
  });
}
