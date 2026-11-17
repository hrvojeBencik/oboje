# Motion

Motion in Oboje confirms that something happened and shows where it went. It is quick and never blocks input.

## Tokens

| Token | Value | Use |
| --- | --- | --- |
| `duration-fast` | 120ms | Presses, chip and toggle changes |
| `duration-base` | 240ms | Check-off, card changes, tab change |
| `duration-slow` | 380ms | Screen and shared-element transitions, digit roll |
| `ease-standard` | cubic-bezier(0.2, 0, 0, 1) | Default |
| `ease-exit` | cubic-bezier(0.4, 0, 1, 1) | Leaving the screen |
| `ease-spring` | spring, light bounce | Sheets, numpad keys, the plus button |

## Signature moments

1. **Check-off.** The tick draws, the text is struck through from left to right, the row glides down to Done. `toggle-on` haptic.
2. **Money moves.** Digits roll when an amount changes. The balance counts up when Home opens.
3. **Open in place.** A list card grows into the list screen; an event row grows into event detail.
4. **Settle up.** The two partner colours slide together into one, then a tick. One `success` haptic.
5. **Partner is here.** When a change arrives live, the partner's avatar pulses once and the changed row briefly takes the `partner-soft` tint.
6. **Sheets.** Rise on a spring, follow the finger, and dismiss with velocity.
7. **Loading.** Skeleton shimmer on first load only; pull down to sync.

## Rules

- Nothing longer than `duration-slow` except a sheet following the finger.
- One moving thing per interaction. No staggered cascades of cards.
- Reduce Motion: every item above becomes a fade at `duration-fast`; haptics stay.

## Haptics

One API, `AppHaptics` (`lib/core/haptics/app_haptics.dart`), one haptic per user action. Settings has a Haptics switch (default on); with it off nothing fires. Reduce Motion does not change haptics.

| Method | When | iOS | Android |
|---|---|---|---|
| `selection` | tab change, segmented control, chip, picker result, week-strip day, switch, numpad key, type card | selection click | selection click |
| `tap` | primary button press, FAB open, opening a sheet from a button or row | light impact | light impact |
| `toggleOn` | checking off an item, marking done | medium impact | medium impact |
| `success` | expense, event, list, fund, rule or category saved; settle-up merge; code joined | success notification | medium impact |
| `warning` | a destructive confirm dialog appears; a swipe-to-delete crosses its threshold | warning notification | medium impact |
| `error` | validation or save failure, wrong pairing code, sign-in failure | error notification | heavy impact |

- A control whose action ends in `success` or `error` is silent on press (`AppButton(haptic: false)`), so the tap is not doubled.
- A confirm dialog warns when it appears; its buttons are silent.
- Never on scroll, on partner or sync updates that arrive on their own, or at app start.
- Android below 11 has no notification haptics, so Android uses the impacts above.
