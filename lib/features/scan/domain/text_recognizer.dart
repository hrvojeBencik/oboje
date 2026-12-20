import 'recognized_line.dart';

/// Reads the text in a photo, on the device. Implemented over a platform
/// channel (Apple Vision, Google ML Kit); a fake serves tests.
abstract class TextRecognizer {
  /// Recognises the text in the image file at [imagePath], in reading order.
  /// An unreadable or empty image gives an empty list.
  Future<List<RecognizedLine>> recognize(String imagePath);

  /// Reads a photo of a handwritten list. The platform reads it more than
  /// once with settings for handwriting; each pass comes back in reading
  /// order, tagged with [RecognizedLine.pass], with confidences and
  /// alternative readings where the platform has them. `ListRecognition`
  /// turns that into one line per written line.
  Future<List<RecognizedLine>> recognizeList(String imagePath);
}
