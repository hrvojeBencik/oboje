import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/root_navigator.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../../shortcuts/domain/app_action_dispatcher.dart';
import '../../shortcuts/domain/deep_link_parser.dart';
import '../domain/push_message.dart';
import '../domain/push_ui.dart';
import '../domain/push_viewing.dart';

/// [PushUi] on the real app: reads the current screen from [AppRouter] and
/// shows the toast as a SnackBar through [RootNavigator]'s overlay context.
@LazySingleton(as: PushUi)
class RootPushUi implements PushUi {
  RootPushUi(this._rootNavigator, this._router, this._dispatcher);

  final RootNavigator _rootNavigator;
  final AppRouter _router;
  final AppActionDispatcher _dispatcher;

  ScreenContext _screen() {
    final RouteData<dynamic> current = _router.current;
    final Object? args = current.args;
    switch (current.name) {
      case HomeShellRoute.name:
        return ScreenContext(
          tab: _router
              .innerRouterOf<TabsRouter>(HomeShellRoute.name)
              ?.activeIndex,
        );
      case ListDetailRoute.name:
        return ScreenContext(
          listId: args is ListDetailRouteArgs ? args.listId : null,
        );
      case ShoppingModeRoute.name:
        return ScreenContext(
          listId: args is ShoppingModeRouteArgs ? args.listId : null,
        );
      case EventDetailRoute.name:
        return ScreenContext(
          eventId: args is EventDetailRouteArgs ? args.eventId : null,
        );
      default:
        return const ScreenContext();
    }
  }

  @override
  bool isViewing(String link) => linkIsOnScreen(link, _screen());

  @override
  void showToast(PushMessage message) {
    final BuildContext? context = _rootNavigator.overlayContext;
    if (context == null) return;
    final String? link = message.link;
    final Uri? uri = link == null ? null : Uri.tryParse(link);
    final action = uri == null ? null : DeepLinkParser.parse(uri);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: AppSnackBarContent(message: message.body),
          action: action == null
              ? null
              : SnackBarAction(
                  label: AppLocalizations.of(context).pushToastOpen,
                  onPressed: () => unawaited(_dispatcher.dispatch(action)),
                ),
        ),
      );
  }
}
