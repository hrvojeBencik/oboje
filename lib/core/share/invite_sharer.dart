import 'dart:ui' show Rect;

import 'package:injectable/injectable.dart';
import 'package:share_plus/share_plus.dart';

import '../analytics/analytics.dart';

/// Opens the system share sheet. Behind an interface so widget tests never
/// reach the platform.
abstract class InviteSharer {
  /// Shares [text]. [origin] is the on-screen rect the share popover
  /// anchors to on iPad (required there).
  Future<void> share(String text, {Rect? origin});
}

@LazySingleton(as: InviteSharer)
class SharePlusInviteSharer implements InviteSharer {
  @override
  Future<void> share(String text, {Rect? origin}) async {
    await SharePlus.instance.share(
      ShareParams(text: text, sharePositionOrigin: origin),
    );
    Analytics.track(AnalyticsEvent.pairingCodeShared);
  }
}
