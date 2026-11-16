Says who paid and whose expense it was. This is new: today every expense is assumed to be split in half.

- Two chip rows inside one card: **Paid by** (me, partner, joint account) and **Split** (50 / 50, just me, for my partner).
- The result line states the effect on the running balance in words, in `positive` when the user is owed, `negative` when they owe, `text-muted` when nothing changes.
- "Joint" hides the split row: money from the joint account never changes the balance.
- Defaults: paid by me, split 50 / 50. The last choice is not remembered, so the default never surprises.
- The consumer provides both names, the amount and the currency; the component returns payer and split.
