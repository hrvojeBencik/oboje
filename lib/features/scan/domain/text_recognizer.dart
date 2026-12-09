import 'recognized_line.dart';

/// Reads the text in a photo, on the device. Implemented over a platform
/// channel (Apple Vision, Google ML Kit); a fake serves tests.
abstract class TextRecognizer {
  /// Recognises the text in the image file at [imagePath], in reading order.
  /// An unreadable or empty image gives an empty list.
  Future<List<RecognizedLine>> recognize(String imagePath);
}
