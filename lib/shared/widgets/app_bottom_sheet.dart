import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../core/haptics/app_haptics.dart';
import '../../core/theme/theme.dart';

/// Asks whether a sheet may close; see [showAppModalSheet].
typedef SheetDismissGuard = Future<bool> Function(BuildContext sheetContext);

/// Shows a modal sheet with the BottomSheet README chrome: `surface`
/// fill, `radius-xl` top corners, `shadow-sheet`, the `scrim` behind it.
/// It rises on the spring in `duration-slow`; with Reduce Motion it
/// appears in `duration-fast` without overshoot.
///
/// Dismissing: the sheet follows the finger 1:1 when dragged down from
/// anywhere (a scrollable inside it scrolls first and only hands over once
/// it is at its top), resists with a rubber band when pulled up past full
/// height, and closes when dragged further than a quarter of its height or
/// flung down; otherwise it springs back. The scrim fades with the drag
/// and a light selection haptic marks crossing the threshold. Taps never
/// start a drag, so keys and buttons inside keep working. A scrim tap or
/// system back also closes it.
///
/// Sheets with unsaved input pass [confirmDismiss]: it runs before any
/// user-initiated close (drag, scrim tap, system back) and resolves to
/// whether the sheet may close; on false the sheet springs back and stays.
/// A typical guard asks with `showAppConfirmDialog`, for example
/// ```dart
/// confirmDismiss: (BuildContext c) async =>
///     !form.isDirty || await showAppConfirmDialog(c, title: 'Discard?', ...),
/// ```
/// Closing from inside the sheet (`Navigator.pop`, e.g. after Save) never
/// asks. Set [enableDrag] to false to turn the drag off entirely.
///
/// [builder] provides the content, including its grabber and padding;
/// most callers want [AppBottomSheet.show], which adds them.
Future<T?> showAppModalSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool useSafeArea = false,
  bool enableDrag = true,
  SheetDismissGuard? confirmDismiss,
}) {
  final NavigatorState navigator = Navigator.of(context);
  return navigator.push<T>(
    _AppSheetRoute<T>(
      builder: builder,
      useSafeArea: useSafeArea,
      enableDrag: enableDrag,
      confirmDismiss: confirmDismiss,
      reduceMotion: AppMotion.reduceMotion(context),
      scrim: context.colors.scrim,
      barrierLabelText: MaterialLocalizations.of(context).scrimLabel,
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
    ),
  );
}

class _AppSheetRoute<T> extends PopupRoute<T> {
  _AppSheetRoute({
    required this.builder,
    required this.useSafeArea,
    required this.enableDrag,
    required this.confirmDismiss,
    required this.reduceMotion,
    required this.scrim,
    required this.barrierLabelText,
    required this.capturedThemes,
  });

  final WidgetBuilder builder;
  final bool useSafeArea;
  final bool enableDrag;
  final SheetDismissGuard? confirmDismiss;
  final bool reduceMotion;
  final Color scrim;
  final String barrierLabelText;
  final CapturedThemes capturedThemes;

  @override
  Duration get transitionDuration =>
      reduceMotion ? AppMotion.durationFast : AppMotion.durationSlow;

  @override
  Duration get reverseTransitionDuration =>
      reduceMotion ? AppMotion.durationFast : AppMotion.durationBase;

  // The sheet draws its own scrim so it can fade with the drag.
  @override
  bool get barrierDismissible => false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => barrierLabelText;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return capturedThemes.wrap(
      _SheetHost(
        route: this,
        animation: animation,
        child: Builder(builder: builder),
      ),
    );
  }
}

/// Stops the sheet's inner scroll views from moving while the sheet itself
/// is being dragged.
class _SheetScrollPhysics extends ClampingScrollPhysics {
  const _SheetScrollPhysics({required this.isSheetDragging, super.parent});

  final bool Function() isSheetDragging;

  @override
  _SheetScrollPhysics applyTo(ScrollPhysics? ancestor) => _SheetScrollPhysics(
    isSheetDragging: isSheetDragging,
    parent: buildParent(ancestor),
  );

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) =>
      isSheetDragging() ? 0 : super.applyPhysicsToUserOffset(position, offset);
}

class _SheetHost extends StatefulWidget {
  const _SheetHost({
    required this.route,
    required this.animation,
    required this.child,
  });

  final _AppSheetRoute<dynamic> route;
  final Animation<double> animation;
  final Widget child;

  @override
  State<_SheetHost> createState() => _SheetHostState();
}

class _SheetHostState extends State<_SheetHost>
    with SingleTickerProviderStateMixin {
  /// Fraction of the height past which a release dismisses.
  static const double _dismissFraction = 0.25;

  /// Downward fling speed (logical px/s) that dismisses.
  static const double _flingVelocity = 700;

  /// Movement before a drag counts as a drag; a tap never gets there.
  static const double _slop = 8;

  /// Vertical offset of the sheet in px: positive is down, negative the
  /// rubber-banded overshoot upwards.
  late final AnimationController _offset = AnimationController.unbounded(
    vsync: this,
  );
  final GlobalKey _sheetKey = GlobalKey();
  final VelocityTracker _tracker = VelocityTracker.withKind(
    PointerDeviceKind.touch,
  );

  int? _pointer;
  Offset _acc = Offset.zero;
  bool _dragging = false;
  bool _closing = false;
  bool _confirming = false;
  bool _pastThreshold = false;
  bool _atTop = true;
  double _raw = 0;

  bool get _guarded => widget.route.confirmDismiss != null;

  double get _height {
    final RenderObject? box = _sheetKey.currentContext?.findRenderObject();
    if (box is RenderBox && box.hasSize) return box.size.height;
    return MediaQuery.sizeOf(context).height;
  }

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  void _onDown(PointerDownEvent e) {
    if (_pointer != null || _closing || _confirming) return;
    _pointer = e.pointer;
    _acc = Offset.zero;
    _raw = 0;
    _tracker.addPosition(e.timeStamp, e.position);
  }

  void _onMove(PointerMoveEvent e) {
    if (e.pointer != _pointer) return;
    _tracker.addPosition(e.timeStamp, e.position);
    if (!_dragging) {
      if (!_atTop) {
        _acc = Offset.zero;
        return;
      }
      _acc = Offset(_acc.dx + e.delta.dx, math.max(0, _acc.dy + e.delta.dy));
      if (_acc.dy > _slop && _acc.dy > _acc.dx.abs()) {
        _dragging = true;
        _raw = _acc.dy - _slop;
        _pastThreshold = false;
        _offset.value = _raw;
      }
      return;
    }
    _raw += e.delta.dy;
    _offset.value = _raw >= 0 ? _raw : _rubberBand(_raw);
    final bool past = _raw > _height * _dismissFraction;
    if (past != _pastThreshold) {
      _pastThreshold = past;
      AppHaptics.selection();
    }
  }

  /// Resistance for pulling up past full height: approaches a limit.
  static double _rubberBand(double raw) {
    const double limit = 120;
    return -limit * (1 - 1 / (-raw * 0.55 / limit + 1));
  }

  void _onUp(PointerEvent e) {
    if (e.pointer != _pointer) return;
    _pointer = null;
    if (!_dragging) return;
    _dragging = false;
    final double velocity = e is PointerUpEvent
        ? _tracker.getVelocity().pixelsPerSecond.dy
        : 0;
    final bool dismiss =
        e is PointerUpEvent &&
        (_raw > _height * _dismissFraction || velocity > _flingVelocity) &&
        velocity > -_flingVelocity;
    if (dismiss) {
      unawaited(_close(velocity: velocity));
    } else {
      _springBack(velocity);
    }
  }

  void _springBack(double velocity) {
    if (!mounted) return;
    if (AppMotion.reduceMotion(context)) {
      unawaited(
        _offset.animateTo(
          0,
          duration: AppMotion.durationFast,
          curve: AppMotion.easeStandard,
        ),
      );
    } else {
      unawaited(
        _offset.animateWith(
          SpringSimulation(AppMotion.spring, _offset.value, 0, velocity),
        ),
      );
    }
  }

  /// Closes after the guard (if any) agrees, sliding the rest of the way
  /// off from wherever the finger left it.
  Future<void> _close({double velocity = 0}) async {
    if (_closing || _confirming) return;
    final SheetDismissGuard? guard = widget.route.confirmDismiss;
    if (guard != null) {
      _confirming = true;
      final bool ok = await guard(context);
      _confirming = false;
      if (!mounted) return;
      if (!ok) {
        _springBack(0);
        return;
      }
    }
    if (!mounted) return;
    _closing = true;
    final NavigatorState navigator = Navigator.of(context);
    final double distance = _height - _offset.value;
    if (_offset.value > 0 && distance > 0) {
      final double seconds = distance / math.max(velocity, 900);
      final Duration d = AppMotion.reduceMotion(context)
          ? AppMotion.durationFast
          : Duration(
              milliseconds: (seconds * 1000).round().clamp(
                AppMotion.durationFast.inMilliseconds,
                AppMotion.durationBase.inMilliseconds,
              ),
            );
      await _offset.animateTo(_height, duration: d, curve: Curves.easeOut);
      if (!mounted) return;
    }
    navigator.pop();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis == Axis.vertical) {
      _atTop = n.metrics.pixels <= n.metrics.minScrollExtent;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final _AppSheetRoute<dynamic> route = widget.route;
    final bool reduce = route.reduceMotion;
    Widget sheet = Material(
      type: MaterialType.transparency,
      child: AppKeyboardInset(child: AppSheetSurface(child: widget.child)),
    );
    if (route.enableDrag) {
      sheet = NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            physics: _SheetScrollPhysics(isSheetDragging: () => _dragging),
          ),
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: _onDown,
            onPointerMove: _onMove,
            onPointerUp: _onUp,
            onPointerCancel: _onUp,
            child: sheet,
          ),
        ),
      );
    }
    if (route.useSafeArea) {
      sheet = SafeArea(bottom: false, child: sheet);
    }
    return PopScope(
      canPop: !_guarded,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) unawaited(_close());
      },
      child: AnimatedBuilder(
        animation: Listenable.merge(<Listenable>[widget.animation, _offset]),
        builder: (BuildContext context, Widget? child) {
          final double v = widget.animation.value;
          final Curve curve = reduce
              ? AppMotion.easeStandard
              : (widget.animation.status == AnimationStatus.reverse
                    ? AppMotion.easeExit
                    : AppMotion.easeSpring);
          final double t = curve.transform(v);
          final double h = _height;
          final double drag = h <= 0 ? 0 : (_offset.value / h).clamp(0.0, 1.0);
          final Color scrim = route.scrim;
          return Stack(
            children: [
              Positioned.fill(
                child: ModalBarrier(
                  color: scrim.withValues(alpha: scrim.a * v * (1 - drag)),
                  dismissible: true,
                  onDismiss: () => unawaited(_close()),
                  semanticsLabel: route.barrierLabelText,
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: IgnorePointer(
                  ignoring: _closing,
                  child: Transform.translate(
                    offset: Offset(0, _offset.value),
                    child: FractionalTranslation(
                      key: _sheetKey,
                      translation: Offset(0, 1 - t),
                      child: child,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        child: sheet,
      ),
    );
  }
}

/// Lifts [child] above the on-screen keyboard.
///
/// `showModalBottomSheet` does not react to `MediaQuery.viewInsets`: the
/// route anchors the sheet to the bottom of the screen, so the keyboard
/// covers whatever input sits there. This pads the sheet by the keyboard's
/// height (animating with it) and then strips the inset from the
/// `MediaQuery` below, so sheet contents neither pad for it a second time
/// nor size themselves against the full screen height. Constraints passed
/// down shrink by the same amount, so a tall sheet scrolls its content
/// instead of overflowing.
class AppKeyboardInset extends StatelessWidget {
  const AppKeyboardInset({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    final double keyboard = media.viewInsets.bottom;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboard),
      child: MediaQuery(
        data: media.copyWith(
          viewInsets: media.viewInsets.copyWith(bottom: 0),
          size: Size(media.size.width, media.size.height - keyboard),
        ),
        child: child,
      ),
    );
  }
}

/// The sheet's own surface: `surface`, `radius-xl` top corners and
/// `shadow-sheet`.
class AppSheetSurface extends StatelessWidget {
  const AppSheetSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const Key('appSheetSurface'),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.radiusXl),
        ),
        boxShadow: context.colors.shadowSheet,
      ),
      child: child,
    );
  }
}

/// The 36 by 5 grabber in `line` at the top of every sheet.
class AppSheetGrabber extends StatelessWidget {
  const AppSheetGrabber({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        key: const Key('appSheetGrabber'),
        width: 36,
        height: 5,
        decoration: BoxDecoration(
          color: context.colors.line,
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    );
  }
}

/// Modal bottom sheet (BottomSheet README): grabber, an optional [title]
/// in `title`, then [child], with `space-6` side and bottom padding. The
/// height fits the content up to 90% of the screen, then the content
/// scrolls under the pinned grabber. See [showAppModalSheet] for the drag
/// to dismiss and [confirmDismiss].
abstract class AppBottomSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    String? title,
    SheetDismissGuard? confirmDismiss,
  }) {
    return showAppModalSheet<T>(
      context,
      confirmDismiss: confirmDismiss,
      builder: (BuildContext sheetContext) {
        final double maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.9;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: AppSpacing.space3),
                  child: AppSheetGrabber(),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.space6,
                      AppSpacing.space3,
                      AppSpacing.space6,
                      AppSpacing.space6,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title != null) ...[
                          Text(title, style: sheetContext.textStyles.title),
                          const SizedBox(height: AppSpacing.space3),
                        ],
                        child,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
