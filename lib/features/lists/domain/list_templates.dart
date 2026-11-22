import 'package:flutter/material.dart' show IconData, Icons;

import '../../../core/db/converters.dart' show ListType;
import '../../../core/l10n/app_localizations.dart';

/// Ready-made lists offered in the New list sheet. Each one fills the
/// name and type and, on Create, adds its items in order. The wording
/// lives in the ARB files (`template*` and `template*Items`, items
/// separated by `|`) so every language reads naturally.
enum ListTemplate {
  weeklyGroceries,
  tripPacking,
  hosting,
  giftWishlist,
  movingHouse,
  springCleaning,
}

extension ListTemplateContent on ListTemplate {
  /// Planning lists are detailed (notes, links, prices, due dates);
  /// shopping and chores are simple checklists.
  ListType get type => switch (this) {
    ListTemplate.weeklyGroceries ||
    ListTemplate.tripPacking ||
    ListTemplate.springCleaning => ListType.simple,
    ListTemplate.hosting ||
    ListTemplate.giftWishlist ||
    ListTemplate.movingHouse => ListType.complex,
  };

  IconData get icon => switch (this) {
    ListTemplate.weeklyGroceries => Icons.shopping_basket_outlined,
    ListTemplate.tripPacking => Icons.luggage_outlined,
    ListTemplate.hosting => Icons.dinner_dining_outlined,
    ListTemplate.giftWishlist => Icons.card_giftcard_outlined,
    ListTemplate.movingHouse => Icons.local_shipping_outlined,
    ListTemplate.springCleaning => Icons.cleaning_services_outlined,
  };

  String title(AppLocalizations l10n) => switch (this) {
    ListTemplate.weeklyGroceries => l10n.templateGroceries,
    ListTemplate.tripPacking => l10n.templateTrip,
    ListTemplate.hosting => l10n.templateHosting,
    ListTemplate.giftWishlist => l10n.templateGifts,
    ListTemplate.movingHouse => l10n.templateMoving,
    ListTemplate.springCleaning => l10n.templateCleaning,
  };

  List<String> items(AppLocalizations l10n) => <String>[
    for (final String item in switch (this) {
      ListTemplate.weeklyGroceries => l10n.templateGroceriesItems,
      ListTemplate.tripPacking => l10n.templateTripItems,
      ListTemplate.hosting => l10n.templateHostingItems,
      ListTemplate.giftWishlist => l10n.templateGiftsItems,
      ListTemplate.movingHouse => l10n.templateMovingItems,
      ListTemplate.springCleaning => l10n.templateCleaningItems,
    }.split('|'))
      if (item.trim().isNotEmpty) item.trim(),
  ];
}
