import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:twogether_app/core/util/locale_case.dart';
import 'package:twogether_app/features/lists/domain/suggestions/item_suggestions.dart';
import 'package:twogether_app/features/store_demo/demo_strings/demo_strings.dart';

void main() {
  tearDown(() => Intl.defaultLocale = null);

  group('upperCase / lowerCase', () {
    test('Turkish: i to İ, ı to I', () {
      expect(upperCase('istanbul ılık', languageCode: 'tr'), 'İSTANBUL ILIK');
      expect(lowerCase('IŞIK İNCE', languageCode: 'tr'), 'ışık ince');
    });

    test('other languages keep the standard mapping', () {
      expect(upperCase('istanbul', languageCode: 'en'), 'ISTANBUL');
      expect(lowerCase('ISTANBUL', languageCode: 'de'), 'istanbul');
      expect(upperCase('čšž', languageCode: 'hr'), 'ČŠŽ');
    });

    test('follows the app language by default', () {
      Intl.defaultLocale = 'tr';
      expect(upperCase('ilk'), 'İLK');
      Intl.defaultLocale = 'en_US';
      expect(upperCase('ilk'), 'ILK');
      Intl.defaultLocale = 'tr_TR';
      expect(lowerCase('IRMAK'), 'ırmak');
    });
  });

  group('foldCase', () {
    test('treats i, ı, İ and I as equal', () {
      expect(foldCase('Işık İnce'), foldCase('isik ince'.replaceAll('s', 'ş')));
      expect(foldCase('I'), 'i');
      expect(foldCase('ı'), 'i');
      expect(foldCase('İ'), 'i');
      expect(foldCase('İSTANBUL'), 'istanbul');
    });
  });

  test('suggestion matching ignores Turkish dotted/dotless i', () {
    expect(normalizeItemText('  IRMAK  süt '), normalizeItemText('irmak süt'));
    expect(normalizeItemText('İrmik'), normalizeItemText('ırmik'));
  });

  group('demoStringsFor', () {
    test('falls back to English for an unknown language', () {
      expect(demoStringsFor('xx').groceriesList, 'Groceries');
      expect(demoStringsFor('hr').groceriesList, 'Namirnice');
      expect(demoStringsFor('en').currency, 'EUR');
    });
  });

  test('foldAccents matches typed confirmations across keyboards', () {
    expect(foldAccents('izbrisi'), foldAccents('IZBRIŠI'));
    expect(foldAccents('sil'), foldAccents('SİL'));
    expect(foldAccents('SIL'), foldAccents('SİL'));
    expect(foldAccents('loschen'), foldAccents('LÖSCHEN'));
    expect(foldAccents('delete'), isNot(foldAccents('DELETED')));
  });
}
