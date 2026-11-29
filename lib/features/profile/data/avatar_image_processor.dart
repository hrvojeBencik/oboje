import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Turns any picked photo into the avatar that gets uploaded: the centre
/// square of the photo, at most [size] px a side, as a JPEG.
abstract final class AvatarImageProcessor {
  static const int size = 512;
  static const int _quality = 85;

  /// Decoding and encoding run on a background isolate so the UI stays
  /// smooth. Throws a [FormatException] when [bytes] is not an image.
  static Future<Uint8List> process(Uint8List bytes) =>
      Isolate.run(() => squareJpeg(bytes));

  /// The synchronous work behind [process].
  static Uint8List squareJpeg(Uint8List bytes) {
    final img.Image? decoded = _decode(bytes);
    if (decoded == null) {
      throw const FormatException('not an image');
    }
    final img.Image upright = img.bakeOrientation(decoded);
    final int side = upright.width < upright.height
        ? upright.width
        : upright.height;
    final img.Image square = img.copyCrop(
      upright,
      x: (upright.width - side) ~/ 2,
      y: (upright.height - side) ~/ 2,
      width: side,
      height: side,
    );
    final img.Image sized = side > size
        ? img.copyResize(
            square,
            width: size,
            height: size,
            interpolation: img.Interpolation.average,
          )
        : square;
    return img.encodeJpg(sized, quality: _quality);
  }

  /// `decodeImage` returns null for unknown formats but may also throw on
  /// short garbage; both mean "not an image".
  static img.Image? _decode(Uint8List bytes) {
    try {
      return img.decodeImage(bytes);
    } catch (_) {
      return null;
    }
  }
}
