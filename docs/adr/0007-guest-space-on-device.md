# 0007. Trying Oboje without an account: a guest space that lives only on the device

- Status: accepted
- Date: 2026-12-27

## Context
The sign-in wall comes before any use of the app, and almost nobody who installs Oboje gets past it. People must be able to use lists, money and calendar first and create an account only when they need one (inviting the other person, Oboje Plus). Every synced row carries a user id and a partnership id that normally come from the server.

## Decision
A **guest space** is a solo space whose user id and partnership id are generated on the device. It lives in the same Drift tables as any space and nothing in it is sent to the server: `SyncEngine` and `AttachmentUploader` never start. The database itself records that it belongs to a guest (a marker row in `sync_state`, next to the owner record), so there is one source of truth and no schema migration. When the guest signs in, the rows are rewritten to the real user and partnership ids and queued in the outbox as new rows; from there the normal sync takes over.

An account whose space is still empty on the server counts as new and gets the data without a question; an account whose space has content is asked first, and can cancel, which signs out and leaves the guest space as it was. Moved rows get the time of the move as `updated_at`, because other devices pull by that column.

The guest's monthly budget comes along only into a space that counts as new and uses the same currency; a space in use keeps its own. Phone backups (iCloud, Google) may hold the local database, so no text may claim that there is no other copy.

## Options considered
- Supabase anonymous sign-in: least client code, but it needs the network on first launch, creates a server account for every install (many are robots), needs a clean-up job and an auth change in production, and Apple/Google/e-mail linking fails when that account already exists.
- Demo with sample data: cheaper, but nothing the person enters survives, so there is no reason to sign up.

## Consequences
Works offline and needs no server change. Guest data exists only on that phone until the person signs in; uninstalling the app loses it. Every new synced table must be added to `GuestSpaceService.adopt` (a test fails when one is missing). Code that talks to Supabase directly must check `CurrentPartnership.isGuest`. To reverse: remove the button on the welcome screen; existing guests keep working until they sign in.
