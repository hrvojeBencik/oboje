import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/theme/theme_mode_cubit.dart';
import 'settings_group.dart';

/// The APPEARANCE group: System / Light / Dark, one row each, with a tick
/// on the current choice. System is the default and follows the device.
class SettingsAppearanceSection extends StatelessWidget {
  const SettingsAppearanceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeModeCubit cubit = getIt<ThemeModeCubit>();
    final Map<ThemeMode, String> labels = <ThemeMode, String>{
      ThemeMode.system: l10n.settingsThemeSystem,
      ThemeMode.light: l10n.settingsThemeLight,
      ThemeMode.dark: l10n.settingsThemeDark,
    };
    return BlocBuilder<ThemeModeCubit, ThemeMode>(
      bloc: cubit,
      builder: (BuildContext context, ThemeMode selected) => SettingsGroup(
        caption: l10n.settingsAppearanceSection,
        rows: [
          for (final MapEntry<ThemeMode, String> option in labels.entries)
            Semantics(
              selected: option.key == selected,
              button: true,
              child: SettingsRow(
                key: ValueKey<ThemeMode>(option.key),
                onTap: () => cubit.select(option.key),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        option.value,
                        style: context.textStyles.label,
                      ),
                    ),
                    if (option.key == selected)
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
