import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/haptics/app_haptics.dart';
import 'package:twogether_app/core/haptics/haptics_cubit.dart';
import 'package:twogether_app/core/testing/fake_haptics_store.dart';

import '../../support/haptics_recorder.dart';

void main() {
  testWidgets('each semantic method maps to one platform haptic (Android)', (
    WidgetTester tester,
  ) async {
    final List<String> calls = recordHaptics(tester);
    AppHaptics.selection();
    AppHaptics.tap();
    AppHaptics.toggleOn();
    AppHaptics.success();
    AppHaptics.warning();
    AppHaptics.error();
    await tester.pump();
    expect(calls, <String>[
      'HapticFeedbackType.selectionClick',
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.mediumImpact',
      'HapticFeedbackType.mediumImpact',
      'HapticFeedbackType.mediumImpact',
      'HapticFeedbackType.heavyImpact',
    ]);
  });

  testWidgets('success, warning and error are notification haptics on iOS', (
    WidgetTester tester,
  ) async {
    final List<String> calls = recordHaptics(tester);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      AppHaptics.success();
      AppHaptics.warning();
      AppHaptics.error();
      await tester.pump();
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
    expect(calls, <String>[
      'HapticFeedbackType.successNotification',
      'HapticFeedbackType.warningNotification',
      'HapticFeedbackType.errorNotification',
    ]);
  });

  testWidgets('nothing fires while the Settings switch is off', (
    WidgetTester tester,
  ) async {
    final List<String> calls = recordHaptics(tester);
    final FakeHapticsStore store = FakeHapticsStore();
    final HapticsCubit cubit = HapticsCubit(store);

    await cubit.setEnabled(false);
    expect(store.saved, isFalse);
    AppHaptics.selection();
    AppHaptics.success();
    await tester.pump();
    expect(calls, isEmpty);

    await cubit.setEnabled(true);
    expect(store.saved, isTrue);
    AppHaptics.tap();
    await tester.pump();
    expect(calls, <String>['HapticFeedbackType.lightImpact']);
    await cubit.close();
  });

  testWidgets('load restores the saved choice into AppHaptics', (
    WidgetTester tester,
  ) async {
    recordHaptics(tester);
    final FakeHapticsStore store = FakeHapticsStore()..saved = false;
    final HapticsCubit cubit = HapticsCubit(store);
    await cubit.load();
    expect(cubit.state, isFalse);
    expect(AppHaptics.enabled, isFalse);
    await cubit.close();
  });
}
