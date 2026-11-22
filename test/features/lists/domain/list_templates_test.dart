import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/features/lists/domain/list_templates.dart';

void main() {
  test('every template has a name and at least six distinct items in every '
      'language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final AppLocalizations l10n = lookupAppLocalizations(locale);
      for (final ListTemplate t in ListTemplate.values) {
        final String name = t.title(l10n);
        final List<String> items = t.items(l10n);
        expect(name.trim(), isNotEmpty, reason: '$locale ${t.name}');
        expect(items.length, greaterThanOrEqualTo(6), reason: '$locale $t');
        expect(
          items.every((String i) => i.trim() == i && i.isNotEmpty),
          isTrue,
        );
        expect(items.toSet(), hasLength(items.length), reason: '$locale $t');
      }
    }
  });

  test('planning templates are detailed lists, shopping ones simple', () {
    expect(ListTemplate.weeklyGroceries.type, ListType.simple);
    expect(ListTemplate.tripPacking.type, ListType.simple);
    expect(ListTemplate.giftWishlist.type, ListType.complex);
    expect(ListTemplate.hosting.type, ListType.complex);
    expect(ListTemplate.movingHouse.type, ListType.complex);
  });

  test('English trip packing reads as written', () {
    final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
    expect(ListTemplate.tripPacking.title(en), 'Trip packing');
    expect(ListTemplate.tripPacking.items(en).first, 'Passports');
  });
}
