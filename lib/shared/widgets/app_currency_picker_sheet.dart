import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/theme.dart';
import '../../core/util/currency_catalogue.dart';
import '../../core/util/locale_case.dart';
import 'app_bottom_sheet.dart';
import 'app_text_field.dart';

/// Codes always offered first, ahead of the device region's currency.
const List<String> commonCurrencyCodes = <String>['EUR', 'USD', 'GBP', 'CHF'];

/// The "Common" group: the device region's currency (when known) followed
/// by [commonCurrencyCodes], without duplicates.
List<Currency> commonCurrencies(String? regionCode) {
  final String? regional = currencyForRegion(regionCode);
  final List<String> codes = <String>[?regional, ...commonCurrencyCodes];
  return <Currency>[
    for (final String code in codes.toSet()) ?currencyByCode(code),
  ];
}

/// Opens the currency picker as a bottom sheet and returns the chosen ISO
/// code, or null when dismissed. The device region comes from the platform
/// locale unless [regionCode] is given.
Future<String?> showCurrencyPickerSheet(
  BuildContext context, {
  required String selected,
  String? regionCode,
}) {
  final String? region =
      regionCode ?? PlatformDispatcher.instance.locale.countryCode;
  return showAppModalSheet<String>(
    context,
    useSafeArea: true,
    builder: (BuildContext sheetContext) => CurrencyPickerSheet(
      selected: selected,
      regionCode: region,
      onSelected: (String code) => Navigator.of(sheetContext).pop(code),
    ),
  );
}

/// Searchable currency list: search by code, English name or symbol; a
/// short "Common" group first, then every currency alphabetical by code.
/// The sheet shrinks with the keyboard so the search field stays visible.
class CurrencyPickerSheet extends StatefulWidget {
  const CurrencyPickerSheet({
    super.key,
    required this.selected,
    required this.onSelected,
    this.regionCode,
  });

  final String selected;
  final ValueChanged<String> onSelected;
  final String? regionCode;

  @override
  State<CurrencyPickerSheet> createState() => _CurrencyPickerSheetState();
}

class _CurrencyPickerSheetState extends State<CurrencyPickerSheet> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Currency> _matches() {
    final String q = foldCase(_query.trim());
    if (q.isEmpty) return currencyCatalogue;
    return <Currency>[
      for (final Currency c in currencyCatalogue)
        if (foldCase(c.code).contains(q) ||
            foldCase(c.name).contains(q) ||
            foldCase(c.symbol).contains(q))
          c,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    final bool searching = _query.trim().isNotEmpty;
    final List<Currency> matches = _matches();
    final List<Currency> common = searching
        ? const <Currency>[]
        : commonCurrencies(widget.regionCode);

    // Rows: a header marker (String) or a Currency.
    final List<Object> rows = <Object>[
      if (common.isNotEmpty) ...<Object>[l10n.currencyPickerCommon, ...common],
      if (!searching) l10n.currencyPickerAll,
      ...matches,
    ];

    final double available =
        media.size.height - media.viewInsets.bottom - media.padding.top;
    final double height = (media.size.height * 0.85).clamp(0, available);

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space6,
            AppSpacing.space3,
            AppSpacing.space6,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppSheetGrabber(),
              const SizedBox(height: AppSpacing.space3),
              Text(
                l10n.pairingCurrencyPickerTitle,
                style: context.textStyles.title,
              ),
              const SizedBox(height: AppSpacing.space3),
              AppTextField(
                controller: _controller,
                hint: l10n.currencyPickerSearchHint,
                autocorrect: false,
                enableSuggestions: false,
                textCapitalization: TextCapitalization.none,
                textInputAction: TextInputAction.search,
                leading: Icon(
                  Icons.search,
                  size: 20,
                  color: context.colors.textMuted,
                ),
                onChanged: (String v) => setState(() => _query = v),
              ),
              const SizedBox(height: AppSpacing.space2),
              Expanded(
                child: rows.isEmpty || matches.isEmpty
                    ? Center(
                        child: Text(
                          l10n.currencyPickerNoResults,
                          style: context.textStyles.body.copyWith(
                            color: context.colors.textMuted,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.only(
                          bottom: media.viewPadding.bottom + AppSpacing.space4,
                        ),
                        itemCount: rows.length,
                        itemBuilder: (BuildContext context, int i) {
                          final Object row = rows[i];
                          if (row is String) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.space3,
                                bottom: AppSpacing.space1,
                              ),
                              child: Text(
                                row,
                                style: context.textStyles.caption,
                              ),
                            );
                          }
                          final Currency c = row as Currency;
                          return _CurrencyRow(
                            key: ValueKey<String>('currency-${i}_${c.code}'),
                            currency: c,
                            selected: c.code == widget.selected,
                            onTap: () => widget.onSelected(c.code),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurrencyRow extends StatelessWidget {
  const _CurrencyRow({
    super.key,
    required this.currency,
    required this.selected,
    required this.onTap,
  });

  final Currency currency;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: '${currency.code}, ${currency.name}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              SizedBox(
                width: 48,
                child: Text(currency.code, style: context.textStyles.label),
              ),
              Expanded(
                child: Text(
                  currency.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.body,
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Text(
                currency.symbol,
                style: context.textStyles.body.copyWith(color: c.textMuted),
              ),
              SizedBox(
                width: 28,
                child: selected
                    ? Icon(Icons.check, size: 20, color: c.accentText)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
