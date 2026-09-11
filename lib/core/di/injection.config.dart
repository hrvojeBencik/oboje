// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:supabase_flutter/supabase_flutter.dart' as _i454;
import 'package:twogether_app/core/db/app_database.dart' as _i590;
import 'package:twogether_app/core/di/register_module.dart' as _i376;
import 'package:twogether_app/core/events/app_event_bus.dart' as _i333;
import 'package:twogether_app/core/router/app_router.dart' as _i533;
import 'package:twogether_app/core/sync/fake_remote_store.dart' as _i592;
import 'package:twogether_app/core/sync/remote_store.dart' as _i60;
import 'package:twogether_app/core/sync/sync_engine.dart' as _i996;
import 'package:twogether_app/core/util/clock.dart' as _i841;
import 'package:twogether_app/features/auth/data/repositories/supabase_auth_repository.dart'
    as _i894;
import 'package:twogether_app/features/auth/domain/repositories/auth_repository.dart'
    as _i99;
import 'package:twogether_app/features/auth/domain/usecases/send_password_reset_use_case.dart'
    as _i48;
import 'package:twogether_app/features/auth/domain/usecases/sign_in_with_apple_use_case.dart'
    as _i299;
import 'package:twogether_app/features/auth/domain/usecases/sign_in_with_email_use_case.dart'
    as _i14;
import 'package:twogether_app/features/auth/domain/usecases/sign_in_with_google_use_case.dart'
    as _i638;
import 'package:twogether_app/features/auth/domain/usecases/sign_out_use_case.dart'
    as _i127;
import 'package:twogether_app/features/auth/domain/usecases/sign_up_with_email_use_case.dart'
    as _i266;
import 'package:twogether_app/features/auth/presentation/bloc/auth_cubit.dart'
    as _i829;

const String _prod = 'prod';
const String _test = 'test';

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.lazySingleton<_i841.Clock>(() => registerModule.clock);
    gh.lazySingleton<_i533.AppRouter>(() => registerModule.router);
    gh.lazySingleton<_i590.AppDatabase>(() => registerModule.db);
    gh.lazySingleton<_i454.SupabaseClient>(() => registerModule.supabase);
    gh.lazySingleton<_i333.AppEventBus>(() => _i333.AppEventBus());
    gh.lazySingleton<_i60.RemoteStore>(
      () => _i592.FakeRemoteStore(),
      registerFor: {_prod, _test},
    );
    gh.lazySingleton<_i996.SyncEngine>(
      () => _i996.SyncEngine(
        gh<_i590.AppDatabase>(),
        gh<_i60.RemoteStore>(),
        gh<_i841.Clock>(),
      ),
    );
    gh.lazySingleton<_i99.AuthRepository>(
      () => _i894.SupabaseAuthRepository(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i48.SendPasswordResetUseCase>(
      () => _i48.SendPasswordResetUseCase(gh<_i99.AuthRepository>()),
    );
    gh.factory<_i299.SignInWithAppleUseCase>(
      () => _i299.SignInWithAppleUseCase(gh<_i99.AuthRepository>()),
    );
    gh.factory<_i14.SignInWithEmailUseCase>(
      () => _i14.SignInWithEmailUseCase(gh<_i99.AuthRepository>()),
    );
    gh.factory<_i638.SignInWithGoogleUseCase>(
      () => _i638.SignInWithGoogleUseCase(gh<_i99.AuthRepository>()),
    );
    gh.factory<_i127.SignOutUseCase>(
      () => _i127.SignOutUseCase(gh<_i99.AuthRepository>()),
    );
    gh.factory<_i266.SignUpWithEmailUseCase>(
      () => _i266.SignUpWithEmailUseCase(gh<_i99.AuthRepository>()),
    );
    gh.factory<_i829.AuthCubit>(
      () => _i829.AuthCubit(
        gh<_i299.SignInWithAppleUseCase>(),
        gh<_i638.SignInWithGoogleUseCase>(),
        gh<_i14.SignInWithEmailUseCase>(),
        gh<_i266.SignUpWithEmailUseCase>(),
        gh<_i48.SendPasswordResetUseCase>(),
        gh<_i127.SignOutUseCase>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i376.RegisterModule {}
