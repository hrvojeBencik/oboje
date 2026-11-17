The surface for every quick task: add, edit, pick, confirm. Shown here as the quick-add sheet behind the plus button.

- `surface` fill, `radius-xl` top corners, `shadow-sheet`, `space-6` padding, a 36 by 5px grabber in `line`. `scrim` behind it.
- Title in `title`. The primary button, when there is one, is large and pinned to the bottom above the safe area.
- Height fits the content up to 90% of the screen, then the content scrolls.
- Dismiss by dragging down, tapping the scrim, or the system back gesture. A sheet with unsaved input asks before closing (`confirmDismiss` in `showAppModalSheet`; the drag springs back if the user keeps editing).
- **Drag:** works from anywhere in the sheet; an inner scroll view scrolls first and hands over only at its top. The sheet follows the finger 1:1, resists with a rubber band when pulled up past full height, and closes past 25% of its height or on a downward fling; otherwise it springs back on `AppMotion.spring`. A light selection haptic marks crossing the threshold. Taps never start a dismiss.
- **Motion:** rises on a spring, follows the finger, dismisses with velocity. The scrim fades with the drag. Reduce Motion: no overshoot.
- **iOS:** date, time and photo pickers inside a sheet are the system's own.
