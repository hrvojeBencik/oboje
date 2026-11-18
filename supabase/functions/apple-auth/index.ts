// apple-auth: keeps Sign in with Apple revocable (App Store guideline
// 5.1.1(v): deleting an account must revoke the Apple token).
//
// Called by the signed-in app (verify JWT ON):
//   POST {action: "store", authorizationCode}  exchanges the code from the
//        native Apple sign-in for a refresh token and saves it.
//   POST {action: "revoke"}  revokes the stored refresh token at Apple and
//        deletes it. Ok when there is none (Google/email users, or Apple
//        sign-ins from before this existed).
//
// Secrets: APPLE_SIWA_KEY (.p8 contents), APPLE_SIWA_KEY_ID, APPLE_TEAM_ID,
// APPLE_CLIENT_ID (the app bundle id). Set with tool/setup_apple_revoke.sh.
// SUPABASE_URL, SUPABASE_ANON_KEY and SUPABASE_SERVICE_ROLE_KEY come from
// the platform. Tokens and codes are never logged.

import { createClient } from "jsr:@supabase/supabase-js@2";
import {
  APPLE_REVOKE_URL,
  APPLE_TOKEN_URL,
  buildClientSecret,
  formEncode,
} from "./logic.ts";

const ENV_NAMES = [
  "APPLE_SIWA_KEY",
  "APPLE_SIWA_KEY_ID",
  "APPLE_TEAM_ID",
  "APPLE_CLIENT_ID",
] as const;

function json(body: unknown, status = 200): Response {
  return Response.json(body, { status });
}

function postForm(url: string, fields: Record<string, string>) {
  return fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: formEncode(fields),
  });
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "method not allowed" }, 405);

  const missing = ENV_NAMES.filter((n) => !Deno.env.get(n));
  if (missing.length > 0) {
    return json({ error: `missing secrets: ${missing.join(", ")}` }, 500);
  }
  const env = (n: (typeof ENV_NAMES)[number]) => Deno.env.get(n)!;

  // The platform already verified the JWT; resolve the user from it.
  const authHeader = req.headers.get("Authorization") ?? "";
  const userClient = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    {
      global: { headers: { Authorization: authHeader } },
      auth: { persistSession: false },
    },
  );
  const { data: userData, error: userError } = await userClient.auth.getUser();
  const userId = userData?.user?.id;
  if (userError || !userId) return json({ error: "unauthorized" }, 401);

  let payload: { action?: string; authorizationCode?: string };
  try {
    payload = await req.json();
  } catch {
    return json({ error: "invalid body" }, 400);
  }

  const db = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );

  let clientSecret: string;
  try {
    clientSecret = await buildClientSecret(
      {
        teamId: env("APPLE_TEAM_ID"),
        clientId: env("APPLE_CLIENT_ID"),
        keyId: env("APPLE_SIWA_KEY_ID"),
      },
      env("APPLE_SIWA_KEY"),
    );
  } catch {
    return json(
      { error: "cannot sign client secret (check APPLE_SIWA_KEY)" },
      500,
    );
  }
  const clientId = env("APPLE_CLIENT_ID");

  if (payload.action === "store") {
    const code = payload.authorizationCode;
    if (!code) return json({ error: "authorizationCode required" }, 400);
    const res = await postForm(APPLE_TOKEN_URL, {
      client_id: clientId,
      client_secret: clientSecret,
      code,
      grant_type: "authorization_code",
    });
    if (!res.ok) {
      const err = await res.json().catch(() => ({}));
      console.error("apple token exchange failed", res.status, err?.error);
      return json({ error: "apple_token_exchange_failed" }, 502);
    }
    const body = await res.json().catch(() => ({}));
    const refresh = body?.refresh_token;
    if (typeof refresh !== "string" || refresh.length === 0) {
      return json({ error: "apple returned no refresh token" }, 502);
    }
    const { error } = await db.from("apple_tokens").upsert({
      user_id: userId,
      refresh_token: refresh,
      updated_at: new Date().toISOString(),
    });
    if (error) return json({ error: "store_failed" }, 500);
    return json({ ok: true });
  }

  if (payload.action === "revoke") {
    const { data, error } = await db.from("apple_tokens")
      .select("refresh_token").eq("user_id", userId).maybeSingle();
    if (error) return json({ error: "lookup_failed" }, 500);
    if (!data) return json({ ok: true, revoked: false });
    const res = await postForm(APPLE_REVOKE_URL, {
      client_id: clientId,
      client_secret: clientSecret,
      token: data.refresh_token,
      token_type_hint: "refresh_token",
    });
    if (!res.ok) {
      console.error("apple revoke failed", res.status);
      return json({ error: "apple_revoke_failed" }, 502);
    }
    await db.from("apple_tokens").delete().eq("user_id", userId);
    return json({ ok: true, revoked: true });
  }

  return json({ error: "unknown action" }, 400);
});
