# Oboje launch plan

Written 2026-11-17. Work happens on `rebrand/tosom`; each item is built on its
own branch by a subagent, reviewed, merged, tested (`flutter analyze`, full
`flutter test`) and pushed. Model per item: **H** = Haiku (small, fully
specified), **S** = Sonnet (default), **O** = Opus/Fable only for planning and
review.

Legend for owner: **you** = needs the owner (accounts, keys, decisions);
**me** = Claude and subagents.

## Phase 1: polish and gaps (no external accounts needed)

| # | Item | Model | Notes |
|---|---|---|---|
| 1.1 | **Who ticked an item**: `list_items.checked_by`; partner activity shows check-offs ("Ana ticked 3 items in Groceries") | S | Additive migration; applied by me |
| 1.2 | **Photo cleanup**: deleting a list item soft-deletes its photos (like expenses) | H | |
| 1.3 | **Pairing moment**: the code's creator gets a "You're connected with Ana" moment with success haptic when the partner joins | H | |
| 1.4 | **Change currency** after pairing: Settings row → picker → confirm ("amounts are not converted"), syncs to both | S | |
| 1.5 | **First-run onboarding** after pairing: create a starter Shopping list, log a first expense, or skip | S | |
| 1.6 | **Croatian translation** (`app_hr.arb`), language follows the phone, override in Settings | S | Owner reviews wording |
| 1.7 | **Sentry on**: crash reporting for testers | you | Put the DSN in `env/dev.json` |

## Phase 2: differentiating features

| # | Item | Model | Notes |
|---|---|---|---|
| 2.1 | **Shopping mode**: full-screen, large-text checklist; ticked items sink; keeps screen awake | S | |
| 2.2 | **Smart suggestions**: items bought often float up when adding to a list | S | Local, from history; no AI service |
| 2.3 | **List → expense**: "Log €X for this trip" pre-fills an expense from ticked items' prices | S | |
| 2.4 | **Monthly money overview**: spending by category, vs last month, top categories | S | Charts drawn in Flutter, no new dependency if possible |
| 2.5 | **Savings goals**: funds get a target and date, progress ring, celebration when reached | S | Additive migration |
| 2.6 | **Home-screen widgets**: balance + next date; shopping list (iOS WidgetKit, Android Glance) | S | Needs `home_widget` package and native targets; app group setup in Xcode |
| 2.7 | **Quick add from anywhere**: Siri / App Shortcuts "Add milk to Oboje"; Android app shortcuts | S | Native App Intents |
| 2.8 | **Calendar import** (read-only): birthdays and holidays from the phone calendar | S | `device_calendar` package; permission texts |

## Phase 3: notifications and compliance (need owner accounts)

| # | Item | Model | Owner first |
|---|---|---|---|
| 3.1 | **Push notifications** for partner activity (batched: one notification per burst), per-type switches in Settings, quiet hours | S | Firebase project (iOS + Android apps), APNs key uploaded to Firebase, `google-services.json` / `GoogleService-Info.plist` |
| 3.2 | **Server side**: Supabase Edge Function triggered by DB webhooks → FCM; device tokens table | S | Firebase service account secret in Supabase |
| 3.3 | **Sign in with Apple revocation** on account deletion (Edge Function) | S | Apple "Sign in with Apple" key (.p8), key id, team id as Supabase secrets |

## Phase 4: Oboje Plus (paid tier)

Proposed split. **One subscription covers both partners.**

| Free | Plus |
|---|---|
| Unlimited shared lists, shopping mode, suggestions | Photos on items and receipts on expenses |
| Shared expenses, running balance, settle up | List budgets |
| Shared calendar, repeating events, reminders | Monthly money overview |
| Partner activity and push notifications | Unlimited savings goals (free: 1) |
| 1 savings goal | Home-screen widgets |
| List → expense | Calendar import |
| | Alternative app icons and accent colours |

Price proposal: €3.99 / month or €29.99 / year per couple, 7-day free trial.
Photos already uploaded stay viewable after Plus ends; only adding new ones is gated.

| # | Item | Model | Owner first |
|---|---|---|---|
| 4.1 | **RevenueCat** integration (`purchases_flutter`), offerings, restore | S | RevenueCat project; subscription products in App Store Connect and Play Console; paid-apps agreement and tax/bank info in both stores |
| 4.2 | **Couple entitlement**: RevenueCat webhook → Edge Function sets `partnerships.plus_until`; both partners read it | S | Webhook secret |
| 4.3 | **Paywall** screen (premium, animated), contextual upsell when tapping a Plus feature, Plus badge in Settings | S | |
| 4.4 | **Feature gates** per the table above, with tests | S | |

## Phase 5: store release

| # | Item | Model | Owner first |
|---|---|---|---|
| 5.1 | **Demo data mode** (debug only) and automated screenshot capture | S | |
| 5.2 | **Screenshots** EN (+ HR), Play feature graphic | S | Approve the set |
| 5.3 | **Listing text**, keywords, privacy answers, content rating | S | Approve |
| 5.4 | **Website**: Terms, Privacy, support page on oboje.app | S | Domain; legal review |
| 5.5 | **Play closed test** 12+ testers × 14 days, then production | you | Start early |
| 5.6 | **App Store review** submission | me + you | |

## Order of execution

1. Phase 1 (1.1–1.6), two agents at a time.
2. Phase 2 in the order 2.1, 2.3, 2.4, 2.5, 2.2, then 2.6–2.8 (native work last).
3. Phase 3 as soon as the owner has created the Firebase project and Apple keys.
4. Phase 4 once the store agreements and RevenueCat project exist.
5. Phase 5 last, when the UI is stable.
