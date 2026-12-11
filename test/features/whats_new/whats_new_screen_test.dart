import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/router/app_router.dart';
import 'package:oboje_app/core/testing/fake_partnership_repository.dart';
import 'package:oboje_app/core/testing/fake_profile_repository.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:oboje_app/features/profile/domain/entities/profile.dart';
import 'package:oboje_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:oboje_app/features/whats_new/domain/entities/whats_new_release.dart';
import 'package:oboje_app/features/whats_new/domain/whats_new_registry.dart';
import 'package:oboje_app/features/whats_new/presentation/screens/whats_new_screen.dart';
import 'package:oboje_app/features/whats_new/presentation/widgets/whats_new_entry_row.dart';

void main() {
  testWidgets(
    'WhatsNewScreen lists releases newest first with version and month/year',
    (WidgetTester tester) async {
      final List<WhatsNewRelease> releases = <WhatsNewRelease>[
        WhatsNewRelease(
          version: '1.2.0',
          year: 2027,
          month: 2,
          entries: <WhatsNewEntry>[
            WhatsNewEntry(
              icon: Icons.auto_awesome_outlined,
              tone: WhatsNewTone.accent,
              title: (_) => 'New thing',
              description: (_) => 'A newer release highlight.',
            ),
          ],
        ),
        WhatsNewRegistry.forVersion('1.1.0')!,
      ];

      tester.view.physicalSize = const Size(430, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: WhatsNewScreen(releases: releases),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("What's new"), findsWidgets);
      expect(find.text('Version 1.2.0'), findsOneWidget);
      expect(find.text('February 2027'), findsOneWidget);
      expect(find.text('Version 1.1.0'), findsOneWidget);
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.byType(WhatsNewEntryRow), findsNWidgets(11));

      final double top120 = tester.getTopLeft(find.text('Version 1.2.0')).dy;
      final double top110 = tester.getTopLeft(find.text('Version 1.1.0')).dy;
      expect(top120, lessThan(top110));
    },
  );

  group('Settings What\'s new row navigation', () {
    setUp(() async {
      await configureDependencies(env: Environment.test);
    });

    tearDown(() async {
      await getIt.reset();
    });

    testWidgets(
      'tapping What\'s new in Settings opens the release notes history screen',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        (getIt<ProfileRepository>() as FakeProfileRepository).setProfile(
          const Profile(userId: 'test-user', displayName: 'Mia'),
        );
        (getIt<PartnershipRepository>() as FakePartnershipRepository)
            .setCurrent(null);

        final AppRouter router = getIt<AppRouter>();
        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: router.config(
              deepLinkBuilder: (_) => SynchronousFuture<DeepLink>(
                DeepLink.single(const SettingsRoute()),
              ),
            ),
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('ABOUT'), findsOneWidget);
        expect(find.byKey(const Key('settingsWhatsNewRow')), findsOneWidget);

        await tester.tap(find.byKey(const Key('settingsWhatsNewRow')));
        await tester.pumpAndSettle();

        expect(find.text('Version 1.1.0'), findsOneWidget);
        expect(find.text('December 2026'), findsOneWidget);
        expect(find.text('Monthly spending limit'), findsOneWidget);
      },
    );
  });
}
