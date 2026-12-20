import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/thanks_repository.dart';
import '../../domain/thanks_target.dart';

/// Whether the user already thanked the partner for one target, and the
/// action to do so. Used where a screen shows a single target (the expense
/// sheet); Home gets the same information through its activity rows.
@injectable
class ThanksCubit extends Cubit<bool> {
  ThanksCubit(this._repository) : super(false);

  final ThanksRepository _repository;
  StreamSubscription<Set<String>>? _sub;
  String? _key;

  /// Starts following [kind]/[targetId]; the state is `true` once thanked.
  void watch(ThanksKind kind, String targetId) {
    _key = thanksKey(kind, targetId);
    unawaited(_sub?.cancel());
    _sub = _repository.watchSentKeys().listen((Set<String> keys) {
      if (!isClosed) emit(keys.contains(_key));
    });
  }

  Future<void> thank(ThanksKind kind, String targetId, {String? label}) async {
    if (state) return;
    emit(true); // optimistic: the Drift write follows right away
    await _repository.thank(kind: kind, targetId: targetId, label: label);
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
