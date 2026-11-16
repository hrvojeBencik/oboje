The surface for every quick task: add, edit, pick, confirm. Shown here as the quick-add sheet behind the plus button.

- `surface` fill, `radius-xl` top corners, `shadow-sheet`, `space-6` padding, a 36 by 5px grabber in `line`. `scrim` behind it.
- Title in `title`. The primary button, when there is one, is large and pinned to the bottom above the safe area.
- Height fits the content up to 90% of the screen, then the content scrolls.
- Dismiss by dragging down, tapping the scrim, or the system back gesture. A sheet with unsaved input asks before closing.
- **Motion:** rises on a spring, follows the finger, dismisses with velocity. The scrim fades with it.
- **iOS:** date, time and photo pickers inside a sheet are the system's own.
