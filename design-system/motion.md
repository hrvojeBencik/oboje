# Motion

Motion in Tosom confirms that something happened and shows where it went. It is quick and never blocks input.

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

1. **Check-off.** The tick draws, the text is struck through from left to right, the row glides down to Done. Light haptic.
2. **Money moves.** Digits roll when an amount changes. The balance counts up when Home opens.
3. **Open in place.** A list card grows into the list screen; an event row grows into event detail.
4. **Settle up.** The two partner colours slide together into one, then a tick. Success haptic.
5. **Partner is here.** When a change arrives live, the partner's avatar pulses once and the changed row briefly takes the `partner-soft` tint.
6. **Sheets.** Rise on a spring, follow the finger, and dismiss with velocity.
7. **Loading.** Skeleton shimmer on first load only; pull down to sync.

## Rules

- Nothing longer than `duration-slow` except a sheet following the finger.
- One moving thing per interaction. No staggered cascades of cards.
- Reduce Motion: every item above becomes a fade at `duration-fast`; haptics stay.
