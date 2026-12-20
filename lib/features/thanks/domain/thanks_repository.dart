import 'thanks_target.dart';

/// One-tap thank-yous from the signed-in user to their partner.
/// Implemented by [DriftThanksRepository](../data/drift_thanks_repository.dart).
abstract class ThanksRepository {
  /// Keys ([thanksKey]) of everything the signed-in user already thanked
  /// the partner for. Empty without a partner.
  Stream<Set<String>> watchSentKeys();

  /// Thanks the partner for the target. [label] is what the partner's push
  /// and activity line call it ("Groceries"). One thank-you per target:
  /// thanking again does nothing. No-op without a partner (a solo space).
  Future<void> thank({
    required ThanksKind kind,
    required String targetId,
    String? label,
  });
}
