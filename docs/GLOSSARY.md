# Glossary

Shared language for humans and agents. One term per line, alphabetical. Use exactly these words in code, docs and talk.

| Term | Meaning | Not to be confused with |
|---|---|---|
| Archived space | A partnership with status `archived` after a disconnect: read-only, kept 30 days if no account is left, then purged | Solo space |
| Attachment | A photo on a list item or a receipt on a transaction; stored in Supabase Storage, row in `attachments` (Plus to add new ones) | Avatar |
| Avatar | A user's profile photo, private `avatars` bucket | Attachment |
| Brief | The task message an orchestrator sends a worker (`docs/workflow/orchestration.md` §3) | Spec |
| Budget | Optional spending cap on a complex list; spent = sum of its items' prices (Plus) | Monthly budget |
| Category | Label on a transaction, kind `expense` or `income` | List type |
| Complex list | A list of type `complex`: planning items with price, notes, photos; ticking an item can create a linked expense | Simple list |
| Connection code | 6-character code, valid 24 h, that a partner enters to join a space (`join_partnership`) | Invite link |
| Countdown | An event pinned to Home showing days left | Reminder |
| Digest | One push per partner per burst of activity, sent by the `notify-partner` Edge Function | Reminder |
| Event | A calendar entry, with repeat rule and reminder; shared or "Just me" | Device event |
| Device event | An event read from the phone's own calendar (calendar import/sync, Plus); never stored as an Oboje event | Event |
| Fund | A shared pot of money (deposits, withdrawals) with an optional savings goal | Category |
| Guest space | A solo space used without an account: its ids are made on the phone and nothing in it is sent to the server until the user signs in (ADR 0007) | Solo space |
| Just me event | An event the partner sees but only its creator can change; sends no push (`events.is_personal`) | Shared event |
| List item | One row in a list; `checked_by` records who ticked it | Transaction |
| Orchestrator | The main AI session the human talks to; sizes, routes and verifies work | Worker |
| Outbox | Local Drift table of pending writes; the sync engine drains it to Supabase | Sync state |
| Partner | The other member of a space, whatever their relationship; UI and code term. Marketing copy says "the two of you" or "the other person" | Romantic partner |
| Partnership | The DB row for a space: `pending` (solo space), `active` (two members), `archived` | Space |
| Payer | Who paid a transaction: `user1`, `user2` or `shared` | Partner |
| Plus | Oboje Plus, paid tier; one subscription covers both partners (`partnerships.plus_until`) | Pro |
| Plus feature | One gated capability (`PlusFeature`: photos, budgets, overview, goals, widgets, phoneCalendars, appIcons) | Feature flag |
| Purge | Server job (`purge-spaces`, daily cron) that erases spaces with no account left 30 days after archiving | Delete account |
| Recurring rule | A rule that materializes transactions weekly/monthly/yearly | Repeat rule |
| Repeat rule | How an event repeats; occurrences are computed on the device | Recurring rule |
| Savings goal | Target amount and date on a fund (free: 1, Plus: unlimited) | Budget |
| Settlement | Legacy transaction type from 1.0 "Settle up"; still synced, never counted as spend | Expense |
| Shopping mode | Full-screen, large-text checklist for a simple list in the store | Simple list |
| Simple list | A list of type `simple`: a checklist (groceries) | Complex list |
| Solo space | A `pending` partnership with one member; fully usable before a partner joins | Archived space |
| Space | Everything two partners share: lists, money, calendar. One per partnership | Account |
| Sync engine | `SyncEngine`: drains the outbox, applies Realtime changes, polls every 60 s | Realtime |
| Transaction | A money movement: `expense`, `income`, `fundDeposit`, `fundWithdrawal`, `settlement` | List item |
| Worker | An agent from `.agents/agents/` that does one job from a brief | Orchestrator |
