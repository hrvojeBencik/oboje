import '../../shortcuts/domain/deep_link_parser.dart';

/// Query parameter value marking a local warranty reminder tap so
/// `NotificationTapRouter` can track `warranty.reminder_opened`.
const String warrantyNotificationSource = 'warranty';

/// Payload carried by every scheduled warranty reminder notification.
String warrantyNotificationPayload(String transactionId) =>
    '${DeepLinkParser.scheme}://receipts'
    '?transaction=$transactionId&from=$warrantyNotificationSource';

/// Whether [payload] came from a local warranty reminder notification.
bool isWarrantyNotificationPayload(String payload) {
  final Uri? uri = Uri.tryParse(payload);
  if (uri == null || uri.scheme != DeepLinkParser.scheme) return false;
  final String host = uri.host.isNotEmpty
      ? uri.host
      : uri.pathSegments.where((String s) => s.isNotEmpty).firstOrNull ?? '';
  return host == 'receipts' &&
      uri.queryParameters['from'] == warrantyNotificationSource;
}
