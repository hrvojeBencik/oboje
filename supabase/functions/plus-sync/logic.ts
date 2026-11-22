// Pure parsing and planning for plus-sync. No I/O here, so it is all unit
// tested (logic_test.ts). index.ts does RevenueCat and the database.

/** "Never expires": an entitlement without an end date, as plus_until. */
export const LIFETIME_MS = Date.UTC(2126, 0, 1);

/**
 * A RevenueCat v2 `active_entitlements` answer as the latest moment any of
 * them runs to (the project has one entitlement, Plus), or null when there
 * is none. An entitlement with no `expires_at` is lifetime.
 */
export function readEntitlements(body: unknown): number | null {
  if (typeof body !== "object" || body === null) return null;
  const items = (body as Record<string, unknown>).items;
  if (!Array.isArray(items)) return null;
  let latest: number | null = null;
  for (const item of items) {
    if (typeof item !== "object" || item === null) continue;
    const exp = (item as Record<string, unknown>).expires_at;
    const ms = exp === null || exp === undefined
      ? LIFETIME_MS
      : typeof exp === "number" && Number.isFinite(exp)
      ? exp
      : null;
    if (ms !== null && (latest === null || ms > latest)) latest = ms;
  }
  return latest;
}

/**
 * The plus_until to write, or null to leave the row alone. Only ever moves
 * it forward: expiry and refunds stay with the webhook, and a RevenueCat
 * lookup that failed (null) can never take Plus away.
 */
export function planExtend(
  rowUntil: string | null,
  partners: (number | null)[],
  nowMs: number,
): string | null {
  let best: number | null = null;
  for (const ms of partners) {
    if (ms !== null && ms > nowMs && (best === null || ms > best)) best = ms;
  }
  if (best === null) return null;
  if (rowUntil !== null && new Date(rowUntil).getTime() >= best) return null;
  return new Date(best).toISOString();
}
