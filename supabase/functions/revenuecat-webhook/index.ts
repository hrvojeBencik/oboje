// revenuecat-webhook: turns RevenueCat events into partnerships.plus_until.
//
// RevenueCat posts every subscription event here (Project settings,
// Integrations, Webhooks). Deployed with --no-verify-jwt and guarded by the
// RC_WEBHOOK_SECRET bearer secret (set the same value as the webhook's
// "Authorization header value" in RevenueCat, as `Bearer <secret>`).
//
// The partnership comes from the `partnership_id` subscriber attribute the
// app sets, else the buyer's current partnership, solo or paired (app_user_id is the Supabase
// user id). Writes use the service role; the update bumps updated_at so both
// phones receive it through sync. Nothing personal is logged: only the event
// type and the outcome.
//
// Secrets: RC_WEBHOOK_SECRET. SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are
// provided by the platform.

import { createClient } from "jsr:@supabase/supabase-js@2";
import {
  decide,
  isAuthorized,
  isUuid,
  parseEvent,
  planUpdate,
  type PlusRow,
} from "./logic.ts";

const json = (status: number, body: Record<string, unknown>) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { error: "method" });
  if (
    !isAuthorized(
      req.headers.get("Authorization"),
      Deno.env.get("RC_WEBHOOK_SECRET"),
    )
  ) {
    return json(401, { error: "unauthorized" });
  }

  let body: unknown;
  try {
    body = await req.json();
  } catch {
    return json(400, { error: "bad json" });
  }
  const ev = parseEvent(body);
  if (!ev) return json(400, { error: "not an event" });

  const decision = decide(ev);
  if (decision.kind === "ignore") {
    console.log(`revenuecat ${ev.type}: ignored (${decision.reason})`);
    return json(200, { ok: true, ignored: decision.reason });
  }

  const db = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );

  try {
    const row = await findPartnership(db, ev.partnershipAttr, ev.appUserId);
    if (!row) {
      // Nothing to unlock (buyer not paired yet). 200 so RevenueCat does not
      // retry for days; the app's purchase still unlocks the buyer locally.
      console.log(`revenuecat ${ev.type}: no partnership`);
      return json(200, { ok: true, ignored: "no_partnership" });
    }
    const update = planUpdate(decision, row, ev.expirationAtMs);
    if (!update) {
      console.log(`revenuecat ${ev.type}: unchanged`);
      return json(200, { ok: true, unchanged: true });
    }
    const { error } = await db.from("partnerships").update({
      ...update,
      updated_at: new Date().toISOString(),
    }).eq("id", row.id);
    if (error) throw error;
    console.log(`revenuecat ${ev.type}: ${decision.kind}`);
    return json(200, { ok: true, applied: decision.kind });
  } catch {
    // 500 makes RevenueCat retry.
    console.error(`revenuecat ${ev.type}: database error`);
    return json(500, { error: "database" });
  }
});

// deno-lint-ignore no-explicit-any
async function findPartnership(
  db: any,
  attr: string | null,
  userId: string | null,
) {
  const cols = "id, plus_until, plus_source";
  if (isUuid(attr)) {
    const { data, error } = await db.from("partnerships").select(cols)
      .eq("id", attr).in("status", ["pending", "active"]).maybeSingle();
    if (error) throw error;
    if (data) return data as PlusRow & { id: string };
  }
  if (isUuid(userId)) {
    const { data, error } = await db.from("partnerships").select(cols)
      .in("status", ["pending", "active"])
      .or(`user1_id.eq.${userId},user2_id.eq.${userId}`)
      .order("created_at", { ascending: false }).limit(1);
    if (error) throw error;
    if (data && data.length > 0) return data[0] as PlusRow & { id: string };
  }
  return null;
}
