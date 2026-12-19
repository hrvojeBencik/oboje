# 0003. Local-first: Drift + outbox, Supabase as the shared backend

- Status: accepted (recorded at kickoff; design in `docs/superpowers/specs/2026-09-10-twogether-v1-design.md`, outside this repo)
- Date: 2026-12-19

## Context
Couples use the app in shops and on the go with poor signal. Two phones edit the same space at the same time.

## Decision
The UI reads and writes only Drift (SQLite). Each write also queues an outbox row; `SyncEngine` drains it to Supabase (Postgres + RLS) and pulls the partner's changes via Realtime plus a 60 s poll. Edits send only changed columns (`update`), deletes are soft. Server logic lives in SQL (RLS, RPCs, triggers) and Deno Edge Functions.

## Options considered
- Online-only Supabase client — unusable offline, slow in shops.
- Firebase Firestore with offline cache — weaker relational model and RLS story; vendor lock for queries.
- CRDT sync (e.g. PowerSync/ElectricSQL) — more moving parts and cost than two writers need.

## Consequences
Every schema change touches Drift tables, the remote store mapping and an additive Supabase migration. Migrations must stay compatible with older app versions still installed. Conflicts resolve per column, last write wins.
