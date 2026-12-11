import '../../../core/analytics/analytics.dart';
import 'app_action.dart';

/// Records [AnalyticsEvent.appActionUsed] for [action] arriving from
/// [source] (`quick_action`, `link`, `notification`). Names are spelled out
/// rather than taken from `runtimeType`, which release builds obfuscate.
void trackAppAction(AppAction action, {required String source}) {
  Analytics.track(
    AnalyticsEvent.appActionUsed,
    props: <String, Object?>{'source': source, 'action': _name(action)},
  );
}

String _name(AppAction action) => switch (action) {
  AddItemAction() => 'add_item',
  LogExpenseAction() => 'log_expense',
  AddEventAction() => 'add_event',
  StartShoppingAction() => 'start_shopping',
  OpenListAction() => 'open_list',
  OpenHomeAction() => 'open_home',
  OpenFinanceAction() => 'open_finance',
  OpenCalendarAction() => 'open_calendar',
  OpenCheckinAction() => 'open_checkin',
  OpenReceiptsAction() => 'open_receipts',
};
