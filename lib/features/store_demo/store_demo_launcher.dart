import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/di/injection.dart';
import '../../core/plus/debug_purchase_service.dart';
import '../../core/plus/plus_access.dart';
import '../../core/router/app_router.dart';
import '../../core/router/root_navigator.dart';
import '../finance/presentation/bloc/add_transaction_prefill.dart';
import '../finance/presentation/widgets/add_transaction_sheet.dart';
import '../lists/domain/list_templates.dart';
import '../lists/presentation/bloc/lists_cubit.dart';
import '../lists/presentation/widgets/new_list_sheet.dart';
import '../plus/presentation/plus_gate.dart';
import '../session/presentation/bloc/session_cubit.dart';
import '../session/presentation/bloc/session_state.dart';
import 'store_demo_ids.dart';
import 'store_demo_screen.dart';

/// Opens [screen] once the session is ready and the first screen has had
/// [settle] to appear, so the capture never races the start-up.
Future<void> launchStoreDemoScreen(
  StoreDemoScreen screen, {
  Duration settle = const Duration(seconds: 2),
}) async {
  final SessionCubit session = getIt<SessionCubit>();
  if (session.state is! SessionReady) {
    await session.stream.firstWhere((SessionState s) => s is SessionReady);
  }
  await Future<void>.delayed(settle);
  await getIt<AppRouter>().replaceAll(screen.routes);
  if (!screen.opensExpenseSheet &&
      !screen.opensPaywall &&
      !screen.opensNewListSheet) {
    return;
  }
  await Future<void>.delayed(const Duration(milliseconds: 900));
  final BuildContext? context = getIt<RootNavigator>().overlayContext;
  if (context == null || !context.mounted) return;
  if (screen.opensNewListSheet) {
    unawaited(
      showNewListSheet(
        context,
        cubit: getIt<ListsCubit>(),
        initialTemplate: ListTemplate.tripPacking,
      ),
    );
    return;
  }
  if (screen.opensPaywall) {
    // The demo's fixed prices (debug builds only, as the demo itself).
    unawaited(
      showPlusPaywall(
        context,
        purchaseService: DebugPurchaseService(getIt<PlusAccess>()),
      ),
    );
    return;
  }
  unawaited(
    showAddTransactionSheet(
      context,
      prefill: const AddTransactionPrefill(
        amountMinor: 4280,
        categoryId: StoreDemoIds.catGroceries,
      ),
    ),
  );
}
