import 'demo_strings_en.dart';
import 'demo_strings_es.dart';
import 'demo_strings_de.dart';
import 'demo_strings_fr.dart';
import 'demo_strings_hr.dart';
import 'demo_strings_pt.dart';
import 'demo_strings_tr.dart';
import 'demo_strings_it.dart';

/// Every user-visible text the store demo seeds (list, item, category,
/// fund and event names, notes, partner names) plus the demo currency, for
/// one language.
///
/// The fields are all required, so a new translation fails to compile
/// until it is complete. Add a language with a `demo_strings_<code>.dart`
/// file defining `const DemoStrings demoStrings<Code> = DemoStrings(...)`
/// and one line in [demoStringsFor]; nothing else changes.
class DemoStrings {
  const DemoStrings({
    required this.currency,
    required this.anaName,
    required this.lukaName,
    required this.catGroceries,
    required this.catEatingOut,
    required this.catHome,
    required this.catTransport,
    required this.catGifts,
    required this.catFun,
    required this.ruleRent,
    required this.ruleStreaming,
    required this.ruleMusic,
    required this.ruleGym,
    required this.groceriesList,
    required this.milk,
    required this.eggs,
    required this.bananas,
    required this.openGroceries,
    required this.renovationList,
    required this.threeQuotes,
    required this.livingRoomPaint,
    required this.kitchenTiles,
    required this.newOven,
    required this.newOvenNote,
    required this.bathroomFaucet,
    required this.pendantLights,
    required this.bookElectrician,
    required this.romeList,
    required this.bookFlights,
    required this.bookHotel,
    required this.colosseumTickets,
    required this.vaticanTour,
    required this.trastevereDinner,
    required this.travelAdapters,
    required this.lunchNote,
    required this.romeFund,
    required this.sofaFund,
    required this.dinnerEvent,
    required this.dinnerLocation,
    required this.romeEvent,
    required this.anniversaryEvent,
    required this.gymEvent,
  });

  /// ISO 4217 code of the demo partnership's currency (EUR for all
  /// languages so far; a Turkish version may use TRY).
  final String currency;

  /// The demo couple's names; "Ana" and "Luka" unless a language overrides.
  final String anaName;
  final String lukaName;

  final String catGroceries;
  final String catEatingOut;
  final String catHome;

  /// Recurring expense names on the Recurring screen.
  final String ruleRent;
  final String ruleStreaming;
  final String ruleMusic;
  final String ruleGym;
  final String catTransport;
  final String catGifts;
  final String catFun;

  final String groceriesList;
  final String milk;
  final String eggs;
  final String bananas;

  /// The six unticked grocery items, in order: bread, tomatoes, pasta,
  /// parmesan, olive oil, coffee beans.
  final List<String> openGroceries;

  final String renovationList;
  final String threeQuotes;
  final String livingRoomPaint;
  final String kitchenTiles;
  final String newOven;
  final String newOvenNote;
  final String bathroomFaucet;
  final String pendantLights;
  final String bookElectrician;

  final String romeList;
  final String bookFlights;
  final String bookHotel;
  final String colosseumTickets;
  final String vaticanTour;
  final String trastevereDinner;
  final String travelAdapters;

  final String lunchNote;
  final String romeFund;
  final String sofaFund;

  final String dinnerEvent;
  final String dinnerLocation;
  final String romeEvent;
  final String anniversaryEvent;
  final String gymEvent;
}

/// The demo texts for [languageCode], English for any language without
/// its own file. The ONLY place that lists the demo locales.
DemoStrings demoStringsFor(String languageCode) {
  switch (languageCode) {
    case 'es':
      return demoStringsEs;
    case 'de':
      return demoStringsDe;
    case 'fr':
      return demoStringsFr;
    case 'hr':
      return demoStringsHr;
    case 'pt':
      return demoStringsPt;
    case 'tr':
      return demoStringsTr;
    case 'it':
      return demoStringsIt;
    default:
      return demoStringsEn;
  }
}
