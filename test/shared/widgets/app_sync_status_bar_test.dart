import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/sync/sync_status.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/shared/widgets/app_sync_status_bar.dart';

void main() {
  Future<void> pumpAt(
    WidgetTester tester, {
    required double width,
    required SyncStatus status,
    bool offline = false,
  }) async {
    tester.view.physicalSize = Size(width, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AppSyncStatusBar(status: status, offline: offline),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('idle status renders nothing', (tester) async {
    await pumpAt(tester, width: 320, status: SyncStatus.idle);

    expect(find.byType(AppSyncStatusBar), findsOneWidget);
    expect(find.byType(Container), findsNothing);
  });

  testWidgets('pending status shows the waiting-to-sync label', (tester) async {
    await pumpAt(tester, width: 320, status: SyncStatus.pending);

    expect(find.text('Waiting to sync'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'error status at a narrow 320px width shows the full error text with '
    'no overflow',
    (tester) async {
      await pumpAt(tester, width: 320, status: SyncStatus.error);

      expect(
        find.text('Some changes could not be saved. We will keep trying.'),
        findsOneWidget,
      );
      // A `RenderFlex overflowed` (or any other) exception during layout
      // would be recorded here instead of thrown synchronously.
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('idle and online renders nothing', (tester) async {
    await pumpAt(tester, width: 320, status: SyncStatus.idle, offline: false);

    expect(find.byType(Container), findsNothing);
  });

  testWidgets('idle but offline shows the muted offline label', (tester) async {
    await pumpAt(tester, width: 320, status: SyncStatus.idle, offline: true);

    expect(find.text('Offline · changes will sync later'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a pending status wins over offline (the more specific outcome shows)',
    (tester) async {
      await pumpAt(
        tester,
        width: 320,
        status: SyncStatus.pending,
        offline: true,
      );

      expect(find.text('Waiting to sync'), findsOneWidget);
      expect(find.text('Offline · changes will sync later'), findsNothing);
    },
  );
}
