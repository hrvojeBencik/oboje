// Pure logic of the `go` function: one short link per social network that
// sends the phone to the right store, tagged with the network, so both
// stores can report installs per network.

export const ANDROID_PACKAGE = "dev.hrvojebencik.oboje";
export const APP_STORE_ID = "6835644050";
/// App Store Connect provider token (`pt`). Public: it is in every
/// campaign link. The APPSTORE_PROVIDER_TOKEN secret can override it.
export const APP_STORE_PROVIDER_TOKEN = "125371519";

/// Networks with their own link. Anything else is `other`.
export const SOURCES = ["instagram", "tiktok", "youtube"] as const;
export type Source = (typeof SOURCES)[number] | "other";

export type Platform = "ios" | "android" | "other";

/// The network named by the last path segment (`/go/instagram`) or the
/// `s` query parameter (`/go?s=instagram`). Short aliases are accepted.
export function sourceFrom(url: URL): Source {
  const segment = url.pathname.split("/").filter(Boolean).pop() ?? "";
  const raw = (url.searchParams.get("s") ?? segment).toLowerCase();
  switch (raw) {
    case "instagram":
    case "ig":
      return "instagram";
    case "tiktok":
    case "tt":
      return "tiktok";
    case "youtube":
    case "yt":
      return "youtube";
    default:
      return "other";
  }
}

/// A short lowercase campaign token from `c`, or null. Lets one network
/// carry several links later (`/go/instagram?c=reel12`).
export function campaignFrom(url: URL): string | null {
  const c = url.searchParams.get("c")?.trim().toLowerCase() ?? "";
  return /^[a-z0-9_-]{1,32}$/.test(c) ? c : null;
}

export function platformFrom(userAgent: string | null): Platform {
  const ua = userAgent ?? "";
  if (/android/i.test(ua)) return "android";
  if (/iphone|ipad|ipod/i.test(ua)) return "ios";
  // iPadOS Safari presents itself as a Mac; it still opens the App Store.
  if (/macintosh/i.test(ua) && /mobile/i.test(ua)) return "ios";
  return "other";
}

/// Play Store link whose `referrer` the app reads on first launch (Play
/// Install Referrer API) and Play Console shows under acquisition.
export function playStoreUrl(source: Source, campaign: string | null): string {
  const referrer = new URLSearchParams({
    utm_source: source,
    utm_medium: "bio",
    utm_campaign: campaign ?? "profile",
  }).toString();
  const params = new URLSearchParams({ id: ANDROID_PACKAGE, referrer });
  return `https://play.google.com/store/apps/details?${params}`;
}

/// App Store campaign link. App Store Connect (App Analytics, Sources,
/// Campaigns) reports installs per `ct` only when `pt` (the provider
/// token from its "Generate a Campaign Link" dialog) is present.
export function appStoreUrl(
  source: Source,
  campaign: string | null,
  providerToken: string | null,
): string {
  const ct = campaign ? `${source}-${campaign}` : source;
  const params = new URLSearchParams();
  if (providerToken) params.set("pt", providerToken);
  params.set("ct", ct);
  params.set("mt", "8");
  return `https://apps.apple.com/app/apple-store/id${APP_STORE_ID}?${params}`;
}

/// Where to send this visitor. Desktop goes to the App Store web page,
/// which lists the app for anyone (Supabase serves no HTML pages).
export function redirectFor(
  url: URL,
  userAgent: string | null,
  providerToken: string | null,
): string {
  const source = sourceFrom(url);
  const campaign = campaignFrom(url);
  return platformFrom(userAgent) === "android"
    ? playStoreUrl(source, campaign)
    : appStoreUrl(source, campaign, providerToken);
}
