import 'package:flutter/foundation.dart';

/// Whether the partnership has Oboje Plus, derived from the partnership's
/// `plus_until` (see [PlusStatus.fromPlusUntil]). One subscription covers
/// both partners, so there is no per-user status.
@immutable
class PlusStatus {
  const PlusStatus.inactive() : until = null;

  const PlusStatus.active(DateTime this.until);

  /// Active as of [now] when [plusUntil] is in the future.
  factory PlusStatus.fromPlusUntil(DateTime? plusUntil, DateTime now) {
    if (plusUntil != null && plusUntil.isAfter(now)) {
      return PlusStatus.active(plusUntil);
    }
    return const PlusStatus.inactive();
  }

  /// When Plus ends; `null` when not active.
  final DateTime? until;

  bool get isActive => until != null;

  @override
  bool operator ==(Object other) => other is PlusStatus && other.until == until;

  @override
  int get hashCode => until.hashCode;

  @override
  String toString() =>
      isActive ? 'PlusStatus.active($until)' : 'PlusStatus.inactive';
}
