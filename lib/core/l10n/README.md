# Localization

Supported languages: en (template), hr, de, fr, es, it, tr, pt (Brazilian
Portuguese). Missing keys in a locale file fall back to the English text, so
a language can be added gradually.

## Adding or finishing a language (`<code>`)

- Translate `lib/core/l10n/app_<code>.arb`: same keys as `app_en.arb`, only
  `"@@locale"` and strings (no `@key` metadata), same `{placeholders}`, ICU
  plurals in the language's own categories.
- When every key is translated add `'<code>'` to `completeLocales` in
  `test/core/l10n/localization_test.dart`; the parity test then requires all
  keys. Partial files are still checked for unknown keys and placeholders.
- Demo data for the store screenshots: add
  `lib/features/store_demo/demo_strings/demo_strings_<code>.dart` (a
  `const DemoStrings demoStrings<Code>`, copy the English file; set the
  currency, e.g. TRY for Turkish) and one `case '<code>': return ...;` line in
  `demoStringsFor` in `demo_strings.dart`.
- Store listing: add `store/listing/<code>.md` (limits in
  `store/listing/README.md`; `pt` is "Portuguese (Brazil)" / pt-BR).
- Siri (iOS): `ruby tool/add_siri_language.rb <code>` creates
  `ios/Runner/<code>.lproj/AppShortcuts.strings` and registers it in the
  Xcode project; translate its values. (`.xcstrings` needs iOS 17, Runner
  targets 15.) Siri supports de, fr, es, it, tr and pt, not hr.
- Native lists are already set up for all eight languages
  (`CFBundleLocalizations` in `ios/Runner/Info.plist`,
  `android/app/src/main/res/xml/locales_config.xml`). For a brand-new code add
  it there, and its native name to `kLanguageNativeNames` in
  `settings_language_section.dart`; the picker is built from
  `AppLocalizations.supportedLocales`.
- Run `flutter gen-l10n` (also done by `flutter pub get`/`flutter run`), then
  capture screenshots with `tool/store_screenshots.sh <udid> --locale <code>`
  (no `--locale` captures every language).
- Upper/lower-casing of text the user reads goes through
  `lib/core/util/locale_case.dart` (Turkish i/İ/ı/I); search uses `foldCase`.
