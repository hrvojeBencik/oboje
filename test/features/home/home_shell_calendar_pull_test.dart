import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/app.dart';
import 'package:oboje_app/core/db/converters.dart' show PartnershipStatus;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/testing/fake_auth_repository.dart';
import 'package:oboje_app/core/testing/fake_partnership_repository.dart';
import 'package:oboje_app/core/testing/fake_profile_repository.dart';
import 'package:oboje_app/core/testing/test_services.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oboje_app/features/calendar/data/phone_sync/phone_calendar_sync_service.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_export_status.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:oboje_app/features/profile/domain/entities/profile.dart';
import 'package:oboje_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';

/// Counts the pulls the app asks for.
class _SpySync extends Fake implements PhoneCalendarSyncService {
  final ValueNotifier<PhoneExportStatus> _status =
      ValueNotifier<PhoneExportStatus>(const PhoneExportStatus());
  int pulls = 0;

  @override
  ValueListenable<PhoneExportStatus> get status => _status;

  @override
  void requestPull({bool force = false}) => pulls++;

  @override
  Future<void> refreshStatus() async {}

  @override
  Future<void> stop() async {}
}

void main() {
  late _SpySync sync;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    sync = _SpySync();
    getIt
      ..unregister<PhoneCalendarSyncService>()
      ..registerSingleton<PhoneCalendarSyncService>(sync);
  });

  tearDown(() async {
    await stopBackgroundServices();
    await getIt.reset();
  });

  testWidgets('opening the Calendar tab asks for the phone\'s changes each '
      'time, not only the first', (WidgetTester tester) async {
    await tester.pumpWidget(const ObojeApp());
    (getIt<AuthRepository>() as FakeAuthRepository).setUser(
      const AuthUser(id: 'test-user', email: 'test@oboje.test'),
    );
    (getIt<ProfileRepository>() as FakeProfileRepository).setProfile(
      const Profile(userId: 'test-user', displayName: 'Mia'),
    );
    (getIt<PartnershipRepository>() as FakePartnershipRepository).setCurrent(
      Partnership(
        id: 'p1',
        user1Id: 'test-user',
        user2Id: 'partner',
        inviteCode: 'TEST01',
        inviteExpiresAt: DateTime.utc(2026, 9, 12),
        status: PartnershipStatus.active,
        currency: 'EUR',
        connectedAt: DateTime.utc(2026, 9, 11),
      ),
    );
    getIt<SessionCubit>().start();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    final int first = sync.pulls;
    expect(first, greaterThanOrEqualTo(1));

    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(sync.pulls, first, reason: 'only the Calendar tab asks');
    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    expect(sync.pulls, first + 1);

    // See home_shell_test.dart for why the tree, the services and drift's
    // cleanup timers are taken down here, in the test body.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    await stopBackgroundServices();
    await tester.pump(const Duration(milliseconds: 1));
  });
}
