import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/router/root_navigator.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/calendar/data/phone_sync/phone_calendar_sync_service.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_export_status.dart';
import 'package:oboje_app/features/calendar/presentation/phone_deletion_toasts.dart';

class _MockSync extends Mock implements PhoneCalendarSyncService {}

void main() {
  testWidgets('a deletion from the phone shows the title with Undo', (
    tester,
  ) async {
    final StreamController<PhoneCalendarDeletion> deletions =
        StreamController<PhoneCalendarDeletion>.broadcast();
    final _MockSync sync = _MockSync();
    when(() => sync.deletions).thenAnswer((_) => deletions.stream);
    when(() => sync.undoDeletion(any())).thenAnswer((_) async {});
    final RootNavigator root = RootNavigator();
    final PhoneDeletionToasts toasts = PhoneDeletionToasts(root, sync)..start();
    addTearDown(() async {
      await toasts.stop();
      await deletions.close();
    });

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: root.navigatorKey,
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: SizedBox()),
      ),
    );

    deletions.add(const PhoneCalendarDeletion(eventId: 'e1', title: 'Dinner'));
    await tester.pumpAndSettle();

    expect(
      find.text('“Dinner” was deleted in your phone calendar'),
      findsOneWidget,
    );
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    verify(() => sync.undoDeletion('e1')).called(1);
  });
}
