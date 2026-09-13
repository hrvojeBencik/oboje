import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/session/current_partnership.dart';
import '../../domain/entities/partnership.dart';
import '../../domain/repositories/partnership_repository.dart';
import '../../domain/usecases/create_partnership_use_case.dart';
import '../../domain/usecases/join_partnership_use_case.dart';
import 'pairing_state.dart';

/// Drives [PairingScreen]. Success does not emit a distinct "connected"
/// state: [PairingCubit] never navigates, and `SessionCubit` (Task 6) reacts
/// to [PartnershipRepository.watchCurrent] once the partnership is active.
@injectable
class PairingCubit extends Cubit<PairingState> {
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
    } on PairingFailure catch (e) {
      if (e.code == 'already_has_partnership') {
        final Partnership? pending = await _repository.watchCurrent().first;
        if (pending != null) {
          emit(PairingState.waiting(pending));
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
    } on PairingFailure catch (e) {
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
