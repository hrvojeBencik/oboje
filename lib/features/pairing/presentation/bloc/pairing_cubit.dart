import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/util/clock.dart';
import '../../data/solo_space_service.dart';
import '../../domain/entities/partnership.dart';
import '../../domain/repositories/partnership_repository.dart';
import '../../domain/usecases/join_partnership_use_case.dart';
import 'pairing_state.dart';

/// Drives [PairingScreen]: the invite step of a solo space. It shows the
/// space's code (issuing a new one when the shown code has expired) and
/// lets the caller enter their partner's code instead. When the partner
/// joins the caller's space, or the caller joins theirs, this cubit has
/// nothing to add: `SessionCubit` moves the app on.
@injectable
class PairingCubit extends Cubit<PairingState> {
  PairingCubit(this._repository, this._join, this._solo, this._clock)
    : super(const PairingState.loading()) {
    _spaceSub = _repository.watchCurrent().listen(
      _onSpace,
      onError: (Object error) =>
          debugPrint('PairingCubit: partnership stream error: $error'),
    );
  }

  final PartnershipRepository _repository;
  final JoinPartnershipUseCase _join;
  final SoloSpaceService _solo;
  final Clock _clock;

  StreamSubscription<Partnership?>? _spaceSub;

  /// The caller's solo space as last seen; what [backToInvite] returns to.
  Partnership? _space;

  /// Whether the issue of a new code is in flight.
  bool _refreshing = false;

  @override
  Future<void> close() async {
    await _spaceSub?.cancel();
    return super.close();
  }

  void _onSpace(Partnership? space) {
    if (space == null || !space.isSolo) return;
    _space = space;
    final PairingState current = state;
    if (current is PairingLoading) {
      emit(PairingState.invite(space));
    } else if (current is PairingInvite) {
      emit(PairingState.invite(space, refreshing: current.refreshing));
    }
    if (_isExpired(space)) unawaited(refreshCode());
  }

  bool _isExpired(Partnership space) =>
      !space.inviteExpiresAt.isAfter(_clock.now().toUtc());

  /// Issues a new code for the solo space. Called on its own when the shown
  /// code has expired and when the user asks for another. A failure leaves
  /// the old code on screen.
  Future<void> refreshCode() async {
    final Partnership? space = _space;
    if (space == null || _refreshing) return;
    _refreshing = true;
    if (state is PairingInvite) {
      emit(PairingState.invite(space, refreshing: true));
    }
    try {
      _space = await _repository.refreshInviteCode();
    } on Object {
      // Keep showing the old code; the next open tries again.
    } finally {
      _refreshing = false;
    }
    if (!isClosed && state is PairingInvite) {
      emit(PairingState.invite(_space!));
    }
  }

  /// Switches to the "enter a code" form.
  void startEnter() => emit(const PairingState.entering());

  /// Returns to the invite (the "show my code" link).
  void backToInvite() {
    final Partnership? space = _space;
    emit(
      space == null ? const PairingState.loading() : PairingState.invite(space),
    );
  }

  /// Uppercases, strips non-alphanumeric characters and caps [value] at 6
  /// characters. Clears any previous [PairingEntering.errorCode].
  void codeChanged(String value) {
    if (state is! PairingEntering) return;
    final String sanitized = value.toUpperCase().replaceAll(
      RegExp('[^A-Z0-9]'),
      '',
    );
    final String truncated = sanitized.length > 6
        ? sanitized.substring(0, 6)
        : sanitized;
    emit(PairingState.entering(code: truncated));
  }

  /// Requires exactly 6 characters. When the caller's own space holds data
  /// the screen is first asked to offer bringing it along
  /// ([PairingEntering.askBring]); otherwise this joins straight away.
  Future<void> submitCode() async {
    final PairingState current = state;
    if (current is! PairingEntering || current.submitting) return;
    if (current.code.length != 6) {
      emit(current.copyWith(errorCode: 'invalid_code'));
      return;
    }
    emit(current.copyWith(submitting: true, errorCode: null));
    if (await _solo.hasData()) {
      emit(PairingState.entering(code: current.code, askBring: true));
      return;
    }
    await _joinWith(current.code, bringData: false);
  }

  /// Answer to [PairingEntering.askBring]: join and move the caller's own
  /// data along, or join with an empty space. Also the way out of a
  /// `currency_mismatch`, with [bringData] false.
  Future<void> confirmJoin({required bool bringData}) async {
    final PairingState current = state;
    if (current is! PairingEntering || current.submitting) return;
    emit(PairingState.entering(code: current.code, submitting: true));
    await _joinWith(current.code, bringData: bringData);
  }

  /// Closes the question without joining.
  void cancelBringChoice() {
    final PairingState current = state;
    if (current is PairingEntering) {
      emit(PairingState.entering(code: current.code));
    }
  }

  /// Joins with [code]. On success nothing more is emitted: the caller's
  /// partnership changed, and `SessionCubit` reacts to that through
  /// [PartnershipRepository.watchCurrent]. On [PairingFailure] the code is
  /// threaded back onto [PairingEntering.errorCode].
  Future<void> _joinWith(String code, {required bool bringData}) async {
    try {
      // The server moves what it has: make sure it has everything.
      if (bringData) await _solo.flush();
      await _join(code, bringData: bringData);
      Analytics.track(
        AnalyticsEvent.pairingConnected,
        props: <String, Object?>{'role': 'joiner', 'brought_data': bringData},
      );
    } on PairingFailure catch (e) {
      Analytics.track(
        AnalyticsEvent.pairingJoinFailed,
        props: <String, Object?>{'reason': e.code},
      );
      emit(PairingState.entering(code: code, errorCode: e.code));
    } catch (_) {
      emit(PairingState.entering(code: code, errorCode: 'unknown'));
    }
  }
}
