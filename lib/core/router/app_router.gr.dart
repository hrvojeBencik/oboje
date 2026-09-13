// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i14;
import 'package:flutter/material.dart' as _i15;
import 'package:twogether_app/features/auth/presentation/screens/email_auth_screen.dart'
    as _i2;
import 'package:twogether_app/features/auth/presentation/screens/welcome_screen.dart'
    as _i13;
import 'package:twogether_app/features/calendar/presentation/screens/calendar_screen.dart'
    as _i1;
import 'package:twogether_app/features/finance/presentation/screens/finance_screen.dart'
    as _i3;
import 'package:twogether_app/features/finance/presentation/screens/fund_detail_screen.dart'
    as _i4;
import 'package:twogether_app/features/home/presentation/screens/home_screen.dart'
    as _i5;
import 'package:twogether_app/features/home/presentation/screens/home_shell_screen.dart'
    as _i6;
import 'package:twogether_app/features/lists/presentation/screens/list_detail_screen.dart'
    as _i7;
import 'package:twogether_app/features/lists/presentation/screens/lists_screen.dart'
    as _i8;
import 'package:twogether_app/features/pairing/presentation/screens/pairing_screen.dart'
    as _i9;
import 'package:twogether_app/features/profile/presentation/screens/profile_setup_screen.dart'
    as _i10;
import 'package:twogether_app/features/settings/presentation/screens/settings_screen.dart'
    as _i11;
import 'package:twogether_app/features/splash/presentation/screens/splash_screen.dart'
    as _i12;

/// generated route for
/// [_i1.CalendarScreen]
class CalendarRoute extends _i14.PageRouteInfo<void> {
  const CalendarRoute({List<_i14.PageRouteInfo>? children})
    : super(CalendarRoute.name, initialChildren: children);

  static const String name = 'CalendarRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i1.CalendarScreen();
    },
  );
}

/// generated route for
/// [_i2.EmailAuthScreen]
class EmailAuthRoute extends _i14.PageRouteInfo<void> {
  const EmailAuthRoute({List<_i14.PageRouteInfo>? children})
    : super(EmailAuthRoute.name, initialChildren: children);

  static const String name = 'EmailAuthRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i2.EmailAuthScreen();
    },
  );
}

/// generated route for
/// [_i3.FinanceScreen]
class FinanceRoute extends _i14.PageRouteInfo<void> {
  const FinanceRoute({List<_i14.PageRouteInfo>? children})
    : super(FinanceRoute.name, initialChildren: children);

  static const String name = 'FinanceRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i3.FinanceScreen();
    },
  );
}

/// generated route for
/// [_i4.FundDetailScreen]
class FundDetailRoute extends _i14.PageRouteInfo<FundDetailRouteArgs> {
  FundDetailRoute({
    _i15.Key? key,
    required String fundId,
    List<_i14.PageRouteInfo>? children,
  }) : super(
         FundDetailRoute.name,
         args: FundDetailRouteArgs(key: key, fundId: fundId),
         initialChildren: children,
       );

  static const String name = 'FundDetailRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<FundDetailRouteArgs>();
      return _i4.FundDetailScreen(key: args.key, fundId: args.fundId);
    },
  );
}

class FundDetailRouteArgs {
  const FundDetailRouteArgs({this.key, required this.fundId});

  final _i15.Key? key;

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
/// [_i5.HomeScreen]
class HomeRoute extends _i14.PageRouteInfo<void> {
  const HomeRoute({List<_i14.PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i5.HomeScreen();
    },
  );
}

/// generated route for
/// [_i6.HomeShellScreen]
class HomeShellRoute extends _i14.PageRouteInfo<void> {
  const HomeShellRoute({List<_i14.PageRouteInfo>? children})
    : super(HomeShellRoute.name, initialChildren: children);

  static const String name = 'HomeShellRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i6.HomeShellScreen();
    },
  );
}

/// generated route for
/// [_i7.ListDetailScreen]
class ListDetailRoute extends _i14.PageRouteInfo<ListDetailRouteArgs> {
  ListDetailRoute({
    _i15.Key? key,
    required String listId,
    List<_i14.PageRouteInfo>? children,
  }) : super(
         ListDetailRoute.name,
         args: ListDetailRouteArgs(key: key, listId: listId),
         initialChildren: children,
       );

  static const String name = 'ListDetailRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ListDetailRouteArgs>();
      return _i7.ListDetailScreen(key: args.key, listId: args.listId);
    },
  );
}

class ListDetailRouteArgs {
  const ListDetailRouteArgs({this.key, required this.listId});

  final _i15.Key? key;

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
/// [_i8.ListsScreen]
class ListsRoute extends _i14.PageRouteInfo<void> {
  const ListsRoute({List<_i14.PageRouteInfo>? children})
    : super(ListsRoute.name, initialChildren: children);

  static const String name = 'ListsRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i8.ListsScreen();
    },
  );
}

/// generated route for
/// [_i9.PairingScreen]
class PairingRoute extends _i14.PageRouteInfo<void> {
  const PairingRoute({List<_i14.PageRouteInfo>? children})
    : super(PairingRoute.name, initialChildren: children);

  static const String name = 'PairingRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i9.PairingScreen();
    },
  );
}

/// generated route for
/// [_i10.ProfileSetupScreen]
class ProfileSetupRoute extends _i14.PageRouteInfo<void> {
  const ProfileSetupRoute({List<_i14.PageRouteInfo>? children})
    : super(ProfileSetupRoute.name, initialChildren: children);

  static const String name = 'ProfileSetupRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i10.ProfileSetupScreen();
    },
  );
}

/// generated route for
/// [_i11.SettingsScreen]
class SettingsRoute extends _i14.PageRouteInfo<void> {
  const SettingsRoute({List<_i14.PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i11.SettingsScreen();
    },
  );
}

/// generated route for
/// [_i12.SplashScreen]
class SplashRoute extends _i14.PageRouteInfo<void> {
  const SplashRoute({List<_i14.PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i12.SplashScreen();
    },
  );
}

/// generated route for
/// [_i13.WelcomeScreen]
class WelcomeRoute extends _i14.PageRouteInfo<void> {
  const WelcomeRoute({List<_i14.PageRouteInfo>? children})
    : super(WelcomeRoute.name, initialChildren: children);

  static const String name = 'WelcomeRoute';

  static _i14.PageInfo page = _i14.PageInfo(
    name,
    builder: (data) {
      return const _i13.WelcomeScreen();
    },
  );
}
