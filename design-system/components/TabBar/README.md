The four sections and the plus button.

- Tabs: Home, Lists, Money, Calendar. "Finance" is renamed "Money".
- **iOS:** the real system tab bar, hosted from Flutter through a platform view, so it takes the system's current material, sizing and accessibility behaviour. The plus is a separate floating `accent` circle to its right. This needs a technical spike before it is final; the fallback is a Flutter-drawn bar that matches this drawing.
- **Android:** a Material 3 navigation bar on `surface`, active icon in `accent-text` on an `accent-soft` pill, the plus button centred and raised with `shadow-float`.
- The plus opens the quick-add sheet: Expense, List item, Event.
- **Motion:** tab content cross-fades in `duration-base`; the plus rotates 45 degrees into a close mark while its sheet is open.
