import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/app.dart';
import 'package:twogether_app/core/di/injection.dart';

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('tab shell shows all four tabs and navigates between them', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TwogetherApp());
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Lists'), findsWidgets);
    expect(find.text('Finance'), findsWidgets);
    expect(find.text('Calendar'), findsWidgets);

    await tester.tap(find.text('Lists').first);
    await tester.pumpAndSettle();

    expect(find.text('No lists yet'), findsOneWidget);
  });
}
