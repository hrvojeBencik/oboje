# Screens

Static mockups of every main screen in Oboje, composed from the approved components in `../components/`. Open `index.html` in a browser. The switch at the top shows every frame in **Dark**, **Light** or **Side by side**. You can also link straight to a mode with `#dark`, `#light` or `#both`.

- Every frame is 390 × 844 (iPhone 15/16) and carries the status bar, Dynamic Island and home indicator.
- Colours, spacing, radii, durations and easings are CSS custom properties generated from `../tokens.json`. Component CSS is copied unchanged from each component's `preview.html`. Screen-only additions use the same tokens.
- The page is generated: the app name lives in one variable (`APP`) in the generator, so a rename changes every screen at once.
- The couple is the same everywhere. **Mia Kovač** is the signed-in user (cobalt, `me`) and **Luka Babić** is her partner (orange, `partner`). They live in Zagreb, use euros, and "today" is **Monday 16 November 2026, 09:41**.

Motion tokens referenced below: `duration-fast` 120ms, `duration-base` 240ms, `duration-slow` 380ms, `ease-standard`, `ease-exit` and `ease-spring` (see `../motion.md`). With Reduce Motion on, every transition below becomes a fade at `duration-fast`. Haptics stay.

---

## Getting in

### 1. Welcome
**For:** the first screen for a signed-out user. Sign in with Apple or Google.
**Components:** Button (large; the Apple style is `text` on `bg`, the Google style is `surface` with a `line` outline), plus the Cover's shapes redrawn at phone size.
**States:** default.
**Motion:** the shapes fade up on `ease-standard` over `duration-slow`, and the wordmark follows. That is one moving group, with no stagger. Buttons scale to 0.97 on press (`duration-fast`). After a successful sign-in, the screen pushes to Pairing (or to Home if already paired) over `duration-slow`.

### 2. Pairing: choose
**For:** a signed-in user without a partner. Pick "Invite your partner" or "Enter a code".
**Components:** Avatar (`l`, with a dashed placeholder for the missing partner), ListCard-style option cards (icon tile, `heading`, caption, chevron).
**States:** default.
**Motion:** the cards press to 0.97 (`duration-fast`) and push the next screen with a standard iOS push (`duration-slow`, `ease-standard`).

### 3. Pairing: invite
**For:** showing the 6-character code, its expiry and the shared currency, then sharing it.
**Components:** CodeCells (show variant: `amount-xl`-sized code with wide tracking), Badge (warning: expiry), Button (primary large "Share invite", ghost "I have a code instead"), Avatar placeholder.
**States:** waiting for the partner. The placeholder breathes slowly to show it is listening.
**Motion:** when the partner joins, the placeholder fills in orange with their initial (`ease-spring`), a success haptic plays, and the screen cross-fades to Home after a short pause (`duration-slow`).

### 4. Pairing: share sheet
**For:** Share invite opens the **system** share sheet with "Join me on Oboje", the code and a join link.
**Components:** a drawing of the system sheet, plus the `scrim` token.
**States:** sheet open.
**Motion:** system-owned.

### 5. Pairing: enter code
**For:** typing or pasting the partner's code.
**Components:** CodeCells (enter variant, with the 4th cell active), Button (primary large, disabled until six characters). The system keyboard is drawn as a stand-in.
**States:** three of six characters entered, Connect disabled.
**Motion:** each cell pops when filled (`ease-spring`, `duration-fast`). A wrong code shakes the row once with an error haptic, and a negative caption replaces the hint ("That code has expired" and similar).

---

## Home

### 6. Home
**For:** the pair's day at a glance.
**Components:** Avatar pair (Luka's avatar shows the live pulse), BalanceHero (the screen's single hero), CountdownCard (plain `surface` card, because Home's hero is the balance), SectionHeader (Home variant, `heading`), ActivityRow (latest one only, unseen `partner-soft` tint), ListCard (checklist and planning, with an overdue line), TabBar (iOS pill bar plus a separate plus button).
**States:** default, with Luka owing Mia €84,50.
**Motion:** the balance counts up from zero when Home opens (`duration-slow`, digit roll). A live change from Luka pulses his avatar once and tints the changed row with `partner-soft`, which then fades to `surface` over `duration-base`. Tabs cross-fade (`duration-base`). The plus springs (`ease-spring`) and rotates 45° into a close mark while the quick-add sheet is open. A list card grows into the list screen (shared element, `duration-slow`).

### 7. Home: offline
**For:** showing that nothing is lost without a network.
**Components:** SyncStatusBar (offline variant) under the greeting, everything else as on Home.
**States:** offline. Times show the last sync (09:10) instead of "just now", and the live pulse is off.
**Motion:** the bar slides down under the greeting over `duration-base`. When the connection returns, it says "Synced" with a tick for one second, then slides away (`ease-exit`).

### 8. Home: first load
**For:** the very first load after sign-in, before local data exists.
**Components:** Skeleton blocks in the exact shapes of the avatar pair, greeting, hero, countdown and cards.
**States:** loading.
**Motion:** a shimmer sweeps every 1.4 s. Real content replaces the skeleton with a single cross-fade (`duration-base`), with no cascade. Later opens come from local data and never show this state.

---

## Lists

### 9. Lists
**For:** every shared list.
**Components:** LargeTitleHeader (tab root: title plus a "new list" action), ListCard (checklists with an icon tile and the latest activity; planning lists with a BudgetBar track and spent/planned), TabBar.
**States:** five lists: two planning, three checklists.
**Motion:** tapping a card grows it into the list screen (`duration-slow`, `ease-standard`). A long press lifts the card for reordering. A swipe deletes it, with an undo Snackbar.

### 10. Lists: empty
**For:** a pair with no lists yet.
**Components:** EmptyState (avatar pair instead of an illustration, `title`, body that names Luka, one primary button).
**States:** empty.
**Motion:** none on arrival. The button opens the new-list sheet on a spring.

### 11. List detail: checklist
**For:** working through a simple list.
**Components:** LargeTitleHeader (back "Lists", avatar pair, menu), CheckRow (open rows with quantity or assignee; done rows with "Checked by Luka · 08:12"), SectionHeader (overline "Done · 3"), and an add-item field pinned to the bottom (TextField styling at pill radius).
**States:** open and checked items, plus three items Luka added just now.
**Motion:** check-off: the tick draws, the text is struck through from left to right, and the row glides down to Done (`duration-base`, light haptic). New rows from Luka arrive with the `partner-soft` tint. The add field rises with the keyboard. A new item drops into place at the bottom of the open group.

### 12. List detail: planning list
**For:** a project list with costs.
**Components:** BudgetBar (spent €1.240 of €3.000), CheckRow (price, due date, overdue in `negative` with words, assignee avatar), Badge ("€699 logged" on a bought item, which opens the expense), and the add-item field.
**States:** six open items (one overdue), done items with a logged amount.
**Motion:** checking an item with a cost shows the "Log it as an expense?" Snackbar offer. Once logged, the budget fill grows from its old width and the spent figure rolls (`duration-slow`).

---

## Money

### 13. Money: spending
**For:** what the pair spent this month, and who owes whom overall.
**Components:** LargeTitleHeader, BalanceHero, SegmentedControl (Spending / Funds / Recurring), a month card (month selector, total, a me/partner paid bar, both totals), SectionHeader (day label with the day's total), TransactionRow (category tile, caption with split and source, payer avatar).
**States:** November 2026, Luka owes €84,50.
**Motion:** the segment thumb slides (`duration-base`). Changing month slides the month card's contents sideways (`duration-slow`) while the hero stays still, because the balance does not depend on the month. Amounts roll.

### 14. Money: funds
**For:** savings goals filled together.
**Components:** FundCard (On track / Behind / no deadline), Button (small secondary "New fund").
**States:** three funds.
**Motion:** progress tracks grow from zero on first view only (`duration-slow`). A card opens fund detail as a shared element.

### 15. Money: recurring
**For:** fixed costs and when they next run.
**Components:** TransactionRow (recurring variant: next date, split or joint, payer avatar), SectionHeader (Monthly, Yearly).
**States:** four monthly costs and one yearly cost.
**Motion:** as on Spending. Deleting a cost uses a swipe with an undo Snackbar.

### 16. Add expense: amount
**For:** entering an expense in three seconds.
**Components:** BottomSheet, AmountNumpad (keys on `surface-alt`, as the token note says for a sheet), Chip (category row, scrolling and never wrapping), a one-line summary of SplitSelector ("You paid · split 50 / 50 · Luka owes you €60,00") that opens the full selector, Chips for Date, Receipt and Note, and Button (large primary "Save expense").
**States:** €120,00, Fun, defaults (paid by Mia, 50 / 50).
**Motion:** the sheet rises on a spring (`ease-spring`), follows the finger, and dismisses with velocity. Numpad keys dip on a spring with a light haptic. The amount's digits roll (`duration-slow`). After saving, the sheet leaves on `ease-exit`, an "Expense saved" Snackbar appears, and the balance hero rolls to the new value.

### 17. Add expense: split and receipt
**For:** the details step: who paid, how it's split, the date and a receipt photo.
**Components:** BottomSheet, Chip, SplitSelector (Paid by; Split with 50 / 50, **Custom**, Just me, For Luka; the result line in words), a **custom percent slider** (a new piece; see below), a date value (the system date picker opens from it), a receipt thumbnail and an add-photo tile (system camera or library), and Button.
**States:** Custom 60 / 40, so Luka owes €48,00. One receipt attached.
**Motion:** choosing Custom expands the slider (`duration-base`). Dragging the handle updates both shares and the result line live, with selection haptics at every 5%. The result colour cross-fades between `positive`, `negative` and `text-muted` (`duration-fast`).

### Expense entry layout (implemented, amount-first)
The app's add / edit transaction screen (`add_transaction_sheet.dart`) supersedes the two-step layout of screens 16 and 17 above: everything is one full-height sheet, with the amount first and the numpad always under the thumb.

From top to bottom:
1. **Header.** Close (×) on the left, the type segment (Expense / Income / Fund) in the middle, and in edit mode a delete action on the right (confirm dialog first). Nothing else. The segment is locked when the type is pinned (editing, withdrawing).
2. **Amount.** Centred at 56, tabular digits that roll in (`duration-slow`, off with Reduce Motion), the currency symbol in its catalogue position, a muted zero as the placeholder. It scales down to fit, so large text never overflows. Under it a one-line, optional "What for?" field (stored as the note). Tapping the field raises the system keyboard and hides the numpad; tapping the amount brings the numpad back. The system keyboard never opens for the amount.
3. **Chip row** (scrolls sideways, never wraps). Each chip shows its current value and opens a small picker sheet: Category (Fund for a fund transaction), Paid by (You, the partner, Shared), Split (the SplitSelector; hidden when paid jointly), Date (Today, Yesterday, Pick a date) and Receipt (the camera / library chooser; attached photos show as a gallery under the row). Defaults: the last-used category, You, 50 / 50, Today.
4. **Numpad.** Fixed above the save button: digits, the decimal key (absent for 0-decimal currencies) and backspace (hold to clear). Keys are 56 high, 48 on screens shorter than 700.
5. **Save button.** Full width, fixed at the bottom above the safe area: "Add expense" / "Add income" / "Add to fund" / "Withdraw", or "Save changes" when editing. Disabled until the amount is above zero and a category (or fund) is set. A failed save keeps the sheet open, plays the error haptic and shows a short message above the button.

A typical expense is three taps after the amount: type it, optionally change the category, save. Swipe-to-dismiss is off so a drag across the numpad cannot discard a typed amount; the close button is the way out.

### 18. Settle up: confirm
**For:** saying exactly what settling will record, including balance carried over from earlier months.
**Components:** BottomSheet, Avatar (`l`: Luka → Mia), `amount-xl`, a breakdown card (carried over from October €52,30, November so far €32,20, running balance €84,50), SectionHeader (overline "What will be recorded"), TransactionRow (preview of the settlement), Button (large primary "Record €84,50 from Luka").
**States:** confirm.
**Motion:** sheet on a spring. On confirm, the signature settle-up moment plays: the two person colours slide together into one disc, then a tick draws, with a success haptic (`duration-slow` in total).

### 19. Settle up: done
**For:** the result.
**Components:** BalanceHero (all-square variant, with the merged me/partner disc and tick), the month card, TransactionRow (the settlement is the newest row), Snackbar (undo, 8 s drain).
**States:** settled.
**Motion:** the hero amount rolls down to €0,00. The settlement row slides in at the top of Today. The Snackbar rises on a spring. Undo restores the balance with a reverse roll.

---

## Calendar

### 20. Calendar: week
**For:** both people's days, with the pinned countdown.
**Components:** WeekStrip (today filled, the selected day outlined, me/partner dots), SegmentedControl (Week / Month), CountdownCard (hero variant: the one hero on Calendar), SectionHeader (overline day plus count), EventRow (partner all-day yearly event, an event with an end time and a reminder, a weekly repeating event, and a "both of us" event with the split bar and avatar pair).
**States:** Wednesday 18 November selected.
**Motion:** the strip slides with the finger between weeks. Selecting a day scrolls the agenda to it (`duration-slow`). An event row grows into event detail. Pulling the strip down expands it into the month grid.

### 21. Calendar: month
**For:** the month at a glance.
**Components:** the WeekStrip grid expanded to six rows (days outside the month muted), EventRow, CountdownCard (plain card: the hero is not repeated here, to leave room for the grid).
**States:** Saturday 21 November selected.
**Motion:** the expand and collapse between week and month follows the finger. Released, it settles on `ease-standard` over `duration-slow`. The segmented thumb moves with it.

### 22. New event
**For:** adding or editing an event. Editing is the same sheet titled "Edit event", with a Delete action in the menu.
**Components:** BottomSheet, TextField (title, location), date and time values that open the **system** pickers, a switch (All day), Chip rows (Repeat, Reminder, For; the For chips carry avatars, and "Both of us" carries the pair), a switch (Pin countdown on Home), Button (large primary "Save event").
**States:** filled in, ready to save.
**Motion:** sheet on a spring. Turning on All day collapses the time values (`duration-base`). Chip changes take `duration-fast`. Saving drops the new row into the agenda, with the selected day's dots updating.

### Event entry layout (implemented, title-first)
The add / edit event sheet (`add_event_sheet.dart`) supersedes the long form of screen 22 above. It follows the expense layout: one big input, one chip row of small pickers, sensible defaults, a fixed primary button.

From top to bottom:
1. **Header.** Close (×) on the left; in edit mode a delete action on the right (confirm dialog first, with the "whole series" wording for a repeating event).
2. **Title.** Large, borderless, "What's happening?". Focused with the keyboard up when creating; not focused when editing.
3. **When line.** One tappable line under the title that reads the whole schedule back: "Today · 19:00 – 20:00", "Sat 21 Nov · All day", "Every week · from Mon 23 Nov · 19:00 – 20:00 · until Thu 31 Dec". Tapping it opens the Date picker. Its screen-reader label is "When: ..., tap to change the date".
4. **Chip row** (scrolls sideways, never wraps), each chip shows its value or a muted label and opens a picker sheet with one decision:
   - **Date**: quick picks (Today, Tomorrow, This weekend, Next week) over an inline calendar. Any choice applies and closes.
   - **Time**: an All day switch; for a timed event the duration quick picks (30 min, 1 hour, 2 hours, All evening, No end) and an iOS-style 24-hour wheel that edits the start or the end (a two-segment control picks which). Moving the start keeps the length; an end time before the start rolls to the next day. For an all-day event a "Last day" row sets a multi-day span.
   - **Repeat**: Never, Daily, Weekly, Every 2 weeks, Monthly, Yearly. Never closes the sheet; any other rule stays open for the optional Until switch and date, with a Done button.
   - **Reminder**: None, 15 min, 1 hour, 1 day, 1 week before; choosing one applies and closes. A set reminder shows as "1 hour before".
   - **More**: location and the Pin countdown on Home switch. The chip shows the location, or "Pinned".
   Chips with a non-default value (Repeat, Reminder, More) are filled with the accent.
5. **Primary button.** Full width, fixed at the bottom above the keyboard or safe area: "Add event" / "Save changes". Disabled until the title is not empty.

Defaults: the day selected in the calendar (today when none), the next full hour, one hour long, not all-day, no repeat, no reminder. Swipe-to-dismiss is off so a drag cannot discard a typed title; the close button is the way out. At 2x text on a 360 by 640 screen the title scrolls horizontally, the chips scroll and the pickers scroll; nothing overflows.

---

## Settings

### 23. Settings
**For:** account, partner and notifications.
**Components:** LargeTitleHeader (back "Home"), SectionHeader (overline), Avatar (`l`, with a camera badge: tapping it opens the system action sheet with Take photo / Choose from library / Remove photo), settings rows (icon tile, label, optional caption, trailing control), switches.
**States:** paired with Luka, three notifications on and one off.
**Motion:** a standard push from Home. Switches are the system's own. The new avatar cross-fades in once uploaded (`duration-base`).

### 24. Settings: scrolled
**For:** preferences, archive, legal and account actions.
**Components:** LargeTitleHeader (collapsed), settings rows, SegmentedControl (Theme: System / Dark / Light), Button (large secondary "Sign out", large danger "Delete account").
**States:** scrolled to the bottom.
**Motion:** the large title collapses into the bar as content scrolls (system). A theme change cross-fades the whole app (`duration-base`).

### 25. Confirm: sign out
**For:** signing out while changes are still queued.
**Components:** ConfirmDialog (with a list of the 3 waiting changes, using the warning cloud icon), Button (secondary "Stay signed in", danger "Sign out anyway").
**States:** 3 changes not yet synced.
**Motion:** on iOS this is a system alert or action sheet with the same copy. In the drawn version, the scrim fades in and the dialog scales from 0.96 to 1 (`duration-base`, `ease-standard`).

### 26. Confirm: delete account
**For:** the last step before deleting the account.
**Components:** ConfirmDialog, Button (secondary "Cancel", danger "Delete account").
**States:** default.
**Motion:** as above, with an error-style (warning) haptic when the dialog appears.

---

## Pieces that are not (yet) components

These were composed on the screens from tokens, because no component covered them:

- **Settings row and switch.** A row with an icon tile, label and trailing control, and an iOS-style switch in `accent`. On iOS, use the system switch.
- **Month selector card.** Previous and next round buttons around the month name, a total, and a two-colour paid-by bar (`me` / `partner`).
- **Custom percent slider** inside SplitSelector. A `me`/`partner` two-colour track with a handle and both shares in words. SplitSelector itself only has 50 / 50, Just me and For Luka today.
- **Receipt thumbnail and add-photo tile.**
- **Settle-up breakdown card** (key/value rows) and the **merged-colour disc** in the all-square hero.
- **Month grid**, drawn with the WeekStrip CSS extended to six rows.
- **System stand-ins:** status bar, share sheet and keyboard. They are drawings only; the app uses the real ones.
