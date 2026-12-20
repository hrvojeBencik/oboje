import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/scan/domain/list_text_parser.dart';
import 'package:oboje_app/features/scan/domain/recognized_line.dart';

List<String> parse(List<String> lines, {String? listName}) =>
    ListTextParser.parse(<RecognizedLine>[
      for (final String l in lines) RecognizedLine(l),
    ], listName: listName);

void main() {
  test('one item per line', () {
    expect(parse(<String>['mlijeko', 'kruh', 'jaja']), <String>[
      'mlijeko',
      'kruh',
      'jaja',
    ]);
  });

  test('strips bullets, dashes and checkboxes', () {
    expect(
      parse(<String>[
        '- mlijeko',
        '• kruh',
        '* jaja',
        '– sir',
        '— šunka',
        '[ ] maslac',
        '[x] jogurt',
        '☐ banane',
        '✓ jabuke',
        '( ) kava',
      ]),
      <String>[
        'mlijeko',
        'kruh',
        'jaja',
        'sir',
        'šunka',
        'maslac',
        'jogurt',
        'banane',
        'jabuke',
        'kava',
      ],
    );
  });

  test('strips numbering but keeps quantities', () {
    expect(
      parse(<String>[
        '1. Mehl',
        '2) 2 kg flour',
        '3: Milch 1,5 l',
        '4 Eier',
        '1.5 l Saft',
        '2x Butter',
      ]),
      <String>[
        'Mehl',
        '2 kg flour',
        'Milch 1,5 l',
        '4 Eier',
        '1.5 l Saft',
        '2x Butter',
      ],
    );
  });

  test('a bullet followed by a checkbox or a number', () {
    expect(parse(<String>['- [ ] latte', '- 1. uova']), <String>[
      'latte',
      'uova',
    ]);
  });

  test('handwriting noise: trailing punctuation and stray marks', () {
    expect(
      parse(<String>[
        'mlijeko ,',
        'kruh .',
        '_ jaja _',
        '| sir |',
        '~ maslac ~',
        'jabuke;',
      ]),
      <String>['mlijeko', 'kruh', 'jaja', 'sir', 'maslac', 'jabuke'],
    );
  });

  test('drops empty lines, single characters and non-text', () {
    expect(
      parse(<String>['', '   ', 'a', '-', '—', '12', '||', '5.', 'kava']),
      <String>['kava'],
    );
  });

  test('drops a heading that is the list name', () {
    expect(
      parse(<String>[
        'Vikend ručak',
        'meso',
        'salata',
      ], listName: 'vikend RUČAK'),
      <String>['meso', 'salata'],
    );
    expect(parse(<String>['Weekend:', 'Brot'], listName: 'Weekend'), <String>[
      'Brot',
    ]);
  });

  test('drops common headings in each language', () {
    expect(parse(<String>['Popis za kupnju', 'kruh']), <String>['kruh']);
    expect(parse(<String>['Shopping list', 'bread']), <String>['bread']);
    expect(parse(<String>['Einkaufsliste:', 'Brot']), <String>['Brot']);
    expect(parse(<String>['Lista de la compra', 'pan']), <String>['pan']);
    expect(parse(<String>['Lista della spesa', 'pane']), <String>['pane']);
    expect(parse(<String>['Liste de courses', 'pain']), <String>['pain']);
    expect(parse(<String>['Alışveriş listesi', 'ekmek']), <String>['ekmek']);
  });

  test('a heading is only dropped when it is the whole line', () {
    expect(parse(<String>['Kruh i popis']), <String>['Kruh i popis']);
  });

  test('joins a word split over two lines by a hyphen', () {
    expect(parse(<String>['čoko-', 'lada', 'kava']), <String>[
      'čokolada',
      'kava',
    ]);
  });

  test(
    'joins after a trailing conjunction; a trailing comma is a list separator',
    () {
      expect(parse(<String>['sir,', 'šunka', 'kruh']), <String>[
        'sir',
        'šunka',
        'kruh',
      ]);
      expect(parse(<String>['kruh i', 'maslac']), <String>['kruh i maslac']);
    },
  );

  test(
    'does not join when the next line starts with a capital or a bullet',
    () {
      expect(parse(<String>['sir i', 'Šunka']), <String>['sir i', 'Šunka']);
      expect(parse(<String>['kruh i', '- maslac']), <String>[
        'kruh i',
        'maslac',
      ]);
    },
  );

  test('does not join ordinary lines', () {
    expect(parse(<String>['mlijeko', 'kruh']), <String>['mlijeko', 'kruh']);
  });

  test('keeps duplicates and order', () {
    expect(parse(<String>['jaja', 'kruh', 'jaja']), <String>[
      'jaja',
      'kruh',
      'jaja',
    ]);
  });

  test('collapses whitespace', () {
    expect(parse(<String>['  2   kg    brašno  ']), <String>['2 kg brašno']);
  });

  test('realistic handwritten photo', () {
    expect(
      parse(<String>[
        'Za vikend',
        '1. mlijeko 2 l',
        '2. kruh',
        '3 ) jaja (10)',
        '- - sir',
        '□ jabuke 1 kg .',
        '/',
      ], listName: 'Za vikend'),
      <String>['mlijeko 2 l', 'kruh', 'jaja (10)', 'sir', 'jabuke 1 kg'],
    );
  });
}
