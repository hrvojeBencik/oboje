import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/haptics/app_haptics.dart';

/// Records every `HapticFeedback` call made while [tester] runs, as the
/// platform channel argument ("HapticFeedbackType.mediumImpact", ...).
/// Resets [AppHaptics.enabled] to on and removes the mock on teardown.
List<String> recordHaptics(WidgetTester tester) {
  final List<String> calls = <String>[];
  AppHaptics.enabled = true;
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (MethodCall call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        calls.add(call.arguments as String);
      }
      return null;
    },
  );
  addTearDown(() {
    AppHaptics.enabled = true;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
  });
  return calls;
}
