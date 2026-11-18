import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/plus/plus_access.dart';
import 'package:twogether_app/core/plus/store_entitlement.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/util/clock.dart';

/// Makes `getIt<PlusAccess>()` available in a widget test and sets whether
/// the partnership has Plus. Works with or without `configureDependencies`
/// (reuses the registered instance when there is one); undone at teardown.
PlusAccess usePlus({required bool plus}) {
  final bool existing = getIt.isRegistered<PlusAccess>();
  final PlusAccess access = existing
      ? getIt<PlusAccess>()
      : PlusAccess(CurrentPartnership(), SystemClock(), StoreEntitlement());
  if (!existing) getIt.registerSingleton<PlusAccess>(access);
  access.debugGrant = plus;
  addTearDown(() {
    access.debugGrant = false;
    if (!existing && getIt.isRegistered<PlusAccess>()) {
      getIt.unregister<PlusAccess>();
    }
  });
  return access;
}
