---
title: Let people use Oboje without an account
status: doing
size: L
agent: developer
blocked-by:
spec: docs/adr/0007-guest-space-on-device.md
---

## Goal
A new user taps "Start without an account" on the welcome screen and lands in a working solo space (lists, money, calendar) that lives only on the phone. An account is asked for when they invite someone or buy Plus, or from Settings, and what they entered comes along.

## Done when
- [x] Welcome offers starting without an account; Home, lists, money, calendar, reminders and recurring rules work with no network and no Supabase call.
- [x] The guest space survives an app restart, also when `authState` emits `null` more than once.
- [x] Inviting (Home card, Settings) and buying/restoring Plus lead a guest to the account screen.
- [x] Signing in to a **new** account moves everything over with no question, keeping the guest's currency and monthly budget.
- [x] Signing in to an account that **already has a space** asks: bring it along, or leave it behind. With an empty guest space nothing is asked.
- [x] A crash, lost network or expired session at any point between sign-in and adoption loses nothing.
- [x] Settings lets a guest create an account / sign in, and delete the trial data from the phone.
- [x] Analytics events fire and are tested. All 8 languages.

## Notes
### Core
- `SyncStateDao`: `_guest:` marker (`guestUserId()`, `setGuestUserId()`), same trick as `_owner:`. `clearAll` and `clearPartnershipData` must be considered: only `adopt`/`discard`/erase may remove a guest's rows.
- `AuthUser.isGuest` (default false), `CurrentPartnership.isGuest`, `SessionReady.isGuest`.
- `GuestSpaceService` (`lib/features/session/data/guest_space_service.dart`): `start(currency)`, `current()`, `hasData()`, `adopt(user, partnership)`, `discard()`, `setCurrency`, `setMonthlyBudget`.
- `adopt`, in one transaction: `created_by`, `checked_by`, `assigned_to`, `to_user` guest id -> user id; `partnership_id` -> real id; if the user is `user2`, mirror `paid_by` and `user1_share_bps` as `join_partnership` does; map categories to the target's by `lower(name)` + kind, others move over; skip deleted rows; replace the outbox with one `upsert` per row; when currencies differ, transactions and recurring rules stay behind (and links to them are cleared). The target's categories are pulled first; if that fails nothing changes and it is retried.
- `SessionCubit`: `startGuest()`, `eraseGuest()`, `resolveGuestData(bring:)`; new state `SessionState.guestData(user, partnership, moneyStays)`; `signedOut` says whether a guest space may start (not while an expired session's unsynced changes are kept).
- `LifecycleSync` runs its resume hooks also when the sync engine is not started.
- Not for guests: push registration and primer, Sentry user, RevenueCat partnership attribute.
### UI
- Welcome: one filled button, "Start without an account", and a quiet "Sign in" that opens Apple / Google / email in a sheet. `GuestAccountRoute` (why an account, sign-in buttons, close). `GuestDataRoute` (bring / leave behind). Settings: account group for guests.
### Events
`guest.started`; `guest.account_prompted` (`source`: invite | plus | settings); `guest.converted` (`account`: new | existing, `data`: brought | left | none); `guest.erased`; `session.resolved` gets `guest`.
### Out of scope
Any server change, the version number, store texts, the site.
