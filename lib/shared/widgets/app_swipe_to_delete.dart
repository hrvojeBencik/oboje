import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../core/di/injection.dart';
import '../../core/haptics/app_haptics.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/prefs/hint_store.dart';
import '../../core/theme/theme.dart';

/// How far the first row slides left during the one-time peek.
const double kSwipePeekDistance = 64;

/// How long after the row appears the peek starts.
const Duration kSwipePeekDelay = Duration(milliseconds: 700);

/// Swipe-left-to-delete for one row, shared by every list that has it.
///
/// * The row and the red delete background are both clipped to
///   [borderRadius], so the first and last row of a grouped card keep the
///   card's outer corners while they move (use [BorderRadius.zero], the
///   default, for rows in the middle of a card). The moving tile is
///   clipped to the same radius, so its right-hand corners stay rounded
///   as it slides.
/// * Discoverability: with a [peekKey] the row slides left by
///   [kSwipePeekDistance] once, revealing the delete action, and springs
///   back. The key names the surface (for example `'swipe:items'`): it is
///   claimed in [HintStore] the first time, so the peek runs once per
///   surface per device. With Reduce Motion there is no peek; a one-line
///   caption under the row says the same instead. Pass [peekKey] on one
///   row per surface (the first).
/// * Accessibility: a "Delete" custom action runs the same confirm and
///   delete path as the swipe.
///
/// Give it a unique `key`: the row is removed by identity once dismissed.
class AppSwipeToDelete extends StatefulWidget {
  const AppSwipeToDelete({
    required Key super.key,
    required this.child,
    this.onDismissed,
    this.confirmDismiss,
    this.onUpdate,
    this.borderRadius = BorderRadius.zero,
    this.peekKey,
    this.hintStore,
  });

  final Widget child;

  /// Called once the row has been swiped away (or deleted through the
  /// accessibility action).
  final VoidCallback? onDismissed;

  /// Asks before deleting; `false` springs the row back.
  final Future<bool?> Function()? confirmDismiss;

  /// Haptic for crossing the delete threshold. Defaults to
  /// [AppHaptics.swipeThreshold]; pass a no-op for a swipe that opens a
  /// confirm dialog of its own.
  final DismissUpdateCallback? onUpdate;

  /// Corners of this row within its group.
  final BorderRadius borderRadius;

  /// Marks this row as the one that peeks for its surface. `null`: never.
  final String? peekKey;

  /// Where the "seen" flag lives. Defaults to the registered [HintStore],
  /// or an in-memory one when there is no dependency graph.
  final HintStore? hintStore;

  /// Radii for row [index] of [count] in a card with [radius] corners:
  /// the first row rounds its top corners, the last its bottom corners.
  static BorderRadius radiusFor(int index, int count, double radius) {
    final Radius r = Radius.circular(radius);
    return BorderRadius.vertical(
      top: index == 0 ? r : Radius.zero,
      bottom: index == count - 1 ? r : Radius.zero,
    );
  }

  @override
  State<AppSwipeToDelete> createState() => _AppSwipeToDeleteState();
}

final HintStore _fallbackHintStore = MemoryHintStore();

/// Test hook: forgets what the in-memory fallback store has shown.
@visibleForTesting
void resetSwipeHintFallback() =>
    (_fallbackHintStore as MemoryHintStore).seen.clear();

class _AppSwipeToDeleteState extends State<AppSwipeToDelete>
    with SingleTickerProviderStateMixin {
  late final AnimationController _peek = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  // 0 -> 1 out, a short hold, then back with the light-bounce curve.
  late final Animation<double> _offset = TweenSequence<double>(
    <TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 0,
          end: 1,
        ).chain(CurveTween(curve: AppMotion.easeStandard)),
        weight: 30,
      ),
      TweenSequenceItem<double>(tween: ConstantTween<double>(1), weight: 25),
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 1,
          end: 0,
        ).chain(CurveTween(curve: AppMotion.easeSpring)),
        weight: 45,
      ),
    ],
  ).animate(_peek);

  Timer? _timer;
  bool _scheduled = false;
  bool _showCaption = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduled || widget.peekKey == null) return;
    _scheduled = true;
    _timer = Timer(kSwipePeekDelay, _startHint);
  }

  HintStore get _store =>
      widget.hintStore ??
      (getIt.isRegistered<HintStore>()
          ? getIt<HintStore>()
          : _fallbackHintStore);

  Future<void> _startHint() async {
    final String? key = widget.peekKey;
    if (key == null || !mounted) return;
    final bool first = await _store.claim(key);
    if (!first || !mounted) return;
    if (AppMotion.reduceMotion(context)) {
      setState(() => _showCaption = true);
    } else {
      unawaited(_peek.forward());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _peek.dispose();
    super.dispose();
  }

  Future<void> _deleteFromSemantics() async {
    final bool? ok = await widget.confirmDismiss?.call();
    if (ok == false) return;
    widget.onDismissed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = widget.borderRadius;
    final bool rounded = radius != BorderRadius.zero;
    final AppLocalizations l10n = AppLocalizations.of(context);

    final Widget tile = rounded
        ? ClipRRect(borderRadius: radius, child: widget.child)
        : widget.child;

    Widget swipe = ClipRRect(
      borderRadius: radius,
      child: Stack(
        children: [
          // The peek's own backdrop: Dismissible only shows its
          // `background` while it is being dragged.
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _offset,
              builder: (BuildContext context, Widget? child) =>
                  _offset.value > 0 ? child! : const SizedBox.shrink(),
              child: const _DeleteBackground(),
            ),
          ),
          Dismissible(
            key: ValueKey<Key?>(widget.key),
            direction: DismissDirection.endToStart,
            onUpdate: widget.onUpdate ?? AppHaptics.swipeThreshold,
            confirmDismiss: widget.confirmDismiss == null
                ? null
                : (DismissDirection _) => widget.confirmDismiss!.call(),
            onDismissed: (DismissDirection _) => widget.onDismissed?.call(),
            background: const _DeleteBackground(),
            child: AnimatedBuilder(
              animation: _offset,
              builder: (BuildContext context, Widget? child) =>
                  Transform.translate(
                    offset: Offset(-kSwipePeekDistance * _offset.value, 0),
                    child: child,
                  ),
              child: tile,
            ),
          ),
        ],
      ),
    );

    swipe = Semantics(
      customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
        CustomSemanticsAction(label: l10n.delete): _deleteFromSemantics,
      },
      child: swipe,
    );

    if (!_showCaption) return swipe;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        swipe,
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space4,
            AppSpacing.space1,
            AppSpacing.space4,
            AppSpacing.space2,
          ),
          child: Text(
            l10n.swipeDeleteHint,
            key: const Key('swipeDeleteCaption'),
            style: context.textStyles.caption,
          ),
        ),
      ],
    );
  }
}

/// The red `negative-soft` backdrop with the trash icon at the right.
class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('swipeDeleteBackground'),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSpacing.space6),
      color: context.colors.negativeSoft,
      child: Icon(Icons.delete_outline, color: context.colors.negative),
    );
  }
}
