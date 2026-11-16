A single-line or multi-line text input.

- Field: `surface` fill, `radius-sm`, 48px high, `body-lg` text, `text-muted` placeholder. Label above in `caption`.
- Focus: 2px `accent-text` outline. Error: 2px `negative` outline and a message underneath that says how to fix it.
- Text saves as the user types (debounced); there is no Save button on detail screens.
- **iOS:** uses the system keyboard toolbar and autofill; never a custom keyboard except AmountNumpad.
