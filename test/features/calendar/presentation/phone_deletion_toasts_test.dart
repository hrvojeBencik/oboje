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
  late StreamController<PhoneCalendarDeletion> deletions;
  late _MockSync sync;
  late RootNavigator root;

  /// Started in the test body, so the stream is listened to in the test's
  /// fake-async zone.
  void startToasts() {
    deletions = StreamController<PhoneCalendarDeletion>.broadcast();
    sync = _MockSync();
    when(() => sync.deletions).thenAnswer((_) => deletions.stream);
    when(() => sync.undoDeletion(any())).thenAnswer((_) async {});
    root = RootNavigator();
    final PhoneDeletionToasts toasts = PhoneDeletionToasts(root, sync)..start();
    addTearDown(() async {
      await toasts.stop();
      await deletions.close();
    });
  }

  Widget app() => MaterialApp(
    navigatorKey: root.navigatorKey,
    navigatorObservers: [root.observer],
    theme: AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Builder(
        builder: (BuildContext context) => TextButton(
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            builder: (_) => const SizedBox(height: 200, child: Text('Sheet')),
          ),
          child: const Text('Open'),
        ),
      ),
    ),
  );

  testWidgets('a deletion from the phone shows the title with Undo', (
    tester,
  ) async {
    startToasts();
    await tester.pumpWidget(app());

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

  testWidgets('a deletion found before the app is drawn (cold start) shows '
      'once it is', (tester) async {
    startToasts();
    deletions.add(const PhoneCalendarDeletion(eventId: 'e1', title: 'Dinner'));
    await tester.pump();

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(
      find.text('“Dinner” was deleted in your phone calendar'),
      findsOneWidget,
    );
  });

  testWidgets('waits for an open sheet to close, then shows each in turn', (
    tester,
  ) async {
    startToasts();
    await tester.pumpWidget(app());
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    deletions
      ..add(const PhoneCalendarDeletion(eventId: 'e1', title: 'Dinner'))
      ..add(const PhoneCalendarDeletion(eventId: 'e2', title: 'Lunch'));
    await tester.pumpAndSettle();
    expect(find.textContaining('was deleted in your phone'), findsNothing);

    Navigator.of(tester.element(find.text('Sheet'))).pop();
    await tester.pumpAndSettle();
    expect(
      find.text('“Dinner” was deleted in your phone calendar'),
      findsOneWidget,
    );
    expect(find.textContaining('Lunch'), findsNothing);

    await tester.pump(PhoneDeletionToasts.showFor);
    await tester.pumpAndSettle();
    expect(
      find.text('“Lunch” was deleted in your phone calendar'),
      findsOneWidget,
    );
    await tester.pump(PhoneDeletionToasts.showFor);
    await tester.pumpAndSettle();
  });
}
