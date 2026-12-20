import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../features/pairing/domain/entities/partnership.dart';
import '../../features/pairing/domain/repositories/partnership_repository.dart';
import '../db/converters.dart' show PartnershipStatus;

/// In-memory [PartnershipRepository] for [Environment.test]: tests drive
/// it via [setCurrent] instead of Supabase RPCs. `prod` uses
/// `SupabasePartnershipRepository` instead (see
/// `features/pairing/data/repositories/supabase_partnership_repository.dart`).
@LazySingleton(as: PartnershipRepository, env: [Environment.test])
class FakePartnershipRepository implements PartnershipRepository {
  Partnership? _current;
  final StreamController<Partnership?> _controller =
      StreamController<Partnership?>.broadcast();

  /// Sets the caller's current partnership (or `null`) and notifies
  /// [watchCurrent] listeners.
  void setCurrent(Partnership? partnership) {
    _current = partnership;
    _controller.add(partnership);
  }

  @override
  Stream<Partnership?> watchCurrent() async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<Partnership> create({required String currency}) async {
    final Partnership partnership = Partnership(
      id: 'test-partnership',
      user1Id: 'test-user',
      inviteCode: 'TEST01',
      inviteExpiresAt: DateTime.now().toUtc().add(const Duration(days: 1)),
      status: PartnershipStatus.pending,
      currency: currency,
    );
    setCurrent(partnership);
    return partnership;
  }

  @override
  Future<Partnership> join(String code, {bool bringData = false}) async {
    final Partnership partnership = Partnership(
      id: 'test-partnership',
      user1Id: 'other-user',
      user2Id: 'test-user',
      inviteCode: code,
      inviteExpiresAt: DateTime.now().toUtc().add(const Duration(days: 1)),
      status: PartnershipStatus.active,
      currency: 'EUR',
      connectedAt: DateTime.now().toUtc(),
    );
    setCurrent(partnership);
    return partnership;
  }

  @override
  Future<Partnership> refreshInviteCode() async {
    final Partnership? current = _current;
    if (current == null) throw const PairingFailure('no_pending_partnership');
    final Partnership refreshed = current.copyWith(
      inviteCode: 'FRESH1',
      inviteExpiresAt: DateTime.now().toUtc().add(const Duration(hours: 24)),
    );
    setCurrent(refreshed);
    return refreshed;
  }

  /// Makes [setCurrency] and [setMonthlyBudget] throw `PairingFailure(failWith)` while set.
  String? failWith;

  /// Currencies passed to [setCurrency], in order.
  final List<String> setCurrencyCalls = <String>[];

  /// Monthly budget limits (minor units, or `null` to clear) passed to
  /// [setMonthlyBudget], in order.
  final List<int?> setMonthlyBudgetCalls = <int?>[];

  @override
  Future<void> setCurrency(String currency) async {
    setCurrencyCalls.add(currency);
    final String? code = failWith;
    if (code != null) throw PairingFailure(code);
    final Partnership? current = _current;
    if (current == null) throw const PairingFailure('no_active_partnership');
    setCurrent(current.copyWith(currency: currency));
  }

  @override
  Future<void> setMonthlyBudget(int? cents) async {
    setMonthlyBudgetCalls.add(cents);
    final String? code = failWith;
    if (code != null) throw PairingFailure(code);
    if (cents != null && cents <= 0) {
      throw const PairingFailure('invalid_budget');
    }
    final Partnership? current = _current;
    if (current == null) throw const PairingFailure('no_active_partnership');
    setCurrent(current.copyWith(monthlyBudgetCents: cents));
  }

  @override
  Future<void> disconnect() async => setCurrent(null);
}
