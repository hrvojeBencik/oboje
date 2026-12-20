import 'package:injectable/injectable.dart';

import '../../../core/config/app_config.dart';
import '../../../core/prefs/hint_store.dart';
import '../../../core/prefs/last_seen_version_store.dart';
import '../../../core/session/current_partnership.dart';
import '../../onboarding/domain/first_run_gate.dart';
import '../../push/data/push_coordinator.dart';
import 'entities/whats_new_release.dart';
import 'semver.dart';
import 'whats_new_registry.dart';

/// Decides whether the "What's new" sheet should be shown on this launch.
///
/// Rules:
/// - **Fresh install** (`lastSeen == null` and no prior install signal):
///   silently records the running version and returns `null`.
/// - **Upgrade from an untracked 1.0.x build** (`lastSeen == null` with prior
///   local prefs from an earlier launch): returns the running version's
///   release if the registry has notes for it; otherwise silently records
///   the running version and returns `null`.
/// - **Same version or older** (`current <= lastSeen`): returns `null` without
///   downgrading the stored version.
/// - **Newer version** (`current > lastSeen`): returns the running version's
///   release if the registry has notes for it; otherwise silently records
///   the running version and returns `null`.
///
/// When [pendingRelease] returns a release, the stored version is intentionally
/// not updated until [markSeen] is called right as the sheet is presented, so
/// deferring for a deep link, paywall, or open modal never swallows the notes.
@injectable
class WhatsNewGate {
  WhatsNewGate(
    this._store,
    this._hints,
    this._current, {
    @ignoreParam this.currentVersion = AppConfig.appVersion,
    @ignoreParam List<WhatsNewRelease>? releases,
  }) : _releases = releases ?? WhatsNewRegistry.releases;

  final LastSeenVersionStore _store;
  final HintStore _hints;
  final CurrentPartnership _current;
  final String currentVersion;
  final List<WhatsNewRelease> _releases;

  /// True when the device already has local prefs from an earlier Home launch
  /// (sampled BEFORE `FirstRunGate` runs on this launch). Used to tell a 1.0.x
  /// upgrade apart from a fresh install when [LastSeenVersionStore] is empty.
  Future<bool> hasPriorInstallSignal() async {
    final String? userId = _current.userId;
    if (userId != null && await _hints.isClaimed(FirstRunGate.keyFor(userId))) {
      return true;
    }
    return _hints.isClaimed(PushCoordinator.primerKey);
  }

  /// Returns the [WhatsNewRelease] to show on this launch, or `null` when
  /// nothing should be shown.
  ///
  /// Pass [hasPriorInstall] when sampled before `FirstRunGate` runs on the
  /// same frame; otherwise [hasPriorInstallSignal] is consulted directly.
  Future<WhatsNewRelease?> pendingRelease({bool? hasPriorInstall}) async {
    final String current = normalizeVersion(currentVersion);
    final String? rawLastSeen = await _store.read();
    final String? lastSeen = rawLastSeen == null
        ? null
        : normalizeVersion(rawLastSeen);

    if (lastSeen == null) {
      final bool existing = hasPriorInstall ?? await hasPriorInstallSignal();
      if (!existing) {
        await _store.write(current);
        return null;
      }
      final WhatsNewRelease? release = WhatsNewRegistry.forVersion(
        current,
        from: _releases,
      );
      if (release == null) {
        await _store.write(current);
        return null;
      }
      return release;
    }

    if (compareVersions(current, lastSeen) <= 0) {
      return null;
    }

    final WhatsNewRelease? release = WhatsNewRegistry.forVersion(
      current,
      from: _releases,
    );
    if (release == null) {
      await _store.write(current);
      return null;
    }
    return release;
  }

  /// Records the running version on a device that never ran the app before;
  /// does nothing when a version is already stored.
  Future<void> recordFreshInstall() async {
    if (await _store.read() == null) await markSeen();
  }

  /// Persists [version] (defaulting to the running version) as seen.
  Future<void> markSeen([String? version]) =>
      _store.write(normalizeVersion(version ?? currentVersion));
}
