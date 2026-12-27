import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/di/injection.dart';
import '../../../core/router/app_router.dart';
import '../../../core/session/current_partnership.dart';

/// What a guest was doing when an account became necessary.
enum GuestAccountSource { invite, plus, settings }

/// Whether the app is used without an account right now. `false` when nothing
/// is registered (plain widget tests).
bool get isGuestSpace =>
    getIt.isRegistered<CurrentPartnership>() &&
    getIt<CurrentPartnership>().isGuest;

/// Opens the screen where a guest creates an account or signs in.
Future<void> openGuestAccount(GuestAccountSource source) async {
  Analytics.track(
    AnalyticsEvent.guestAccountPrompted,
    props: <String, Object?>{'source': source.name},
  );
  await getIt<AppRouter>().push(GuestAccountRoute(source: source));
}

/// Opens the invite screen; a guest needs an account first, and gets the
/// invite step right after creating it.
void openInvite(BuildContext context) {
  if (isGuestSpace) {
    unawaited(openGuestAccount(GuestAccountSource.invite));
  } else {
    unawaited(context.router.push(PairingRoute()));
  }
}
