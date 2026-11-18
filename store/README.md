# Oboje: store placeholders for testing

Goal: get the app onto TestFlight and Play internal testing. Not a public listing yet.

## Identity

| What | Value |
|---|---|
| App name | Oboje |
| Bundle ID / package | `dev.hrvojebencik.oboje` |
| Apple team | W8S6KJRW8C |
| SKU (App Store Connect) | `oboje` |
| Primary language | English (U.S.) |
| Category | Lifestyle (secondary: Productivity) |
| Version / build | 1.0.0 / 1 |
| Upload keystore | `~/.keys/oboje-upload.keystore`, details in `~/.keys/oboje-upload.txt` |
| Upload key SHA-1 | `B1:60:74:4F:13:63:A1:5F:6F:78:C5:67:4D:9C:28:76:0D:0A:42:C1` |

## Builds

```
tool/build_store.sh android        # build/app/outputs/bundle/release/app-release.aab
tool/build_store.sh ios --upload   # archives and uploads to App Store Connect
```

Bump the build number in `pubspec.yaml` (`version: 1.0.0+N`) before every upload.

## App Store Connect (TestFlight)

1. Apps → + → New App: platform iOS, name `Oboje`, language English (U.S.),
   bundle ID `dev.hrvojebencik.oboje` (already registered), SKU `oboje`, full access.
2. Run `tool/build_store.sh ios --upload`. Processing takes 15 to 30 minutes.
3. TestFlight → Internal Testing → + → create a group, add yourself, add the build.
   Internal testers need no review. Install through the TestFlight app.

## Google Play (internal testing)

1. Play Console → Create app: name `Oboje`, English (United States), App, Free.
2. Testing → Internal testing → Create new release → upload
   `build/app/outputs/bundle/release/app-release.aab`. Accept Play App Signing
   (Google-generated key). Release name `1.0.0 (1)`, notes: `First test build.`
3. Testers tab → create an email list with your Google accounts → copy the opt-in link
   and open it on the phone.

Internal testing does not need the store listing, content rating or data safety forms.
If the console asks for an icon: `store/play-icon-512.png`.

## Placeholder listing text (only if a form insists)

- Short description: `Shared lists, money and calendar for two.`
- Full description: `Oboje keeps a couple's shared lists, expenses and calendar in one place, in sync on both phones.`
- Privacy policy URL: `https://oboje.app/privacy` (page not published yet)

## Sign-in on the store builds

The app signs in with native Google and Apple flows, so the new app ID needs:

- **Apple:** Supabase → Authentication → Providers → Apple → add `dev.hrvojebencik.oboje`
  to the client IDs.
- **Google, iOS:** a Google Cloud OAuth client of type iOS for `dev.hrvojebencik.oboje`.
  Put its ID in `env/dev.json` (`GOOGLE_IOS_CLIENT_ID`) and its reversed form in
  `ios/Runner/Info.plist` (the second `CFBundleURLSchemes` entry), then rebuild.
- **Google, Android:** an OAuth client of type Android for package `dev.hrvojebencik.oboje`
  with the SHA-1 of the **Play app signing key** (Play Console → Test and release →
  App integrity → App signing). Add a second one with the upload key SHA-1 above if you
  also install builds straight from this Mac.

## Sentry

- **DSN:** Sentry project `oboje` (org `lootique`) → Settings → Client Keys. Put it in the
  env file as `SENTRY_DSN` (`env/dev.json` or `env/prod.json`, both git-ignored; the
  `*.example.json` files show the keys). Set `APP_ENV` to `prod` for store builds. With no
  DSN, Sentry is never initialised.
- **Debug symbols:** without a Sentry auth token, store builds are not obfuscated and
  stack traces are readable as they are. To get smaller, obfuscated builds with symbol
  upload, create the token once in your own terminal (it opens the browser to
  re-authorize the CLI) and store it in the keychain, never in the repo:

  ```
  sentry token create lootique/oboje-store-builds --json \
    | python3 -c "import json,sys,subprocess; t=json.load(sys.stdin)['token']; subprocess.run(['security','add-generic-password','-U','-a','oboje','-s','oboje-sentry-auth-token','-w',t])"
  ```

  `tool/build_store.sh` reads it from the keychain (or from `SENTRY_AUTH_TOKEN`).
- **Production build:** `ENV_FILE=env/prod.json tool/build_store.sh ios --upload`.
- **Session Replay masks all text and images** (including asset images), because the app
  shows lists, money amounts, names and calendar events. Do not add unmask rules.
  Replay samples 10% of sessions and every session with an error in prod, and error
  screenshots use the same masking.
- **User:** events carry the Supabase user id only, no email or name.

## Screenshots (store demo mode)

`tool/store_screenshots.sh` captures App Store screenshots from the offline demo mode
(`--dart-define=STORE_DEMO=true`, see `lib/features/store_demo/README.md`): a signed-in,
paired demo couple with seeded data, no Supabase, nothing real read or written.

```
xcrun simctl list devices booted                       # find the UDID of a booted simulator
tool/store_screenshots.sh <udid>                       # all screens, en and hr
tool/store_screenshots.sh <udid> --locale hr           # one language
tool/store_screenshots.sh <udid> --screen goal         # one screen
```

Screens: `home list shopping money overview expense calendar goal`. Output:
`store/screens/<locale>/<NN>-<screen>.png`. Every capture is its own debug build (the screen
and the language are compile-time defines), so a full run takes a while. The script sets the
simulator status bar to the clean 9:41 style and restores it afterwards. `SETTLE=15` waits
longer before each screenshot. Use a simulator of the size App Store Connect asks for (for
example iPhone 6.9-inch).
