# Oboje store listing

Draft copy for the 1.0 public release. Character counts are computed from the text below (Unicode characters, including spaces). Primary language English (U.S.), localisation Croatian. Contact and URLs use placeholders until the domain is live: `support@oboje.app`, `https://oboje.app/privacy`, `https://oboje.app/support`.

Claims were checked against the code: lists with prices, budgets and photos; expenses with categories, payer, recurring rules and receipt photos; funds/goals; shared calendar with optional read-only device calendar; local reminders; home-screen widgets (quick expense, shopping list, next date and upcoming week); offline copy via a local database; Apple, Google and email sign-in; in-app account deletion; EN and HR localisation. Nothing is claimed about end-to-end encryption, Android/iOS tablets, subscriptions being live, or push notifications (still being added).

## Category

- **App Store:** primary **Lifestyle**, secondary **Productivity**. Recommended over Finance: Oboje is a household and couple tool, not a banking or money-management product, and Finance carries extra review expectations (and a user base that expects account aggregation). Productivity as secondary helps lists/calendar searches.
- **Google Play:** **Lifestyle** (alternative: Productivity). Keep Finance out unless money features become the lead.

## App Store: App Privacy ("nutrition label")

Tracking: **No** (no data is used to track users across other companies' apps and sites; no ad SDKs). No "Data used to track you" entries.

Data types to declare as **collected, linked to the user's identity**, none used for tracking:

| Apple data type | Collected? | Purpose | Notes |
|---|---|---|---|
| Contact Info: Email Address | Yes | App Functionality (sign-in, account) | From Apple/Google/email sign-in, may be a private relay |
| Contact Info: Name | Yes | App Functionality | Display name shown to partner |
| User Content: Photos or Videos | Yes | App Functionality | Photos attached to lists/receipts |
| User Content: Other User Content | Yes | App Functionality | Lists, items, notes, events, expense text |
| Financial Info: Other Financial Info | Yes (conservative) | App Functionality | User-entered expenses, budgets, savings amounts. This is not payment data (no card or bank details); declaring it is the safer reading, confirm in review |
| Identifiers: User ID | Yes | App Functionality; Analytics (Sentry attaches it to reports) | Internal account id |
| Identifiers: Device ID | Yes once push is live | App Functionality | FCM/APNs push token |
| Diagnostics: Crash Data | Yes | App Functionality | Sentry, linked to account id |
| Diagnostics: Performance Data | Yes | App Functionality / Analytics | Sentry traces |
| Diagnostics: Other Diagnostic Data | Yes | App Functionality | Device model, OS version, breadcrumbs |
| Purchases: Purchase History | Only when Oboje Plus launches | App Functionality | Via Apple and RevenueCat |

Not collected: location, contacts, browsing/search history, health, sensitive info, usage data/product interaction (no analytics SDK), advertising data. Device calendar events are read on the device and not transmitted, so they are not "collected".

Privacy Policy URL: `https://oboje.app/privacy`. Account deletion: available in-app (Settings, Account, Delete account) and on the web at `https://oboje.app/delete-account`.

Developer / seller details (Apple and Google Play developer address, country): Hrvoje Bencik, Ive Lole Ribara 27, 24214 Donji Tavankut, Subotica, Serbia. Support email `support@oboje.app`. The controller is established outside the EU/EEA, so the EU trader/representative fields (DSA trader status, GDPR Art. 27 representative) need review before submission.

## Google Play: Data safety

- Does the app collect or share data? **Collects: yes. Shares: no** (processors acting for us, such as Supabase and Sentry, are service providers and are not counted as "sharing"; the partner is another user, not a third party).
- Encrypted in transit: **Yes** (HTTPS).
- Users can request deletion: **Yes**, in-app, plus the web page. **Account deletion URL (Play Console): `https://oboje.app/delete-account`** (Play requires a web URL; the page explains the in-app steps, what is deleted and kept, and email deletion requests).

| Play category / type | Collected | Shared | Required or optional | Purpose |
|---|---|---|---|---|
| Personal info: Name | Yes | No | Required | App functionality, account management |
| Personal info: Email address | Yes | No | Required | App functionality, account management |
| Personal info: User IDs | Yes | No | Required | App functionality, account management; analytics (error reports) |
| Financial info: Other financial info | Yes | No | Optional | App functionality (user-entered expenses/savings) |
| Financial info: Purchase history | Only when Oboje Plus launches | No | Optional | App functionality |
| Photos and videos: Photos | Yes | No | Optional | App functionality |
| App activity: Other user-generated content | Yes | No | Required | App functionality |
| App info and performance: Crash logs | Yes | No | Required | Analytics (stability) |
| App info and performance: Diagnostics | Yes | No | Required | Analytics (performance) |
| Device or other IDs | Yes once push is live | No | Optional | App functionality (push notifications) |

Not collected: location, contacts, messages, audio, files, health, web browsing. Calendar: device calendar is accessed on the device only and not collected.

## Age rating suggestions

- **Apple (new questionnaire):** answer "None" / "No" to violence, sexual content, nudity, profanity, horror, mature themes, medical, alcohol/tobacco/drugs, simulated or real gambling, contests, unrestricted web access. User-generated content shared publicly: No (content is private between two people). Expected result: **4+**. The Terms set a minimum age of 16 for data-protection reasons; that is a legal restriction in the Terms, not the store rating.
- **Google Play (IARC):** category Utility or Productivity; no violence, sex, language, controlled substances, gambling; users cannot interact with unknown users (only an invited partner) and no location sharing. Expected: **Everyone / PEGI 3 / USK 0**.
- **Play Target audience:** select 16-17 and 18+ only (not "designed for children"), consistent with the Terms.
- **Export compliance (Apple):** uses only standard HTTPS encryption (exempt).

## To fill in before submitting

- Contact email, privacy and terms URLs once `oboje.app` is live (set up `support@oboje.app`).
- Marketing URL `https://oboje.app`, Support URL `https://oboje.app/support`.
- Screenshots (not covered here). Review notes should include a demo sign-in path (partner invite needs two accounts).
- Update the privacy label and Data safety form when Firebase push and Oboje Plus ship.
