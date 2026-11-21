import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' show Environment;
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/l10n/locale_cubit.dart';
import 'package:oboje_app/core/l10n/locale_store.dart';
import 'package:oboje_app/core/testing/fake_locale_store.dart';
import 'package:oboje_app/core/testing/fake_partnership_repository.dart';
import 'package:oboje_app/core/testing/fake_profile_repository.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/core/util/relative_time.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:oboje_app/features/profile/domain/entities/profile.dart';
import 'package:oboje_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:oboje_app/features/settings/presentation/screens/settings_screen.dart';

Map<String, dynamic> _arb(String name) =>
    jsonDecode(File('lib/core/l10n/$name').readAsStringSync())
        as Map<String, dynamic>;

/// The `{placeholder}` names a message uses, including those inside ICU
/// plural/select branches, ignoring the plural keywords themselves and
/// the literal text of a case body (`11{November}`, which each language
/// words differently).
Set<String> _placeholders(String message) =>
    RegExp(r'\{\s*(\w+)\s*(?=,)|(?<![\w=])\{\s*(\w+)\s*(?=\})')
        .allMatches(message)
        .map((RegExpMatch m) => m.group(1) ?? m.group(2)!)
        .toSet();

/// Locale files whose translation is finished: every key of the English
/// template must be there. Translators append their code when done; a locale
/// not listed (placeholder or work in progress) falls back to English for
/// missing keys and is only checked for what it does contain.
const List<String> completeLocales = <String>[
  'hr',
  'pt',
  'tr',
  'es',
  'it',
  'de',
  'fr',
];

void main() {
  final Map<String, dynamic> en = _arb('app_en.arb');
  final List<String> keys = en.keys
      .where((String k) => !k.startsWith('@'))
      .toList();
  final List<String> localeFiles =
      Directory('lib/core/l10n')
          .listSync()
          .map((FileSystemEntity e) => e.path.split('/').last)
          .where((String n) => RegExp(r'^app_[a-z]{2}\.arb$').hasMatch(n))
          .where((String n) => n != 'app_en.arb')
          .toList()
        ..sort();

  test('every complete locale has its file', () {
    expect(localeFiles, isNotEmpty);
    for (final String code in completeLocales) {
      expect(localeFiles, contains('app_$code.arb'));
    }
  });

  for (final String file in localeFiles) {
    final String code = file.substring(4, 6);
    final bool complete = completeLocales.contains(code);
    group('$file (${complete ? 'complete' : 'partial'})', () {
      final Map<String, dynamic> arb = _arb(file);
      final List<String> present = keys
          .where((String k) => arb.containsKey(k))
          .toList();

      test('translates every key of the English template', () {
        final List<String> missing = keys
            .where((String k) => !arb.containsKey(k))
            .toList();
        expect(missing, isEmpty);
      }, skip: complete ? false : 'not marked complete in completeLocales');

      test('has no keys the template does not have', () {
        final List<String> extra = arb.keys
            .where((String k) => !k.startsWith('@@') && !en.containsKey(k))
            .toList();
        expect(extra, isEmpty);
      });

      test('is a plain translation file: locale and strings only', () {
        expect(arb['@@locale'], code);
        expect(arb.keys.where((String k) => k.startsWith('@@')), ['@@locale']);
        expect(
          arb.keys.where((String k) => k.startsWith('@') && k != '@@locale'),
          isEmpty,
        );
      });

      test('uses the same placeholders as English for every key it has', () {
        for (final String k in present) {
          expect(
            _placeholders(arb[k] as String),
            _placeholders(en[k] as String),
            reason: 'placeholders of "$k" differ',
          );
        }
      });

      test('has no empty translations', () {
        for (final String k in present) {
          expect((arb[k] as String).isNotEmpty, isTrue, reason: k);
        }
      });

      test('falls back to the English text for a key it lacks', () {
        final AppLocalizations l = lookupAppLocalizations(Locale(code));
        final AppLocalizations english = lookupAppLocalizations(
          const Locale('en'),
        );
        if (!arb.containsKey('addExpense')) {
          expect(l.addExpense, english.addExpense);
        }
      });
    });
  }

  group('Croatian plurals', () {
    final AppLocalizations hr = lookupAppLocalizations(const Locale('hr'));

    test('items left: one, few, other', () {
      expect(hr.itemsLeft(0), 'Sve gotovo');
      expect(hr.itemsLeft(1), 'Preostala 1 stavka');
      expect(hr.itemsLeft(2), 'Preostale 2 stavke');
      expect(hr.itemsLeft(5), 'Preostalo 5 stavki');
      expect(hr.itemsLeft(21), 'Preostala 21 stavka');
      expect(hr.itemsLeft(12), 'Preostalo 12 stavki');
    });

    test('activity sentence declines the item count, not the name', () {
      expect(
        hr.activityAddedItems('Ana', 3, 'Namirnice'),
        'Ana: dodano 3 stavke u popis Namirnice',
      );
      expect(
        hr.activityAddedItems('Marko', 7, 'Namirnice'),
        'Marko: dodano 7 stavki u popis Namirnice',
      );
    });

    test('relative days', () {
      final DateTime now = DateTime(2026, 5, 30, 12);
      expect(
        relativeTime(hr, now.subtract(const Duration(days: 2)), now),
        'prije 2 dana',
      );
      expect(
        relativeTime(hr, now.subtract(const Duration(days: 21)), now),
        'prije 21 dan',
      );
      expect(
        relativeTime(hr, now.subtract(const Duration(days: 1)), now),
        'jučer',
      );
    });
  });

  group('UI language', () {
    setUp(() async {
      await initializeDateFormatting();
      await configureDependencies(env: Environment.test);
    });

    tearDown(() async {
      Intl.defaultLocale = null;
      await getIt.reset();
    });

    testWidgets('renders Croatian when the locale is hr', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('hr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (BuildContext context) => Column(
              children: [
                Text(AppLocalizations.of(context).addExpense),
                // A system widget string: Material's own Croatian.
                Text(MaterialLocalizations.of(context).cancelButtonLabel),
                Text(
                  AppLocalizations.of(context).itemsLeft(1),
                  key: const Key('one'),
                ),
                Text(
                  AppLocalizations.of(context).itemsLeft(2),
                  key: const Key('two'),
                ),
                Text(
                  AppLocalizations.of(context).itemsLeft(5),
                  key: const Key('five'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Dodaj trošak'), findsOneWidget);
      expect(find.text('Odustani'), findsOneWidget);
      expect(find.text('Preostala 1 stavka'), findsOneWidget);
      expect(find.text('Preostale 2 stavke'), findsOneWidget);
      expect(find.text('Preostalo 5 stavki'), findsOneWidget);
    });

    testWidgets('falls back to English for an unsupported device language', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ja'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          localeListResolutionCallback: resolveAppLocale,
          home: Builder(
            builder: (BuildContext context) =>
                Text(AppLocalizations.of(context).addExpense),
          ),
        ),
      );
      expect(find.text('Add expense'), findsOneWidget);
    });

    testWidgets('the Language setting switches between en and hr live', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      (getIt<ProfileRepository>() as FakeProfileRepository).setProfile(
        const Profile(userId: 'test-user', displayName: 'Mia'),
      );
      (getIt<PartnershipRepository>() as FakePartnershipRepository).setCurrent(
        null,
      );

      await tester.pumpWidget(
        BlocBuilder<LocaleCubit, Locale?>(
          bloc: getIt<LocaleCubit>(),
          builder: (BuildContext context, Locale? locale) => MaterialApp(
            theme: AppTheme.light,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // No locale set: the test device is English.
      expect(find.text('Settings'), findsOneWidget);
      expect(getIt<LocaleCubit>().state, isNull);

      final Finder scrollable = find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<String>('settingsLanguage_hr')),
        100,
        scrollable: scrollable,
      );
      expect(find.text('LANGUAGE'), findsOneWidget);
      expect(find.text('Device language'), findsOneWidget);

      await tester.tap(find.text('Hrvatski'));
      await tester.pumpAndSettle();

      expect(getIt<LocaleCubit>().state, const Locale('hr'));
      expect(
        (getIt<LocaleStore>() as FakeLocaleStore).saved,
        const Locale('hr'),
      );
      expect(find.text('Postavke'), findsOneWidget);
      expect(find.text('Settings'), findsNothing);
      expect(find.text('JEZIK'), findsOneWidget);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(getIt<LocaleCubit>().state, const Locale('en'));
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Postavke'), findsNothing);

      await tester.tap(find.text('Device language'));
      await tester.pumpAndSettle();
      expect(getIt<LocaleCubit>().state, isNull);
      expect((getIt<LocaleStore>() as FakeLocaleStore).saved, isNull);
    });
  });

  group('LocaleCubit', () {
    test('starts on system and restores a saved language', () async {
      final FakeLocaleStore store = FakeLocaleStore()
        ..saved = const Locale('hr');
      final LocaleCubit cubit = LocaleCubit(store);
      expect(cubit.state, isNull);
      await cubit.load();
      expect(cubit.state, const Locale('hr'));
    });

    test('ignores a saved language the app is not translated into', () async {
      final LocaleCubit cubit = LocaleCubit(
        FakeLocaleStore()..saved = const Locale('ja'),
      );
      await cubit.load();
      expect(cubit.state, isNull);
    });

    test('select applies and saves; null goes back to system', () async {
      final FakeLocaleStore store = FakeLocaleStore();
      final LocaleCubit cubit = LocaleCubit(store);
      await cubit.select(const Locale('hr'));
      expect(cubit.state, const Locale('hr'));
      expect(store.saved, const Locale('hr'));
      await cubit.select(null);
      expect(cubit.state, isNull);
      expect(store.saved, isNull);
    });
  });
}
