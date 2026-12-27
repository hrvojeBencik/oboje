# Console answers for the 1.0 release

The forms that only exist in App Store Connect and Play Console (no API), answered for
build 8: Firebase push, Sentry crash reports and session replay (masked), RevenueCat and
Oboje Plus are all live. Supersedes the "to update when push / Plus ship" notes in
`listing/common.md`.

## App Store Connect

### App Privacy (App → App Privacy → Get started / Edit)

- Do you or your third-party partners collect data from this app? **Yes**.
- Tracking: **No** for every type (no ads, no data brokers, no cross-app tracking).
- Every type below: **Linked to the user: Yes**, **Used for tracking: No**.

| Data type | Purposes to tick |
|---|---|
| Contact Info → Name | App Functionality |
| Contact Info → Email Address | App Functionality |
| User Content → Photos or Videos | App Functionality |
| User Content → Other User Content | App Functionality |
| Financial Info → Other Financial Info | App Functionality |
| Purchases → Purchase History | App Functionality |
| Identifiers → User ID | App Functionality, Analytics |
| Identifiers → Device ID | App Functionality (push token) |
| Usage Data → Product Interaction | Analytics (Sentry session replay, masked; MightyS Pulse usage analytics from 1.1) |
| Diagnostics → Crash Data | App Functionality |
| Diagnostics → Performance Data | Analytics |
| Diagnostics → Other Diagnostic Data | App Functionality |

Not collected: Health, Fitness, Location, Sensitive Info, Contacts, Browsing History, Search
History, Advertising Data, Audio, Gameplay, Customer Support, Payment Info (Apple handles
payment), Credit Info. Phone calendar events stay on the device.

From 1.1, MightyS Pulse usage analytics (event names, screen views, device model, OS,
language; a random install ID sent only hashed; no account ID, no device or advertising ID)
falls under the existing **Usage Data → Product Interaction → Analytics** and
**Diagnostics → Performance Data → Analytics** rows, so the answers above do not change.

Profile photos (1.0.0+13: optional, 512 px JPEG in the private `avatars` bucket, seen by the
user and their partner, deleted with the account) fall under the existing **User Content →
Photos or Videos → App Functionality** row. Solo spaces and "Just me" events add no new data
types. No change to the label.

### Other App Store items

- Export compliance: uses encryption **Yes** → only exempt (standard HTTPS) → no documentation.
  The build sets `ITSAppUsesNonExemptEncryption = false`, so this is usually not asked.
- App Store version 1.0 → **In-App Purchases and Subscriptions**: add `oboje_plus_monthly`
  and `oboje_plus_yearly` (first subscriptions are reviewed with the version).
- Release: **Manually release this version** (so the launch day is yours).
- Sign-in info for review: see the review notes the API set; no demo account needed
  (Sign in with Apple works for the reviewer).

## Google Play Console

All under **Policy and programs → App content** unless noted.

- **Privacy policy:** `https://oboje.app/privacy`
- **App access:** choose "All or some functionality is restricted" and add one instruction:
  name "Demo account", username `review@oboje.app`, password (the review account's),
  instructions: "On the first screen tap 'Sign in', then 'Continue with email'. The account is already
  connected to a partner with sample lists, expenses, a savings goal and calendar events.
  A new account also works on its own; inviting a partner is optional."
  The same demo account goes into App Store Connect → App Review Information.
- **Ads:** No, the app does not contain ads.
- **Content rating (IARC):** email `support@oboje.app`; category **All other app types**
  (Utility / Productivity). Violence, sexuality, language, controlled substances, gambling,
  crude humour: **No** to all. Users can interact or exchange content: **Yes**, but only
  with one invited partner, not with strangers; shares location: **No**; digital purchases:
  **Yes**. Expected: Everyone / PEGI 3 / USK 0.
- **Target audience and content:** ages **16–17** and **18 and over** only. Not designed
  for children. Appeals to children: No.
- **News app:** No. **Government app:** No. **COVID-19:** not a tracing/status app.
- **Health apps:** My app does not have any health features.
- **Financial features:** My app doesn't provide any financial features (it records what the
  two people enter; no banking, payments, loans, investing or crypto).
- **Data safety:**
  - Collects data: **Yes**. Shares data: **No** (Supabase, Sentry, MightyS Pulse, Firebase and RevenueCat are
    service providers acting for us).
  - Encrypted in transit: **Yes**. Users can request deletion: **Yes**, URL
    `https://oboje.app/delete-account`.
  - Account creation: **Yes** (OAuth and email). Delete account URL as above.

| Category → type | Collected | Shared | Optional? | Purposes |
|---|---|---|---|---|
| Personal info → Name | Yes | No | Required | App functionality, Account management |
| Personal info → Email address | Yes | No | Required | App functionality, Account management |
| Personal info → User IDs | Yes | No | Required | App functionality, Account management, Analytics |
| Financial info → Purchase history | Yes | No | Optional | App functionality |
| Financial info → Other financial info | Yes | No | Optional | App functionality |
| Photos and videos → Photos | Yes | No | Optional | App functionality |
| App activity → App interactions | Yes | No | Required | Analytics |
| App activity → Other user-generated content | Yes | No | Required | App functionality |
| App info and performance → Crash logs | Yes | No | Required | Analytics |
| App info and performance → Diagnostics | Yes | No | Required | Analytics |
| Device or other IDs | Yes | No | Optional | App functionality (push notifications), Analytics (from 1.1: ML Kit's per-installation identifier) |

  Profile photos (1.0.0+13) are covered by the existing **Photos** row (optional, app
  functionality); solo spaces and "Just me" events add no new data types.
  Scanning (1.1.0): text is read on the device with ML Kit. Photos and text never reach Google;
  ML Kit sends technical metrics (device and app info, installation identifier, latency, error
  codes), covered by **Diagnostics** and by **Analytics** on **Device or other IDs**. Tick that
  purpose before releasing 1.1.0. https://developers.google.com/ml-kit/android-data-disclosure
  Ephemeral processing: **No** for all. Not collected: location, contacts, messages, audio,
  files and docs, calendar (the phone calendar is read on the device only), health, web
  browsing.

- **Store settings (Grow → Store presence → Store settings):** category **Lifestyle**,
  tags: Lifestyle, Productivity, Shopping list, Budget / Personal finance (pick what Play
  offers), contact email `support@oboje.app`, website `https://oboje.app`.
- **Countries (Production → Countries/regions):** all.
- **Production access:** a new personal developer account needs a closed test with 12+
  testers opted in for 14 days before Production unlocks; organisation accounts do not.
