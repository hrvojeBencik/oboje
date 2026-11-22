import 'package:flutter/widgets.dart';

import '../../core/theme/theme.dart';

/// Fades [child] in while it rises a few pixels, once, when it first
/// builds (motion.md, "Things arrive"). [index] staggers siblings by
/// `duration-fast / 3` each, capped so a long list never waits. With
/// Reduce Motion the child simply fades, with no rise and no stagger.
/// Inside a lazy list it keeps itself alive, so scrolling it away and back
/// never replays the entrance.
class AppEntrance extends StatefulWidget {
  const AppEntrance({super.key, this.index = 0, required this.child});

  final int index;
  final Widget child;

  @override
  State<AppEntrance> createState() => _AppEntranceState();
}

class _AppEntranceState extends State<AppEntrance>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  static const int _maxStagger = 6;
  static const double _rise = 12;

  // The stagger is the first part of one animation (an [Interval]), so
  // there is no timer to outlive the widget.
  late final AnimationController _controller = AnimationController(vsync: this);
  late Animation<double> _curve = const AlwaysStoppedAnimation<double>(0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.status != AnimationStatus.dismissed) return;
    final bool reduce = AppMotion.reduceMotion(context);
    final int step = widget.index.clamp(0, _maxStagger);
    final Duration delay = reduce
        ? Duration.zero
        : AppMotion.durationFast * (step / 3);
    final Duration total = delay + AppMotion.durationBase;
    _controller.duration = total;
    _curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: AppMotion.easeStandard,
      ),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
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
