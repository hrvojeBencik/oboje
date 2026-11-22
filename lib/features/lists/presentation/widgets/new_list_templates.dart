import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_entrance.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../domain/list_templates.dart';

/// "Start from a template" and a sideways row of template tiles for
/// `NewListSheet` (new_list_sheet.dart). The tiles cascade in when the
/// sheet opens; the picked one takes the selected-card look of the type
/// cards below it.
class NewListTemplateRow extends StatelessWidget {
  const NewListTemplateRow({
    super.key,
    required this.selected,
    required this.onPick,
  });

  final ListTemplate? selected;
  final ValueChanged<ListTemplate> onPick;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.templateStartFrom, style: context.textStyles.label),
        const SizedBox(height: AppSpacing.space3),
        // Every tile as tall as the tallest one, whatever the language or
        // the reader's text size.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.space2,
              children: [
                for (final (int i, ListTemplate template)
                    in ListTemplate.values.indexed)
                  AppEntrance(
                    index: i,
                    child: _TemplateTile(
                      key: Key('template_${template.name}'),
                      template: template,
                      selected: template == selected,
                      onTap: () => onPick(template),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({
    super.key,
    required this.template,
    required this.selected,
    required this.onTap,
  });

  final ListTemplate template;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: AppPressable(
        onTap: onTap,
        builder: (BuildContext context, AppPressState state) =>
            AnimatedContainer(
              duration: AppMotion.durationFast,
              curve: AppMotion.easeStandard,
              // Narrow enough that the fourth tile peeks in from the edge.
              width: 104,
              padding: const EdgeInsets.all(AppSpacing.space3),
              decoration: BoxDecoration(
                color: selected ? c.surfaceAlt : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                border: Border.all(
                  color: selected ? c.text : c.line,
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedScale(
                    scale: selected ? 1.12 : 1,
                    duration: AppMotion.durationBase,
                    curve: AppMotion.easeSpring,
                    alignment: Alignment.centerLeft,
                    child: Icon(template.icon, size: 22, color: c.accentText),
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  const Spacer(),
                  Text(
                    template.title(l10n),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.label,
                  ),
                  Text(
                    l10n.templateItemCount(template.items(l10n).length),
                    style: context.textStyles.caption,
                  ),
                ],
              ),
            ),
      ),
    );
  }
}

/// The items the picked template will add, as soft chips. Grows open
/// when a template is picked and cross-fades when another one is.
class NewListTemplatePreview extends StatelessWidget {
  const NewListTemplatePreview({super.key, required this.template});

  final ListTemplate? template;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ListTemplate? t = template;
    return AnimatedSize(
      duration: AppMotion.resolve(context, AppMotion.durationBase),
      curve: AppMotion.easeStandard,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: AppMotion.durationBase,
        switchInCurve: AppMotion.easeStandard,
        switchOutCurve: AppMotion.easeExit,
        child: t == null
            ? const SizedBox(width: double.infinity)
            : Padding(
                key: ValueKey<ListTemplate>(t),
                padding: const EdgeInsets.only(top: AppSpacing.space4),
                child: Wrap(
                  spacing: AppSpacing.space2,
                  runSpacing: AppSpacing.space2,
                  children: [
                    for (final String item in t.items(l10n))
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space3,
                          vertical: AppSpacing.space1 + 2,
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.surfaceAlt,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(item, style: context.textStyles.caption),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
