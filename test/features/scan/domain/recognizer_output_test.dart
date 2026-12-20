import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/scan/domain/list_recognition.dart';
import 'package:oboje_app/features/scan/domain/list_text_parser.dart';
import 'package:oboje_app/features/scan/domain/list_word_fixer.dart';
import 'package:oboje_app/features/scan/domain/receipt_parser.dart';
import 'package:oboje_app/features/scan/domain/receipt_scan.dart';
import 'package:oboje_app/features/scan/domain/recognized_line.dart';

/// Real recogniser output for rendered receipts and a handwriting-style list
/// (fixtures: `## image`, then left, top, width, height, text per line).
Map<String, List<RecognizedLine>> load(String name) {
  final Map<String, List<RecognizedLine>> out = {};
  late List<RecognizedLine> current;
  for (final String line in File(
    'test/features/scan/fixtures/$name.tsv',
  ).readAsLinesSync()) {
    if (line.startsWith('## ')) {
      current = out[line.substring(3).replaceAll('.jpg', '')] = [];
      continue;
    }
    final List<String> c = line.split('\t');
    if (c.length < 5) continue;
    current.add(
      RecognizedLine(
        c[4],
        left: double.parse(c[0]),
        top: double.parse(c[1]),
        width: double.parse(c[2]),
        height: double.parse(c[3]),
      ),
    );
  }
  return out;
}

void main() {
  final DateTime today = DateTime(2026, 12, 10);
  for (final String engine in <String>['apple_vision', 'android_mlkit']) {
    final Map<String, List<RecognizedLine>> images = load(engine);
    for (final (String image, int cents, DateTime? date)
        in <(String, int, DateTime?)>[
          ('rs_cyr', 121998, DateTime(2026, 12, 8)),
          ('rs_lat', 251998, DateTime(2026, 12, 7)),
          ('hr', 1078, DateTime(2026, 12, 5)),
          ('de', 1073, DateTime(2026, 12, 4)),
        ]) {
      test('$engine: $image', () {
        final ReceiptScan scan = ReceiptParser.parse(
          images[image]!,
          today: today,
        );
        expect(scan.totalCents, cents);
        expect(scan.date, date);
      });
    }

    test('$engine: handwritten list', () {
      final List<String> items = ListTextParser.parse(images['list']!);
      expect(items, contains('2 kg krumpira'));
      // ML Kit misreads two of the handwritten words.
      expect(items, containsAll(<String>['kruh', 'maslac', '6 piva']));
      expect(items, hasLength(7));
    });

    test('$engine: handwritten list, words repaired', () {
      final List<String> items = <String>[
        for (final String item in ListTextParser.parse(
          ListRecognition.resolve(images['list']!),
        ))
          ListWordFixer.fix(item),
      ];
      // Both engines' misreadings ("mlíjeko", "jQja", "jabulee") come out
      // as written.
      expect(items, <String>[
        'mlijeko',
        '2 kg krumpira',
        'jaja',
        'kruh',
        'maslac',
        '6 piva',
        'jabuke',
      ]);
    });
  }
}
