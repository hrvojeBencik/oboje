/// Upper-cases [input] and strips the accents of the languages the app
/// ships in, so receipt keywords match however the OCR rendered them
/// ("UKUPNO"/"Ukupno", "ZA PLATIŤI", "ÖDENECEK" -> "ODENECEK").
String foldForMatching(String input) {
  final StringBuffer out = StringBuffer();
  for (final int rune in input.runes) {
    final String ch = String.fromCharCode(rune);
    out.write(_folds[ch] ?? ch.toUpperCase());
  }
  return out.toString();
}

const Map<String, String> _folds = <String, String>{
  'č': 'C',
  'ć': 'C',
  'Č': 'C',
  'Ć': 'C',
  'ç': 'C',
  'Ç': 'C',
  'š': 'S',
  'Š': 'S',
  'ş': 'S',
  'Ş': 'S',
  'ß': 'SS',
  'ž': 'Z',
  'Ž': 'Z',
  'đ': 'D',
  'Đ': 'D',
  'ä': 'A',
  'Ä': 'A',
  'à': 'A',
  'á': 'A',
  'â': 'A',
  'ã': 'A',
  'À': 'A',
  'Á': 'A',
  'Â': 'A',
  'ö': 'O',
  'Ö': 'O',
  'ò': 'O',
  'ó': 'O',
  'ô': 'O',
  'õ': 'O',
  'Ò': 'O',
  'Ó': 'O',
  'ü': 'U',
  'Ü': 'U',
  'ù': 'U',
  'ú': 'U',
  'û': 'U',
  'Ù': 'U',
  'Ú': 'U',
  'é': 'E',
  'è': 'E',
  'ê': 'E',
  'ë': 'E',
  'É': 'E',
  'È': 'E',
  'Ê': 'E',
  'í': 'I',
  'ì': 'I',
  'î': 'I',
  'ï': 'I',
  'ı': 'I',
  'İ': 'I',
  'Í': 'I',
  'Ì': 'I',
  'ğ': 'G',
  'Ğ': 'G',
  'ñ': 'N',
  'Ñ': 'N',
};
