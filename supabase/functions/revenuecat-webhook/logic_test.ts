import { assertEquals } from "jsr:@std/assert@1";
import {
  decide,
  isAuthorized,
  isUuid,
  parseEvent,
  planUpdate,
  sourceFor,
} from "./logic.ts";

const EXP = Date.UTC(2026, 11, 18, 12);
const ISO = new Date(EXP).toISOString();
const PID = "11111111-2222-3333-4444-555555555555";

function body(over: Record<string, unknown> = {}, attr: unknown = PID) {
  return {
    api_version: "1.0",
    event: {
      type: "INITIAL_PURCHASE",
      app_user_id: "aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee",
      store: "APP_STORE",
      expiration_at_ms: EXP,
      subscriber_attributes: attr === null ? {} : {
        partnership_id: { value: attr, updated_at_ms: 1 },
      },
      ...over,
    },
  };
}

Deno.test("auth: exact bearer secret only", () => {
  assertEquals(isAuthorized("Bearer s3cret", "s3cret"), true);
  assertEquals(isAuthorized("Bearer wrong", "s3cret"), false);
  assertEquals(isAuthorized("s3cret", "s3cret"), false);
  assertEquals(isAuthorized(null, "s3cret"), false);
  assertEquals(isAuthorized("Bearer s3cret", undefined), false);
  assertEquals(isAuthorized("Bearer ", ""), false);
});

Deno.test("parse: fields and the partnership attribute", () => {
  const ev = parseEvent(body())!;
  assertEquals(ev.type, "INITIAL_PURCHASE");
  assertEquals(ev.partnershipAttr, PID);
  assertEquals(ev.expirationAtMs, EXP);
  assertEquals(ev.store, "APP_STORE");
});

Deno.test("parse: missing or empty attribute is null (fallback to buyer)", () => {
  assertEquals(parseEvent(body({}, null))!.partnershipAttr, null);
  assertEquals(parseEvent(body({}, ""))!.partnershipAttr, null);
  assertEquals(
    parseEvent(body({ subscriber_attributes: null }))!.partnershipAttr,
    null,
  );
});

Deno.test("parse: rejects non-events", () => {
  assertEquals(parseEvent(null), null);
  assertEquals(parseEvent({}), null);
  assertEquals(parseEvent({ event: { app_user_id: "x" } }), null);
});

Deno.test("store mapping", () => {
  assertEquals(sourceFor("APP_STORE"), "app_store");
  assertEquals(sourceFor("PLAY_STORE"), "play_store");
  assertEquals(sourceFor("TEST_STORE"), "promo");
  assertEquals(sourceFor("PROMOTIONAL"), "promo");
  assertEquals(sourceFor("STRIPE"), null);
  assertEquals(sourceFor(null), null);
});

Deno.test("granting events set plus_until from expiration_at_ms", () => {
  for (
    const type of [
      "INITIAL_PURCHASE",
      "RENEWAL",
      "PRODUCT_CHANGE",
      "UNCANCELLATION",
      "NON_RENEWING_PURCHASE",
      "SUBSCRIPTION_EXTENDED",
      "CANCELLATION",
    ]
  ) {
    assertEquals(
      decide(parseEvent(body({ type }))!),
      { kind: "set", until: ISO, source: "app_store" },
      type,
    );
  }
});

Deno.test("source follows the store", () => {
  assertEquals(
    decide(parseEvent(body({ store: "PLAY_STORE" }))!),
    { kind: "set", until: ISO, source: "play_store" },
  );
  assertEquals(
    decide(parseEvent(body({ store: "TEST_STORE" }))!),
    { kind: "set", until: ISO, source: "promo" },
  );
});

Deno.test("EXPIRATION clears", () => {
  assertEquals(decide(parseEvent(body({ type: "EXPIRATION" }))!), {
    kind: "clear",
  });
});

Deno.test("BILLING_ISSUE, TRANSFER, TEST, unknown are ignored", () => {
  for (const type of ["BILLING_ISSUE", "TRANSFER", "TEST", "WHATEVER"]) {
    assertEquals(decide(parseEvent(body({ type }))!).kind, "ignore", type);
  }
});

Deno.test("granting without a date or with an unknown store is ignored", () => {
  assertEquals(
    decide(parseEvent(body({ expiration_at_ms: null }))!),
    { kind: "ignore", reason: "no_expiration" },
  );
  assertEquals(
    decide(parseEvent(body({ store: "STRIPE" }))!),
    { kind: "ignore", reason: "unsupported_store" },
  );
});

Deno.test("uuid check guards the lookups", () => {
  assertEquals(isUuid(PID), true);
  assertEquals(isUuid("$RCAnonymousID:abc"), false);
  assertEquals(isUuid("x,user1_id.eq.y"), false);
  assertEquals(isUuid(null), false);
});

Deno.test("planUpdate: idempotent set", () => {
  const set = { kind: "set", until: ISO, source: "app_store" } as const;
  assertEquals(
    planUpdate(set, { plus_until: null, plus_source: null }, EXP),
    { plus_until: ISO, plus_source: "app_store" },
  );
  assertEquals(
    planUpdate(set, { plus_until: ISO, plus_source: "app_store" }, EXP),
    null,
  );
  assertEquals(
    planUpdate(set, {
      plus_until: "2026-11-01T00:00:00Z",
      plus_source: "promo",
    }, EXP),
    { plus_until: ISO, plus_source: "app_store" },
  );
});

Deno.test("planUpdate: clear is idempotent and ignores stale expirations", () => {
  const clear = { kind: "clear" } as const;
  assertEquals(
    planUpdate(clear, { plus_until: ISO, plus_source: "app_store" }, EXP),
    { plus_until: null, plus_source: null },
  );
  assertEquals(
    planUpdate(clear, { plus_until: null, plus_source: null }, EXP),
    null,
  );
  // A renewal already moved the date past this expiration.
  assertEquals(
    planUpdate(
      clear,
      {
        plus_until: new Date(EXP + 86400000).toISOString(),
        plus_source: "app_store",
      },
      EXP,
    ),
    null,
  );
  assertEquals(
    planUpdate({ kind: "ignore", reason: "test" }, {
      plus_until: ISO,
      plus_source: "x",
    }, EXP),
    null,
  );
});
