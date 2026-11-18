import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' show Environment;
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/plus/debug_purchase_service.dart';
import 'package:twogether_app/core/plus/plus_access.dart';
import 'package:twogether_app/core/plus/store_entitlement.dart';
import 'package:twogether_app/core/plus/purchase_service.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/core/util/clock.dart';
import 'package:twogether_app/shared/debug/component_gallery_screen.dart';

import '../../support/plus_test_support.dart';

void main() {
  setUp(() => configureDependencies(env: Environment.test));
  tearDown(() => getIt.reset());

  testWidgets('the debug gallery switch grants and revokes Plus locally', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900 * 2, 800 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final PlusAccess access = usePlus(plus: false);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ComponentGalleryScreen(),
      ),
    );
    for (
      int i = 0;
      i < 80 && find.byKey(const Key('galleryPlusSwitch')).evaluate().isEmpty;
      i++
    ) {
      await tester.dragFrom(const Offset(4, 700), const Offset(0, -600));
      await tester.pump();
    }
    await tester.ensureVisible(find.byKey(const Key('galleryPlusSwitch')));
    await tester.pump();
    expect(access.isPlus, isFalse);

    await tester.tap(find.byKey(const Key('galleryPlusSwitch')));
    await tester.pump();
    expect(access.isPlus, isTrue);
    expect(find.text('Plus is active'), findsOneWidget);

    await tester.tap(find.byKey(const Key('galleryPlusSwitch')));
    await tester.pump();
    expect(access.isPlus, isFalse);
  });

  test('the debug store grants Plus on purchase and restore', () async {
    final PlusAccess access = PlusAccess(
      CurrentPartnership(),
      SystemClock(),
      StoreEntitlement(),
    );
    final DebugPurchaseService store = DebugPurchaseService(access);
    expect(store.isAvailable, isTrue);
    expect(
      (await store.offerings()).map((PlusOffering o) => o.productId),
      <String>[PlusProducts.yearly, PlusProducts.monthly],
    );
    expect(await store.purchase(PlusProducts.yearly), PurchaseOutcome.success);
    expect(access.isPlus, isTrue);
    access.debugGrant = false;
    expect(await store.restore(), PurchaseOutcome.success);
    expect(access.isPlus, isTrue);
  });
}
