/// Words that mark the final total of a receipt, in the app's languages and
/// the region's (Croatian/Serbian/Bosnian, German, Spanish, Italian, French,
/// Turkish, Portuguese, English). All compared upper-case without accents
/// (see `foldForMatching`).
library;

/// Phrases that name the amount to pay, nothing else.
const List<String> kStrongTotalPhrases = <String>[
  'ZA PLATITI',
  'ZA UPLATU',
  'ZA NAPLATU',
  'UKUPAN IZNOS',
  'IZNOS RACUNA',
  'ZU ZAHLEN',
  'ZAHLBETRAG',
  'GESAMTBETRAG',
  'ENDBETRAG',
  'TOTAL A PAGAR',
  'A PAGAR',
  'TOTAL A PAYER',
  'NET A PAYER',
  'A PAYER',
  'DA PAGARE',
  'TOTALE DA PAGARE',
  'ODENECEK',
  'GENEL TOPLAM',
  'AMOUNT DUE',
  'BALANCE DUE',
  'TOTAL DUE',
  'GRAND TOTAL',
  'TOTAL TO PAY',
];

/// Words that usually, but not always, name the final total.
const List<String> kWeakTotalPhrases = <String>[
  'UKUPNO',
  'UKUPAN',
  'TOTAL',
  'TOTALE',
  'SUMME',
  'GESAMT',
  'GESAMTSUMME',
  'IMPORTE',
  'IMPORTO',
  'TOPLAM',
  'MONTANT',
  'SUMA',
  'TOTALT',
];

/// Rows with these are never the total: sub-totals, change, cash handed
/// over, discounts, tips and points.
const List<String> kNeverTotalPhrases = <String>[
  'SUBTOTAL',
  'SUB TOTAL',
  'SUBTOTALE',
  'MEDUZBROJ',
  'MEDUZBIR',
  'ZWISCHENSUMME',
  'ZWISCHENTOTAL',
  'SOUS TOTAL',
  'SOUSTOTAL',
  'ARA TOPLAM',
  'POVRAT',
  'POVRACAJ',
  'KUSUR',
  'GOTOVINA',
  'GOTOVINOM',
  'GOTOVIN',
  'CASH',
  'EFECTIVO',
  'CONTANTI',
  'CONTANTE',
  'DINHEIRO',
  'TROCO',
  'DESCONTO',
  'BARGELD',
  'MONNAIE',
  'RABAT',
  'RUCKGELD',
  'RESTGELD',
  'GEGEBEN',
  'BAR',
  'RESTO',
  'CAMBIO',
  'RESTE',
  'RENDU',
  'ESPECES',
  'NAKIT',
  'PARA USTU',
  'CHANGE',
  'TENDERED',
  'BODOVI',
  'POPUST',
  'DISCOUNT',
  'RABATT',
  'SCONTO',
  'REMISE',
  'INDIRIM',
  'USTEDA',
  'SAVINGS',
  'TIP',
  'NAPOJNICA',
  'TRINKGELD',
  'PROPINA',
  'MANCIA',
  'PUANI',
  'POINTS',
  'DESCUENTO',
  'DEPOZIT',
  'DEPOSIT',
];

/// Tax rows (VAT breakdowns): excluded unless the row says the total
/// includes the tax ("UKUPNO S PDV-OM").
const List<String> kTaxPhrases = <String>[
  'PDV',
  'POREZ',
  'POREZA',
  'MWST',
  'UST',
  'STEUER',
  'IVA',
  'KDV',
  'TAX',
  'VAT',
  'TVA',
  'TAXE',
  'IMPOSTA',
  'IMPOSTO',
  'PDV-A',
];

/// Phrases saying a total already contains the tax.
const List<String> kTaxIncludedPhrases = <String>[
  'S PDV',
  'SA PDV',
  'INKL',
  'INCL',
  'INCLUDED',
  'INCLUIDO',
  'INCLUSIVO',
  'COMPRIS',
  'TTC',
  'DAHIL',
  'MIT MWST',
  'WITH VAT',
  'WITH TAX',
  'BRUTTO',
];

/// Legacy-currency markers on Croatian receipts of 2023, which showed the
/// total in euro and again in kuna: the kuna row must not win.
const List<String> kLegacyCurrencyPhrases = <String>['HRK', 'KUNA', 'KN'];

/// Serbian fiscal receipts are printed in Cyrillic, which ML Kit's Latin model
/// (Android) spells with the Latin letters and digits that look alike:
/// "Укупан износ" comes back as "YKynaH M3H0C". These patterns match those
/// spellings, already folded, of the few words the fiscal layout uses.
const String _n = '[HN]';
const String _p = '[NP]';
const String _i = '(?:[MNUVW]|VI|LI)';
const String _o = '[O0]';
const String _z = '[3Z]';

/// "Укупан износ".
const List<String> kStrongTotalLookalikes = <String>[
  '[YV]K[YV]${_p}A$_n\\s*$_i$_z$_n$_o[CS]',
];

/// "Готовина", "Повраћај".
const List<String> kNeverTotalLookalikes = <String>[
  '[FGIL]${_o}T$_o[B8]$_i${_n}A',
  '$_p$_o[B8S]PA[HTC]AJ',
];

/// "порез", "пореза".
const List<String> kTaxLookalikes = <String>['$_p${_o}PE${_z}A?'];

/// A single regex matching any of [phrases] or of the raw [patterns].
RegExp anyPhrase(
  List<String> phrases, [
  List<String> patterns = const <String>[],
]) {
  final String any = <String>[
    for (final String p in phrases)
      p.split(' ').map(RegExp.escape).join(r'\s*'),
    ...patterns,
  ].join('|');
  return RegExp('(?<![A-Z0-9])(?:$any)(?![A-Z0-9])');
}
