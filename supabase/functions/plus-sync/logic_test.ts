import { assertEquals } from "jsr:@std/assert@1";
import { LIFETIME_MS, planExtend, readEntitlements } from "./logic.ts";

const NOW = Date.UTC(2026, 10, 22, 12);
const LATER = Date.UTC(2026, 10, 26, 9);
const LATEST = Date.UTC(2027, 10, 26, 9);

Deno.test("reads the latest expiry of the active entitlements", () => {
  assertEquals(
    readEntitlements({
      object: "list",
      items: [
        { entitlement_id: "e1", expires_at: LATER },
        { entitlement_id: "e2", expires_at: LATEST },
      ],
    }),
    LATEST,
  );
});

Deno.test("no active entitlement reads as null", () => {
  assertEquals(readEntitlements({ object: "list", items: [] }), null);
});

Deno.test("an entitlement without expiry is lifetime", () => {
  assertEquals(
    readEntitlements({ items: [{ entitlement_id: "e1", expires_at: null }] }),
    LIFETIME_MS,
  );
});

Deno.test("an answer that is not a list reads as null", () => {
  assertEquals(readEntitlements({ error: "x" }), null);
  assertEquals(readEntitlements(null), null);
});

Deno.test("an empty row takes the later of both partners", () => {
  assertEquals(
    planExtend(null, [LATER, null, LATEST], NOW),
    new Date(LATEST).toISOString(),
  );
});

Deno.test("only ever moves plus_until forward", () => {
  const row = new Date(LATEST).toISOString();
  assertEquals(planExtend(row, [LATER], NOW), null);
  assertEquals(planExtend(row, [LATEST], NOW), null);
  assertEquals(
    planExtend(new Date(LATER).toISOString(), [LATEST], NOW),
    new Date(LATEST).toISOString(),
  );
});

Deno.test("nothing active: nothing to write", () => {
  assertEquals(planExtend(null, [null, null], NOW), null);
  assertEquals(planExtend(null, [], NOW), null);
});

Deno.test("an expiry already passed is not written", () => {
  assertEquals(planExtend(null, [NOW - 1000], NOW), null);
});

Deno.test("lifetime maps to a far date", () => {
  assertEquals(
    planExtend(null, [LIFETIME_MS], NOW),
    new Date(LIFETIME_MS).toISOString(),
  );
});
