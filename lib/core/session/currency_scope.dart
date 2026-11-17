import 'package:flutter/widgets.dart';

import '../di/injection.dart';
import 'current_partnership.dart';

/// Rebuilds everything that reads [BuildContext.partnershipCurrency] when
/// the partnership's currency changes (by either partner), without a
/// restart. Placed once above the router in `app.dart`.
class CurrencyScope extends StatelessWidget {
  const CurrencyScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final CurrentPartnership current = getIt<CurrentPartnership>();
    return ValueListenableBuilder<String?>(
      valueListenable: current.currencyListenable,
      builder: (BuildContext context, String? currency, Widget? child) =>
          _CurrencyInherited(currency: currency ?? 'EUR', child: child!),
      child: child,
    );
  }
}

class _CurrencyInherited extends InheritedWidget {
  const _CurrencyInherited({required this.currency, required super.child});

  final String currency;

  @override
  bool updateShouldNotify(_CurrencyInherited old) => currency != old.currency;
}

extension PartnershipCurrencyContext on BuildContext {
  /// The partnership's currency code (`EUR` when there is none yet).
  /// Depends on [CurrencyScope], so the caller rebuilds on a change; without
  /// a scope (plain widget tests) it reads the current value once.
  String get partnershipCurrency {
    final _CurrencyInherited? scope =
        dependOnInheritedWidgetOfExactType<_CurrencyInherited>();
    return scope?.currency ?? getIt<CurrentPartnership>().currency ?? 'EUR';
  }
}
