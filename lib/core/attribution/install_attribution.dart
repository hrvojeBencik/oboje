import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../analytics/analytics.dart';
import 'install_attribution_store.dart';
import 'install_referrer_reader.dart';
import 'install_source.dart';

/// Works out once per install which social network (if any) the install
/// came from, and hands it to [Analytics] so that `session.resolved` and the
/// Plus events carry an `installSource` prop. That is what lets the Pulse
/// dashboard split active users, pairing and Plus purchases by network.
///
/// On the first launch it reads the Play install referrer, sends
/// `install.attributed` once (props `source`, plus `medium` / `campaign`
/// when the link had them) and stores the source. Later launches only load
/// the stored value. iOS never gets a referrer, so iOS installs are
/// `unknown`: their split lives in App Store Connect's campaign report.
@lazySingleton
class InstallAttribution {
  InstallAttribution(this._store, this._reader);

  final InstallAttributionStore _store;
  final InstallReferrerReader _reader;

  /// Failed reads (Play Store unavailable or slow) before giving up as
  /// [InstallSource.unknown]. One attempt per launch.
  static const int maxAttempts = 3;

  /// How long one launch waits for the Play Store.
  static const Duration readTimeout = Duration(seconds: 10);

  final Completer<void> _ready = Completer<void>();

  /// Completes once this launch has finished trying (source known, or the
  /// read failed and will be retried next launch). Never errors.
  Future<void> get ready => _ready.future;

  /// Resolves the source. Called once from `main`, not awaited. Never
  /// throws.
  Future<void> start() async {
    if (_ready.isCompleted || _starting) return;
    _starting = true;
    try {
      final InstallSource? stored = await _store.source();
      if (stored != null) {
        Analytics.installSource = stored.signal;
        return;
      }
      await _resolve();
    } on Object catch (e) {
      debugPrint('InstallAttribution: $e');
    } finally {
      _ready.complete();
    }
  }

  bool _starting = false;

  Future<void> _resolve() async {
    if (!_reader.isSupported) {
      await _settle(const InstallAttributionInfo(InstallSource.unknown));
      return;
    }
    final String? referrer;
    try {
      referrer = await _reader.read().timeout(readTimeout);
    } on Object {
      final int failures = await _store.failedAttempts() + 1;
      await _store.setFailedAttempts(failures);
      if (failures >= maxAttempts) {
        await _settle(const InstallAttributionInfo(InstallSource.unknown));
      }
      return;
    }
    await _settle(InstallAttributionInfo.parseReferrer(referrer));
  }

  Future<void> _settle(InstallAttributionInfo info) async {
    await _store.setSource(info.source);
    Analytics.installSource = info.source.signal;
    Analytics.track(AnalyticsEvent.installAttributed, props: info.toProps());
  }
}
