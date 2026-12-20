import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../analytics/analytics.dart';
import '../session/current_partnership.dart';
import 'review_prompt_store.dart';
import 'review_requester.dart';

/// A moment right after the two of them used the app together and it went
/// well, when asking for a store rating is least intrusive. Connecting is
/// deliberately not one: couples often install together and connect in the
/// first minute, before they have used anything they could rate.
enum ReviewMoment {
  /// Shopping mode was closed after every item went in the cart.
  shoppingFinished('shopping_finished'),

  /// A savings goal's celebration sheet was closed.
  goalReached('goal_reached');

  const ReviewMoment(this.signal);

  /// The value of the `moment` prop on `review.requested`.
  final String signal;
}

/// Decides whether a [ReviewMoment] may ask the system for a store rating.
///
/// It asks only when all of these hold:
/// - the user has a partner: Oboje is at its best for two, so a person
///   still on their own has not seen what they would be rating;
/// - this device first opened the app at least [minDaysSinceFirstOpen]
///   days ago, so nobody is asked on day one;
/// - it has not asked in the last [minDaysBetweenAsks] days.
///
/// The system has its own limits on top (Apple: three times a year), so a
/// request is never guaranteed to show anything.
@lazySingleton
class ReviewPrompter {
  ReviewPrompter(this._store, this._requester, this._partnership);

  final ReviewPromptStore _store;
  final ReviewRequester _requester;
  final CurrentPartnership _partnership;

  static const int minDaysSinceFirstOpen = 3;
  static const int minDaysBetweenAsks = 120;

  /// The current time; replaced in tests.
  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  bool _asking = false;

  /// Records this launch as the first one if none is stored yet. Called
  /// once from `main`.
  Future<void> recordFirstOpen() => _store.recordFirstOpen(clock());

  /// Asks for a rating at [moment] if every rule above allows it. Never
  /// throws: a failed prompt must not break the success it follows.
  Future<bool> maybeAsk(ReviewMoment moment) async {
    if (_asking) return false;
    _asking = true;
    try {
      if (!await _allowed()) return false;
      if (!await _requester.isAvailable()) return false;
      await _store.setLastAskedAt(clock());
      await _requester.request();
      Analytics.track(
        AnalyticsEvent.reviewRequested,
        props: <String, Object?>{'moment': moment.signal},
      );
      return true;
    } on Object {
      return false;
    } finally {
      _asking = false;
    }
  }

  Future<bool> _allowed() async {
    final bool paired =
        _partnership.partnershipId != null && _partnership.partnerId != null;
    if (!paired) return false;
    final DateTime now = clock();
    final DateTime? firstOpen = await _store.firstOpenedAt();
    if (firstOpen == null ||
        now.difference(firstOpen).inDays < minDaysSinceFirstOpen) {
      return false;
    }
    final DateTime? lastAsked = await _store.lastAskedAt();
    if (lastAsked != null &&
        now.difference(lastAsked).inDays < minDaysBetweenAsks) {
      return false;
    }
    return true;
  }
}
