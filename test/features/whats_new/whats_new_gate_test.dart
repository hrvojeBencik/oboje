import 'package:flutter/material.dart' show Icons, Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/prefs/hint_store.dart';
import 'package:oboje_app/core/prefs/last_seen_version_store.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/features/onboarding/domain/first_run_gate.dart';
import 'package:oboje_app/features/push/data/push_coordinator.dart';
import 'package:oboje_app/features/whats_new/domain/entities/whats_new_release.dart';
import 'package:oboje_app/features/whats_new/domain/semver.dart';
import 'package:oboje_app/features/whats_new/domain/whats_new_gate.dart';
import 'package:oboje_app/features/whats_new/domain/whats_new_registry.dart';

void main() {
  late MemoryLastSeenVersionStore store;
  late MemoryHintStore hints;
  late CurrentPartnership current;

  WhatsNewGate gate({
    required String currentVersion,
    List<WhatsNewRelease>? releases,
  }) => WhatsNewGate(
    store,
    hints,
    current,
    currentVersion: currentVersion,
    releases: releases ?? WhatsNewRegistry.releases,
  );

  setUp(() {
    store = MemoryLastSeenVersionStore();
    hints = MemoryHintStore();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'me',
        partnerId: 'partner',
        currency: 'EUR',
      );
  });

  group('WhatsNewGate', () {
    test(
      'fresh install never sees What\'s new and silently records the version',
      () async {
        final WhatsNewGate g = gate(currentVersion: '1.1.0');

        expect(await g.hasPriorInstallSignal(), isFalse);
        expect(await g.pendingRelease(), isNull);
        expect(store.saved, '1.1.0');

        // Subsequent launch on the same version stays silent.
        expect(await g.pendingRelease(), isNull);
      },
    );

    test(
      'upgrade from untracked 1.0.x (onboarding hint present) shows 1.1.0 once',
      () async {
        await hints.claim(FirstRunGate.keyFor('me'));
        final WhatsNewGate g = gate(currentVersion: '1.1.0');

        expect(await g.hasPriorInstallSignal(), isTrue);
        final WhatsNewRelease? release = await g.pendingRelease();
        expect(release, isNotNull);
        expect(release!.version, '1.1.0');
        // Stored version is not updated until markSeen is called (so deferring
        // for a deep link or paywall does not swallow the notes).
        expect(store.saved, isNull);

        await g.markSeen(release.version);
        expect(store.saved, '1.1.0');
        expect(await g.pendingRelease(), isNull);
      },
    );

    test(
      'upgrade from untracked 1.0.x also detected via push primer hint',
      () async {
        await hints.claim(PushCoordinator.primerKey);
        final WhatsNewGate g = gate(currentVersion: '1.1.0');

        expect(await g.hasPriorInstallSignal(), isTrue);
        final WhatsNewRelease? release = await g.pendingRelease();
        expect(release?.version, '1.1.0');
      },
    );

    test(
      'untracked 1.0.0 user silently records 1.0.0, then sees 1.1.0 after '
      'updating',
      () async {
        await hints.claim(FirstRunGate.keyFor('me'));

        // Still on 1.0.0 (no notes in registry).
        expect(await gate(currentVersion: '1.0.0').pendingRelease(), isNull);
        expect(store.saved, '1.0.0');

        // Later updates to 1.1.0.
        final WhatsNewRelease? release = await gate(
          currentVersion: '1.1.0',
        ).pendingRelease();
        expect(release?.version, '1.1.0');
      },
    );

    test('same version does not show again', () async {
      store.saved = '1.1.0';
      final WhatsNewGate g = gate(currentVersion: '1.1.0');

      expect(await g.pendingRelease(), isNull);
      expect(store.saved, '1.1.0');
    });

    test('version without notes does not show and records the version', () async {
      store.saved = '1.0.0';
      final WhatsNewGate g = gate(currentVersion: '1.1.1');

      expect(await g.pendingRelease(), isNull);
      expect(store.saved, '1.1.1');
    });

    test(
      'older notes are not shown when a newer version was already seen '
      '(and stored version is not downgraded)',
      () async {
        store.saved = '1.2.0';
        final WhatsNewGate g = gate(currentVersion: '1.1.0');

        expect(await g.pendingRelease(), isNull);
        expect(store.saved, '1.2.0');
      },
    );

    test(
      'older notes in registry are not shown for a newer version without notes',
      () async {
        store.saved = '1.1.0';
        final WhatsNewGate g = gate(currentVersion: '1.2.0');

        expect(await g.pendingRelease(), isNull);
        expect(store.saved, '1.2.0');
      },
    );

    test('normalizes build metadata when matching and recording', () async {
      store.saved = '1.0.0+3';
      final WhatsNewGate g = gate(currentVersion: '1.1.0+12');

      final WhatsNewRelease? release = await g.pendingRelease();
      expect(release?.version, '1.1.0');

      await g.markSeen();
      expect(store.saved, '1.1.0');
    });

    test('empty release entry list is treated as having no notes', () async {
      store.saved = '1.0.0';
      final WhatsNewGate g = gate(
        currentVersion: '1.2.0',
        releases: const <WhatsNewRelease>[
          WhatsNewRelease(
            version: '1.2.0',
            year: 2027,
            month: 1,
            entries: <WhatsNewEntry>[],
          ),
        ],
      );

      expect(await g.pendingRelease(), isNull);
      expect(store.saved, '1.2.0');
    });

    test('explicit hasPriorInstall overrides hint lookup', () async {
      // Simulates HomeShellScreen sampling prior state before FirstRunGate
      // claims the onboarding key on the same frame.
      await hints.claim(FirstRunGate.keyFor('me'));
      final WhatsNewGate g = gate(currentVersion: '1.1.0');

      expect(await g.pendingRelease(hasPriorInstall: false), isNull);
      expect(store.saved, '1.1.0');
    });
  });

  group('semver', () {
    test('compares major, minor and patch numerically', () {
      expect(compareVersions('1.1.0', '1.0.0'), greaterThan(0));
      expect(compareVersions('1.10.0', '1.2.0'), greaterThan(0));
      expect(compareVersions('2.0.0', '1.9.9'), greaterThan(0));
      expect(compareVersions('1.1.0', '1.1.0'), 0);
      expect(compareVersions('1.1', '1.1.0'), 0);
      expect(compareVersions('1.1.0+5', '1.1.0+9'), 0);
      expect(compareVersions('1.0.9', '1.1.0'), lessThan(0));
    });

    test('strips build and prerelease suffixes', () {
      expect(normalizeVersion(' 1.1.0+42 '), '1.1.0');
      expect(normalizeVersion('1.1.0-beta.1'), '1.1.0');
    });
  });

  group('WhatsNewRegistry', () {
    test('ships 1.1.0 with 10 entries localized in every supported locale', () {
      final WhatsNewRelease? r = WhatsNewRegistry.forVersion('1.1.0');
      expect(r, isNotNull);
      expect(r!.entries, hasLength(10));
      expect(WhatsNewRegistry.forVersion('1.0.0'), isNull);

      for (final Locale locale in AppLocalizations.supportedLocales) {
        final AppLocalizations l10n = lookupAppLocalizations(locale);
        expect(l10n.whatsNewSheetTitle(r.version), contains('1.1.0'));
        expect(l10n.whatsNewGotIt, isNotEmpty);
        for (final WhatsNewEntry entry in r.entries) {
          expect(entry.title(l10n), isNotEmpty, reason: locale.languageCode);
          expect(
            entry.description(l10n),
            isNotEmpty,
            reason: locale.languageCode,
          );
          expect(entry.icon, isNot(Icons.error));
        }
      }
    });
  });
}
