import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/plus/presentation/widgets/plus_benefit_list.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/converters.dart' show AttachmentParent;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/plus/plus_access.dart';
import 'package:oboje_app/core/plus/plus_feature.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_device_calendar_source.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/attachments/domain/entities/attachment.dart';
import 'package:oboje_app/features/attachments/presentation/widgets/attachment_gallery.dart';
import 'package:oboje_app/features/attachments/presentation/widgets/attachment_thumb.dart';
import 'package:oboje_app/features/calendar/domain/device_calendar_source.dart';
import 'package:oboje_app/features/finance/domain/entities/fund.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/presentation/widgets/fund_form_sheet.dart';
import 'package:oboje_app/features/plus/presentation/plus_gate.dart';
import 'package:oboje_app/features/settings/presentation/widgets/settings_phone_calendars_section.dart';
import 'package:oboje_app/features/settings/presentation/widgets/settings_plus_section.dart';

import '../../support/plus_test_support.dart';

Widget _app(Widget home) => MaterialApp(
  theme: AppTheme.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: home),
);

double _top(WidgetTester tester, PlusFeature f) =>
    tester.getTopLeft(find.byKey(Key('plusBenefit_${f.name}'))).dy;

void _expectHighlighted(WidgetTester tester, PlusFeature feature) {
  expect(find.byKey(const Key('plusHeroTitle')), findsOneWidget);
  final double first = _top(tester, feature);
  for (final PlusFeature f in PlusFeature.values.where(
    (PlusFeature f) => f != feature && !kUnreleasedPlusFeatures.contains(f),
  )) {
    expect(first, lessThan(_top(tester, f)), reason: f.name);
  }
}

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  group('requirePlus', () {
    // Goals need a count and are covered under "savings goals" below;
    // unreleased features are not on the paywall.
    for (final PlusFeature feature in PlusFeature.values.where(
      (PlusFeature f) =>
          f != PlusFeature.goals && !kUnreleasedPlusFeatures.contains(f),
    )) {
      testWidgets('${feature.name}: free opens the paywall with it first', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(393 * 2, 1000 * 2);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        usePlus(plus: false);
        bool? result;
        await tester.pumpWidget(
          _app(
            Builder(
              builder: (BuildContext context) => TextButton(
                onPressed: () async =>
                    result = await requirePlus(context, feature),
                child: const Text('go'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('go'));
        await tester.pumpAndSettle();

        _expectHighlighted(tester, feature);
        await tester.tap(find.byKey(const Key('plusCloseButton')));
        await tester.pumpAndSettle();
        expect(result, isFalse);
      });
    }

    testWidgets('plus passes straight through', (tester) async {
      usePlus(plus: true);
      bool? result;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () async =>
                  result = await requirePlus(context, PlusFeature.overview),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(find.byKey(const Key('plusHeroTitle')), findsNothing);
    });
  });

  group('photos', () {
    final List<Attachment> existing = <Attachment>[
      for (int i = 0; i < 2; i++)
        Attachment(
          id: 'a$i',
          parentType: AttachmentParent.listItem,
          parentId: 'item1',
          width: 100,
          height: 100,
          position: i,
        ),
    ];

    Widget gallery(List<int> picks) => _app(
      AttachmentGallery(
        attachments: existing,
        fileFor: (_) async => null,
        onAddPhoto: (bool camera) async => picks.add(1),
        onRemove: (_) {},
      ),
    );

    testWidgets('free: existing photos stay, the add tile shows a Plus badge '
        'and opens the paywall instead of the picker', (tester) async {
      tester.view.physicalSize = const Size(393 * 2, 1000 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      usePlus(plus: false);
      final List<int> picks = <int>[];
      await tester.pumpWidget(gallery(picks));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(AttachmentThumb), findsNWidgets(2));
      expect(find.byKey(const Key('plusBadge')), findsOneWidget);

      await tester.tap(find.byIcon(Icons.camera_alt_outlined));
      await tester.pumpAndSettle();
      _expectHighlighted(tester, PlusFeature.photos);
      expect(find.text('Take photo'), findsNothing);
      expect(picks, isEmpty);
      expect(find.byType(AttachmentThumb), findsNWidgets(2));
    });

    testWidgets('plus: no badge, the source chooser opens', (tester) async {
      usePlus(plus: true);
      await tester.pumpWidget(gallery(<int>[]));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byKey(const Key('plusBadge')), findsNothing);

      await tester.tap(find.byIcon(Icons.camera_alt_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Take photo'), findsOneWidget);
      expect(find.byKey(const Key('plusHeroTitle')), findsNothing);
    });
  });

  group('phone calendars', () {
    testWidgets('free: the switch opens the paywall and asks for nothing', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(393 * 2, 1400 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      usePlus(plus: false);
      final FakeDeviceCalendarSource source =
          getIt<DeviceCalendarSource>() as FakeDeviceCalendarSource;
      await tester.pumpWidget(_app(const SettingsPhoneCalendarsSection()));
      await tester.pumpAndSettle();
      // One on "Phone calendars", one on "Add Oboje events to my calendar".
      expect(find.byKey(const Key('plusBadge')), findsNWidgets(2));

      await tester.tap(find.byKey(const Key('settingsPhoneCalendarsSwitch')));
      await tester.pumpAndSettle();

      _expectHighlighted(tester, PlusFeature.phoneCalendars);
      expect(source.requestCalls, 0);
      expect(
        tester
            .widget<Switch>(
              find.byKey(const Key('settingsPhoneCalendarsSwitch')),
            )
            .value,
        isFalse,
      );
    });
  });

  group('settings row', () {
    testWidgets('shows Free and opens the paywall', (tester) async {
      tester.view.physicalSize = const Size(393 * 2, 1000 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      usePlus(plus: false);
      await tester.pumpWidget(_app(const SettingsPlusSection()));
      expect(find.text('Oboje Plus'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);

      await tester.tap(find.byKey(const Key('settingsPlusRow')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('plusHeroTitle')), findsOneWidget);
    });

    testWidgets('shows "Active until" from the partnership', (tester) async {
      final PlusAccess access = getIt<PlusAccess>();
      getIt<CurrentPartnership>().set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        plusUntil: DateTime.now().add(const Duration(days: 400)),
      );
      expect(access.isPlus, isTrue);
      await tester.pumpWidget(_app(const SettingsPlusSection()));
      expect(find.textContaining('Active until'), findsOneWidget);
      expect(find.text('Free'), findsNothing);
    });
  });

  group('savings goals', () {
    Future<void> pumpForm(WidgetTester tester, {Fund? fund}) async {
      tester.view.physicalSize = const Size(393 * 3, 1800 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(SingleChildScrollView(child: FundFormSheet(fund: fund))),
      );
      // Let the goal count (a real database read) arrive.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }

    Future<Fund> createFund(
      WidgetTester tester,
      String name, {
      int? target,
    }) async {
      late Fund fund;
      await tester.runAsync(() async {
        fund = await getIt<FinanceRepository>().createFund(
          name: name,
          icon: '🏖️',
          targetAmount: target,
        );
      });
      return fund;
    }

    testWidgets('free: the first goal is allowed', (tester) async {
      usePlus(plus: false);
      await pumpForm(tester);
      expect(find.byKey(const Key('fundGoalLocked')), findsNothing);
      expect(find.byKey(const Key('fundByChip')), findsOneWidget);
    });

    testWidgets('free: a second goal is a Plus entry point', (tester) async {
      usePlus(plus: false);
      await createFund(tester, 'Trip', target: 100000);
      await pumpForm(tester);

      expect(find.byKey(const Key('fundGoalLocked')), findsOneWidget);
      expect(find.byKey(const Key('fundByChip')), findsNothing);
      expect(find.byKey(const Key('plusBadge')), findsOneWidget);

      await tester.tap(find.byKey(const Key('fundGoalLocked')));
      await tester.pumpAndSettle();
      _expectHighlighted(tester, PlusFeature.goals);
    });

    testWidgets('free: the fund that has the goal can still edit it', (
      tester,
    ) async {
      usePlus(plus: false);
      final Fund trip = await createFund(tester, 'Trip', target: 100000);
      await pumpForm(tester, fund: trip);
      expect(find.byKey(const Key('fundGoalLocked')), findsNothing);
      expect(find.byKey(const Key('fundByChip')), findsOneWidget);
    });

    testWidgets('plus: more goals are fine', (tester) async {
      usePlus(plus: true);
      await createFund(tester, 'Trip', target: 100000);
      await pumpForm(tester);
      expect(find.byKey(const Key('fundGoalLocked')), findsNothing);
      expect(find.byKey(const Key('fundByChip')), findsOneWidget);
    });
  });
}
