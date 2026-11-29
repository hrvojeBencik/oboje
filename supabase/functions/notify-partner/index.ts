// notify-partner: drains public.push_outbox and sends the partner one digest
// push per actor (everything that actor did, across kinds and lists).
//
// Triggered every minute by pg_cron + pg_net (see
// public.schedule_notify_partner in 20260925000100_push.sql and
// ../README.md); the outbox itself is filled by SQL triggers, so no
// database webhook is involved. Deployed with --no-verify-jwt and guarded
// by the PUSH_CRON_SECRET bearer secret instead.
//
// Secrets: FCM_SERVICE_ACCOUNT (service account JSON), PUSH_CRON_SECRET.
// SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are provided by the platform.

import { createClient } from "jsr:@supabase/supabase-js@2";
import { getAccessToken, sendMessage, type ServiceAccount } from "./fcm.ts";
import {
  buildMessage,
  DEFAULT_PREFS,
  digestTag,
  EXPIRY_MS,
  firstName,
  groupRows,
  isExpired,
  isQuietHour,
  isReady,
  langOf,
  type OutboxRow,
  type Prefs,
  splitByPrefs,
} from "./logic.ts";

const STALE_CLAIM_MS = 5 * 60 * 1000;

Deno.serve(async (req) => {
  const secret = Deno.env.get("PUSH_CRON_SECRET");
  if (!secret || req.headers.get("Authorization") !== `Bearer ${secret}`) {
    return new Response("unauthorized", { status: 401 });
  }
  const saJson = Deno.env.get("FCM_SERVICE_ACCOUNT");
  if (!saJson) {
    return new Response("FCM_SERVICE_ACCOUNT missing", { status: 500 });
  }

  const db = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );
  const now = Date.now();
  const stats = { sent: 0, dropped: 0, held: 0, removedTokens: 0, errors: 0 };

  // Expired rows (held by quiet hours for a day, or stuck) are dropped.
  await db.from("push_outbox").delete().lt(
    "created_at",
    new Date(now - EXPIRY_MS).toISOString(),
  );

  const { data: rows, error } = await db
    .from("push_outbox")
    .select("*")
    .or(
      `claimed_at.is.null,claimed_at.lt.${
        new Date(now - STALE_CLAIM_MS).toISOString()
      }`,
    )
    .order("created_at", { ascending: true })
    .limit(1000);
  if (error) return new Response(error.message, { status: 500 });

  const pending = (rows ?? []) as OutboxRow[];
  if (pending.length === 0) return Response.json(stats);

  const recipients = [...new Set(pending.map((r) => r.recipient_id))];

  const prefsById = new Map<string, Prefs>();
  const { data: prefRows } = await db.from("notification_prefs").select("*")
    .in("user_id", recipients);
  for (const p of prefRows ?? []) prefsById.set(p.user_id, p as Prefs);

  const tokensById = new Map<
    string,
    { token: string; locale: string | null }[]
  >();
  const { data: tokenRows } = await db.from("device_tokens").select(
    "user_id, token, locale",
  ).in("user_id", recipients);
  for (const t of tokenRows ?? []) {
    const list = tokensById.get(t.user_id) ?? [];
    list.push({ token: t.token, locale: t.locale });
    tokensById.set(t.user_id, list);
  }

  // Muted kinds and device-less recipients are discarded before grouping.
  const { send, drop } = splitByPrefs(
    pending,
    prefsById,
    new Set(tokensById.keys()),
  );
  if (drop.length > 0) {
    await db.from("push_outbox").delete().in("id", drop.map((r) => r.id));
    stats.dropped += drop.length;
  }

  const groups = groupRows(send).filter((g) =>
    !isExpired(g, now) && isReady(g, now)
  );
  if (groups.length === 0) return Response.json(stats);

  const actors = [...new Set(groups.map((g) => g.actorId))];

  const names = new Map<string, string>();
  const { data: profiles } = await db.from("profiles").select(
    "user_id, display_name",
  ).in("user_id", actors);
  for (const p of profiles ?? []) {
    names.set(p.user_id, firstName(p.display_name));
  }

  let accessToken: string | null = null;
  const sa = JSON.parse(saJson) as ServiceAccount;
  const deadTokens = new Set<string>();

  for (const g of groups) {
    const prefs = prefsById.get(g.recipientId) ?? DEFAULT_PREFS;
    const ids = g.rows.map((r) => r.id);
    const tokens = tokensById.get(g.recipientId) ?? [];

    if (isQuietHour(now, prefs)) {
      stats.held += ids.length; // stays in the outbox until quiet hours end
      continue;
    }

    // Claim, so an overlapping run cannot send the same group twice.
    const { data: claimed } = await db.from("push_outbox")
      .update({ claimed_at: new Date(now).toISOString() })
      .in("id", ids)
      .or(
        `claimed_at.is.null,claimed_at.lt.${
          new Date(now - STALE_CLAIM_MS).toISOString()
        }`,
      )
      .select("id");
    if ((claimed ?? []).length !== ids.length) continue;

    accessToken ??= await getAccessToken(sa);
    const actorName = names.get(g.actorId) ?? "";
    const tag = digestTag(g);
    let delivered = 0;
    let failed = 0;
    for (const t of tokens) {
      if (deadTokens.has(t.token)) continue;
      const msg = buildMessage(g, actorName, langOf(t.locale));
      const result = await sendMessage(accessToken, t.token, {
        ...msg,
        tag,
      });
      if (result === "ok") delivered++;
      else if (result === "unregistered") deadTokens.add(t.token);
      else failed++;
    }
    if (delivered === 0 && failed > 0) {
      // Transient FCM trouble: release the claim and retry next minute.
      await db.from("push_outbox").update({ claimed_at: null }).in("id", ids);
      stats.errors += failed;
    } else {
      await db.from("push_outbox").delete().in("id", ids);
      stats.sent += delivered;
    }
  }

  if (deadTokens.size > 0) {
    await db.from("device_tokens").delete().in("token", [...deadTokens]);
    stats.removedTokens = deadTokens.size;
  }
  return Response.json(stats);
});
