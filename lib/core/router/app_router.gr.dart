// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i13;
import 'package:flutter/material.dart' as _i14;
import 'package:twogether_app/features/auth/presentation/screens/email_auth_screen.dart'
    as _i2;
import 'package:twogether_app/features/auth/presentation/screens/welcome_screen.dart'
    as _i12;
import 'package:twogether_app/features/calendar/presentation/screens/calendar_screen.dart'
    as _i1;
import 'package:twogether_app/features/finance/presentation/screens/finance_screen.dart'
    as _i3;
import 'package:twogether_app/features/home/presentation/screens/home_screen.dart'
    as _i4;
import 'package:twogether_app/features/home/presentation/screens/home_shell_screen.dart'
    as _i5;
import 'package:twogether_app/features/lists/presentation/screens/list_detail_screen.dart'
    as _i6;
import 'package:twogether_app/features/lists/presentation/screens/lists_screen.dart'
    as _i7;
import 'package:twogether_app/features/pairing/presentation/screens/pairing_screen.dart'
    as _i8;
import 'package:twogether_app/features/profile/presentation/screens/profile_setup_screen.dart'
    as _i9;
import 'package:twogether_app/features/settings/presentation/screens/settings_screen.dart'
    as _i10;
import 'package:twogether_app/features/splash/presentation/screens/splash_screen.dart'
    as _i11;

/// generated route for
/// [_i1.CalendarScreen]
class CalendarRoute extends _i13.PageRouteInfo<void> {
  const CalendarRoute({List<_i13.PageRouteInfo>? children})
    : super(CalendarRoute.name, initialChildren: children);

  static const String name = 'CalendarRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i1.CalendarScreen();
    },
  );
}

/// generated route for
/// [_i2.EmailAuthScreen]
class EmailAuthRoute extends _i13.PageRouteInfo<void> {
  const EmailAuthRoute({List<_i13.PageRouteInfo>? children})
    : super(EmailAuthRoute.name, initialChildren: children);

  static const String name = 'EmailAuthRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i2.EmailAuthScreen();
    },
  );
}

/// generated route for
/// [_i3.FinanceScreen]
class FinanceRoute extends _i13.PageRouteInfo<void> {
  const FinanceRoute({List<_i13.PageRouteInfo>? children})
    : super(FinanceRoute.name, initialChildren: children);

  static const String name = 'FinanceRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i3.FinanceScreen();
    },
  );
}

/// generated route for
/// [_i4.HomeScreen]
class HomeRoute extends _i13.PageRouteInfo<void> {
  const HomeRoute({List<_i13.PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i4.HomeScreen();
    },
  );
}

/// generated route for
/// [_i5.HomeShellScreen]
class HomeShellRoute extends _i13.PageRouteInfo<void> {
  const HomeShellRoute({List<_i13.PageRouteInfo>? children})
    : super(HomeShellRoute.name, initialChildren: children);

  static const String name = 'HomeShellRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i5.HomeShellScreen();
    },
  );
}

/// generated route for
/// [_i6.ListDetailScreen]
class ListDetailRoute extends _i13.PageRouteInfo<ListDetailRouteArgs> {
  ListDetailRoute({
    _i14.Key? key,
    required String listId,
    List<_i13.PageRouteInfo>? children,
  }) : super(
         ListDetailRoute.name,
         args: ListDetailRouteArgs(key: key, listId: listId),
         initialChildren: children,
       );

  static const String name = 'ListDetailRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ListDetailRouteArgs>();
      return _i6.ListDetailScreen(key: args.key, listId: args.listId);
    },
  );
}

class ListDetailRouteArgs {
  const ListDetailRouteArgs({this.key, required this.listId});

  final _i14.Key? key;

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
/// [_i7.ListsScreen]
class ListsRoute extends _i13.PageRouteInfo<void> {
  const ListsRoute({List<_i13.PageRouteInfo>? children})
    : super(ListsRoute.name, initialChildren: children);

  static const String name = 'ListsRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i7.ListsScreen();
    },
  );
}

/// generated route for
/// [_i8.PairingScreen]
class PairingRoute extends _i13.PageRouteInfo<void> {
  const PairingRoute({List<_i13.PageRouteInfo>? children})
    : super(PairingRoute.name, initialChildren: children);

  static const String name = 'PairingRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i8.PairingScreen();
    },
  );
}

/// generated route for
/// [_i9.ProfileSetupScreen]
class ProfileSetupRoute extends _i13.PageRouteInfo<void> {
  const ProfileSetupRoute({List<_i13.PageRouteInfo>? children})
    : super(ProfileSetupRoute.name, initialChildren: children);

  static const String name = 'ProfileSetupRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i9.ProfileSetupScreen();
    },
  );
}

/// generated route for
/// [_i10.SettingsScreen]
class SettingsRoute extends _i13.PageRouteInfo<void> {
  const SettingsRoute({List<_i13.PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i10.SettingsScreen();
    },
  );
}

/// generated route for
/// [_i11.SplashScreen]
class SplashRoute extends _i13.PageRouteInfo<void> {
  const SplashRoute({List<_i13.PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i11.SplashScreen();
    },
  );
}

/// generated route for
/// [_i12.WelcomeScreen]
class WelcomeRoute extends _i13.PageRouteInfo<void> {
  const WelcomeRoute({List<_i13.PageRouteInfo>? children})
    : super(WelcomeRoute.name, initialChildren: children);

  static const String name = 'WelcomeRoute';

  static _i13.PageInfo page = _i13.PageInfo(
    name,
    builder: (data) {
      return const _i12.WelcomeScreen();
    },
  );
}
