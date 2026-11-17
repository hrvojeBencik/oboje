import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/sync/sync_status.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_sync_status_bar.dart';

import 'theme_harness.dart';

const Key _pill = Key('appSyncStatusBar');
const Key _content = Key('content');

class _Host extends StatelessWidget {
  const _Host({required this.status, this.offline = false, this.onTap});

  final SyncStatus status;
  final bool offline;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppSyncStatusBar(
      status: status,
      offline: offline,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 60),
            child: SizedBox(
              key: _content,
              height: 40,
              child: TextButton(
                onPressed: onTap ?? () {},
                child: const Text('content button'),
              ),
            ),
          ),
          const Expanded(child: SizedBox.expand()),
        ],
      ),
    );
  }
}

void main() {
  Future<void> pumpHost(
    WidgetTester tester,
    ValueNotifier<(SyncStatus, bool)> input, {
    double width = 320,
    double topInset = 0,
    VoidCallback? onTap,
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = Size(width, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.of(brightness),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(padding: EdgeInsets.only(top: topInset)),
          child: child!,
        ),
        home: Scaffold(
          body: ValueListenableBuilder<(SyncStatus, bool)>(
            valueListenable: input,
            builder: (_, (SyncStatus, bool) v, _) =>
                _Host(status: v.$1, offline: v.$2, onTap: onTap),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  ValueNotifier<(SyncStatus, bool)> notifier(
    SyncStatus status, {
    bool offline = false,
  }) {
    final ValueNotifier<(SyncStatus, bool)> n =
        ValueNotifier<(SyncStatus, bool)>((status, offline));
    addTearDown(n.dispose);
    return n;
  }

  // Flushes a pending rebuild first: `pump(d)` moves the clock before it
  // builds, so timers would otherwise fire ahead of the new input.
  Future<void> wait(WidgetTester tester, Duration d) async {
    await tester.pump();
    await tester.pump(d);
    await tester.pump(const Duration(milliseconds: 1));
  }

  // The first frame of an animation has zero elapsed time, so pump twice.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(AppMotion.durationBase * 2);
  }

  Finder pill() => find.byKey(_pill);

  testWidgets('idle and online shows no pill', (tester) async {
    await pumpHost(tester, notifier(SyncStatus.idle));
    await settle(tester);
    expect(pill(), findsNothing);
  });

  testWidgets('waiting appears only after 800 ms of pending', (tester) async {
    await pumpHost(tester, notifier(SyncStatus.pending));
    await wait(tester, const Duration(milliseconds: 700));
    expect(find.text('Waiting to sync'), findsNothing);
    await wait(tester, const Duration(milliseconds: 150));
    await settle(tester);
    expect(find.text('Waiting to sync'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a sync that ends within 800 ms never shows anything', (
    tester,
  ) async {
    final input = notifier(SyncStatus.pending);
    await pumpHost(tester, input);
    await wait(tester, const Duration(milliseconds: 500));
    input.value = (SyncStatus.idle, false);
    await wait(tester, const Duration(seconds: 3));
    await settle(tester);
    expect(pill(), findsNothing);
    expect(find.text('Waiting to sync'), findsNothing);
    expect(find.text('Synced'), findsNothing);
  });

  testWidgets('once shown it stays 1.2 s, then Synced, then goes away', (
    tester,
  ) async {
    final input = notifier(SyncStatus.pending);
    await pumpHost(tester, input);
    await wait(tester, AppSyncStatusBar.showDelay);
    await settle(tester);
    expect(find.text('Waiting to sync'), findsOneWidget);

    // Done 300 ms later: still within the minimum, so still "waiting".
    await wait(tester, const Duration(milliseconds: 100));
    input.value = (SyncStatus.idle, false);
    await wait(tester, const Duration(milliseconds: 500));
    expect(find.text('Waiting to sync'), findsOneWidget);
    expect(find.text('Synced'), findsNothing);

    // Past 1.2 s since it was shown: "Synced".
    await wait(tester, const Duration(milliseconds: 1000));
    await settle(tester);
    expect(find.text('Synced'), findsOneWidget);
    expect(find.text('Waiting to sync'), findsNothing);

    await wait(tester, AppSyncStatusBar.syncedHold);
    await settle(tester);
    expect(pill(), findsNothing);
  });

  testWidgets('pending, synced, pending again keeps one steady pill', (
    tester,
  ) async {
    final input = notifier(SyncStatus.pending);
    await pumpHost(tester, input);
    await wait(tester, AppSyncStatusBar.showDelay);
    await wait(tester, AppSyncStatusBar.minVisible);
    input.value = (SyncStatus.idle, false);
    await settle(tester);
    expect(find.text('Synced'), findsOneWidget);

    input.value = (SyncStatus.pending, false);
    await settle(tester);
    expect(find.text('Waiting to sync'), findsOneWidget);
    expect(pill(), findsOneWidget);
    await wait(tester, const Duration(seconds: 3));
    expect(find.text('Waiting to sync'), findsOneWidget);
    expect(find.text('Synced'), findsNothing);
  });

  testWidgets('offline shows at once and persists until resolved', (
    tester,
  ) async {
    final input = notifier(SyncStatus.idle, offline: true);
    await pumpHost(tester, input);
    await settle(tester);
    expect(find.text('Offline · changes will sync later'), findsOneWidget);
    await wait(tester, const Duration(seconds: 30));
    expect(find.text('Offline · changes will sync later'), findsOneWidget);

    input.value = (SyncStatus.idle, false);
    await settle(tester);
    expect(pill(), findsNothing);
  });

  testWidgets('an error persists, with its full text and no overflow', (
    tester,
  ) async {
    await pumpHost(tester, notifier(SyncStatus.error));
    await settle(tester);
    await wait(tester, const Duration(seconds: 30));
    expect(
      find.text('Some changes could not be saved. We will keep trying.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a pending status wins over offline', (tester) async {
    await pumpHost(tester, notifier(SyncStatus.pending, offline: true));
    await wait(tester, AppSyncStatusBar.showDelay);
    await settle(tester);
    expect(find.text('Waiting to sync'), findsOneWidget);
    expect(find.text('Offline · changes will sync later'), findsNothing);
  });

  testWidgets('the content never moves, whatever the pill does', (
    tester,
  ) async {
    final input = notifier(SyncStatus.idle);
    await pumpHost(tester, input, topInset: 59);
    final Rect without = tester.getRect(find.byKey(_content));
    final Size screen = tester.getSize(find.byType(Scaffold));

    for (final (SyncStatus, bool) v in <(SyncStatus, bool)>[
      (SyncStatus.error, false),
      (SyncStatus.idle, true),
      (SyncStatus.pending, false),
    ]) {
      input.value = v;
      await wait(tester, const Duration(seconds: 2));
      expect(tester.getRect(find.byKey(_content)), without);
      expect(tester.getSize(find.byType(Scaffold)), screen);
      // And mid-animation too.
      input.value = (SyncStatus.idle, false);
      await wait(tester, const Duration(milliseconds: 60));
      expect(tester.getRect(find.byKey(_content)), without);
      await wait(tester, const Duration(seconds: 3));
    }
  });

  testWidgets('the pill clears the top safe-area inset', (tester) async {
    await pumpHost(tester, notifier(SyncStatus.error), topInset: 59);
    await settle(tester);
    expect(tester.getTopLeft(pill()).dy, greaterThanOrEqualTo(59));
  });

  testWidgets('taps pass through everywhere except the pill', (tester) async {
    int taps = 0;
    await pumpHost(
      tester,
      notifier(SyncStatus.error),
      onTap: () => taps++,
      width: 400,
    );
    await settle(tester);
    // The pill is centred; the content button sits lower, but a tap on the
    // transparent strip beside the pill (same row) reaches what is beneath.
    final Rect p = tester.getRect(pill());
    await tester.tapAt(Offset(4, p.center.dy));
    await tester.tap(find.text('content button'));
    expect(taps, 1);
  });

  testWidgets('reduced motion fades the pill without a slide', (tester) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const Scaffold(
          body: AppSyncStatusBar(
            status: SyncStatus.idle,
            offline: true,
            child: SizedBox.expand(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(AppMotion.durationFast ~/ 2);
    final double mid = tester.getTopLeft(pill()).dy;
    await tester.pump(AppMotion.durationFast * 2);
    expect(tester.getTopLeft(pill()).dy, mid);
  });

  testBothThemes('token colours per state', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final ValueNotifier<SyncStatus> status = ValueNotifier<SyncStatus>(
      SyncStatus.error,
    );
    addTearDown(status.dispose);
    final AppColorTokens c = await pumpThemed(
      tester,
      ValueListenableBuilder<SyncStatus>(
        valueListenable: status,
        builder: (_, SyncStatus s, _) => SizedBox(
          width: 300,
          height: 200,
          child: AppSyncStatusBar(status: s, child: const SizedBox.expand()),
        ),
      ),
      brightness: brightness,
    );
    await settle(tester);

    BoxDecoration box() =>
        tester.widget<AnimatedContainer>(pill()).decoration! as BoxDecoration;
    expect(box().color, c.negativeSoft);
    expect(box().borderRadius, BorderRadius.circular(AppRadius.radiusPill));
    expect(box().boxShadow, c.shadowFloat);

    status.value = SyncStatus.pending;
    await wait(tester, AppSyncStatusBar.showDelay);
    await settle(tester);
    expect(box().color, c.surfaceAlt);
    expect(
      tester.widget<Text>(find.text('Waiting to sync')).style!.color,
      c.warning,
    );

    status.value = SyncStatus.idle;
    await wait(tester, const Duration(milliseconds: 400));
    await settle(tester);
    expect(tester.widget<Text>(find.text('Synced')).style!.color, c.positive);
    await wait(tester, AppSyncStatusBar.syncedHold);
    await settle(tester);
    expect(pill(), findsNothing);
  });
}
