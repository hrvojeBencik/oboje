import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// What the store (RevenueCat) says about the signed-in buyer: until when
/// their own `plus` entitlement runs, or `null` when they have none.
///
/// This is only an input to `PlusAccess`, which stays the single source of
/// truth. It lets the buyer's phone unlock the moment a purchase or restore
/// completes, before the server webhook has written the partnership's
/// `plus_until` and sync has delivered it. The partner never sees this; they
/// get Plus through `plus_until`.
@lazySingleton
class StoreEntitlement {
  final ValueNotifier<DateTime?> _until = ValueNotifier<DateTime?>(null);

  /// Notifies when [until] changes.
  ValueListenable<DateTime?> get listenable => _until;

  /// When the buyer's entitlement ends, or `null`.
  DateTime? get until => _until.value;

  set until(DateTime? value) => _until.value = value;
}
