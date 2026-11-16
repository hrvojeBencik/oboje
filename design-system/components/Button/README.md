The one way to trigger an action. Always a pill, always the `label` style.

- **Primary** (`accent` fill, `on-accent` text): one per screen or sheet, the thing the user came to do.
- **Secondary** (`surface-alt`): the alternative next to a primary.
- **Ghost** (`accent-text`, no fill): low-weight actions inside cards and headers.
- **Danger** (`negative-soft` fill, `negative` text): destructive actions. Always followed by a ConfirmDialog.
- **Sizes:** large 52px full-width at the bottom of sheets, default 44px, small 36px inside rows.
- **Label** names the result: "Save expense", not "OK".
- **Motion:** scales to 0.97 on press in `duration-fast`; light haptic on primary. Disabled buttons do not move.
- **Flutter:** one `AppButton` with `variant` and `size`; the consumer provides the label, an optional leading icon and `onPressed` (null means disabled).
