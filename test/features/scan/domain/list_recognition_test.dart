import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/scan/domain/list_recognition.dart';
import 'package:oboje_app/features/scan/domain/recognized_line.dart';

RecognizedLine line(
  String text,
  double top, {
  int pass = 0,
  double left = 0.1,
  double? confidence,
  List<String> candidates = const <String>[],
}) => RecognizedLine(
  text,
  left: left,
  top: top,
  width: 0.4,
  height: 0.05,
  pass: pass,
  confidence: confidence,
  candidates: candidates,
);

List<String> texts(List<RecognizedLine> lines) => <String>[
  for (final RecognizedLine l in lines) l.text,
];

void main() {
  test('no lines, nothing back', () {
    expect(ListRecognition.resolve(const <RecognizedLine>[]), isEmpty);
  });

  test('one pass: picks the candidate that is a grocery word', () {
    final List<RecognizedLine> out = ListRecognition.resolve(<RecognizedLine>[
      line('- mIeko', 0.1, candidates: <String>['- mIeko', '- mleko']),
      line('hlcb', 0.2, candidates: <String>['hlcb', 'hleb', 'hlab']),
      line('poklon', 0.3, candidates: <String>['poklon', 'paklon']),
    ]);
    expect(texts(out), <String>['- mleko', 'hleb', 'poklon']);
  });

  test('two passes: the base is the pass that reads like a list', () {
    final List<RecognizedLine> out = ListRecognition.resolve(<RecognizedLine>[
      // Pass 0: English language correction mangled the Serbian words.
      line('melee', 0.1, confidence: 1),
      line('help', 0.2, confidence: 1),
      line('sugar', 0.3, confidence: 1),
      // Pass 1: no correction.
      line('mleko', 0.1, pass: 1, confidence: 0.5),
      line('hleb', 0.2, pass: 1, confidence: 0.5),
      line('secer', 0.3, pass: 1, confidence: 0.5),
    ]);
    expect(texts(out), <String>['mleko', 'hleb', 'secer']);
  });

  test('lines borrow a better reading from the other pass', () {
    final List<RecognizedLine> out = ListRecognition.resolve(<RecognizedLine>[
      line('mleko', 0.1),
      line('jQja', 0.2),
      line('hleb', 0.3),
      line('mleko', 0.1, pass: 1),
      line('jaja', 0.2, pass: 1),
      line('hlcb', 0.3, pass: 1),
    ]);
    expect(texts(out), <String>['mleko', 'jaja', 'hleb']);
  });

  test('a grocery line only the other pass found is added in place', () {
    final List<RecognizedLine> out = ListRecognition.resolve(<RecognizedLine>[
      line('mleko', 0.1),
      line('hleb', 0.3),
      line('banane', 0.4),
      line('mleko', 0.1, pass: 1),
      line('jaja', 0.2, pass: 1),
      line('x7', 0.5, pass: 1),
    ]);
    expect(texts(out), <String>['mleko', 'jaja', 'hleb', 'banane']);
  });

  test('two columns on one row stay two lines', () {
    final List<RecognizedLine> out = ListRecognition.resolve(<RecognizedLine>[
      line('mleko', 0.1, left: 0.05),
      line('banane', 0.1, left: 0.55),
      line('mleko', 0.1, left: 0.05, pass: 1),
      line('banane', 0.1, left: 0.55, pass: 1),
    ]);
    expect(texts(out), <String>['mleko', 'banane']);
  });
}
