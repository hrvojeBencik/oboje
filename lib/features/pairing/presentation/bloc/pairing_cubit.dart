import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/converters.dart' show PartnershipStatus;
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/first_name.dart';
import '../../domain/entities/partnership.dart';
import '../../domain/repositories/partnership_repository.dart';
import '../../domain/usecases/create_partnership_use_case.dart';
import '../../domain/usecases/join_partnership_use_case.dart';
import 'pairing_state.dart';
import '../../../../core/analytics/analytics.dart';

/// Drives [PairingScreen]. The joiner never gets a distinct state: their
/// screen leaves through `SessionCubit`, as before. The code creator, once
/// their pending partnership turns active while this cubit is waiting,
/// gets [PairingState.connected] first; `SessionNavigator` holds the move
/// to Home for [connectedHold] so the celebration can be seen.
@injectable
class PairingCubit extends Cubit<PairingState> {
  /// How long the "connected" celebration stays before the app moves on.
  /// `static` so tests can shorten it; production never overrides it.
  static Duration connectedHold = const Duration(milliseconds: 1200);

  PairingCubit(
    this._create,
    this._join,
    this._repository,
    this._db,
    this._current,
  ) : super(const PairingState.choose()) {
    unawaited(_loadHasArchived());
  }

  final CreatePartnershipUseCase _create;
  final JoinPartnershipUseCase _join;
  final PartnershipRepository _repository;
  final AppDatabase _db;
  final CurrentPartnership _current;

  /// Open only while waiting on a code this caller generated.
  StreamSubscription<Partnership?>? _connectionSub;

  /// Convenience accessor for `PairingChooseView`'s caption, backed by
  /// [PairingState.choose]'s own field so a change to it triggers the
  /// usual `BlocBuilder` rebuild rather than needing a separate stream.
  bool get hasArchived {
    final PairingState current = state;
    return current is PairingChoose && current.hasArchived;
  }

  /// One-shot check for an archived partnership left over from before
  /// this user's current (or absent) partnership, run once at
  /// construction. Only updates state while still on `choose` — if the
  /// user has already moved on (generating/waiting/entering) by the time
  /// this resolves, there is nothing showing the caption anyway.
  Future<void> _loadHasArchived() async {
    final String? userId = _current.userId;
    if (userId == null) return;
    final bool hasArchived = await _db.partnershipDao.hasArchivedForUser(
      userId,
    );
    if (!isClosed && hasArchived && state is PairingChoose) {
      emit(const PairingState.choose(hasArchived: true));
    }
  }

  @override
  Future<void> close() {
    _connectionSub?.cancel();
    _connectionSub = null;
    return super.close();
  }

  /// Watches for the partner joining the code this caller generated. Only
  /// the creator reaches this path, so the joiner never sees the
  /// celebration.
  void _watchForConnection() {
    _connectionSub?.cancel();
    _connectionSub = _repository.watchCurrent().listen((Partnership? current) {
      if (current == null || current.status != PartnershipStatus.active) {
        return;
      }
      _connectionSub?.cancel();
      _connectionSub = null;
      unawaited(_emitConnected(current));
    });
  }

  Future<void> _emitConnected(Partnership active) async {
    final String? me = _current.userId;
    final String? partnerId = active.user1Id == me
        ? active.user2Id
        : active.user1Id;
    final String name = partnerId == null
        ? ''
        : firstName(await _partnerDisplayName(partnerId));
    if (isClosed) return;
    Analytics.track(
      AnalyticsEvent.pairingConnected,
      props: const <String, Object?>{'role': 'inviter'},
    );
    emit(PairingState.connected(partnerName: name));
  }

  /// The partner's name once `SessionCubit` has mirrored their profile
  /// into Drift, which happens just after the partnership turns active.
  /// Gives up after [partnerNameWait] so the success screen never hangs;
  /// it then greets without a name.
  Future<String?> _partnerDisplayName(String partnerId) async {
    try {
      final ProfileRow? row = await _db.partnershipDao
          .watchProfile(partnerId)
          .firstWhere((ProfileRow? r) => r != null && r.displayName.isNotEmpty)
          .timeout(partnerNameWait);
      return row?.displayName;
    } on TimeoutException {
      return null;
    } on StateError {
      return null;
    }
  }

  /// How long [_partnerDisplayName] waits for the partner's profile.
  /// Mutable only so tests can shorten it.
  @visibleForTesting
  static Duration partnerNameWait = const Duration(seconds: 4);

  /// Generates a code for [currency]. On success moves to
  /// [PairingState.waiting]. If a pending partnership already exists
  /// server-side (the caller navigated back to "choose" from "waiting"
  /// and tapped Generate again), `create_partnership` rejects with
  /// `already_has_partnership` rather than creating a second one; that
  /// case is not a failure, it just re-shows the existing pending
  /// partnership read via [PartnershipRepository.watchCurrent]. Any other
  /// failure ends the flow at [PairingState.failure] since there is no
  /// form left to retry from.
  Future<void> startGenerate(String currency) async {
    emit(const PairingState.generating());
    try {
      final Partnership partnership = await _create(currency: currency);
      emit(PairingState.waiting(partnership));
      _watchForConnection();
    } on PairingFailure catch (e) {
      if (e.code == 'already_has_partnership') {
        final Partnership? pending = await _repository.watchCurrent().first;
        if (pending != null) {
          emit(PairingState.waiting(pending));
          _watchForConnection();
          return;
        }
      }
      emit(PairingState.failure(e.code));
    } catch (_) {
      emit(const PairingState.failure('unknown'));
    }
  }

  /// Switches to the "enter a code" form.
  void startEnter() => emit(const PairingState.entering());

  /// Returns to the initial choose-a-flow screen (the "I have a code
  /// instead" / "Generate a code instead" links).
  void backToChoose() => emit(PairingState.choose(hasArchived: hasArchived));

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

  /// Requires exactly 6 characters, then calls
  /// [JoinPartnershipUseCase]. On success nothing more is emitted: the
  /// caller's `partnerships` row is now `active`, and `SessionCubit` reacts
  /// to that via [PartnershipRepository.watchCurrent]. On [PairingFailure]
  /// the code is threaded back onto [PairingEntering.errorCode].
  Future<void> submitCode() async {
    final PairingState current = state;
    if (current is! PairingEntering) return;
    if (current.code.length != 6) {
      emit(current.copyWith(errorCode: 'invalid_code'));
      return;
    }
    emit(current.copyWith(submitting: true, errorCode: null));
    try {
      await _join(current.code);
      Analytics.track(
        AnalyticsEvent.pairingConnected,
        props: const <String, Object?>{'role': 'joiner'},
      );
    } on PairingFailure catch (e) {
      Analytics.track(
        AnalyticsEvent.pairingJoinFailed,
        props: <String, Object?>{'reason': e.code},
      );
      emit(
        PairingState.entering(
          code: current.code,
          submitting: false,
          errorCode: e.code,
        ),
      );
    } catch (_) {
      emit(
        PairingState.entering(
          code: current.code,
          submitting: false,
          errorCode: 'unknown',
        ),
      );
    }
  }
}
