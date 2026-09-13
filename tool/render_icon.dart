// Renders the Twogether logo mark (two interlaced arcs) to PNG files for
// the app icon, Android adaptive icon foreground, and launch screen assets.
//
// Pure Dart — run with `dart run tool/render_icon.dart` (no Flutter needed).
//
// The mark matches the SVG used across design/canvas/*.dc.html:
//   <svg viewBox="0 0 48 48" stroke="#D89A88" stroke-width="3.5"
//        stroke-linecap="round" fill="none">
//     <path d="M14 30a10 10 0 1 1 10-10"/>
//     <path d="M34 18a10 10 0 1 1-10 10"/>
//   </svg>
//
// Each `a10 10 0 1 1 dx dy` command is a 270° circular arc. The two arcs
// below are the pre-computed centers/angles for those paths (SVG
// endpoint-to-center arc conversion, done by hand since rx == ry and the
// rotation is 0):
//   Arc A: center (14, 20), r = 10, sweeps from 90°  to 360° (i.e. +270°)
//   Arc B: center (34, 28), r = 10, sweeps from 270° to 540° (i.e. +270°)

import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const double _viewBoxSize = 48;
const double _strokeWidth = 3.5;
img.ColorRgba8 get _background => img.ColorRgba8(0xF5, 0xEF, 0xE6, 255);
img.ColorRgba8 get _accent => img.ColorRgba8(0xD8, 0x9A, 0x88, 255);
img.ColorRgba8 get _transparent => img.ColorRgba8(0, 0, 0, 0);

class _Arc {
  const _Arc(this.cx, this.cy, this.startDeg, this.sweepDeg);

  final double cx;
  final double cy;
  final double startDeg;
  final double sweepDeg;
}

const List<_Arc> _arcs = <_Arc>[_Arc(14, 20, 90, 270), _Arc(34, 28, 270, 270)];

/// Renders the mark into a square [size]x[size] image.
///
/// [markScale] is the fraction of the canvas the 48-unit view box occupies
/// (the mark is centered). [transparentBackground] draws the mark on a
/// transparent canvas instead of filling it with the app background color.
img.Image _renderMark(
  int size, {
  required double markScale,
  required bool transparentBackground,
}) {
  final img.Image image = img.Image(width: size, height: size, numChannels: 4);
  img.fill(image, color: transparentBackground ? _transparent : _background);

  final double pixelsPerUnit = (size * markScale) / _viewBoxSize;
  final double offset = (size - _viewBoxSize * pixelsPerUnit) / 2;
  final double strokeRadiusPx = (_strokeWidth * pixelsPerUnit) / 2;

  for (final _Arc arc in _arcs) {
    final double radiusPx = 10 * pixelsPerUnit;
    final double arcLengthPx = (arc.sweepDeg / 360) * 2 * math.pi * radiusPx;
    final int samples = math.max(400, (arcLengthPx / 2).ceil());

    for (int i = 0; i <= samples; i++) {
      final double t = i / samples;
      final double angleDeg = arc.startDeg + arc.sweepDeg * t;
      final double angleRad = angleDeg * math.pi / 180;
      final double vx = arc.cx + 10 * math.cos(angleRad);
      final double vy = arc.cy + 10 * math.sin(angleRad);

      final double px = offset + vx * pixelsPerUnit;
      final double py = offset + vy * pixelsPerUnit;

      img.fillCircle(
        image,
        x: px.round(),
        y: py.round(),
        radius: strokeRadiusPx.round(),
        color: _accent,
        antialias: true,
      );
    }
  }

  return image;
}

void _writePng(img.Image image, String path) {
  final File file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(img.encodePng(image));
  stdout.writeln('Wrote $path (${image.width}x${image.height})');
}

void main() {
  // App icon: opaque background, mark fills the canvas as designed.
  _writePng(
    _renderMark(1024, markScale: 1.0, transparentBackground: false),
    'assets/icon/icon.png',
  );

  // Android adaptive icon foreground: transparent background, mark scaled
  // down so it sits inside the adaptive icon safe zone.
  _writePng(
    _renderMark(1024, markScale: 0.6, transparentBackground: true),
    'assets/icon/icon_foreground.png',
  );

  // iOS launch screen mark, 1x/2x/3x (120/240/360 px), transparent bg.
  const Map<String, int> launchSizes = <String, int>{
    'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png': 120,
    'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@2x.png': 240,
    'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@3x.png': 360,
  };
  launchSizes.forEach((String path, int size) {
    _writePng(
      _renderMark(size, markScale: 0.9, transparentBackground: true),
      path,
    );
  });

  // Android launch screen mark, one per density bucket, transparent bg.
  const Map<String, int> androidLaunchSizes = <String, int>{
    'android/app/src/main/res/mipmap-mdpi/launch_mark.png': 120,
    'android/app/src/main/res/mipmap-hdpi/launch_mark.png': 180,
    'android/app/src/main/res/mipmap-xhdpi/launch_mark.png': 240,
    'android/app/src/main/res/mipmap-xxhdpi/launch_mark.png': 360,
    'android/app/src/main/res/mipmap-xxxhdpi/launch_mark.png': 480,
  };
  androidLaunchSizes.forEach((String path, int size) {
    _writePng(
      _renderMark(size, markScale: 0.9, transparentBackground: true),
      path,
    );
  });
}
