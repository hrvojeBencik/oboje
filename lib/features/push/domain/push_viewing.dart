import '../../shortcuts/domain/app_action.dart';
import '../../shortcuts/domain/deep_link_parser.dart';

/// What the user is looking at right now, in router-independent terms.
class ScreenContext {
  const ScreenContext({this.tab, this.listId, this.eventId});

  /// The active tab (0 Home, 1 Lists, 2 Money, 3 Calendar) while the home
  /// shell is the top screen, otherwise `null`.
  final int? tab;

  /// The list whose detail or shopping screen is on top.
  final String? listId;

  /// The event whose detail screen is on top.
  final String? eventId;

  static const int homeTab = 0;
  static const int financeTab = 2;
  static const int calendarTab = 3;
}

/// Whether [link] points at what [screen] already shows, so a foreground
/// notification about it needs no toast.
bool linkIsOnScreen(String link, ScreenContext screen) {
  final Uri? uri = Uri.tryParse(link);
  final AppAction? action = uri == null ? null : DeepLinkParser.parse(uri);
  return switch (action) {
    OpenListAction(:final String listId) => screen.listId == listId,
    OpenHomeAction() => screen.tab == ScreenContext.homeTab,
    OpenFinanceAction() => screen.tab == ScreenContext.financeTab,
    OpenCalendarAction(:final String? eventId) =>
      eventId == null
          ? screen.tab == ScreenContext.calendarTab
          : screen.eventId == eventId,
    _ => false,
  };
}
