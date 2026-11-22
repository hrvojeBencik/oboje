import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';

/// The welcome and sign-in background: a field of small line icons from a
/// couple's life together (lists, money, plans, trips), like a messaging
/// app's chat wallpaper, drifting slowly on the diagonal. A soft accent
/// glow sits behind the logo, and the field fades into `bg` towards
/// [fadeFrom] so whatever sits on top stays easy to read.
///
/// The icons are painted once into their own layer; the drift only moves
/// that layer. With Reduce Motion the field stands still.
class AuthBackdrop extends StatefulWidget {
  const AuthBackdrop({
    super.key,
    this.glowCenter = const Alignment(0, -0.35),
    this.fadeFrom = 0.55,
    this.clearAt,
    this.child,
  });

  /// Where the accent glow is centred.
  final Alignment glowCenter;

  /// From this fraction of the height down, the icons fade out into `bg`.
  final double fadeFrom;

  /// Where the field opens up so the logo and text on top of it stand on
  /// a clean background; `null` keeps the field whole.
  final Alignment? clearAt;

  final Widget? child;

  /// One tile of the repeating pattern, in logical pixels.
  static const double tile = 300;

  @override
  State<AuthBackdrop> createState() => _AuthBackdropState();
}

class _AuthBackdropState extends State<AuthBackdrop>
    with SingleTickerProviderStateMixin {
  // One full loop moves the field by exactly one tile, so it never jumps.
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 48),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduceMotion(context)) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color ink = c.text.withValues(alpha: dark ? 0.075 : 0.06);
    final Widget field = AnimatedBuilder(
      animation: _drift,
      builder: (BuildContext context, Widget? child) {
        const double t = AuthBackdrop.tile;
        return Transform.translate(
          offset: Offset(-t * _drift.value, -t * _drift.value),
          child: child,
        );
      },
      child: OverflowBox(
        alignment: Alignment.topLeft,
        maxWidth: double.infinity,
        maxHeight: double.infinity,
        child: LayoutBuilder(
          builder: (BuildContext context, _) {
            final Size screen = MediaQuery.sizeOf(context);
            return RepaintBoundary(
              child: CustomPaint(
                size: Size(
                  screen.width + AuthBackdrop.tile,
                  screen.height + AuthBackdrop.tile,
                ),
                painter: _IconFieldPainter(ink),
              ),
            );
          },
        ),
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: c.bg),
        ClipRect(
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (Rect r) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: const [Color(0xFFFFFFFF), Color(0x00FFFFFF)],
              stops: [widget.fadeFrom, math.min(1, widget.fadeFrom + 0.3)],
            ).createShader(r),
            child: switch (widget.clearAt) {
              null => field,
              final Alignment at => ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (Rect r) => RadialGradient(
                  center: at,
                  radius: 0.62,
                  colors: const [Color(0x00FFFFFF), Color(0xFFFFFFFF)],
                  stops: const [0.55, 1],
                ).createShader(r),
                child: field,
              ),
            },
          ),
        ),
        // The glow behind the logo.
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: widget.glowCenter,
                radius: 0.9,
                colors: [
                  c.accent.withValues(alpha: dark ? 0.22 : 0.12),
                  c.accent.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
        ?widget.child,
      ],
    );
  }
}

/// Paints the repeating icon tile across its whole size.
class _IconFieldPainter extends CustomPainter {
  _IconFieldPainter(this.color);

  final Color color;

  static const List<IconData> _icons = <IconData>[
    Icons.shopping_cart_outlined,
    Icons.favorite_border_rounded,
    Icons.calendar_today_outlined,
    Icons.flight_takeoff_rounded,
    Icons.card_giftcard_outlined,
    Icons.local_cafe_outlined,
    Icons.checklist_rounded,
    Icons.savings_outlined,
    Icons.home_outlined,
    Icons.restaurant_outlined,
    Icons.luggage_outlined,
    Icons.local_florist_outlined,
    Icons.receipt_long_outlined,
    Icons.movie_outlined,
    Icons.beach_access_outlined,
    Icons.cake_outlined,
    Icons.shopping_bag_outlined,
    Icons.pets_outlined,
    Icons.music_note_outlined,
    Icons.celebration_outlined,
  ];

  /// Icon centres inside one tile, as fractions, staggered so no row or
  /// column lines up. Sizes and tilts come from a fixed seed, so every
  /// launch shows the same field.
  static final List<(Offset, IconData, double, double)> _tile = () {
    final math.Random r = math.Random(7);
    const int rows = 5, cols = 5;
    final List<IconData> order = <IconData>[..._icons, ..._icons]..shuffle(r);
    return <(Offset, IconData, double, double)>[
      for (int row = 0; row < rows; row++)
        for (int col = 0; col < cols; col++)
          (
            Offset(
              (col +
                      0.5 +
                      (row.isOdd ? 0.5 : 0) +
                      (r.nextDouble() - 0.5) * 0.5) /
                  cols,
              (row + 0.5 + (r.nextDouble() - 0.5) * 0.45) / rows,
            ),
            order[row * cols + col],
            18 + r.nextDouble() * 8,
            (r.nextDouble() - 0.5) * 0.7,
          ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    const double t = AuthBackdrop.tile;
    final Map<(IconData, double), TextPainter> cache =
        <(IconData, double), TextPainter>{};
    TextPainter glyph(IconData icon, double size) =>
        cache.putIfAbsent((icon, size), () {
          return TextPainter(
            text: TextSpan(
              text: String.fromCharCode(icon.codePoint),
              style: TextStyle(
                fontFamily: icon.fontFamily,
                package: icon.fontPackage,
                fontSize: size,
                color: color,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
        });

    for (double ty = 0; ty < size.height; ty += t) {
      for (double tx = 0; tx < size.width; tx += t) {
        for (final (Offset at, IconData icon, double s, double tilt) in _tile) {
          // Odd rows overhang the tile; wrap them back in.
          final double cx = tx + (at.dx % 1) * t;
          final double cy = ty + at.dy * t;
          final TextPainter p = glyph(icon, s.roundToDouble());
          canvas
            ..save()
            ..translate(cx, cy)
            ..rotate(tilt);
          p.paint(canvas, Offset(-p.width / 2, -p.height / 2));
          canvas.restore();
        }
      }
    }
    for (final TextPainter p in cache.values) {
      p.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant _IconFieldPainter oldDelegate) =>
      oldDelegate.color != color;
}
