import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/theme.dart';
import 'settings_group.dart';

/// Each language's own name, shown in the picker whatever language the app
/// is in. A language without an entry shows its code until one is added.
const Map<String, String> kLanguageNativeNames = <String, String>{
  'en': 'English',
  'hr': 'Hrvatski',
  'de': 'Deutsch',
  'fr': 'Français',
  'es': 'Español',
  'it': 'Italiano',
  'tr': 'Türkçe',
  'pt': 'Português (Brasil)',
};

/// The LANGUAGE group: Device language first, then one row per entry of
/// `AppLocalizations.supportedLocales`, with a tick on the current choice. System is the default and follows the
/// phone. Language names are shown in their own language on purpose, so
/// they stay findable whatever language the app is currently in.
class SettingsLanguageSection extends StatelessWidget {
  const SettingsLanguageSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final LocaleCubit cubit = getIt<LocaleCubit>();
    final Map<String, (Locale?, String)> options = <String, (Locale?, String)>{
      'system': (null, l10n.settingsLanguageSystem),
      for (final Locale locale in AppLocalizations.supportedLocales)
        locale.languageCode: (
          Locale(locale.languageCode),
          kLanguageNativeNames[locale.languageCode] ?? locale.languageCode,
        ),
    };
    return BlocBuilder<LocaleCubit, Locale?>(
      bloc: cubit,
      builder: (BuildContext context, Locale? selected) => SettingsGroup(
        caption: l10n.settingsLanguageSection,
        rows: [
          for (final MapEntry<String, (Locale?, String)> option
              in options.entries)
            Semantics(
              selected: option.value.$1?.languageCode == selected?.languageCode,
              button: true,
              child: SettingsRow(
                key: ValueKey<String>('settingsLanguage_${option.key}'),
                onTap: () => cubit.select(option.value.$1),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        option.value.$2,
                        style: context.textStyles.label,
                      ),
                    ),
                    if (option.value.$1?.languageCode == selected?.languageCode)
                      Icon(
                        Icons.check,
                        size: AppSizing.iconSmall,
                        color: context.colors.accentText,
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
