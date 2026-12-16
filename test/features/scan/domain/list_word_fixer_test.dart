import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/scan/domain/list_word_fixer.dart';

void main() {
  group('fix', () {
    test('puts back the diacritics a quick hand leaves out', () {
      expect(ListWordFixer.fix('secer'), 'šećer');
      expect(ListWordFixer.fix('brasno'), 'brašno');
      expect(ListWordFixer.fix('sargarepa'), 'šargarepa');
      expect(ListWordFixer.fix('Cokolada'), 'Čokolada');
      expect(ListWordFixer.fix('2 kg brasna'), '2 kg brašna');
    });

    test('drops accents the recogniser made up', () {
      expect(ListWordFixer.fix('mlíjeko'), 'mlijeko');
    });

    test('repairs a misread letter in a longer grocery word', () {
      expect(ListWordFixer.fix('jabulee'), 'jabuke');
      expect(ListWordFixer.fix('paradajs'), 'paradajz');
      expect(ListWordFixer.fix('deterdzent'), 'deterdžent');
      expect(ListWordFixer.fix('detergent'), 'detergent');
      expect(ListWordFixer.fix('bananes'), 'bananes');
      expect(ListWordFixer.fix('tomatoes'), 'tomatoes');
      expect(ListWordFixer.fix('toothpaset'), 'toothpaste');
    });

    test('repairs garbled short words', () {
      expect(ListWordFixer.fix('jQja'), 'jaja');
      expect(ListWordFixer.fix('m1eko'), 'mleko');
    });

    test('keeps correct, inflected and unknown words as written', () {
      for (final String item in <String>[
        'mleko',
        'šećer',
        '2 kg krumpira',
        'jabukama',
        '6 piva',
        'sir',
        'luk',
        'milk',
        'eggs',
        'poklon za mamu',
        'Ana rođendan',
        '500g',
        '2kg',
      ]) {
        expect(ListWordFixer.fix(item), item, reason: item);
      }
    });

    test('does not guess short words that are one letter off', () {
      // "kora" is a real word one letter from "kola"; four letters is too
      // short to tell a misreading from a different word.
      expect(ListWordFixer.fix('kora'), 'kora');
      expect(ListWordFixer.fix('mila'), 'mila');
    });

    test('keeps the writer case', () {
      expect(ListWordFixer.fix('Secer'), 'Šećer');
      expect(ListWordFixer.fix('SECER'), 'ŠEĆER');
    });

    test('never rewrites Cyrillic into Latin', () {
      expect(ListWordFixer.fix('шећер'), 'шећер');
      expect(ListWordFixer.fix('хлеб'), 'хлеб');
    });
  });

  group('score', () {
    test('grocery words score above misreadings', () {
      expect(
        ListWordFixer.score('- mleko'),
        greaterThan(ListWordFixer.score('- mIeko')),
      );
      expect(
        ListWordFixer.score('hleb'),
        greaterThan(ListWordFixer.score('hlcb')),
      );
      expect(
        ListWordFixer.score('jaja'),
        greaterThan(ListWordFixer.score('jQja')),
      );
    });

    test('Cyrillic grocery words count too', () {
      expect(ListWordFixer.score('хлеб'), greaterThan(0));
    });
  });
}
