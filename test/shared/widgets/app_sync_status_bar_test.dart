import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/sync/sync_status.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_sync_status_bar.dart';

import 'theme_harness.dart';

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

  testBothThemes('token colours per state; Synced shows for a second', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final ValueNotifier<SyncStatus> status = ValueNotifier<SyncStatus>(
      SyncStatus.pending,
    );
    final AppColorTokens c = await pumpThemed(
      tester,
      ValueListenableBuilder<SyncStatus>(
        valueListenable: status,
        builder: (_, SyncStatus s, _) => AppSyncStatusBar(status: s),
      ),
      brightness: brightness,
    );
    await tester.pumpAndSettle();

    BoxDecoration box() =>
        tester
                .widget<Container>(find.byKey(const Key('appSyncStatusBar')))
                .decoration!
            as BoxDecoration;
    expect(box().color, c.surfaceAlt);
    expect(box().borderRadius, BorderRadius.circular(AppRadius.radiusSm));
    expect(
      tester.getSize(find.byKey(const Key('appSyncStatusBar'))).height,
      greaterThanOrEqualTo(40),
    );
    expect(
      tester.widget<Text>(find.text('Waiting to sync')).style!.color,
      c.warning,
    );

    status.value = SyncStatus.error;
    await tester.pumpAndSettle();
    expect(box().color, c.negativeSoft);

    status.value = SyncStatus.idle;
    await tester.pumpAndSettle();
    expect(find.text('Synced'), findsOneWidget);
    expect(tester.widget<Text>(find.text('Synced')).style!.color, c.positive);
    await tester.pump(AppSyncStatusBar.syncedHold);
    await tester.pumpAndSettle();
    expect(find.text('Synced'), findsNothing);
    expect(find.byKey(const Key('appSyncStatusBar')), findsNothing);
  });

  testWidgets('the bar content sits below the top safe-area inset', (
    tester,
  ) async {
    Future<double> textTop(double inset) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(padding: EdgeInsets.only(top: inset)),
            child: child!,
          ),
          home: const Scaffold(
            body: AppSyncStatusBar(status: SyncStatus.pending),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getTopLeft(find.text('Waiting to sync')).dy;
    }

    final double flat = await textTop(0);
    final double notched = await textTop(59);
    expect(notched, greaterThanOrEqualTo(59));
    expect(notched, greaterThan(flat));
    expect(tester.getTopLeft(find.byKey(const Key('appSyncStatusBar'))).dy, 0);
  });

  testWidgets('body loses the top inset only while the bar is showing', (
    tester,
  ) async {
    double? bodyTop;
    Future<void> pump(SyncStatus status) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(padding: const EdgeInsets.only(top: 59)),
            child: child!,
          ),
          home: Scaffold(
            body: AppSyncStatusBar(
              status: status,
              body: Builder(
                builder: (context) {
                  bodyTop = MediaQuery.paddingOf(context).top;
                  return const SizedBox.expand();
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pump(SyncStatus.pending);
    expect(find.byKey(const Key('appSyncStatusBar')), findsOneWidget);
    expect(bodyTop, 0);

    await pump(SyncStatus.idle); // "Synced" is held for a second first.
    expect(bodyTop, 0);
    await tester.pump(AppSyncStatusBar.syncedHold);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('appSyncStatusBar')), findsNothing);
    expect(bodyTop, 59);
  });
}
