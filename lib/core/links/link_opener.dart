import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens web pages. Behind an interface so widget tests never reach the
/// platform.
abstract class LinkOpener {
  /// Opens [url] in the in-app browser view. Returns false if it could not
  /// be opened.
  Future<bool> open(Uri url);
}

@LazySingleton(as: LinkOpener)
class UrlLauncherLinkOpener implements LinkOpener {
  @override
  Future<bool> open(Uri url) async {
    try {
      return await launchUrl(url, mode: LaunchMode.inAppBrowserView);
    } catch (_) {
      return false;
    }
  }
}
