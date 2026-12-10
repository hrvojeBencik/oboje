import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../../../core/plus/plus_access.dart';
import '../../../core/plus/plus_feature.dart';
import '../../../core/plus/purchase_service.dart';
import '../../../shared/widgets/app_bottom_sheet.dart';
import 'bloc/paywall_cubit.dart';
import 'widgets/plus_paywall_sheet.dart';
import '../../../core/analytics/analytics.dart';

/// Opens the paywall as a full-height sheet. [feature] is the one that
/// triggered it (listed first and highlighted); null for a general open
/// such as the Settings row. [purchaseService] defaults to the registered
/// one; the debug screen passes a fake.
Future<void> showPlusPaywall(
  BuildContext context, {
  PlusFeature? feature,
  PurchaseService? purchaseService,
}) {
  final PaywallCubit cubit = PaywallCubit(
    purchaseService ?? getIt<PurchaseService>(),
    feature: feature,
  );
  Analytics.track(
    AnalyticsEvent.paywallViewed,
    props: <String, Object?>{'feature': feature?.name ?? 'none'},
  );
  unawaited(cubit.load());
  return showAppModalSheet<void>(
    context,
    useSafeArea: true,
    builder: (BuildContext sheetContext) => BlocProvider<PaywallCubit>.value(
      value: cubit,
      child: PlusPaywallSheet(feature: feature),
    ),
  ).whenComplete(() => unawaited(cubit.close()));
}

/// The one way a gated tap is handled: returns true when [feature] is
/// available (go ahead), otherwise opens the paywall with [feature]
/// highlighted and returns false. [access] defaults to the registered
/// `PlusAccess`.
Future<bool> requirePlus(
  BuildContext context,
  PlusFeature feature, {
  PlusAccess? access,
  PurchaseService? purchaseService,
}) async {
  if ((access ?? getIt<PlusAccess>()).allows(feature)) return true;
  await showPlusPaywall(
    context,
    feature: feature,
    purchaseService: purchaseService,
  );
  return false;
}
