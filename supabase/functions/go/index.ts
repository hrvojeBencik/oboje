// go: the link in each social bio. Sends a phone to the right store with
// the network attached, so installs can be counted per network:
//   https://<project>.supabase.co/functions/v1/go/instagram
//   https://<project>.supabase.co/functions/v1/go/tiktok
//   https://<project>.supabase.co/functions/v1/go/youtube
// Optional `?c=<token>` for a second link on the same network.
//
// Android: Play Store with `referrer=utm_source=...`, which the app reads
// on first launch and sends to Pulse as `install.attributed`.
// iOS and desktop: App Store campaign link (`ct=<network>`), reported in
// App Store Connect.
//
// Public (deploy with --no-verify-jwt). Reads nothing, stores nothing,
// logs nothing. The App Store `pt` is built in; the optional secret
// APPSTORE_PROVIDER_TOKEN overrides it.

import { APP_STORE_PROVIDER_TOKEN, redirectFor } from "./logic.ts";

Deno.serve((req) => {
  if (req.method !== "GET" && req.method !== "HEAD") {
    return new Response(null, { status: 405, headers: { Allow: "GET, HEAD" } });
  }
  const location = redirectFor(
    new URL(req.url),
    req.headers.get("user-agent"),
    Deno.env.get("APPSTORE_PROVIDER_TOKEN") ?? APP_STORE_PROVIDER_TOKEN,
  );
  return new Response(null, {
    status: 302,
    headers: { Location: location, "Cache-Control": "no-store" },
  });
});
