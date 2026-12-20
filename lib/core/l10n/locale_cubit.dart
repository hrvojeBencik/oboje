import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'app_localizations.dart';
import 'locale_store.dart';
import '../analytics/analytics.dart';

/// The app's language setting. State `null` means System: the app follows
/// the phone language if it is translated, English otherwise. Otherwise it
/// is one of `AppLocalizations.supportedLocales`.
///
/// One instance for the app: the root `MaterialApp` listens to it and the
/// settings screen changes it.
@lazySingleton
class LocaleCubit extends Cubit<Locale?> {
  LocaleCubit(this._store) : super(null);

  final LocaleStore _store;

  /// Restores the saved choice. Called once before the first frame.
  Future<void> load() async {
    final Locale? saved = await _store.read();
    emit(_supported(saved));
  }

  /// Applies [locale] (`null` = System) immediately and saves it. A failed
  /// save keeps the choice for this run.
  Future<void> select(Locale? locale) async {
    final Locale? next = _supported(locale);
    if (next == state) return;
    emit(next);
    Analytics.track(
      AnalyticsEvent.languageChanged,
      props: <String, Object?>{'language': next?.languageCode ?? 'system'},
    );
    try {
      await _store.write(next);
    } catch (error) {
      debugPrint('LocaleCubit: saving $next failed: $error');
    }
  }

  /// [locale] if the app is translated into it, otherwise `null` (System).
  static Locale? _supported(Locale? locale) {
    if (locale == null) return null;
    for (final Locale s in AppLocalizations.supportedLocales) {
      if (s.languageCode == locale.languageCode) return Locale(s.languageCode);
    }
    return null;
  }
}

/// Which supported locale the app shows for the phone's language list: the
/// first preferred language that is translated, English otherwise. Flutter's
/// default would pick the alphabetically first supported locale (German) for
/// an untranslated phone language such as Japanese.
Locale resolveAppLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  for (final Locale p in preferred ?? const <Locale>[]) {
    for (final Locale s in supported) {
      if (s.languageCode == p.languageCode) return Locale(s.languageCode);
    }
  }
  return const Locale('en');
}

/// The language the app shows for the setting [chosen] (`LocaleCubit.state`),
/// for code that runs without a `BuildContext`.
Locale currentAppLocale(Locale? chosen) => resolveAppLocale(
  chosen == null ? PlatformDispatcher.instance.locales : <Locale>[chosen],
  AppLocalizations.supportedLocales,
);
