/// Const catalogue of the ISO 4217 currencies that are active today, with
/// the display data money formatting needs. Pure Dart: it never touches
/// locale data, so it works before any locale is initialised.
library;

/// One currency: ISO [code], English [name], display [symbol] (the code when
/// there is no well-known symbol), [digits] of minor units per ISO 4217 and
/// whether the symbol is written after the amount in common usage.
class Currency {
  const Currency(
    this.code,
    this.name,
    this.symbol,
    this.digits, {
    this.symbolAfter = false,
  });

  final String code;
  final String name;
  final String symbol;

  /// Minor-unit digits: 0 (JPY), 2 (EUR), 3 (KWD) or 4 (CLF).
  final int digits;

  /// True for "42,80 kr", false for "€42,80".
  final bool symbolAfter;
}

/// Digits used for a code that is not in the catalogue.
const int fallbackCurrencyDigits = 2;

/// Looks up [code] in O(1); null when the catalogue does not know it.
Currency? currencyByCode(String code) => _byCode[code];

/// Minor-unit digits of [code], [fallbackCurrencyDigits] when unknown.
int currencyDigits(String code) =>
    _byCode[code]?.digits ?? fallbackCurrencyDigits;

/// Symbol for an ISO currency code, e.g. EUR -> "€". Falls back to the code
/// itself when the code is unknown.
String currencySymbol(String code) => _byCode[code]?.symbol ?? code;

/// The currency commonly used in the ISO 3166 [regionCode] (e.g. "HR" ->
/// "EUR"), or null when unknown. Derived from a built-in table, so it needs
/// no locale data and no extra package.
String? currencyForRegion(String? regionCode) {
  if (regionCode == null) return null;
  final String region = regionCode.toUpperCase();
  if (_euroRegions.contains(region)) return 'EUR';
  return _regionCurrencies[region];
}

const Set<String> _euroRegions = <String>{
  'AT', 'BE', 'BG', 'CY', 'DE', 'EE', 'ES', 'FI', 'FR', 'GR', 'HR', 'IE', //
  'IT', 'LT', 'LU', 'LV', 'MT', 'NL', 'PT', 'SI', 'SK', 'AD', 'MC', 'SM',
  'VA', 'ME', 'XK',
};

const Map<String, String> _regionCurrencies = <String, String>{
  'US': 'USD', 'GB': 'GBP', 'CH': 'CHF', 'LI': 'CHF', 'RS': 'RSD', //
  'BA': 'BAM', 'MK': 'MKD', 'AL': 'ALL', 'RO': 'RON', 'HU': 'HUF',
  'CZ': 'CZK', 'PL': 'PLN', 'SE': 'SEK', 'NO': 'NOK', 'DK': 'DKK',
  'IS': 'ISK', 'TR': 'TRY', 'UA': 'UAH', 'RU': 'RUB', 'BY': 'BYN',
  'MD': 'MDL', 'GE': 'GEL', 'AM': 'AMD', 'AZ': 'AZN', 'KZ': 'KZT',
  'CA': 'CAD', 'MX': 'MXN', 'BR': 'BRL', 'AR': 'ARS', 'CL': 'CLP',
  'CO': 'COP', 'PE': 'PEN', 'UY': 'UYU', 'AU': 'AUD', 'NZ': 'NZD',
  'JP': 'JPY', 'CN': 'CNY', 'HK': 'HKD', 'TW': 'TWD', 'KR': 'KRW',
  'IN': 'INR', 'PK': 'PKR', 'BD': 'BDT', 'LK': 'LKR', 'ID': 'IDR',
  'MY': 'MYR', 'SG': 'SGD', 'TH': 'THB', 'VN': 'VND', 'PH': 'PHP',
  'IL': 'ILS', 'AE': 'AED', 'SA': 'SAR', 'QA': 'QAR', 'KW': 'KWD',
  'BH': 'BHD', 'OM': 'OMR', 'JO': 'JOD', 'EG': 'EGP', 'MA': 'MAD',
  'TN': 'TND', 'DZ': 'DZD', 'NG': 'NGN', 'KE': 'KES', 'GH': 'GHS',
  'ZA': 'ZAR', 'TZ': 'TZS', 'UG': 'UGX',
};

final Map<String, Currency> _byCode = <String, Currency>{
  for (final Currency c in currencyCatalogue) c.code: c,
};

/// Every active ISO 4217 currency, alphabetical by code.
const List<Currency> currencyCatalogue = <Currency>[
  Currency('AED', 'United Arab Emirates Dirham', 'AED', 2),
  Currency('AFN', 'Afghan Afghani', 'AFN', 2),
  Currency('ALL', 'Albanian Lek', 'Lek', 2, symbolAfter: true),
  Currency('AMD', 'Armenian Dram', '֏', 2, symbolAfter: true),
  Currency('AOA', 'Angolan Kwanza', 'Kz', 2, symbolAfter: true),
  Currency('ARS', 'Argentine Peso', 'AR\$', 2),
  Currency('AUD', 'Australian Dollar', 'A\$', 2),
  Currency('AWG', 'Aruban Florin', 'ƒ', 2),
  Currency('AZN', 'Azerbaijani Manat', '₼', 2, symbolAfter: true),
  Currency(
    'BAM',
    'Bosnia-Herzegovina Convertible Mark',
    'KM',
    2,
    symbolAfter: true,
  ),
  Currency('BBD', 'Barbadian Dollar', 'Bds\$', 2),
  Currency('BDT', 'Bangladeshi Taka', '৳', 2),
  Currency('BHD', 'Bahraini Dinar', 'BHD', 3),
  Currency('BIF', 'Burundian Franc', 'FBu', 0),
  Currency('BMD', 'Bermudian Dollar', 'BD\$', 2),
  Currency('BND', 'Brunei Dollar', 'B\$', 2),
  Currency('BOB', 'Bolivian Boliviano', 'Bs.', 2),
  Currency('BRL', 'Brazilian Real', 'R\$', 2),
  Currency('BSD', 'Bahamian Dollar', 'B\$', 2),
  Currency('BTN', 'Bhutanese Ngultrum', 'Nu.', 2),
  Currency('BWP', 'Botswana Pula', 'P', 2),
  Currency('BYN', 'Belarusian Ruble', 'Br', 2, symbolAfter: true),
  Currency('BZD', 'Belize Dollar', 'BZ\$', 2),
  Currency('CAD', 'Canadian Dollar', 'CA\$', 2),
  Currency('CDF', 'Congolese Franc', 'FC', 2),
  Currency('CHF', 'Swiss Franc', 'CHF', 2),
  Currency('CLF', 'Chilean Unit of Account (UF)', 'UF', 4),
  Currency('CLP', 'Chilean Peso', 'CL\$', 0),
  Currency('CNY', 'Chinese Yuan', 'CN¥', 2),
  Currency('COP', 'Colombian Peso', 'CO\$', 2),
  Currency('CRC', 'Costa Rican Colón', '₡', 2),
  Currency('CUP', 'Cuban Peso', 'CUP', 2),
  Currency('CVE', 'Cape Verdean Escudo', 'CVE', 2),
  Currency('CZK', 'Czech Koruna', 'Kč', 2, symbolAfter: true),
  Currency('DJF', 'Djiboutian Franc', 'Fdj', 0),
  Currency('DKK', 'Danish Krone', 'kr.', 2, symbolAfter: true),
  Currency('DOP', 'Dominican Peso', 'RD\$', 2),
  Currency('DZD', 'Algerian Dinar', 'DZD', 2),
  Currency('EGP', 'Egyptian Pound', 'E£', 2),
  Currency('ERN', 'Eritrean Nakfa', 'ERN', 2),
  Currency('ETB', 'Ethiopian Birr', 'ETB', 2),
  Currency('EUR', 'Euro', '€', 2),
  Currency('FJD', 'Fijian Dollar', 'FJ\$', 2),
  Currency('FKP', 'Falkland Islands Pound', 'FK£', 2),
  Currency('GBP', 'British Pound', '£', 2),
  Currency('GEL', 'Georgian Lari', '₾', 2),
  Currency('GHS', 'Ghanaian Cedi', 'GH₵', 2),
  Currency('GIP', 'Gibraltar Pound', 'GI£', 2),
  Currency('GMD', 'Gambian Dalasi', 'GMD', 2),
  Currency('GNF', 'Guinean Franc', 'FG', 0),
  Currency('GTQ', 'Guatemalan Quetzal', 'Q', 2),
  Currency('GYD', 'Guyanese Dollar', 'GY\$', 2),
  Currency('HKD', 'Hong Kong Dollar', 'HK\$', 2),
  Currency('HNL', 'Honduran Lempira', 'HNL', 2),
  Currency('HTG', 'Haitian Gourde', 'HTG', 2),
  Currency('HUF', 'Hungarian Forint', 'Ft', 2, symbolAfter: true),
  Currency('IDR', 'Indonesian Rupiah', 'Rp', 2),
  Currency('ILS', 'Israeli New Shekel', '₪', 2),
  Currency('INR', 'Indian Rupee', '₹', 2),
  Currency('IQD', 'Iraqi Dinar', 'IQD', 3),
  Currency('IRR', 'Iranian Rial', 'IRR', 2),
  Currency('ISK', 'Icelandic Króna', 'kr', 0, symbolAfter: true),
  Currency('JMD', 'Jamaican Dollar', 'J\$', 2),
  Currency('JOD', 'Jordanian Dinar', 'JOD', 3),
  Currency('JPY', 'Japanese Yen', '¥', 0),
  Currency('KES', 'Kenyan Shilling', 'KSh', 2),
  Currency('KGS', 'Kyrgyzstani Som', 'сом', 2, symbolAfter: true),
  Currency('KHR', 'Cambodian Riel', '៛', 2),
  Currency('KMF', 'Comorian Franc', 'CF', 0),
  Currency('KPW', 'North Korean Won', 'KPW', 2),
  Currency('KRW', 'South Korean Won', '₩', 0),
  Currency('KWD', 'Kuwaiti Dinar', 'KWD', 3),
  Currency('KYD', 'Cayman Islands Dollar', 'CI\$', 2),
  Currency('KZT', 'Kazakhstani Tenge', '₸', 2),
  Currency('LAK', 'Lao Kip', '₭', 2),
  Currency('LBP', 'Lebanese Pound', 'L£', 2),
  Currency('LKR', 'Sri Lankan Rupee', 'Rs', 2),
  Currency('LRD', 'Liberian Dollar', 'L\$', 2),
  Currency('LSL', 'Lesotho Loti', 'LSL', 2),
  Currency('LYD', 'Libyan Dinar', 'LYD', 3),
  Currency('MAD', 'Moroccan Dirham', 'DH', 2, symbolAfter: true),
  Currency('MDL', 'Moldovan Leu', 'lei', 2, symbolAfter: true),
  Currency('MGA', 'Malagasy Ariary', 'Ar', 2),
  Currency('MKD', 'Macedonian Denar', 'ден.', 2, symbolAfter: true),
  Currency('MMK', 'Myanmar Kyat', 'K', 2),
  Currency('MNT', 'Mongolian Tögrög', '₮', 2),
  Currency('MOP', 'Macanese Pataca', 'MOP\$', 2),
  Currency('MRU', 'Mauritanian Ouguiya', 'UM', 2),
  Currency('MUR', 'Mauritian Rupee', 'Rs', 2),
  Currency('MVR', 'Maldivian Rufiyaa', 'Rf', 2),
  Currency('MWK', 'Malawian Kwacha', 'MK', 2),
  Currency('MXN', 'Mexican Peso', 'MX\$', 2),
  Currency('MYR', 'Malaysian Ringgit', 'RM', 2),
  Currency('MZN', 'Mozambican Metical', 'MT', 2, symbolAfter: true),
  Currency('NAD', 'Namibian Dollar', 'N\$', 2),
  Currency('NGN', 'Nigerian Naira', '₦', 2),
  Currency('NIO', 'Nicaraguan Córdoba', 'C\$', 2),
  Currency('NOK', 'Norwegian Krone', 'kr', 2, symbolAfter: true),
  Currency('NPR', 'Nepalese Rupee', 'Rs', 2),
  Currency('NZD', 'New Zealand Dollar', 'NZ\$', 2),
  Currency('OMR', 'Omani Rial', 'OMR', 3),
  Currency('PAB', 'Panamanian Balboa', 'B/.', 2),
  Currency('PEN', 'Peruvian Sol', 'S/', 2),
  Currency('PGK', 'Papua New Guinean Kina', 'PGK', 2),
  Currency('PHP', 'Philippine Peso', '₱', 2),
  Currency('PKR', 'Pakistani Rupee', 'Rs', 2),
  Currency('PLN', 'Polish Złoty', 'zł', 2, symbolAfter: true),
  Currency('PYG', 'Paraguayan Guaraní', '₲', 0),
  Currency('QAR', 'Qatari Riyal', 'QAR', 2),
  Currency('RON', 'Romanian Leu', 'lei', 2, symbolAfter: true),
  Currency('RSD', 'Serbian Dinar', 'din.', 2, symbolAfter: true),
  Currency('RUB', 'Russian Ruble', '₽', 2, symbolAfter: true),
  Currency('RWF', 'Rwandan Franc', 'FRw', 0),
  Currency('SAR', 'Saudi Riyal', 'SAR', 2),
  Currency('SBD', 'Solomon Islands Dollar', 'SI\$', 2),
  Currency('SCR', 'Seychellois Rupee', 'SR', 2),
  Currency('SDG', 'Sudanese Pound', 'SDG', 2),
  Currency('SEK', 'Swedish Krona', 'kr', 2, symbolAfter: true),
  Currency('SGD', 'Singapore Dollar', 'S\$', 2),
  Currency('SHP', 'Saint Helena Pound', 'SH£', 2),
  Currency('SLE', 'Sierra Leonean Leone', 'Le', 2),
  Currency('SOS', 'Somali Shilling', 'Sh', 2),
  Currency('SRD', 'Surinamese Dollar', 'Sr\$', 2),
  Currency('SSP', 'South Sudanese Pound', 'SS£', 2),
  Currency('STN', 'São Tomé and Príncipe Dobra', 'Db', 2),
  Currency('SVC', 'Salvadoran Colón', 'SVC', 2),
  Currency('SYP', 'Syrian Pound', 'SYP', 2),
  Currency('SZL', 'Swazi Lilangeni', 'E', 2),
  Currency('THB', 'Thai Baht', '฿', 2),
  Currency('TJS', 'Tajikistani Somoni', 'SM', 2),
  Currency('TMT', 'Turkmenistani Manat', 'TMT', 2),
  Currency('TND', 'Tunisian Dinar', 'TND', 3),
  Currency('TOP', 'Tongan Paʻanga', 'T\$', 2),
  Currency('TRY', 'Turkish Lira', '₺', 2),
  Currency('TTD', 'Trinidad and Tobago Dollar', 'TT\$', 2),
  Currency('TWD', 'New Taiwan Dollar', 'NT\$', 2),
  Currency('TZS', 'Tanzanian Shilling', 'TSh', 2),
  Currency('UAH', 'Ukrainian Hryvnia', '₴', 2, symbolAfter: true),
  Currency('UGX', 'Ugandan Shilling', 'USh', 0),
  Currency('USD', 'US Dollar', '\$', 2),
  Currency('UYU', 'Uruguayan Peso', '\$U', 2),
  Currency('UZS', 'Uzbekistani Som', 'soʻm', 2, symbolAfter: true),
  Currency('VES', 'Venezuelan Bolívar', 'Bs.S', 2),
  Currency('VND', 'Vietnamese Dong', '₫', 0, symbolAfter: true),
  Currency('VUV', 'Vanuatu Vatu', 'VT', 0),
  Currency('WST', 'Samoan Tala', 'WS\$', 2),
  Currency('XAF', 'Central African CFA Franc', 'FCFA', 0, symbolAfter: true),
  Currency('XCD', 'East Caribbean Dollar', 'EC\$', 2),
  Currency('XCG', 'Caribbean Guilder', 'Cg', 2),
  Currency('XOF', 'West African CFA Franc', 'CFA', 0, symbolAfter: true),
  Currency('XPF', 'CFP Franc', 'CFPF', 0, symbolAfter: true),
  Currency('YER', 'Yemeni Rial', 'YER', 2),
  Currency('ZAR', 'South African Rand', 'R', 2),
  Currency('ZMW', 'Zambian Kwacha', 'ZK', 2),
  Currency('ZWG', 'Zimbabwe Gold', 'ZiG', 2),
];
