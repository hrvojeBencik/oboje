# Oboje

> Filled by `/kickoff` on 2026-12-19. Keep each section short.

## One-liner
Oboje ("both"): **productivity for two**. One local-first app where two people run what they share — lists, money and dates — in sync on two phones. Positioning: `docs/adr/0006-productivity-for-two.md`.

## Problem
Two people who share a home, money or plans spread them over chat threads, notes apps, spreadsheets and two separate calendars. Shopping lists get lost, nobody knows who paid what, and dates are missed. Generic tools are built for teams or for one person, not for exactly two.

## Users
- Any two people who share a home, money or plans: partners, roommates, family members, friends. iOS and Android, often one of each. Partners living together are still the largest group, but we do not market Oboje as a couples app.
- One person alone in a **solo space** (before the partner joins, or after a disconnect).
- Markets: English first, then de, fr, es, it, pt (Brazilian), tr, hr. Ranked by market potential, not by the owner's location.

## Goals
- Ship 1.1.0 (three new Plus features: calendar sync, money tools, receipts) to both stores after the owner's device tests.
- Grow: retention (D7/D30 from MightyS Pulse) and conversion to **Oboje Plus** (one subscription covers both partners).
- Keep the app fully usable offline; sync catches up silently.

## Non-goals
- Web or desktop app.
- More than two people in a space (no families, flatmates, groups).
- Bill splitting between friends (removed 2026-11-21, see `docs/superpowers/specs/2026-11-21-remove-bill-splitting-design.md`).
- Bank connections or AI services that send user data to third parties.

## Constraints
- Platforms: iOS and Android phones (+ home-screen widgets, Siri / App Shortcuts, Android shortcuts).
- Live app: every DB change is an additive migration applied to production Supabase; never break the previous app version still installed on phones.
- Compliance: GDPR (controller in Serbia, not EU; Art. 27 EU representative deferred, owner accepted the risk 2026-12-20), Serbian DPA, App Store and Play policies (account deletion, Sign in with Apple revocation, Data safety / privacy labels).
- Budget: solo owner; Supabase, Firebase (FCM only), RevenueCat, Sentry, Cloudflare Workers (site) on free/low tiers.
- Every feature ships with Pulse analytics events and a test for them.

## Stack
Flutter 3.47.2 (Dart ^3.13.2), BLoC/Cubit, get_it + injectable, auto_route, freezed, Drift (SQLite) local DB, Supabase (Postgres + RLS, Auth, Realtime, Storage, Edge Functions in Deno), FCM push, RevenueCat, Sentry, MightyS Pulse analytics. Site: `site/` on Cloudflare Workers. See `docs/adr/0002`–`0004`.

## Success looks like
- 1.1.0 live on both stores with no new Sentry crash groups in its first week.
- Pulse shows spaces with both people active retaining at D30, and Plus conversions growing release over release.
- An agent can open the repo and ship a feature without asking the owner how things work.

## Open questions
- Numeric targets for retention and Plus conversion (owner has none yet; set after 1.1 data).
- EU representative (GDPR Art. 27): deferred; appoint one (e.g. Prighter, about €350/year) once Oboje earns meaningfully in the EU, then add a section to `site/privacy/`.
