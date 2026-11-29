import 'dart:math' as math;

/// How long a deleted row waits for Undo before the delete is committed,
/// shared by every cubit with a deferred delete; the toast is derived from
/// it by [undoSnackBarDuration].
const Duration kUndoDelay = Duration(seconds: 5);

/// Shared timing rule for every "deleted — Undo" `SnackBar` paired with a
/// cubit's deferred-delete `Timer` (see `ListDetailCubit.deleteItem` /
/// `ListsCubit.deleteList`).
///
/// Flutter's `SnackBar` defaults its `duration` to exactly 4 seconds. If a
/// SnackBar's duration were left at that default (or otherwise allowed to
/// equal the cubit's own `undoDelay`), the SnackBar's dismiss `Timer` and
/// the cubit's delete `Timer` would be two independently created `Timer`s
/// racing on the same nominal duration. Whichever fires
/// first depends on frame-scheduling jitter between when the delete timer
/// starts (immediately, on swipe) and when the SnackBar's own timer starts
/// (one frame later, once it's actually shown), so on a slow enough frame
/// the delete can commit to the repository while "Undo" is still visibly
/// showing — tapping it then does nothing, since there is no way to
/// resurrect an already-deleted row.
///
/// Deriving the SnackBar's duration from the cubit's `undoDelay` (instead of
/// letting them default independently to the same value) guarantees, by
/// construction, that "Undo" always disappears comfortably before the
/// delete can fire — at least [minMargin] before it, or 25% of [undoDelay],
/// whichever leaves more room. Always returns a positive duration no
/// greater than [undoDelay] itself.
Duration undoSnackBarDuration(
  Duration undoDelay, {
  Duration minMargin = const Duration(milliseconds: 750),
}) {
  final int desiredMarginMs = math.max(
    minMargin.inMilliseconds,
    (undoDelay.inMilliseconds * 0.25).round(),
  );
  final int marginMs = desiredMarginMs.clamp(0, undoDelay.inMilliseconds);
  final int durationMs = math.max(1, undoDelay.inMilliseconds - marginMs);
  return Duration(milliseconds: durationMs);
}
