import { assertEquals } from "jsr:@std/assert@1";
import {
  appStoreUrl,
  campaignFrom,
  platformFrom,
  playStoreUrl,
  redirectFor,
  sourceFrom,
} from "./logic.ts";

const IPHONE =
  "Mozilla/5.0 (iPhone; CPU iPhone OS 18_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 Instagram 350.0";
const ANDROID =
  "Mozilla/5.0 (Linux; Android 15; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Mobile Safari/537.36 musical_ly";
const DESKTOP =
  "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131.0 Safari/537.36";

const u = (s: string) => new URL(`https://x.supabase.co/functions/v1${s}`);

Deno.test("source from path, query and aliases", () => {
  assertEquals(sourceFrom(u("/go/instagram")), "instagram");
  assertEquals(sourceFrom(u("/go/TikTok")), "tiktok");
  assertEquals(sourceFrom(u("/go/yt")), "youtube");
  assertEquals(sourceFrom(u("/go?s=ig")), "instagram");
  assertEquals(sourceFrom(u("/go")), "other");
  assertEquals(sourceFrom(u("/go/facebook")), "other");
});

Deno.test("campaign is a short token or nothing", () => {
  assertEquals(campaignFrom(u("/go/instagram?c=Reel12")), "reel12");
  assertEquals(campaignFrom(u("/go/instagram?c=a%20b")), null);
  assertEquals(campaignFrom(u("/go/instagram")), null);
});

Deno.test("platform from user agent", () => {
  assertEquals(platformFrom(IPHONE), "ios");
  assertEquals(platformFrom(ANDROID), "android");
  assertEquals(platformFrom(DESKTOP), "other");
  assertEquals(platformFrom(null), "other");
});

Deno.test("play link carries an encoded utm referrer", () => {
  const url = new URL(playStoreUrl("tiktok", null));
  assertEquals(url.searchParams.get("id"), "dev.hrvojebencik.oboje");
  assertEquals(
    url.searchParams.get("referrer"),
    "utm_source=tiktok&utm_medium=bio&utm_campaign=profile",
  );
});

Deno.test("app store link carries pt and ct", () => {
  assertEquals(
    appStoreUrl("youtube", null, "123456"),
    "https://apps.apple.com/app/apple-store/id6835644050?pt=123456&ct=youtube&mt=8",
  );
  assertEquals(
    appStoreUrl("instagram", "reel12", null),
    "https://apps.apple.com/app/apple-store/id6835644050?ct=instagram-reel12&mt=8",
  );
});

Deno.test("redirect picks the store by device", () => {
  const url = u("/go/instagram");
  assertEquals(
    new URL(redirectFor(url, ANDROID, "1")).host,
    "play.google.com",
  );
  assertEquals(new URL(redirectFor(url, IPHONE, "1")).host, "apps.apple.com");
  assertEquals(new URL(redirectFor(url, DESKTOP, "1")).host, "apps.apple.com");
});
