import 'package:flutter/widgets.dart';

import '../../core/theme/theme.dart';

/// Fades [child] in while it rises a few pixels, once, when it first
/// builds (motion.md, "Things arrive"). [index] staggers siblings by
/// `duration-fast / 3` each, capped so a long list never waits. With
/// Reduce Motion the child simply fades, with no rise and no stagger.
class AppEntrance extends StatefulWidget {
  const AppEntrance({super.key, this.index = 0, required this.child});

  final int index;
  final Widget child;

  @override
  State<AppEntrance> createState() => _AppEntranceState();
}

class _AppEntranceState extends State<AppEntrance>
    with SingleTickerProviderStateMixin {
  static const int _maxStagger = 6;
  static const double _rise = 12;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.durationBase,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.easeStandard,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.status != AnimationStatus.dismissed) return;
    final bool reduce = AppMotion.reduceMotion(context);
    final int step = widget.index.clamp(0, _maxStagger);
    final Duration delay = reduce
        ? Duration.zero
        : AppMotion.durationFast * (step / 3);
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduce = AppMotion.reduceMotion(context);
    return AnimatedBuilder(
      animation: _curve,
      builder: (BuildContext context, Widget? child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, reduce ? 0 : _rise * (1 - _curve.value)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}
