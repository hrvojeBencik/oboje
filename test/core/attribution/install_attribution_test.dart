import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/attribution/install_attribution.dart';
import 'package:oboje_app/core/attribution/install_attribution_store.dart';
import 'package:oboje_app/core/attribution/install_source.dart';
import 'package:oboje_app/core/testing/fake_install_attribution.dart';

void main() {
  late MemoryInstallAttributionStore store;
  late FakeInstallReferrerReader reader;
  late List<AnalyticsRecord> recorded;

  InstallAttribution attribution() => InstallAttribution(store, reader);

  setUp(() {
    store = MemoryInstallAttributionStore();
    reader = FakeInstallReferrerReader()..supported = true;
    recorded = <AnalyticsRecord>[];
    Analytics.debugRecorder = recorded.add;
    Analytics.installSource = null;
  });

  tearDown(() {
    Analytics.debugRecorder = null;
    Analytics.installSource = null;
  });

  test(
    'first launch reads the referrer, stores it and tracks it once',
    () async {
      reader.referrer =
          'utm_source=instagram&utm_medium=bio&utm_campaign=profile';
      final InstallAttribution a = attribution();

      await a.start();
      await a.ready;

      expect(store.stored, InstallSource.instagram);
      expect(Analytics.installSource, 'instagram');
      expect(recorded.single.type, AnalyticsEvent.installAttributed);
      expect(recorded.single.props, <String, Object?>{
        'source': 'instagram',
        'medium': 'bio',
        'campaign': 'profile',
      });
    },
  );

  test(
    'later launches use the stored source without reading or tracking',
    () async {
      store.stored = InstallSource.tiktok;

      await attribution().start();

      expect(reader.reads, 0);
      expect(recorded, isEmpty);
      expect(Analytics.installSource, 'tiktok');
    },
  );

  test('iOS (no referrer API) settles as unknown', () async {
    reader.supported = false;

    await attribution().start();

    expect(reader.reads, 0);
    expect(store.stored, InstallSource.unknown);
    expect(recorded.single.props, <String, Object?>{'source': 'unknown'});
  });

  test('a failed read is retried on later launches, then gives up', () async {
    reader.error = Exception('Play Store unavailable');

    for (int launch = 1; launch < InstallAttribution.maxAttempts; launch++) {
      final InstallAttribution a = attribution();
      await a.start();
      await a.ready;
      expect(store.stored, isNull);
      expect(store.failures, launch);
      expect(recorded, isEmpty);
    }

    await attribution().start();
    expect(store.stored, InstallSource.unknown);
    expect(recorded.single.props, <String, Object?>{'source': 'unknown'});
  });

  test('ready completes even when the store throws', () async {
    final InstallAttribution a = InstallAttribution(_ThrowingStore(), reader);
    await a.start();
    await expectLater(a.ready, completes);
  });

  group('installSource tagging', () {
    test('is added to the session and Plus signals once known', () {
      Analytics.installSource = 'youtube';

      Analytics.track(
        AnalyticsEvent.purchaseResult,
        props: <String, Object?>{'outcome': 'success'},
      );
      Analytics.track(AnalyticsEvent.sessionResolved);
      Analytics.track(AnalyticsEvent.itemAdded);

      expect(recorded[0].props, <String, Object?>{
        'outcome': 'success',
        'installSource': 'youtube',
      });
      expect(recorded[1].props, <String, Object?>{'installSource': 'youtube'});
      expect(recorded[2].props, isNull);
    });

    test('is left out while unknown', () {
      Analytics.track(
        AnalyticsEvent.paywallViewed,
        props: <String, Object?>{'feature': 'none'},
      );
      expect(recorded.single.props, <String, Object?>{'feature': 'none'});
    });
  });
}

class _ThrowingStore implements InstallAttributionStore {
  @override
  Future<int> failedAttempts() => throw StateError('disk');

  @override
  Future<void> setFailedAttempts(int count) => throw StateError('disk');

  @override
  Future<void> setSource(InstallSource source) => throw StateError('disk');

  @override
  Future<InstallSource?> source() => throw StateError('disk');
}
