# Tosom

Tosom is an app for exactly two people to run the practical side of a shared life: lists, money and dates. The name comes from the Norwegian and Danish word for "twosomeness" (*tosomhet*, *tosomhed*).

The system holds the tokens, type, scales and motion, and 28 components designed for the app's four areas: lists, money, calendar and home.

## What the brand is

- **For two.** Everything belongs to the pair. The interface always shows both people.
- **Practical, not romantic.** No hearts, no streaks, no confetti. The tone is a good banking app that happens to know you live with someone.
- **Calm and exact.** Money is shown to the cent, dates to the day, and the app says plainly who paid and who owes.

## Voice

- Say who did what: "Luka added 3 items to Groceries", never "New activity".
- Buttons name the result: "Save expense", "Settle up", "Share invite".
- Money reads as a fact: "Luka owes you €84,50". Never "Balance: +84.50".
- Errors say what happened and what to do: "Couldn't reach the server. Your changes are saved on this phone and will sync."
- Sentence case everywhere. Capitals only for `overline` section labels.

## Colour

Dark is the lead theme; light is its equal, not an afterthought.

- **Cobalt** (`accent`) is the brand. It fills primary buttons, checked boxes, progress and the plus button. For cobalt-coloured text use `accent-text`, which is tuned to stay readable on dark surfaces.
- **Two people, two colours.** `me` is cobalt and `partner` is orange. They appear on avatars, on who paid, on who an item is assigned to, and on who created an event. They differ in lightness as well as hue, so they stay distinct for colour-blind users. Never use either for a meaning other than a person.
- **One hero per screen.** `hero` is the single strongest surface on a screen: the running balance on Home, the pinned countdown on Calendar. It is cobalt in dark and ink in light.
- **Surfaces are flat.** `bg`, then `surface` for cards, then `surface-alt` for controls inside cards. Depth comes from these three steps, not from shadows. Only sheets and floating elements cast a shadow.
- **Signals** are `positive`, `negative` and `warning`. Green means money owed to you or a finished sync; red means money you owe, deletion or an error. Signals never stand in for the accent.

No warm cream or beige neutrals. Neutrals lean slightly blue toward the accent.

## Type

One family, Schibsted Grotesk, for everything. It was made in Norway, which is where the name comes from. It is loaded from Google Fonts on the web and bundled as a font asset in the app.

- Amounts use `amount-xl`, `display` or `title` at weight 700–800 with tabular digits, so figures do not jump when a value changes. Only the digits are tabular; commas and points keep their natural width.
- Text uses `body-lg` for the main line of a row and `body` for everything else.
- `label` (600) is the only style on controls.
- Currency symbol first, comma decimals, dot thousands in the default locale: `€1.240,50`. The format follows the device locale once more currencies ship.

## Shape and space

- Controls are pills (`radius-pill`). Containers are rounded rectangles: `radius-md` for cards, `radius-lg` for hero cards, `radius-xl` for sheet tops.
- Spacing is a 4px scale. `space-4` is the screen gutter and the default card padding; `space-6` separates sections.
- Every touch target is at least `tap-target` (44px).

## Platform

- **iOS:** system components wherever the system has one: tab bar, date and time pickers, context menus, action sheets, the share sheet, swipe-back, haptics, large-title headers. Cards, lists, the numpad, charts and sheet content are drawn by the app and carry the brand.
- **Android:** Material 3 equivalents with the same tokens.

## Iconography

No icon set or logo is chosen yet. Until one is, use the platform's own symbols (SF Symbols on iOS, Material Symbols on Android) at `icon` size with a 1.75px stroke look, and set the name in plain type at weight 800.

## Accessibility

- Text meets 4.5:1 on the surfaces its usage note names, in both themes; large display type and control borders meet 3:1.
- Nothing is told by colour alone: person colours come with initials, signals come with a sign, an icon or words.
- Motion is replaced by simple fades when the system's Reduce Motion setting is on.
