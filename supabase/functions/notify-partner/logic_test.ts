import { assert, assertEquals } from "jsr:@std/assert@1";
import {
  buildMessage,
  DEFAULT_PREFS,
  digestTag,
  firstName,
  formatAmount,
  groupRows,
  isExpired,
  isQuietHour,
  isReady,
  type Kind,
  type Lang,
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

Deno.test("locale: language part of the device locale, English otherwise", () => {
  assertEquals(langOf("de_AT"), "de");
  assertEquals(langOf("pt-BR"), "pt");
  assertEquals(langOf("pt_PT"), "pt");
  assertEquals(langOf("ES"), "es");
  assertEquals(langOf("fr-CA"), "fr");
  assertEquals(langOf("it"), "it");
  assertEquals(langOf("tr_TR"), "tr");
  assertEquals(langOf("hr-HR"), "hr");
  assertEquals(langOf("en_GB"), "en");
  assertEquals(langOf("ja_JP"), "en");
  assertEquals(langOf("hre"), "en");
  assertEquals(langOf(""), "en");
  assertEquals(langOf(undefined), "en");
});

// One expectation per language: single and plural list texts, expenses,
// settle, events, the stand-in for an unknown actor and a mixed digest.
const PER_LANG: Record<
  "de" | "es" | "fr" | "it" | "pt" | "tr",
  {
    add1: string;
    addN: string;
    check1: string;
    checkN: string;
    expense1: string;
    expenseN: string;
    settle: string;
    settleNoName: string;
    eventAdd1: string;
    eventAddN: string;
    eventMove1: string;
    eventMoveN: string;
    digest: string;
    digestMore: string;
  }
> = {
  de: {
    add1: "Ana hat Milk zu Groceries hinzugefügt",
    addN: "Ana hat 3 Einträge zu Groceries hinzugefügt",
    check1: "Ana hat Milk in Groceries abgehakt",
    checkN: "Ana hat 2 Einträge in Groceries abgehakt",
    expense1: "Ana hat eine Ausgabe von 12,50 EUR erfasst",
    expenseN: "Ana hat 2 Ausgaben erfasst",
    settle: "Ana hat 40,00 EUR ausgeglichen",
    settleNoName: "Dein Partner hat 40,00 EUR ausgeglichen",
    eventAdd1: "Ana hat Dinner zum Kalender hinzugefügt",
    eventAddN: "Ana hat 2 Termine zum Kalender hinzugefügt",
    eventMove1: "Ana hat Dinner geändert",
    eventMoveN: "Ana hat 2 Termine geändert",
    digest: "5 Einträge in Groceries, 2 Ausgaben, 1 neuer Termin",
    digestMore: "5 Einträge in Groceries, Hardware und 2 weitere",
  },
  es: {
    add1: "Ana añadió Milk a Groceries",
    addN: "Ana añadió 3 elementos a Groceries",
    check1: "Ana marcó Milk en Groceries",
    checkN: "Ana marcó 2 elementos en Groceries",
    expense1: "Ana registró un gasto de 12,50 EUR",
    expenseN: "Ana registró 2 gastos",
    settle: "Ana saldó cuentas: 40,00 EUR",
    settleNoName: "La otra persona saldó cuentas: 40,00 EUR",
    eventAdd1: "Ana añadió Dinner al calendario",
    eventAddN: "Ana añadió 2 eventos al calendario",
    eventMove1: "Ana cambió Dinner",
    eventMoveN: "Ana cambió 2 eventos",
    digest: "5 elementos en Groceries, 2 gastos, 1 evento nuevo",
    digestMore: "5 elementos en Groceries, Hardware y 2 más",
  },
  fr: {
    add1: "Ana a ajouté Milk à Groceries",
    addN: "Ana a ajouté 3 éléments à Groceries",
    check1: "Ana a coché Milk dans Groceries",
    checkN: "Ana a coché 2 éléments dans Groceries",
    expense1: "Ana a ajouté une dépense de 12,50 EUR",
    expenseN: "Ana a ajouté 2 dépenses",
    settle: "Ana a réglé 40,00 EUR",
    settleNoName: "Ton partenaire a réglé 40,00 EUR",
    eventAdd1: "Ana a ajouté Dinner à l’agenda",
    eventAddN: "Ana a ajouté 2 événements à l’agenda",
    eventMove1: "Ana a modifié Dinner",
    eventMoveN: "Ana a modifié 2 événements",
    digest: "5 éléments dans Groceries, 2 dépenses, 1 nouvel événement",
    digestMore: "5 éléments dans Groceries, Hardware et 2 autres",
  },
  it: {
    add1: "Ana ha aggiunto Milk a Groceries",
    addN: "Ana ha aggiunto 3 voci a Groceries",
    check1: "Ana ha completato Milk in Groceries",
    checkN: "Ana ha completato 2 voci in Groceries",
    expense1: "Ana ha registrato una spesa di 12,50 EUR",
    expenseN: "Ana ha registrato 2 spese",
    settle: "Ana ha saldato 40,00 EUR",
    settleNoName: "Il tuo partner ha saldato 40,00 EUR",
    eventAdd1: "Ana ha aggiunto Dinner al calendario",
    eventAddN: "Ana ha aggiunto 2 eventi al calendario",
    eventMove1: "Ana ha modificato Dinner",
    eventMoveN: "Ana ha modificato 2 eventi",
    digest: "5 voci in Groceries, 2 spese, 1 nuovo evento",
    digestMore: "5 voci in Groceries, Hardware e altre 2",
  },
  pt: {
    add1: "Ana adicionou Milk a Groceries",
    addN: "Ana adicionou 3 itens a Groceries",
    check1: "Ana marcou Milk em Groceries",
    checkN: "Ana marcou 2 itens em Groceries",
    expense1: "Ana registrou uma despesa de 12,50 EUR",
    expenseN: "Ana registrou 2 despesas",
    settle: "Ana acertou 40,00 EUR",
    settleNoName: "Parceiro(a) acertou 40,00 EUR",
    eventAdd1: "Ana adicionou Dinner à agenda",
    eventAddN: "Ana adicionou 2 eventos à agenda",
    eventMove1: "Ana alterou Dinner",
    eventMoveN: "Ana alterou 2 eventos",
    digest: "5 itens em Groceries, 2 despesas, 1 novo evento",
    digestMore: "5 itens em Groceries, Hardware e mais 2",
  },
  tr: {
    add1: "Ana, Groceries listesine Milk ekledi",
    addN: "Ana, Groceries listesine 3 öğe ekledi",
    check1: "Ana, Groceries listesinde Milk öğesini işaretledi",
    checkN: "Ana, Groceries listesinde 2 öğeyi işaretledi",
    expense1: "Ana 12,50 EUR tutarında harcama ekledi",
    expenseN: "Ana 2 harcama ekledi",
    settle: "Ana 40,00 EUR hesaplaştı",
    settleNoName: "Partnerin 40,00 EUR hesaplaştı",
    eventAdd1: "Ana, takvime Dinner ekledi",
    eventAddN: "Ana, takvime 2 etkinlik ekledi",
    eventMove1: "Ana, Dinner etkinliğini değiştirdi",
    eventMoveN: "Ana, 2 etkinliği değiştirdi",
    digest: "5 öğe: Groceries, 2 harcama, 1 yeni etkinlik",
    digestMore: "5 öğe: Groceries, Hardware ve 2 liste daha",
  },
};

for (const [lang, x] of Object.entries(PER_LANG)) {
  Deno.test(`text in ${lang}: every kind, plurals and digest`, () => {
    const l = lang as keyof typeof PER_LANG;
    const body = (rows: OutboxRow[], who = "Ana") =>
      buildMessage(groupRows(rows)[0], who, l).body;
    const none = { list_id: null };
    assertEquals(body([row({})]), x.add1);
    assertEquals(body([row({}), row({}), row({})]), x.addN);
    assertEquals(body([row({ kind: "list_check" })]), x.check1);
    assertEquals(
      body([row({ kind: "list_check" }), row({ kind: "list_check" })]),
      x.checkN,
    );
    assertEquals(
      body([row({ kind: "expense", amount: 1250, currency: "EUR", ...none })]),
      x.expense1,
    );
    assertEquals(
      body([
        row({ kind: "expense", ...none }),
        row({ kind: "expense", ...none }),
      ]),
      x.expenseN,
    );
    const settle = row({
      kind: "settle",
      amount: 4000,
      currency: "EUR",
      ...none,
    });
    assertEquals(body([settle]), x.settle);
    assertEquals(body([settle], ""), x.settleNoName);
    assertEquals(
      body([row({ kind: "event_add", label: "Dinner", ...none })]),
      x.eventAdd1,
    );
    assertEquals(
      body([
        row({ kind: "event_add", ...none }),
        row({ kind: "event_add", ...none }),
      ]),
      x.eventAddN,
    );
    assertEquals(
      body([row({ kind: "event_move", label: "Dinner", ...none })]),
      x.eventMove1,
    );
    assertEquals(
      body([
        row({ kind: "event_move", ...none }),
        row({ kind: "event_move", ...none }),
      ]),
      x.eventMoveN,
    );
    const items = [1, 2, 3, 4, 5].map(() => row({}));
    const mixed = buildMessage(
      groupRows([
        ...items,
        row({ kind: "expense", ...none }),
        row({ kind: "expense", ...none }),
        row({ kind: "event_add", entity_id: "E1", ...none }),
      ])[0],
      "Ana",
      l,
    );
    assertEquals(mixed.title, "Ana");
    assertEquals(mixed.body, x.digest);
    assertEquals(mixed.kind, "digest");
    const five = [
      row({}),
      row({}),
      row({ list_id: "L2", list_name: "Hardware" }),
      row({ list_id: "L3", list_name: "Trip" }),
      row({ list_id: "L4", list_name: "Gifts" }),
    ];
    assertEquals(body(five), x.digestMore);
  });
}

Deno.test("amounts follow the language's number format", () => {
  assertEquals(formatAmount(123456, "EUR", "en"), "1,234.56 EUR");
  assertEquals(formatAmount(123456, "EUR", "de"), "1.234,56 EUR");
  assertEquals(formatAmount(123456, "BRL", "pt"), "1.234,56 BRL");
  assertEquals(formatAmount(5000, "JPY", "tr"), "5.000 JPY");
});

Deno.test("text: Italian counts the remaining lists naturally", () => {
  const rows = ["A", "B", "C"].map((n, i) =>
    row({ list_id: `L${i}`, list_name: n })
  );
  assertEquals(
    buildMessage(groupRows(rows)[0], "Ana", "it").body,
    "3 voci in A, B e un’altra",
  );
});

// Thank-yous: the pref switch, the deep link, the single and plural
// sentences in every language and their place in a mixed digest.
Deno.test("thanks: pref switch defaults to on and can be muted", () => {
  assert(prefAllows("thanks", DEFAULT_PREFS));
  // A row saved before the column existed has no `thanks` key.
  const { thanks: _omit, ...old } = DEFAULT_PREFS;
  assert(prefAllows("thanks", old));
  assert(!prefAllows("thanks", { ...DEFAULT_PREFS, thanks: false }));
  assert(!prefAllows("thanks", { ...DEFAULT_PREFS, enabled: false }));
  assert(prefAllows("list_add", { ...DEFAULT_PREFS, thanks: false }));
});

Deno.test("thanks: muted ones are dropped, quiet hours still apply", () => {
  const prefs = new Map([["bob", { ...DEFAULT_PREFS, thanks: false }]]);
  const t = row({ kind: "thanks", list_id: null, label: "Groceries" });
  const { send, drop } = splitByPrefs([t, row({})], prefs, new Set(["bob"]));
  assertEquals(drop, [t]);
  assertEquals(send.length, 1);
  assert(
    isQuietHour(Date.parse("2026-12-12T23:00:00Z"), DEFAULT_PREFS),
  );
});

Deno.test("thanks: text and link", () => {
  const [g] = groupRows([
    row({
      kind: "thanks",
      list_id: null,
      entity_id: "T1",
      label: "the groceries",
    }),
  ]);
  const m = buildMessage(g, "Hrvoje", "en");
  assertEquals(m.body, "Hrvoje says thanks for the groceries ♥");
  assertEquals(m.link, "oboje://home");
  assertEquals(m.kind, "thanks");
  const [none] = groupRows([
    row({ kind: "thanks", list_id: null, label: null }),
  ]);
  assertEquals(buildMessage(none, "Hrvoje", "en").body, "Hrvoje says thanks ♥");
  const [many] = groupRows([
    row({ kind: "thanks", list_id: null }),
    row({ kind: "thanks", list_id: null }),
  ]);
  assertEquals(
    buildMessage(many, "Hrvoje", "en").body,
    "Hrvoje sent you 2 thank-yous ♥",
  );
});

Deno.test("thanks: joins a digest with its own phrase and the home link", () => {
  const [g] = groupRows([
    row({}),
    row({ kind: "thanks", list_id: null }),
  ]);
  const m = buildMessage(g, "Ana", "en");
  assertEquals(m.body, "1 item in Groceries, 1 thank-you");
  assertEquals(m.link, null);
  const [only] = groupRows([
    row({ kind: "thanks", list_id: null }),
    row({ kind: "thanks", list_id: null, label: "Dinner" }),
  ]);
  assertEquals(buildMessage(only, "Ana", "en").link, "oboje://home");
});

const THANKS_LANG: Record<
  Lang,
  { one: string; none: string; many: string; digest: string }
> = {
  en: {
    one: "Ana says thanks for Dinner ♥",
    none: "Ana says thanks ♥",
    many: "Ana sent you 3 thank-yous ♥",
    digest: "1 item in Groceries, 2 thank-yous",
  },
  hr: {
    one: "Ana ti zahvaljuje na „Dinner” ♥",
    none: "Ana ti zahvaljuje ♥",
    many: "Ana: 3 zahvale ♥",
    digest: "1 stavka na popisu Groceries, 2 zahvale",
  },
  de: {
    one: "Ana sagt Danke für Dinner ♥",
    none: "Ana sagt Danke ♥",
    many: "Ana hat dir 3-mal Danke gesagt ♥",
    digest: "1 Eintrag in Groceries, 2 Dankeschöns",
  },
  es: {
    one: "Ana te da las gracias por Dinner ♥",
    none: "Ana te da las gracias ♥",
    many: "Ana te dio las gracias 3 veces ♥",
    digest: "1 elemento en Groceries, 2 agradecimientos",
  },
  fr: {
    one: "Ana te remercie pour Dinner ♥",
    none: "Ana te remercie ♥",
    many: "Ana t’a remercié 3 fois ♥",
    digest: "1 élément dans Groceries, 2 remerciements",
  },
  it: {
    one: "Ana ti ringrazia per Dinner ♥",
    none: "Ana ti ringrazia ♥",
    many: "Ana ti ha ringraziato 3 volte ♥",
    digest: "1 voce in Groceries, 2 ringraziamenti",
  },
  pt: {
    one: "Ana agradece por Dinner ♥",
    none: "Ana agradece ♥",
    many: "Ana agradeceu 3 vezes ♥",
    digest: "1 item em Groceries, 2 agradecimentos",
  },
  tr: {
    one: "Ana, Dinner için teşekkür ediyor ♥",
    none: "Ana teşekkür ediyor ♥",
    many: "Ana sana 3 kez teşekkür etti ♥",
    digest: "1 öğe: Groceries, 2 teşekkür",
  },
};

for (const [lang, x] of Object.entries(THANKS_LANG)) {
  Deno.test(`thanks in ${lang}: single, plain, plural and digest`, () => {
    const l = lang as Lang;
    const t = (over: Partial<OutboxRow> = {}) =>
      row({ kind: "thanks", list_id: null, label: null, ...over });
    const body = (rows: OutboxRow[]) =>
      buildMessage(groupRows(rows)[0], "Ana", l).body;
    assertEquals(body([t({ label: "Dinner" })]), x.one);
    assertEquals(body([t()]), x.none);
    assertEquals(body([t(), t(), t()]), x.many);
    assertEquals(body([row({}), t(), t()]), x.digest);
  });
}
