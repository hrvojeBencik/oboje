// plus-sync: brings the caller's partnership Plus up to date from the store.
//
// The webhook only hears store events (purchase, renewal, expiry). It never
// hears about pairing again after buying, or a restore, so the new
// partnership's plus_until stayed empty and the partner never got Plus
// (issue #2). The app calls this whenever it joins a partnership (also at
// every launch) and after a restore. It asks RevenueCat for both partners'
// active entitlements (app_user_id is the Supabase user id) and moves
// plus_until forward to the later one. It never clears Plus: expiry and
// refunds stay with the webhook.
//
// Deployed with JWT verification on (the platform checks the caller).
// Secrets: REVENUECAT_SECRET_KEY (v2 secret key, Customer information read
// only) and REVENUECAT_PROJECT_ID. SUPABASE_URL, SUPABASE_ANON_KEY and
// SUPABASE_SERVICE_ROLE_KEY are provided by the platform. Nothing personal
// is logged.

import { createClient } from "jsr:@supabase/supabase-js@2";
import { planExtend, readEntitlements } from "./logic.ts";

const json = (status: number, body: Record<string, unknown>) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });

Deno.serve(async (req) => {
  const key = Deno.env.get("REVENUECAT_SECRET_KEY");
  const project = Deno.env.get("REVENUECAT_PROJECT_ID");
  if (!key || !project) return json(503, { error: "not configured" });

  const userClient = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    {
      global: {
        headers: { Authorization: req.headers.get("Authorization") ?? "" },
      },
      auth: { persistSession: false },
    },
  );
  const { data: userData, error: userError } = await userClient.auth.getUser();
  const userId = userData?.user?.id;
  if (userError || !userId) return json(401, { error: "unauthorized" });

  const db = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );

  const { data: rows, error } = await db.from("partnerships")
    .select("id, user1_id, user2_id, plus_until")
    .in("status", ["pending", "active"])
    .or(`user1_id.eq.${userId},user2_id.eq.${userId}`)
    .order("created_at", { ascending: false })
    .limit(1);
  if (error) return json(500, { error: "database" });
  const row = rows?.[0];
  if (!row) return json(200, { ok: true, ignored: "no_partnership" });

  const members = [row.user1_id, row.user2_id].filter(
    (id): id is string => typeof id === "string",
  );
  const partners = await Promise.all(
    members.map((id) => entitlementEnd(key, project, id)),
  );

  const until = planExtend(row.plus_until, partners, Date.now());
  if (!until) {
    console.log("plus-sync: unchanged");
    return json(200, { ok: true, unchanged: true });
  }
  const { error: updateError } = await db.from("partnerships").update({
    plus_until: until,
    updated_at: new Date().toISOString(),
  }).eq("id", row.id);
  if (updateError) return json(500, { error: "database" });
  console.log("plus-sync: extended");
  return json(200, { ok: true, extended: true });
});

/** When [userId]'s Plus ends per RevenueCat; null for none or any failure. */
async function entitlementEnd(
  key: string,
  project: string,
  userId: string,
): Promise<number | null> {
  const url = `https://api.revenuecat.com/v2/projects/${
    encodeURIComponent(project)
  }/customers/${encodeURIComponent(userId)}/active_entitlements`;
  try {
    const res = await fetch(url, {
      headers: { Authorization: `Bearer ${key}` },
      signal: AbortSignal.timeout(10_000),
    });
    if (!res.ok) {
      // 404: this partner never opened the store. Anything else is logged
      // by status only.
      if (res.status !== 404) console.log(`plus-sync: revenuecat ${res.status}`);
      await res.body?.cancel();
      return null;
    }
    return readEntitlements(await res.json());
  } catch {
    console.log("plus-sync: revenuecat unreachable");
    return null;
  }
}
