// purge-spaces: erases spaces that no account belongs to any more, 30 days
// after they were archived (privacy policy promise).
//
// Triggered daily by pg_cron + pg_net (public.schedule_purge_spaces in
// 20261130000100_purge_orphaned_spaces.sql, see ../README.md). Deployed with
// --no-verify-jwt and guarded by the PUSH_CRON_SECRET bearer secret.
//
// Per orphaned space: remove its files from the private `attachments`
// bucket through the Storage API (SQL cannot delete storage.objects), then
// call purge_space() which deletes the rows. If anything but "not found"
// goes wrong the space is skipped and retried on the next run, so the rows
// (which hold the storage paths) are never deleted before the files.
//
// SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are provided by the platform.

import { createClient } from "jsr:@supabase/supabase-js@2";
import { chunk, cleanPaths } from "./logic.ts";

const BUCKET = "attachments";
const SPACES_PER_RUN = 50;
const PAGE = 1000;

Deno.serve(async (req) => {
  const secret = Deno.env.get("PUSH_CRON_SECRET");
  if (!secret || req.headers.get("Authorization") !== `Bearer ${secret}`) {
    return new Response("unauthorized", { status: 401 });
  }

  const db = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );

  const { data: ids, error } = await db.rpc("orphaned_space_ids", {
    p_limit: SPACES_PER_RUN,
  });
  if (error) return new Response(error.message, { status: 500 });

  let purged = 0;
  let failed = 0;

  for (const id of (ids ?? []) as string[]) {
    try {
      // Paged: the API caps one select at 1000 rows, and a missed path
      // would leave its file behind once purge_space deletes the row.
      const rows: { storage_path: string | null }[] = [];
      for (let from = 0;; from += PAGE) {
        const { data, error: selErr } = await db
          .from("attachments")
          .select("storage_path")
          .eq("partnership_id", id)
          .not("storage_path", "is", null)
          .order("id")
          .range(from, from + PAGE - 1);
        if (selErr) throw selErr;
        rows.push(...(data ?? []));
        if (!data || data.length < PAGE) break;
      }

      for (const part of chunk(cleanPaths(rows))) {
        const { error: rmErr } = await db.storage.from(BUCKET).remove(part);
        if (rmErr && !isNotFound(rmErr)) throw rmErr;
      }

      const { error: purgeErr } = await db.rpc("purge_space", { p_id: id });
      if (purgeErr) throw purgeErr;
      purged++;
    } catch (e) {
      failed++;
      console.error(`purge-spaces: ${id} skipped`, e);
    }
  }

  return Response.json({ purged, failed });
});

// remove() normally succeeds for missing files; this only guards against an
// error that says so explicitly.
function isNotFound(e: { message?: string; statusCode?: string | number }) {
  return String(e.statusCode) === "404" ||
    /not.?found/i.test(e.message ?? "");
}
