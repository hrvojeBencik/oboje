import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/home_data.dart';

part 'home_state.freezed.dart';

/// UI state for `HomeCubit` (home_cubit.dart).
@freezed
sealed class HomeState with _$HomeState {
  const factory HomeState.loading() = HomeLoading;

  const factory HomeState.loaded(HomeData data) = HomeLoaded;
}
