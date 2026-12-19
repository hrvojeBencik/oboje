# 0004. Oboje Plus: one RevenueCat subscription per couple

- Status: accepted (recorded at kickoff; live since 1.0)
- Date: 2026-12-19

## Context
A couple shares one space; making both partners pay feels wrong, and partners are often on different platforms.

## Decision
RevenueCat handles purchases on both stores. The `revenuecat-webhook` Edge Function (and `plus-sync` on demand) writes `partnerships.plus_until`; the app treats Plus as active for both partners while it is in the future. Gates go through `PlusAccess` with a named `PlusFeature`. Content added under Plus stays viewable after Plus ends; only adding new is gated.

## Options considered
- Per-user entitlement — partner on the other platform can't use what was paid for.
- Direct StoreKit / Play Billing — two integrations and receipt validation to maintain.

## Consequences
Entitlement truth is the DB, not the SDK; webhook outages delay unlocks until `plus-sync` runs. Disconnect or a new partnership must recompute `plus_until`.
