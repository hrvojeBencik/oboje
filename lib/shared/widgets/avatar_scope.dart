import 'package:flutter/widgets.dart';

/// The profile photos of the two people on screen. [mine] is the signed-in
/// user's, [partner] the partner's; `null` when that person has none.
abstract interface class AvatarImages implements Listenable {
  ImageProvider? get mine;
  ImageProvider? get partner;
}

/// Gives every `AppAvatar` below it the photos of [images], so an avatar
/// in the `me` or `partner` tone shows the right face wherever it sits and
/// updates the moment a photo changes. Placed once above the router in
/// `app.dart`; without one (plain widget tests) avatars show initials.
class AvatarScope extends InheritedNotifier<AvatarImages> {
  const AvatarScope({
    super.key,
    required AvatarImages images,
    required super.child,
  }) : super(notifier: images);

  /// The nearest [AvatarImages], or `null` without a scope. Depends on it,
  /// so the caller rebuilds when a photo changes.
  static AvatarImages? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AvatarScope>()?.notifier;
}
