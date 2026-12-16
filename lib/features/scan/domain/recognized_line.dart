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
    this.confidence,
    this.pass = 0,
    this.candidates = const <String>[],
  });

  /// Decodes a line sent over the `text_recognition` channel.
  factory RecognizedLine.fromMap(Map<Object?, Object?> map) => RecognizedLine(
    (map['text'] as String?) ?? '',
    left: (map['left'] as num?)?.toDouble() ?? 0,
    top: (map['top'] as num?)?.toDouble() ?? 0,
    width: (map['width'] as num?)?.toDouble() ?? 0,
    height: (map['height'] as num?)?.toDouble() ?? 0,
    confidence: (map['confidence'] as num?)?.toDouble(),
    pass: (map['pass'] as num?)?.toInt() ?? 0,
    candidates: <String>[
      for (final Object? c in (map['candidates'] as List<Object?>?) ?? const [])
        if (c is String && c.trim().isNotEmpty) c.trim(),
    ],
  );

  final String text;
  final double left;
  final double top;
  final double width;
  final double height;

  /// The recogniser's confidence in [text], 0..1; null when it gives none.
  final double? confidence;

  /// Which reading of the photo this line came from. A handwritten list is
  /// read more than once (with and without language correction, or plain
  /// and high-contrast); receipts have a single pass 0.
  final int pass;

  /// Other readings of the same line, best first, [text] included when the
  /// recogniser offers alternatives; empty otherwise.
  final List<String> candidates;

  /// A copy with [text] replaced.
  RecognizedLine withText(String value) => RecognizedLine(
    value,
    left: left,
    top: top,
    width: width,
    height: height,
    confidence: confidence,
    pass: pass,
    candidates: candidates,
  );

  /// Whether the line carries a usable box.
  bool get hasBox => height > 0;

  double get centerY => top + height / 2;
  double get bottom => top + height;

  @override
  String toString() => 'RecognizedLine($text)';
}
