import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/lists/presentation/widgets/assignee_picker_row.dart';

void main() {
  setUp(() {
    if (!getIt.isRegistered<CurrentPartnership>()) {
      getIt.registerSingleton<CurrentPartnership>(CurrentPartnership());
    }
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
    );
  });

  tearDown(() => getIt.reset());

  Future<void> pump(WidgetTester tester, String? assignedTo) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AssigneePickerRow(
              assignedTo: assignedTo,
              onChanged: (_) {},
              myName: 'Mia',
              partnerName: 'Luka',
            ),
          ),
        ),
      );

  testWidgets('an unknown assignee shows the "Former partner" fallback', (
    tester,
  ) async {
    await pump(tester, 'deleted-user');

    expect(find.text('Former partner'), findsOneWidget);
    expect(find.text('Mia'), findsOneWidget);
    expect(find.text('Luka'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a known assignee shows no fallback chip', (tester) async {
    await pump(tester, 'u2');
    expect(find.text('Former partner'), findsNothing);
  });
}
