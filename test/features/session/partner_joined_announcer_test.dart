import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/router/root_navigator.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/session/presentation/partner_joined_announcer.dart';

import '../../support/haptics_recorder.dart';

void main() {
  late AppDatabase db;
  late RootNavigator root;
  late PartnerJoinedAnnouncer announcer;

  const AuthUser me = AuthUser(id: 'u1', email: 'mia@oboje.test');
  final Partnership joined = Partnership(
    id: 'p1',
    user1Id: 'u1',
    user2Id: 'u2',
    inviteCode: 'ABC123',
    inviteExpiresAt: DateTime.utc(2026, 11, 30),
    status: PartnershipStatus.active,
    currency: 'EUR',
  );

  setUp(() {
    db = AppDatabase.forTesting();
    root = RootNavigator();
    announcer = PartnerJoinedAnnouncer(root, db);
    PartnerJoinedAnnouncer.nameWait = const Duration(milliseconds: 50);
  });

  tearDown(() async {
    PartnerJoinedAnnouncer.nameWait = const Duration(seconds: 4);
    await db.close();
  });

  Future<void> pumpApp(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      navigatorKey: root.navigatorKey,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: SizedBox.shrink()),
    ),
  );

  testWidgets('names the partner by their first name, with a success haptic', (
    tester,
  ) async {
    final List<String> haptics = recordHaptics(tester);
    await pumpApp(tester);
    await tester.runAsync(
      () => db.partnershipDao.applyRemoteProfile(
        ProfileRow(
          userId: 'u2',
          displayName: 'Luka Horvat',
          updatedAt: DateTime.utc(2026, 11, 29),
        ),
      ),
    );

    await tester.runAsync(() => announcer.announce(joined, me));
    await tester.pump();

    expect(find.text('Luka joined'), findsOneWidget);
    expect(find.byKey(const Key('appSnackBarTick')), findsOneWidget);
    expect(haptics, contains('HapticFeedbackType.mediumImpact'));
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('does not make up a name when the profile never arrives', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.runAsync(() => announcer.announce(joined, me));
    await tester.pump();

    expect(find.text('Your partner joined'), findsOneWidget);
    expect(find.textContaining('null'), findsNothing);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('works out the partner whichever of the two the user is', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.runAsync(
      () => db.partnershipDao.applyRemoteProfile(
        ProfileRow(
          userId: 'u2',
          displayName: 'Luka',
          updatedAt: DateTime.utc(2026, 11, 29),
        ),
      ),
    );

    await tester.runAsync(
      () =>
          announcer.announce(joined.copyWith(user1Id: 'u2', user2Id: 'u1'), me),
    );
    await tester.pump();

    expect(find.text('Luka joined'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('says the partner deleted their account, by first name', (
    tester,
  ) async {
    final List<String> haptics = recordHaptics(tester);
    await pumpApp(tester);
    await tester.runAsync(
      () => db.partnershipDao.applyRemoteProfile(
        ProfileRow(
          userId: 'u2',
          displayName: 'Luka Horvat',
          updatedAt: DateTime.utc(2026, 11, 29),
        ),
      ),
    );

    await tester.runAsync(() => announcer.announcePartnerLeft(joined, me));
    await tester.pump();

    expect(
      find.text(
        'Luka deleted their account. Your lists, money and dates are still '
        'here.',
      ),
      findsOneWidget,
    );
    expect(haptics, contains('HapticFeedbackType.mediumImpact'));
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('does not make up a name for the partner who left', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.runAsync(() => announcer.announcePartnerLeft(joined, me));
    await tester.pump();

    expect(
      find.text(
        'Your partner deleted their account. Your lists, money and dates are '
        'still here.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('null'), findsNothing);
    await tester.pump(const Duration(seconds: 10));
  });
}
