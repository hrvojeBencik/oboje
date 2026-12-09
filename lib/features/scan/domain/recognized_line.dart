/// One line of text found in a photo by the platform's on-device text
/// recognition, in reading order. The box is normalised to 0..1 of the image
/// with a top-left origin; a recogniser without geometry reports zeros and
/// the parsers then fall back to the order of the lines alone.
class RecognizedLine {
  const RecognizedLine(
    this.text, {
    this.left = 0,
    this.top = 0,
    this.width = 0,
    this.height = 0,
  });

  /// Decodes a line sent over the `text_recognition` channel.
  factory RecognizedLine.fromMap(Map<Object?, Object?> map) => RecognizedLine(
    (map['text'] as String?) ?? '',
    left: (map['left'] as num?)?.toDouble() ?? 0,
    top: (map['top'] as num?)?.toDouble() ?? 0,
    width: (map['width'] as num?)?.toDouble() ?? 0,
    height: (map['height'] as num?)?.toDouble() ?? 0,
  );

  final String text;
  final double left;
  final double top;
  final double width;
  final double height;

  /// Whether the line carries a usable box.
  bool get hasBox => height > 0;

  double get centerY => top + height / 2;
  double get bottom => top + height;

  @override
  String toString() => 'RecognizedLine($text)';
}
