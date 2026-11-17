import 'package:injectable/injectable.dart';
import 'package:quick_actions/quick_actions.dart';

/// One home screen shortcut, platform-neutral.
class QuickActionItem {
  const QuickActionItem({
    required this.type,
    required this.title,
    required this.icon,
  });

  final String type;
  final String title;

  /// iOS: template image name in `Assets.xcassets`; Android: drawable name.
  final String icon;

  @override
  bool operator ==(Object other) =>
      other is QuickActionItem &&
      other.type == type &&
      other.title == title &&
      other.icon == icon;

  @override
  int get hashCode => Object.hash(type, title, icon);
}

/// The `quick_actions` plugin behind an interface so tests never reach the
/// platform.
abstract class QuickActionsGateway {
  /// Registers [onAction], called with the shortcut's type when one is
  /// tapped, including the one that launched the app (cold start).
  Future<void> initialize(void Function(String type) onAction);

  Future<void> setItems(List<QuickActionItem> items);

  Future<void> clear();
}

@LazySingleton(as: QuickActionsGateway)
class PluginQuickActionsGateway implements QuickActionsGateway {
  final QuickActions _plugin = const QuickActions();

  @override
  Future<void> initialize(void Function(String type) onAction) =>
      _plugin.initialize(onAction);

  @override
  Future<void> setItems(List<QuickActionItem> items) =>
      _plugin.setShortcutItems(<ShortcutItem>[
        for (final QuickActionItem item in items)
          ShortcutItem(
            type: item.type,
            localizedTitle: item.title,
            icon: item.icon,
          ),
      ]);

  @override
  Future<void> clear() => _plugin.clearShortcutItems();
}
