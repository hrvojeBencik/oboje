import 'package:injectable/injectable.dart';

import '../../features/scan/domain/recognized_line.dart';
import '../../features/scan/domain/text_recognizer.dart';

/// [TextRecognizer] for [Environment.test]: returns [lines] (set by the
/// test) for any image and remembers the last path it was asked about.
/// [failNext] makes the next call throw, as a broken recogniser would.
@LazySingleton(as: TextRecognizer, env: [Environment.test])
class FakeTextRecognizer implements TextRecognizer {
  List<RecognizedLine> lines = const <RecognizedLine>[];
  String? lastPath;
  bool _failNext = false;

  void failNext() => _failNext = true;

  @override
  Future<List<RecognizedLine>> recognize(String imagePath) async {
    lastPath = imagePath;
    if (_failNext) {
      _failNext = false;
      throw StateError('recognition failed');
    }
    return lines;
  }
}
