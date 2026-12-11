// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i24;
import 'package:collection/collection.dart' as _i28;
import 'package:flutter/material.dart' as _i25;
import 'package:oboje_app/features/auth/presentation/screens/email_auth_screen.dart'
    as _i3;
import 'package:oboje_app/features/auth/presentation/screens/welcome_screen.dart'
    as _i22;
import 'package:oboje_app/features/calendar/presentation/screens/calendar_screen.dart'
    as _i1;
import 'package:oboje_app/features/calendar/presentation/screens/event_detail_screen.dart'
    as _i4;
import 'package:oboje_app/features/checkin/presentation/screens/weekly_checkin_screen.dart'
    as _i21;
import 'package:oboje_app/features/finance/presentation/screens/categories_screen.dart'
    as _i2;
import 'package:oboje_app/features/finance/presentation/screens/finance_screen.dart'
    as _i5;
import 'package:oboje_app/features/finance/presentation/screens/fund_detail_screen.dart'
    as _i6;
import 'package:oboje_app/features/finance/presentation/screens/recurring_screen.dart'
    as _i16;
import 'package:oboje_app/features/finance/presentation/screens/spending_overview_screen.dart'
    as _i19;
import 'package:oboje_app/features/home/presentation/screens/home_screen.dart'
    as _i7;
import 'package:oboje_app/features/home/presentation/screens/home_shell_screen.dart'
    as _i8;
import 'package:oboje_app/features/lists/presentation/screens/list_detail_screen.dart'
    as _i9;
import 'package:oboje_app/features/lists/presentation/screens/lists_screen.dart'
    as _i10;
import 'package:oboje_app/features/lists/presentation/screens/shopping_mode_screen.dart'
    as _i18;
import 'package:oboje_app/features/onboarding/presentation/screens/onboarding_screen.dart'
    as _i11;
import 'package:oboje_app/features/pairing/presentation/screens/pairing_screen.dart'
    as _i12;
import 'package:oboje_app/features/profile/presentation/screens/profile_setup_screen.dart'
    as _i13;
import 'package:oboje_app/features/recap/domain/month_recap.dart' as _i26;
import 'package:oboje_app/features/recap/presentation/screens/recap_screen.dart'
    as _i14;
import 'package:oboje_app/features/receipts/presentation/screens/receipts_screen.dart'
    as _i15;
import 'package:oboje_app/features/settings/presentation/screens/settings_screen.dart'
    as _i17;
import 'package:oboje_app/features/splash/presentation/screens/splash_screen.dart'
    as _i20;
import 'package:oboje_app/features/whats_new/domain/entities/whats_new_release.dart'
    as _i27;
import 'package:oboje_app/features/whats_new/presentation/screens/whats_new_screen.dart'
    as _i23;

/// generated route for
/// [_i1.CalendarScreen]
class CalendarRoute extends _i24.PageRouteInfo<void> {
  const CalendarRoute({List<_i24.PageRouteInfo>? children})
    : super(CalendarRoute.name, initialChildren: children);

  static const String name = 'CalendarRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      return const _i1.CalendarScreen();
    },
  );
}

/// generated route for
/// [_i2.CategoriesScreen]
class CategoriesRoute extends _i24.PageRouteInfo<void> {
  const CategoriesRoute({List<_i24.PageRouteInfo>? children})
    : super(CategoriesRoute.name, initialChildren: children);

  static const String name = 'CategoriesRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      return const _i2.CategoriesScreen();
    },
  );
}

/// generated route for
/// [_i3.EmailAuthScreen]
class EmailAuthRoute extends _i24.PageRouteInfo<void> {
  const EmailAuthRoute({List<_i24.PageRouteInfo>? children})
    : super(EmailAuthRoute.name, initialChildren: children);

  static const String name = 'EmailAuthRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      return const _i3.EmailAuthScreen();
    },
  );
}

/// generated route for
/// [_i4.EventDetailScreen]
class EventDetailRoute extends _i24.PageRouteInfo<EventDetailRouteArgs> {
  EventDetailRoute({
    _i25.Key? key,
    required String eventId,
    List<_i24.PageRouteInfo>? children,
  }) : super(
         EventDetailRoute.name,
         args: EventDetailRouteArgs(key: key, eventId: eventId),
         initialChildren: children,
       );

  static const String name = 'EventDetailRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EventDetailRouteArgs>();
      return _i4.EventDetailScreen(key: args.key, eventId: args.eventId);
    },
  );
}

class EventDetailRouteArgs {
  const EventDetailRouteArgs({this.key, required this.eventId});

  final _i25.Key? key;

  final String eventId;

  @override
  String toString() {
    return 'EventDetailRouteArgs{key: $key, eventId: $eventId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EventDetailRouteArgs) return false;
    return key == other.key && eventId == other.eventId;
  }

  @override
  int get hashCode => key.hashCode ^ eventId.hashCode;
}

/// generated route for
/// [_i5.FinanceScreen]
class FinanceRoute extends _i24.PageRouteInfo<void> {
  const FinanceRoute({List<_i24.PageRouteInfo>? children})
    : super(FinanceRoute.name, initialChildren: children);

  static const String name = 'FinanceRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      return const _i5.FinanceScreen();
    },
  );
}

/// generated route for
/// [_i6.FundDetailScreen]
class FundDetailRoute extends _i24.PageRouteInfo<FundDetailRouteArgs> {
  FundDetailRoute({
    _i25.Key? key,
    required String fundId,
    List<_i24.PageRouteInfo>? children,
  }) : super(
         FundDetailRoute.name,
         args: FundDetailRouteArgs(key: key, fundId: fundId),
         initialChildren: children,
       );

  static const String name = 'FundDetailRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<FundDetailRouteArgs>();
      return _i6.FundDetailScreen(key: args.key, fundId: args.fundId);
    },
  );
}

class FundDetailRouteArgs {
  const FundDetailRouteArgs({this.key, required this.fundId});

  final _i25.Key? key;

  final String fundId;

  @override
  String toString() {
    return 'FundDetailRouteArgs{key: $key, fundId: $fundId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! FundDetailRouteArgs) return false;
    return key == other.key && fundId == other.fundId;
  }

  @override
  int get hashCode => key.hashCode ^ fundId.hashCode;
}

/// generated route for
/// [_i7.HomeScreen]
class HomeRoute extends _i24.PageRouteInfo<void> {
  const HomeRoute({List<_i24.PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      return const _i7.HomeScreen();
    },
  );
}

/// generated route for
/// [_i8.HomeShellScreen]
class HomeShellRoute extends _i24.PageRouteInfo<void> {
  const HomeShellRoute({List<_i24.PageRouteInfo>? children})
    : super(HomeShellRoute.name, initialChildren: children);

  static const String name = 'HomeShellRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      return const _i8.HomeShellScreen();
    },
  );
}

/// generated route for
/// [_i9.ListDetailScreen]
class ListDetailRoute extends _i24.PageRouteInfo<ListDetailRouteArgs> {
  ListDetailRoute({
    _i25.Key? key,
    required String listId,
    List<_i24.PageRouteInfo>? children,
  }) : super(
         ListDetailRoute.name,
         args: ListDetailRouteArgs(key: key, listId: listId),
         initialChildren: children,
       );

  static const String name = 'ListDetailRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ListDetailRouteArgs>();
      return _i9.ListDetailScreen(key: args.key, listId: args.listId);
    },
  );
}

class ListDetailRouteArgs {
  const ListDetailRouteArgs({this.key, required this.listId});

  final _i25.Key? key;

  final String listId;

  @override
  String toString() {
    return 'ListDetailRouteArgs{key: $key, listId: $listId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ListDetailRouteArgs) return false;
    return key == other.key && listId == other.listId;
  }

  @override
  int get hashCode => key.hashCode ^ listId.hashCode;
}

/// generated route for
/// [_i10.ListsScreen]
class ListsRoute extends _i24.PageRouteInfo<void> {
  const ListsRoute({List<_i24.PageRouteInfo>? children})
    : super(ListsRoute.name, initialChildren: children);

  static const String name = 'ListsRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      return const _i10.ListsScreen();
    },
  );
}

/// generated route for
/// [_i11.OnboardingScreen]
class OnboardingRoute extends _i24.PageRouteInfo<void> {
  const OnboardingRoute({List<_i24.PageRouteInfo>? children})
    : super(OnboardingRoute.name, initialChildren: children);

  static const String name = 'OnboardingRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      return const _i11.OnboardingScreen();
    },
  );
}

/// generated route for
/// [_i12.PairingScreen]
class PairingRoute extends _i24.PageRouteInfo<PairingRouteArgs> {
  PairingRoute({
    _i25.Key? key,
    bool firstRun = false,
    List<_i24.PageRouteInfo>? children,
  }) : super(
         PairingRoute.name,
         args: PairingRouteArgs(key: key, firstRun: firstRun),
         initialChildren: children,
       );

  static const String name = 'PairingRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PairingRouteArgs>(
        orElse: () => const PairingRouteArgs(),
      );
      return _i12.PairingScreen(key: args.key, firstRun: args.firstRun);
    },
  );
}

class PairingRouteArgs {
  const PairingRouteArgs({this.key, this.firstRun = false});

  final _i25.Key? key;

  final bool firstRun;

  @override
  String toString() {
    return 'PairingRouteArgs{key: $key, firstRun: $firstRun}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PairingRouteArgs) return false;
    return key == other.key && firstRun == other.firstRun;
  }

  @override
  int get hashCode => key.hashCode ^ firstRun.hashCode;
}

/// generated route for
/// [_i13.ProfileSetupScreen]
class ProfileSetupRoute extends _i24.PageRouteInfo<void> {
  const ProfileSetupRoute({List<_i24.PageRouteInfo>? children})
    : super(ProfileSetupRoute.name, initialChildren: children);

  static const String name = 'ProfileSetupRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      return const _i13.ProfileSetupScreen();
    },
  );
}

/// generated route for
/// [_i14.RecapScreen]
class RecapRoute extends _i24.PageRouteInfo<RecapRouteArgs> {
  RecapRoute({
    _i25.Key? key,
    required _i26.MonthRecap recap,
    required String currency,
    List<_i24.PageRouteInfo>? children,
  }) : super(
         RecapRoute.name,
         args: RecapRouteArgs(key: key, recap: recap, currency: currency),
         initialChildren: children,
       );

  static const String name = 'RecapRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<RecapRouteArgs>();
      return _i14.RecapScreen(
        key: args.key,
        recap: args.recap,
        currency: args.currency,
      );
    },
  );
}

class RecapRouteArgs {
  const RecapRouteArgs({this.key, required this.recap, required this.currency});

  final _i25.Key? key;

  final _i26.MonthRecap recap;

  final String currency;

  @override
  String toString() {
    return 'RecapRouteArgs{key: $key, recap: $recap, currency: $currency}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! RecapRouteArgs) return false;
    return key == other.key &&
        recap == other.recap &&
        currency == other.currency;
  }

  @override
  int get hashCode => key.hashCode ^ recap.hashCode ^ currency.hashCode;
}

/// generated route for
/// [_i15.ReceiptsScreen]
class ReceiptsRoute extends _i24.PageRouteInfo<ReceiptsRouteArgs> {
  ReceiptsRoute({
    _i25.Key? key,
    String source = 'money',
    String? initialTransactionId,
    List<_i24.PageRouteInfo>? children,
  }) : super(
         ReceiptsRoute.name,
         args: ReceiptsRouteArgs(
           key: key,
           source: source,
           initialTransactionId: initialTransactionId,
         ),
         initialChildren: children,
       );

  static const String name = 'ReceiptsRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ReceiptsRouteArgs>(
        orElse: () => const ReceiptsRouteArgs(),
      );
      return _i15.ReceiptsScreen(
        key: args.key,
        source: args.source,
        initialTransactionId: args.initialTransactionId,
      );
    },
  );
}

class ReceiptsRouteArgs {
  const ReceiptsRouteArgs({
    this.key,
    this.source = 'money',
    this.initialTransactionId,
  });

  final _i25.Key? key;

  final String source;

  final String? initialTransactionId;

  @override
  String toString() {
    return 'ReceiptsRouteArgs{key: $key, source: $source, initialTransactionId: $initialTransactionId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ReceiptsRouteArgs) return false;
    return key == other.key &&
        source == other.source &&
        initialTransactionId == other.initialTransactionId;
  }

  @override
  int get hashCode =>
      key.hashCode ^ source.hashCode ^ initialTransactionId.hashCode;
}

/// generated route for
/// [_i16.RecurringScreen]
class RecurringRoute extends _i24.PageRouteInfo<void> {
  const RecurringRoute({List<_i24.PageRouteInfo>? children})
    : super(RecurringRoute.name, initialChildren: children);

  static const String name = 'RecurringRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      return const _i16.RecurringScreen();
    },
  );
}

/// generated route for
/// [_i17.SettingsScreen]
class SettingsRoute extends _i24.PageRouteInfo<void> {
  const SettingsRoute({List<_i24.PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      return const _i17.SettingsScreen();
    },
  );
}

/// generated route for
/// [_i18.ShoppingModeScreen]
class ShoppingModeRoute extends _i24.PageRouteInfo<ShoppingModeRouteArgs> {
  ShoppingModeRoute({
    _i25.Key? key,
    required String listId,
    List<_i24.PageRouteInfo>? children,
  }) : super(
         ShoppingModeRoute.name,
         args: ShoppingModeRouteArgs(key: key, listId: listId),
         initialChildren: children,
       );

  static const String name = 'ShoppingModeRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ShoppingModeRouteArgs>();
      return _i18.ShoppingModeScreen(key: args.key, listId: args.listId);
    },
  );
}

class ShoppingModeRouteArgs {
  const ShoppingModeRouteArgs({this.key, required this.listId});

  final _i25.Key? key;

  final String listId;

  @override
  String toString() {
    return 'ShoppingModeRouteArgs{key: $key, listId: $listId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ShoppingModeRouteArgs) return false;
    return key == other.key && listId == other.listId;
  }

  @override
  int get hashCode => key.hashCode ^ listId.hashCode;
}

/// generated route for
/// [_i19.SpendingOverviewScreen]
class SpendingOverviewRoute
    extends _i24.PageRouteInfo<SpendingOverviewRouteArgs> {
  SpendingOverviewRoute({
    _i25.Key? key,
    DateTime? initialMonth,
    List<_i24.PageRouteInfo>? children,
  }) : super(
         SpendingOverviewRoute.name,
         args: SpendingOverviewRouteArgs(key: key, initialMonth: initialMonth),
         initialChildren: children,
       );

  static const String name = 'SpendingOverviewRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SpendingOverviewRouteArgs>(
        orElse: () => const SpendingOverviewRouteArgs(),
      );
      return _i19.SpendingOverviewScreen(
        key: args.key,
        initialMonth: args.initialMonth,
      );
    },
  );
}

class SpendingOverviewRouteArgs {
  const SpendingOverviewRouteArgs({this.key, this.initialMonth});

  final _i25.Key? key;

  final DateTime? initialMonth;

  @override
  String toString() {
    return 'SpendingOverviewRouteArgs{key: $key, initialMonth: $initialMonth}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SpendingOverviewRouteArgs) return false;
    return key == other.key && initialMonth == other.initialMonth;
  }

  @override
  int get hashCode => key.hashCode ^ initialMonth.hashCode;
}

/// generated route for
/// [_i20.SplashScreen]
class SplashRoute extends _i24.PageRouteInfo<void> {
  const SplashRoute({List<_i24.PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      return const _i20.SplashScreen();
    },
  );
}

/// generated route for
/// [_i21.WeeklyCheckinScreen]
class WeeklyCheckinRoute extends _i24.PageRouteInfo<void> {
  const WeeklyCheckinRoute({List<_i24.PageRouteInfo>? children})
    : super(WeeklyCheckinRoute.name, initialChildren: children);

  static const String name = 'WeeklyCheckinRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      return const _i21.WeeklyCheckinScreen();
    },
  );
}

/// generated route for
/// [_i22.WelcomeScreen]
class WelcomeRoute extends _i24.PageRouteInfo<void> {
  const WelcomeRoute({List<_i24.PageRouteInfo>? children})
    : super(WelcomeRoute.name, initialChildren: children);

  static const String name = 'WelcomeRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      return const _i22.WelcomeScreen();
    },
  );
}

/// generated route for
/// [_i23.WhatsNewScreen]
class WhatsNewRoute extends _i24.PageRouteInfo<WhatsNewRouteArgs> {
  WhatsNewRoute({
    _i25.Key? key,
    List<_i27.WhatsNewRelease>? releases,
    List<_i24.PageRouteInfo>? children,
  }) : super(
         WhatsNewRoute.name,
         args: WhatsNewRouteArgs(key: key, releases: releases),
         initialChildren: children,
       );

  static const String name = 'WhatsNewRoute';

  static _i24.PageInfo page = _i24.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<WhatsNewRouteArgs>(
        orElse: () => const WhatsNewRouteArgs(),
      );
      return _i23.WhatsNewScreen(key: args.key, releases: args.releases);
    },
  );
}

class WhatsNewRouteArgs {
  const WhatsNewRouteArgs({this.key, this.releases});

  final _i25.Key? key;

  final List<_i27.WhatsNewRelease>? releases;

  @override
  String toString() {
    return 'WhatsNewRouteArgs{key: $key, releases: $releases}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! WhatsNewRouteArgs) return false;
    return key == other.key &&
        const _i28.ListEquality<_i27.WhatsNewRelease>().equals(
          releases,
          other.releases,
        );
  }

  @override
  int get hashCode =>
      key.hashCode ^
      const _i28.ListEquality<_i27.WhatsNewRelease>().hash(releases);
}
