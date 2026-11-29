import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:oboje_app/features/profile/data/avatar_image_processor.dart';

Uint8List _png(int width, int height) {
  final img.Image image = img.Image(width: width, height: height);
  // Left half red, right half blue.
  for (final img.Pixel p in image) {
    p.setRgb(p.x < width ~/ 2 ? 255 : 0, 0, p.x < width ~/ 2 ? 0 : 255);
  }
  return img.encodePng(image);
}

void main() {
  test(
    'crops a landscape photo to its centre square and downsizes it',
    () async {
      final Uint8List out = await AvatarImageProcessor.process(_png(1600, 800));

      final img.Image result = img.decodeJpg(out)!;
      expect(result.width, AvatarImageProcessor.size);
      expect(result.height, AvatarImageProcessor.size);
      // The centre square of a 1600x800 photo is x 400..1200: red | blue.
      expect(result.getPixel(40, 256).r, greaterThan(200));
      expect(result.getPixel(470, 256).b, greaterThan(200));
    },
  );

  test('crops a portrait photo to a square', () {
    final img.Image result = img.decodeJpg(
      AvatarImageProcessor.squareJpeg(_png(300, 900)),
    )!;
    expect(result.width, 300);
    expect(result.height, 300);
  });

  test('never upscales a small photo', () {
    final img.Image result = img.decodeJpg(
      AvatarImageProcessor.squareJpeg(_png(64, 64)),
    )!;
    expect(result.width, 64);
  });

  test('rejects bytes that are not an image', () {
    expect(
      AvatarImageProcessor.process(Uint8List.fromList(<int>[1, 2, 3])),
      throwsFormatException,
    );
  });
}
