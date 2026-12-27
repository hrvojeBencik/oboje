import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/analytics/session_analytics.dart';
import 'package:oboje_app/core/attribution/install_attribution.dart';
import 'package:oboje_app/core/plus/plus_access.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:oboje_app/features/pairing/domain/usecases/set_partnership_currency_use_case.dart';
import 'package:oboje_app/features/pairing/domain/usecases/set_partnership_monthly_budget_use_case.dart';
import 'package:oboje_app/features/scan/data/supabase_scan_feedback_repository.dart';
import 'package:oboje_app/features/scan/domain/scan_feedback.dart';
import 'package:oboje_app/features/session/data/guest_space_service.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

import '../shortcuts/shortcuts_fakes.dart';

class _Repository extends Mock implements PartnershipRepository {}

class _GuestSpace extends Mock implements GuestSpaceService {}

class _Client extends Mock implements SupabaseClient {}

class _Feedback extends Mock implements ScanFeedback {}

class _Plus extends Mock implements PlusAccess {}

class _Attribution extends Mock implements InstallAttribution {}

void main() {
  late CurrentPartnership current;

  setUp(() {
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p',
        userId: 'g',
        partnerId: null,
        currency: 'EUR',
        isGuest: true,
      );
  });

  test('currency and monthly budget of a guest stay on the device', () async {
    final _Repository repository = _Repository();
    final _GuestSpace guest = _GuestSpace();
    when(() => guest.setCurrency(any())).thenAnswer((_) async {});
    when(() => guest.setMonthlyBudget(any())).thenAnswer((_) async {});

    await SetPartnershipCurrencyUseCase(repository, current, guest)('USD');
    await SetPartnershipMonthlyBudgetUseCase(repository, current, guest)(100);

    verify(() => guest.setCurrency('USD')).called(1);
    verify(() => guest.setMonthlyBudget(100)).called(1);
    verifyZeroInteractions(repository);
    expect(current.currency, 'USD');
    expect(current.monthlyBudgetCents, 100);
  });

  test('scan feedback of a guest is not sent', () async {
    final _Client client = _Client();
    await SupabaseScanFeedbackRepository(client, current).save(_Feedback());
    verifyZeroInteractions(client);
  });

  test('session.resolved says it is a guest', () async {
    final List<Map<String, Object?>?> props = <Map<String, Object?>?>[];
    Analytics.debugRecorder = (signal) => props.add(signal.props);
    addTearDown(() => Analytics.debugRecorder = null);
    final _Plus plus = _Plus();
    final _Attribution attribution = _Attribution();
    when(() => plus.isPlus).thenReturn(false);
    when(() => attribution.ready).thenAnswer((_) async {});

    SessionAnalytics(
      FakeSessionCubit(
        SessionState.ready(
          const AuthUser(id: 'g', email: '', isGuest: true),
          testPartnership.copyWith(user2Id: null),
        ),
      ),
      plus,
      attribution,
    ).start();
    await Future<void>.delayed(Duration.zero);

    expect(props.single, containsPair('guest', true));
    expect(props.single, containsPair('state', 'ready'));
  });
}
