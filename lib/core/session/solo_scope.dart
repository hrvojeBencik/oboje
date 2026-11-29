import 'package:flutter/widgets.dart';

import '../di/injection.dart';
import 'current_partnership.dart';

/// Rebuilds everything that reads [SoloContext.isSolo] when the user's
/// partner joins (or leaves), without a restart. Placed once above the
/// router in `app.dart`, next to `CurrencyScope`.
class SoloScope extends StatelessWidget {
  const SoloScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final CurrentPartnership current = getIt<CurrentPartnership>();
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        current.partnershipIdListenable,
        current.partnerIdListenable,
      ]),
      builder: (BuildContext context, Widget? child) =>
          _SoloInherited(solo: current.isSolo, child: child!),
      child: child,
    );
  }
}

class _SoloInherited extends InheritedWidget {
  const _SoloInherited({required this.solo, required super.child});

  final bool solo;

  @override
  bool updateShouldNotify(_SoloInherited old) => solo != old.solo;
}

extension SoloContext on BuildContext {
  /// Whether the user is on their own: in a space no partner has joined
  /// yet. Anything that names, shows or asks for a partner stays out of
  /// the way while this is true. Depends on [SoloScope], so the caller
  /// rebuilds on a change; without a scope (plain widget tests) it reads the
  /// current value once, and is `false` when nothing is registered.
  bool get isSolo {
    final _SoloInherited? scope =
        dependOnInheritedWidgetOfExactType<_SoloInherited>();
    if (scope != null) return scope.solo;
    return getIt.isRegistered<CurrentPartnership>() &&
        getIt<CurrentPartnership>().isSolo;
  }
}
