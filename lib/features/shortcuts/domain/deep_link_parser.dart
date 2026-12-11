import 'app_action.dart';

/// Turns an `oboje://` URL into an [AppAction].
///
/// Supported (the host is the action name):
/// - `oboje://add-item?text=Milk[&list=<listId>]`
/// - `oboje://expense`
/// - `oboje://event`
/// - `oboje://shopping[?list=<listId>]`
///
/// Links carried by push notifications (`notify-partner`):
/// - `oboje://list?id=<listId>`
/// - `oboje://expenses` and `oboje://settle` (the Money tab)
/// - `oboje://calendar[?event=<eventId>]`
/// - `oboje://home` (a thank-you)
///
/// Anything else returns `null`, including the auth callback
/// (`oboje://login-callback/`), which belongs to Supabase and is never
/// touched here.
abstract final class DeepLinkParser {
  static const String scheme = 'oboje';

  static AppAction? parse(Uri uri) {
    if (uri.scheme != scheme) return null;
    // `oboje://add-item` has the action as host; tolerate
    // `oboje:///add-item` too.
    final String name = uri.host.isNotEmpty
        ? uri.host
        : uri.pathSegments.where((String s) => s.isNotEmpty).firstOrNull ?? '';
    switch (name) {
      case 'add-item':
        return AddItemAction(
          text: _param(uri, 'text'),
          listId: _param(uri, 'list'),
        );
      case 'expense':
        return const LogExpenseAction();
      case 'event':
        return const AddEventAction();
      case 'shopping':
        return StartShoppingAction(listId: _param(uri, 'list'));
      case 'list':
        final String? id = _param(uri, 'id');
        return id == null ? null : OpenListAction(id);
      case 'expenses':
      case 'settle':
        return const OpenFinanceAction();
      case 'home':
        return const OpenHomeAction();
      case 'checkin':
        return const OpenCheckinAction();
      case 'receipts':
        return OpenReceiptsAction(transactionId: _param(uri, 'transaction'));
      case 'calendar':
        return OpenCalendarAction(eventId: _param(uri, 'event'));
      default:
        return null;
    }
  }

  static String? _param(Uri uri, String key) {
    final String? value = uri.queryParameters[key]?.trim();
    return value == null || value.isEmpty ? null : value;
  }
}
