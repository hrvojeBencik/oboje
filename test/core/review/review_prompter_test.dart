import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/review/review_prompt_store.dart';
import 'package:oboje_app/core/review/review_prompter.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_review_requester.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 20, 12);
  late MemoryReviewPromptStore store;
  late FakeReviewRequester requester;
  late CurrentPartnership partnership;
  late ReviewPrompter prompter;
  late List<AnalyticsRecord> recorded;

  void pair({bool withPartner = true}) => partnership.set(
    partnershipId: 'p1',
    userId: 'u1',
    partnerId: withPartner ? 'u2' : null,
    currency: 'EUR',
  );

  setUp(() {
    store = MemoryReviewPromptStore(
      firstOpen: now.subtract(const Duration(days: 5)),
    );
    requester = FakeReviewRequester();
    partnership = CurrentPartnership();
    prompter = ReviewPrompter(store, requester, partnership)..clock = () => now;
    recorded = <AnalyticsRecord>[];
    Analytics.debugRecorder = recorded.add;
  });

  tearDown(() => Analytics.debugRecorder = null);

  test('asks a paired user after three days and remembers when', () async {
    pair();

    expect(await prompter.maybeAsk(ReviewMoment.goalReached), isTrue);

    expect(requester.requests, 1);
    expect(store.lastAsked, now);
    expect(recorded.single.type, AnalyticsEvent.reviewRequested);
    expect(recorded.single.props, <String, Object?>{'moment': 'goal_reached'});
  });

  test('never asks someone still on their own', () async {
    pair(withPartner: false);

    expect(await prompter.maybeAsk(ReviewMoment.shoppingFinished), isFalse);
    expect(requester.requests, 0);
  });

  test('never asks without a partnership', () async {
    expect(await prompter.maybeAsk(ReviewMoment.goalReached), isFalse);
    expect(requester.requests, 0);
  });

  test('waits until three days after the first launch', () async {
    pair();
    store.firstOpen = now.subtract(const Duration(days: 2, hours: 23));

    expect(await prompter.maybeAsk(ReviewMoment.shoppingFinished), isFalse);
    expect(requester.requests, 0);
  });

  test('does not ask when the first launch was never recorded', () async {
    pair();
    store.firstOpen = null;

    expect(await prompter.maybeAsk(ReviewMoment.goalReached), isFalse);
  });

  test('asks at most once every 120 days', () async {
    pair();
    store.lastAsked = now.subtract(const Duration(days: 119));
    expect(await prompter.maybeAsk(ReviewMoment.goalReached), isFalse);

    store.lastAsked = now.subtract(const Duration(days: 120));
    expect(await prompter.maybeAsk(ReviewMoment.goalReached), isTrue);
    expect(requester.requests, 1);
  });

  test('a second moment right after the first does not ask again', () async {
    pair();

    await prompter.maybeAsk(ReviewMoment.shoppingFinished);
    expect(await prompter.maybeAsk(ReviewMoment.goalReached), isFalse);
    expect(requester.requests, 1);
  });

  test('does nothing where the system prompt is unavailable', () async {
    pair();
    requester.available = false;

    expect(await prompter.maybeAsk(ReviewMoment.goalReached), isFalse);
    expect(store.lastAsked, isNull);
  });

  test('recordFirstOpen keeps the earliest launch', () async {
    store.firstOpen = null;
    await prompter.recordFirstOpen();
    prompter.clock = () => now.add(const Duration(days: 10));
    await prompter.recordFirstOpen();

    expect(store.firstOpen, now);
  });
}
