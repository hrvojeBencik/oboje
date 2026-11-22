import 'package:flutter/widgets.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart'
    show AppleLogoPainter;

/// The Apple logo for "Continue with Apple", in the button's foreground
/// colour (from the surrounding [IconTheme]), as Apple's guidelines ask.
class AppleLogo extends StatelessWidget {
  const AppleLogo({super.key, this.height = 18});

  final double height;

  @override
  Widget build(BuildContext context) {
    final Color color = IconTheme.of(context).color ?? const Color(0xFF000000);
    return ExcludeSemantics(
      child: SizedBox(
        // The painter's own proportions (sign_in_with_apple's button).
        width: height * 25 / 31,
        height: height,
        child: CustomPaint(painter: AppleLogoPainter(color: color)),
      ),
    );
  }
}

/// Google's four-colour "G" for "Continue with Google", always in its own
/// colours, as Google's branding guidelines ask.
class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: const CustomPaint(painter: _GooglePainter()),
    ),
  );
}

class _GooglePainter extends CustomPainter {
  const _GooglePainter();

  /// Google's own "G" in a 48 × 48 box (the sign-in button asset).
  static const List<(int, String)> _parts = <(int, String)>[
    (
      0xFFEA4335,
      'M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 '
          '14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 '
          '9.5z',
    ),
    (
      0xFF4285F4,
      'M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 '
          '5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z',
    ),
    (
      0xFFFBBC05,
      'M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C'
          '.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z',
    ),
    (
      0xFF34A853,
      'M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 '
          '2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 '
          '24 48z',
    ),
  ];

  static final List<(Color, Path)> _paths = <(Color, Path)>[
    for (final (int color, String d) in _parts) (Color(color), parseSvgPath(d)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48, size.height / 48);
    for (final (Color color, Path path) in _paths) {
      canvas.drawPath(path, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A minimal SVG path-data reader: M, L, H, V, C, S and Z, absolute and
/// relative, with repeated arguments. Enough for the logo above.
@visibleForTesting
Path parseSvgPath(String d) {
  final Path path = Path();
  final Iterable<RegExpMatch> tokens = RegExp(
    r'[MmLlHhVvCcSsZz]|-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?',
  ).allMatches(d);
  final List<String> t = <String>[for (final RegExpMatch m in tokens) m[0]!];
  int i = 0;
  String cmd = 'M';
  double x = 0, y = 0, startX = 0, startY = 0;
  double? lastCx, lastCy;
  bool isCmd(String s) => RegExp(r'^[A-Za-z]$').hasMatch(s);
  double next() => double.parse(t[i++]);

  while (i < t.length) {
    if (isCmd(t[i])) cmd = t[i++];
    final bool rel = cmd == cmd.toLowerCase();
    final double ox = rel ? x : 0, oy = rel ? y : 0;
    switch (cmd.toUpperCase()) {
      case 'M':
        x = ox + next();
        y = oy + next();
        path.moveTo(x, y);
        startX = x;
        startY = y;
        // Further pairs after a move are lines.
        cmd = rel ? 'l' : 'L';
        lastCx = null;
      case 'L':
        x = ox + next();
        y = oy + next();
        path.lineTo(x, y);
        lastCx = null;
      case 'H':
        x = ox + next();
        path.lineTo(x, y);
        lastCx = null;
      case 'V':
        y = oy + next();
        path.lineTo(x, y);
        lastCx = null;
      case 'C':
        final double x1 = ox + next(), y1 = oy + next();
        final double x2 = ox + next(), y2 = oy + next();
        x = ox + next();
        y = oy + next();
        path.cubicTo(x1, y1, x2, y2, x, y);
        lastCx = x2;
        lastCy = y2;
      case 'S':
        final double x1 = lastCx == null ? x : 2 * x - lastCx;
        final double y1 = lastCy == null || lastCx == null ? y : 2 * y - lastCy;
        final double x2 = ox + next(), y2 = oy + next();
        x = ox + next();
        y = oy + next();
        path.cubicTo(x1, y1, x2, y2, x, y);
        lastCx = x2;
        lastCy = y2;
      case 'Z':
        path.close();
        x = startX;
        y = startY;
        lastCx = null;
    }
  }
  return path;
}
