import { assert, assertEquals } from "jsr:@std/assert@1";
import {
  buildMessage,
  DEFAULT_PREFS,
  digestTag,
  firstName,
  groupRows,
  isExpired,
  isQuietHour,
  isReady,
  type Kind,
  langOf,
  localMinutes,
  type OutboxRow,
  prefAllows,
  splitByPrefs,
} from "./logic.ts";

const T0 = Date.parse("2026-09-25T10:00:00Z");

let nextId = 1;
function row(over: Partial<OutboxRow> & { atMs?: number }): OutboxRow {
  const { atMs, ...rest } = over;
  return {
    id: nextId++,
    partnership_id: "p",
    actor_id: "ana",
    recipient_id: "bob",
    kind: "list_add" as Kind,
    list_id: "L1",
    entity_id: null,
    label: "Milk",
    list_name: "Groceries",
    amount: null,
    currency: null,
    created_at: new Date(atMs ?? T0).toISOString(),
    ...rest,
  };
}

Deno.test("groups by recipient and actor across kinds and lists", () => {
  const groups = groupRows([
    row({}),
    row({ atMs: T0 + 1000 }),
    row({ list_id: "L2" }),
    row({ kind: "list_check" }),
    row({ kind: "expense", list_id: null }),
    row({ actor_id: "cy" }),
    row({ recipient_id: "dee" }),
  ]);
  assertEquals(groups.length, 3);
  assertEquals(groups[0].rows.length, 5);
  assertEquals(groups.map((g) => g.actorId), ["ana", "cy", "ana"]);
});

Deno.test("a digest has one tag per actor", () => {
  const [a, b] = groupRows([row({}), row({ actor_id: "cy" })]);
  assertEquals(digestTag(a), "activity-ana");
  assertEquals(digestTag(b), "activity-cy");
  assertEquals(
    digestTag(groupRows([row({ kind: "expense", list_id: null })])[0]),
    "activity-ana",
  );
});

Deno.test("muted kinds and device-less recipients are split off", () => {
  const prefs = new Map([["bob", { ...DEFAULT_PREFS, expenses: false }]]);
  const lists = row({});
  const expense = row({ kind: "expense", list_id: null });
  const noDevice = row({ recipient_id: "dee" });
  const { send, drop } = splitByPrefs(
    [lists, expense, noDevice],
    prefs,
    new Set(["bob"]),
  );
  assertEquals(send, [lists]);
  assertEquals(drop, [expense, noDevice]);
});

Deno.test("a muted kind does not delay or join the digest", () => {
  const prefs = new Map([["bob", { ...DEFAULT_PREFS, expenses: false }]]);
  const { send } = splitByPrefs(
    [
      row({}),
      row({ kind: "expense", list_id: null, atMs: T0 + 5 * 60_000 }),
    ],
    prefs,
    new Set(["bob"]),
  );
  const [g] = groupRows(send);
  assertEquals(g.rows.length, 1);
  assert(isReady(g, T0 + 120_000));
  assertEquals(
    buildMessage(g, "Ana", "en").body,
    "Ana added Milk to Groceries",
  );
});

Deno.test("a burst is ready when quiet for 2 minutes, not before", () => {
  const [g] = groupRows([row({}), row({ atMs: T0 + 60_000 })]);
  assert(!isReady(g, T0 + 60_000 + 119_000));
  assert(isReady(g, T0 + 60_000 + 120_000));
});

Deno.test("a long mixed burst is released after 10 minutes", () => {
  const rows = [];
  for (let i = 0; i < 12; i++) {
    rows.push(
      row({
        atMs: T0 + i * 60_000,
        kind: i % 2 ? "expense" : "list_add",
        list_id: i % 2 ? null : "L1",
      }),
    );
  }
  const [g] = groupRows(rows);
  assert(!isReady(g, T0 + 9 * 60_000 + 30_000 - 1)); // still being added
  assert(isReady(g, T0 + 10 * 60_000 + 1));
});

Deno.test("expiry after a day", () => {
  const [g] = groupRows([row({})]);
  assert(!isExpired(g, T0 + 23 * 3600_000));
  assert(isExpired(g, T0 + 24 * 3600_000));
});

Deno.test("quiet hours wrap midnight", () => {
  const prefs = { quiet_start: "22:00", quiet_end: "07:00", tz: null };
  const at = (h: number, m = 0) => Date.UTC(2026, 8, 25, h, m);
  assert(isQuietHour(at(22), prefs));
  assert(isQuietHour(at(23, 59), prefs));
  assert(isQuietHour(at(3), prefs));
  assert(isQuietHour(at(6, 59), prefs));
  assert(!isQuietHour(at(7), prefs));
  assert(!isQuietHour(at(12), prefs));
  assert(!isQuietHour(at(21, 59), prefs));
});

Deno.test("quiet hours within a day and empty window", () => {
  const at = (h: number) => Date.UTC(2026, 8, 25, h);
  const day = { quiet_start: "13:00:00", quiet_end: "15:00:00", tz: null };
  assert(isQuietHour(at(14), day));
  assert(!isQuietHour(at(15), day));
  const none = { quiet_start: "08:00", quiet_end: "08:00", tz: null };
  assert(!isQuietHour(at(8), none));
});

Deno.test("quiet hours use the partner's time zone", () => {
  // 21:30 UTC is 23:30 in Zagreb (CEST, UTC+2) -> quiet there, not in UTC.
  const now = Date.UTC(2026, 8, 25, 21, 30);
  const base = { quiet_start: "22:00", quiet_end: "07:00" };
  assert(!isQuietHour(now, { ...base, tz: "UTC" }));
  assert(isQuietHour(now, { ...base, tz: "Europe/Zagreb" }));
  assert(isQuietHour(now, { ...base, tz: "+02:00" }));
  assert(isQuietHour(now, { ...base, tz: "UTC+02:00" }));
  assertEquals(localMinutes(now, "-05:30"), 16 * 60);
  // Unknown zone falls back to UTC.
  assertEquals(localMinutes(now, "Mars/Olympus"), 21 * 60 + 30);
});

Deno.test("per-type prefs and master switch", () => {
  assert(prefAllows("list_add", DEFAULT_PREFS));
  assert(!prefAllows("list_add", { ...DEFAULT_PREFS, lists: false }));
  assert(!prefAllows("expense", { ...DEFAULT_PREFS, expenses: false }));
  assert(!prefAllows("event_move", { ...DEFAULT_PREFS, calendar: false }));
  assert(!prefAllows("settle", { ...DEFAULT_PREFS, settle: false }));
  assert(!prefAllows("settle", { ...DEFAULT_PREFS, enabled: false }));
});

Deno.test("names and locales", () => {
  assertEquals(firstName(" Ana  Horvat "), "Ana");
  assertEquals(firstName(null), "");
  assertEquals(langOf("hr"), "hr");
  assertEquals(langOf("hr_HR"), "hr");
  assertEquals(langOf("en-US"), "en");
  assertEquals(langOf(null), "en");
});

Deno.test("text: Ana added 4 items to Groceries", () => {
  const [g] = groupRows([row({}), row({}), row({}), row({})]);
  const m = buildMessage(g, "Ana", "en");
  assertEquals(m.body, "Ana added 4 items to Groceries");
  assertEquals(m.link, "oboje://list?id=L1");
  assertEquals(
    buildMessage(g, "Ana", "hr").body,
    "Ana: dodano 4 stavke na popis Groceries",
  );
});

Deno.test("text: single item, check-off, plural forms in Croatian", () => {
  const [one] = groupRows([row({})]);
  assertEquals(
    buildMessage(one, "Ana", "en").body,
    "Ana added Milk to Groceries",
  );
  assertEquals(
    buildMessage(one, "Ana", "hr").body,
    "Ana: dodano „Milk” na popis Groceries",
  );
  const five = groupRows(
    [1, 2, 3, 4, 5].map(() => row({ kind: "list_check" })),
  )[0];
  assertEquals(
    buildMessage(five, "Ana", "hr").body,
    "Ana: označeno 5 stavki na popisu Groceries",
  );
  assertEquals(
    buildMessage(five, "Ana", "en").body,
    "Ana checked off 5 items on Groceries",
  );
});

Deno.test("text: expenses, settle and events with links", () => {
  const [e] = groupRows([
    row({ kind: "expense", amount: 1250, currency: "EUR", list_id: null }),
  ]);
  assertEquals(
    buildMessage(e, "Ana", "en").body,
    "Ana logged an expense of 12.50 EUR",
  );
  assertEquals(buildMessage(e, "Ana", "en").link, "oboje://expenses");
  const [s] = groupRows([
    row({ kind: "settle", amount: 4000, currency: "EUR", list_id: null }),
  ]);
  assertEquals(buildMessage(s, "Ana", "en").body, "Ana settled up 40.00 EUR");
  assertEquals(buildMessage(s, "Ana", "en").link, "oboje://settle");
  const [ev] = groupRows([
    row({ kind: "event_add", entity_id: "E1", label: "Dinner", list_id: null }),
  ]);
  assertEquals(
    buildMessage(ev, "Ana", "en").body,
    "Ana added Dinner to the calendar",
  );
  assertEquals(buildMessage(ev, "Ana", "en").link, "oboje://calendar?event=E1");
});

Deno.test("text: single kind and list keep their wording and title", () => {
  const [g] = groupRows([row({}), row({})]);
  const m = buildMessage(g, "Ana", "en");
  assertEquals(m.title, "Oboje");
  assertEquals(m.body, "Ana added 2 items to Groceries");
  assertEquals(m.kind, "list_add");
});

Deno.test("text: mixed kinds become one digest", () => {
  const [g] = groupRows([
    ...[1, 2, 3, 4, 5].map(() => row({})),
    row({ kind: "expense", list_id: null }),
    row({ kind: "expense", list_id: null }),
    row({ kind: "event_add", entity_id: "E1", list_id: null }),
  ]);
  const en = buildMessage(g, "Ana", "en");
  assertEquals(en.title, "Ana");
  assertEquals(en.body, "5 items in Groceries, 2 expenses, 1 new event");
  assertEquals(en.kind, "digest");
  assertEquals(en.link, null);
  const hr = buildMessage(g, "Ana", "hr");
  assertEquals(hr.title, "Ana");
  assertEquals(
    hr.body,
    "5 stavki na popisu Groceries, 2 troška, 1 novi događaj",
  );
  assertEquals(buildMessage(g, "", "en").title, "Your partner");
  assertEquals(buildMessage(g, "", "hr").title, "Partner");
});

Deno.test("text: digest names up to two lists, then a count", () => {
  const items = (id: string, name: string) =>
    row({ list_id: id, list_name: name });
  const [two] = groupRows([items("L1", "Groceries"), items("L2", "Hardware")]);
  assertEquals(
    buildMessage(two, "Ana", "en").body,
    "2 items in Groceries, Hardware",
  );
  const [many] = groupRows([
    items("L1", "Groceries"),
    items("L1", "Groceries"),
    items("L2", "Hardware"),
    items("L3", "Trip"),
    items("L4", "Gifts"),
  ]);
  assertEquals(
    buildMessage(many, "Ana", "en").body,
    "5 items in Groceries, Hardware and 2 more",
  );
  assertEquals(
    buildMessage(many, "Ana", "hr").body,
    "5 stavki na popisu Groceries, Hardware i još 2",
  );
  assertEquals(buildMessage(many, "Ana", "en").link, null);
});

Deno.test("text: digest covers checks, settle-ups and moved events", () => {
  const [g] = groupRows([
    row({ kind: "list_check" }),
    row({ kind: "settle", amount: 4000, currency: "EUR", list_id: null }),
    row({ kind: "event_move", entity_id: "E1", list_id: null }),
    row({ kind: "event_move", entity_id: "E2", list_id: null }),
  ]);
  assertEquals(
    buildMessage(g, "Ana", "en").body,
    "1 checked off in Groceries, settled up 40.00 EUR, 2 events changed",
  );
});

Deno.test("link: a digest about one place keeps its deep link", () => {
  const [sameList] = groupRows([row({}), row({ kind: "list_check" })]);
  const m = buildMessage(sameList, "Ana", "en");
  assertEquals(m.kind, "digest");
  assertEquals(m.link, "oboje://list?id=L1");
  const [sameEvent] = groupRows([
    row({ kind: "event_add", entity_id: "E1", list_id: null }),
    row({ kind: "event_move", entity_id: "E1", list_id: null }),
  ]);
  assertEquals(
    buildMessage(sameEvent, "Ana", "en").link,
    "oboje://calendar?event=E1",
  );
  const [elsewhere] = groupRows([
    row({}),
    row({ kind: "expense", list_id: null }),
  ]);
  assertEquals(buildMessage(elsewhere, "Ana", "en").link, null);
});
