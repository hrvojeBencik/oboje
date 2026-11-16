import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';

void main() {
  Future<Duration> resolveWith(WidgetTester tester, bool disable) async {
    late Duration resolved;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: disable),
        child: Builder(
          builder: (BuildContext context) {
            resolved = context.motion(AppMotion.durationBase);
            return const SizedBox();
          },
        ),
      ),
    );
    return resolved;
  }

  testWidgets('keeps the duration when motion is allowed', (tester) async {
    expect(await resolveWith(tester, false), AppMotion.durationBase);
  });

  testWidgets('is zero when the platform asks for reduced motion', (
    tester,
  ) async {
    expect(await resolveWith(tester, true), Duration.zero);
  });
}
