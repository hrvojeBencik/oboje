// Pure parsing and mapping for the RevenueCat webhook. No I/O here, so it is
// all unit tested (logic_test.ts). index.ts does the database work.

export type PlusSource = "app_store" | "play_store" | "promo";

export interface RcEvent {
  type: string;
  appUserId: string | null;
  store: string | null;
  expirationAtMs: number | null;
  partnershipAttr: string | null;
}

export type Decision =
  | { kind: "set"; until: string; source: PlusSource }
  | { kind: "clear" }
  | { kind: "ignore"; reason: string };

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export function isUuid(v: string | null | undefined): v is string {
  return typeof v === "string" && UUID.test(v);
}

/** Constant-time check of `Authorization: Bearer <secret>`. */
export function isAuthorized(
  header: string | null,
  secret: string | undefined,
): boolean {
  if (!secret || !header) return false;
  const expected = new TextEncoder().encode(`Bearer ${secret}`);
  const given = new TextEncoder().encode(header);
  let diff = expected.length ^ given.length;
  const n = Math.max(expected.length, given.length);
  for (let i = 0; i < n; i++) diff |= (expected[i] ?? 0) ^ (given[i] ?? 0);
  return diff === 0;
}

/** Reads the fields we use from a webhook body; null when it is not an event. */
export function parseEvent(body: unknown): RcEvent | null {
  if (typeof body !== "object" || body === null) return null;
  const e = (body as Record<string, unknown>).event;
  if (typeof e !== "object" || e === null) return null;
  const ev = e as Record<string, unknown>;
  if (typeof ev.type !== "string") return null;

  const attrs = ev.subscriber_attributes;
  let partnershipAttr: string | null = null;
  if (typeof attrs === "object" && attrs !== null) {
    const a = (attrs as Record<string, unknown>)["partnership_id"];
    if (typeof a === "object" && a !== null) {
      const v = (a as Record<string, unknown>).value;
      if (typeof v === "string" && v.trim() !== "") partnershipAttr = v.trim();
    }
  }
  return {
    type: ev.type,
    appUserId: typeof ev.app_user_id === "string" ? ev.app_user_id : null,
    store: typeof ev.store === "string" ? ev.store : null,
    expirationAtMs: typeof ev.expiration_at_ms === "number" &&
        Number.isFinite(ev.expiration_at_ms)
      ? ev.expiration_at_ms
      : null,
    partnershipAttr,
  };
}

export function sourceFor(store: string | null): PlusSource | null {
  switch (store) {
    case "APP_STORE":
    case "MAC_APP_STORE":
      return "app_store";
    case "PLAY_STORE":
      return "play_store";
    case "TEST_STORE":
    case "PROMOTIONAL":
      return "promo";
    default:
      return null;
  }
}

const GRANTING = new Set([
  "INITIAL_PURCHASE",
  "RENEWAL",
  "PRODUCT_CHANGE",
  "UNCANCELLATION",
  "NON_RENEWING_PURCHASE",
  "SUBSCRIPTION_EXTENDED",
  // Cancelled (or refunded): the entitlement runs to expiration_at_ms, which
  // RevenueCat sets to "now" on a refund.
  "CANCELLATION",
]);

/** What an event means for the partnership's Plus. */
export function decide(ev: RcEvent): Decision {
  if (ev.type === "EXPIRATION") return { kind: "clear" };
  if (GRANTING.has(ev.type)) {
    if (ev.expirationAtMs === null) {
      return { kind: "ignore", reason: "no_expiration" };
    }
    const source = sourceFor(ev.store);
    if (source === null) return { kind: "ignore", reason: "unsupported_store" };
    return {
      kind: "set",
      until: new Date(ev.expirationAtMs).toISOString(),
      source,
    };
  }
  switch (ev.type) {
    case "BILLING_ISSUE": // grace period: keep the current plus_until
      return { kind: "ignore", reason: "billing_issue_keep" };
    case "TRANSFER": // the entitlement follows the next purchase/renewal event
      return { kind: "ignore", reason: "transfer" };
    case "TEST":
      return { kind: "ignore", reason: "test" };
    default:
      return { kind: "ignore", reason: "unhandled_type" };
  }
}

/** The partnership row's relevant columns. */
export interface PlusRow {
  plus_until: string | null;
  plus_source: string | null;
}

/**
 * Idempotence and ordering: returns the update to write, or null when the row
 * already says the same (a redelivered event changes nothing, so it does not
 * bump updated_at and wake both phones again). An EXPIRATION for a date the
 * row has already moved past (an older event arriving late) is dropped.
 */
export function planUpdate(
  decision: Decision,
  row: PlusRow,
  expirationAtMs: number | null,
): { plus_until: string | null; plus_source: string | null } | null {
  if (decision.kind === "ignore") return null;
  if (decision.kind === "set") {
    const same = row.plus_until !== null &&
      new Date(row.plus_until).getTime() ===
        new Date(decision.until).getTime() &&
      row.plus_source === decision.source;
    return same
      ? null
      : { plus_until: decision.until, plus_source: decision.source };
  }
  if (row.plus_until === null && row.plus_source === null) return null;
  if (
    row.plus_until !== null && expirationAtMs !== null &&
    new Date(row.plus_until).getTime() > expirationAtMs
  ) {
    return null;
  }
  return { plus_until: null, plus_source: null };
}
