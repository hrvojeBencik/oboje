The amount entry for expenses, income and fund movements. Built for three seconds at a checkout.

- Amount in `amount-xl`, centred, currency symbol first. Keys are `surface` tiles with `radius-sm`, 56px high, in the `numpad` style.
- Two decimals at most; a second comma and a third decimal are ignored; a leading zero is replaced.
- The Save button stays disabled while the amount is zero.
- **Motion:** each key dips on a spring with a light haptic; the amount's digits roll when they change (`duration-slow`).
- **Flutter:** drawn by the app on both platforms so the layout never shifts with the system keyboard.
- The consumer provides the currency and an optional starting amount; the component returns minor units.
