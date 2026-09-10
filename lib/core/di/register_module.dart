import 'package:injectable/injectable.dart';

import '../router/app_router.dart';
import '../util/clock.dart';

/// Provides third-party and framework instances that cannot carry
/// injectable annotations themselves.
@module
abstract class RegisterModule {
  @lazySingleton
  Clock get clock => SystemClock();

  @lazySingleton
  AppRouter get router => AppRouter();
}
