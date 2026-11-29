// Pure parts of notify-partner (no I/O), unit-tested in logic_test.ts.

export type Kind =
  | "list_add"
  | "list_check"
  | "expense"
  | "settle"
  | "event_add"
  | "event_move";

export interface OutboxRow {
  id: number;
  partnership_id: string;
  actor_id: string;
  recipient_id: string;
  kind: Kind;
  list_id: string | null;
  entity_id: string | null;
  label: string | null;
  list_name: string | null;
  amount: number | null;
  currency: string | null;
  created_at: string;
}

export interface Prefs {
  enabled: boolean;
  lists: boolean;
  expenses: boolean;
  calendar: boolean;
  settle: boolean;
  quiet_start: string; // "HH:MM" or "HH:MM:SS"
  quiet_end: string;
  tz: string | null;
}

export const DEFAULT_PREFS: Prefs = {
  enabled: true,
  lists: true,
  expenses: true,
  calendar: true,
  settle: true,
  quiet_start: "22:00",
  quiet_end: "07:00",
  tz: null,
};

/** A group is sent once nothing new arrived for this long ... */
export const QUIET_MS = 2 * 60 * 1000;
/** ... or, for a very long burst, once its oldest change is this old. */
export const MAX_WAIT_MS = 10 * 60 * 1000;
/** Rows older than this are dropped without sending (held by quiet hours). */
export const EXPIRY_MS = 24 * 60 * 60 * 1000;

export interface Group {
  key: string;
  recipientId: string;
  actorId: string;
  rows: OutboxRow[];
}

/** Everything one actor did for one recipient goes out as a single digest,
 * whatever the kind or list. */
export function groupKey(r: OutboxRow): string {
  return [r.recipient_id, r.actor_id].join("|");
}

export function groupRows(rows: OutboxRow[]): Group[] {
  const map = new Map<string, Group>();
  const sorted = [...rows].sort((a, b) =>
    Date.parse(a.created_at) - Date.parse(b.created_at) || a.id - b.id
  );
  for (const r of sorted) {
    const key = groupKey(r);
    let g = map.get(key);
    if (!g) {
      g = { key, recipientId: r.recipient_id, actorId: r.actor_id, rows: [] };
      map.set(key, g);
    }
    g.rows.push(r);
  }
  return [...map.values()];
}

/** Whether the burst is over (quiet for QUIET_MS) or has waited MAX_WAIT_MS. */
export function isReady(g: Group, nowMs: number): boolean {
  const times = g.rows.map((r) => Date.parse(r.created_at));
  const newest = Math.max(...times);
  const oldest = Math.min(...times);
  return nowMs - newest >= QUIET_MS || nowMs - oldest >= MAX_WAIT_MS;
}

export function isExpired(g: Group, nowMs: number): boolean {
  return nowMs - Math.max(...g.rows.map((r) => Date.parse(r.created_at))) >=
    EXPIRY_MS;
}

// ---------------------------------------------------------------------
// Quiet hours
// ---------------------------------------------------------------------

/** "HH:MM[:SS]" to minutes after midnight. */
export function parseTimeOfDay(t: string): number {
  const [h, m] = t.split(":");
  return Number(h) * 60 + Number(m ?? 0);
}

/** Minutes after midnight at instant [nowMs] in [tz]: IANA name, "+02:00",
 * "UTC+02:00" or null (UTC). Unknown names fall back to UTC. */
export function localMinutes(nowMs: number, tz: string | null): number {
  const offset = tz?.match(/^(?:UTC|GMT)?\s*([+-])(\d{1,2})(?::?(\d{2}))?$/i);
  if (offset) {
    const sign = offset[1] === "-" ? -1 : 1;
    const delta = sign * (Number(offset[2]) * 60 + Number(offset[3] ?? 0));
    return mod(Math.floor(nowMs / 60000) + delta, 1440);
  }
  if (tz) {
    try {
      const parts = new Intl.DateTimeFormat("en-GB", {
        timeZone: tz,
        hour: "2-digit",
        minute: "2-digit",
        hourCycle: "h23",
      }).formatToParts(new Date(nowMs));
      const h = Number(parts.find((p) => p.type === "hour")!.value);
      const m = Number(parts.find((p) => p.type === "minute")!.value);
      return h * 60 + m;
    } catch (_) {
      // unknown time zone: UTC below
    }
  }
  return mod(Math.floor(nowMs / 60000), 1440);
}

function mod(a: number, n: number): number {
  return ((a % n) + n) % n;
}

/** [start, end) may wrap midnight (22:00-07:00). start == end means no
 * quiet hours. */
export function isQuietHour(
  nowMs: number,
  prefs: Pick<Prefs, "quiet_start" | "quiet_end" | "tz">,
): boolean {
  const start = parseTimeOfDay(prefs.quiet_start);
  const end = parseTimeOfDay(prefs.quiet_end);
  if (start === end) return false;
  const now = localMinutes(nowMs, prefs.tz);
  return start < end ? now >= start && now < end : now >= start || now < end;
}

export function prefAllows(kind: Kind, prefs: Prefs): boolean {
  if (!prefs.enabled) return false;
  switch (kind) {
    case "list_add":
    case "list_check":
      return prefs.lists;
    case "expense":
      return prefs.expenses;
    case "settle":
      return prefs.settle;
    case "event_add":
    case "event_move":
      return prefs.calendar;
  }
}

/** Splits pending rows into those worth digesting and those to discard:
 * kinds the recipient switched off, and recipients without a device. Done
 * before grouping so a muted kind neither shows up in nor delays a digest. */
export function splitByPrefs(
  rows: OutboxRow[],
  prefsById: Map<string, Prefs>,
  recipientsWithDevice: Set<string>,
): { send: OutboxRow[]; drop: OutboxRow[] } {
  const send: OutboxRow[] = [];
  const drop: OutboxRow[] = [];
  for (const r of rows) {
    const prefs = prefsById.get(r.recipient_id) ?? DEFAULT_PREFS;
    (prefAllows(r.kind, prefs) && recipientsWithDevice.has(r.recipient_id)
      ? send
      : drop).push(r);
  }
  return { send, drop };
}

// ---------------------------------------------------------------------
// Text
// ---------------------------------------------------------------------

export type Lang = "en" | "hr";

export function langOf(locale: string | null | undefined): Lang {
  return (locale ?? "").toLowerCase().startsWith("hr") ? "hr" : "en";
}

/** First word of a display name ("Ana Horvat" -> "Ana"). */
export function firstName(name: string | null | undefined): string {
  const t = (name ?? "").trim();
  return t === "" ? "" : t.split(/\s+/)[0];
}

function clip(s: string | null, max = 40): string {
  const t = (s ?? "").trim().replace(/\s+/g, " ");
  return t.length > max ? t.slice(0, max - 1).trimEnd() + "…" : t;
}

const ZERO_DECIMAL = new Set(["JPY", "KRW", "VND", "CLP", "ISK", "HUF"]);

export function formatAmount(
  minor: number | null,
  currency: string | null,
  lang: Lang,
): string {
  if (minor == null) return "";
  const cur = (currency ?? "").toUpperCase();
  const digits = ZERO_DECIMAL.has(cur) ? 0 : 2;
  const value = Math.abs(minor) / Math.pow(10, digits);
  const num = value.toLocaleString(lang === "hr" ? "hr-HR" : "en-US", {
    minimumFractionDigits: digits,
    maximumFractionDigits: digits,
  });
  return cur ? `${num} ${cur}` : num;
}

/** Croatian: 2-4 "few", others "many" (n >= 2 only here). */
function hrFew(n: number): boolean {
  return n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14);
}

export interface Message {
  title: string;
  body: string;
  /** Deep link, or null to just open the app. */
  link: string | null;
  /** The row kind when the digest has a single one, else "digest". */
  kind: string;
}

/** Android tag / iOS collapse id and thread: a newer digest from the same
 * actor replaces the previous one on the device. */
export function digestTag(g: Group): string {
  return `activity-${g.actorId}`;
}

/** Rows about the same thing: one kind on one list (or none). */
function topics(rows: OutboxRow[]): OutboxRow[][] {
  const map = new Map<string, OutboxRow[]>();
  for (const r of rows) {
    const key = `${r.kind}|${r.list_id ?? "-"}`;
    map.set(key, [...(map.get(key) ?? []), r]);
  }
  return [...map.values()];
}

/** Text and deep link for one group. [actorName] is already a first name.
 * One kind on one list keeps its specific sentence; anything else becomes
 * a short digest. */
export function buildMessage(
  g: Group,
  actorName: string,
  lang: Lang,
): Message {
  const parts = topics(g.rows);
  const who = actorName || (lang === "hr" ? "Partner" : "Your partner");
  if (parts.length === 1) {
    return {
      title: "Oboje",
      body: topicBody(parts[0], who, lang),
      link: topicLink(parts[0]),
      kind: parts[0][0].kind,
    };
  }
  const links = new Set(parts.map(topicLink));
  return {
    title: who,
    body: digestBody(g.rows, lang),
    link: links.size === 1 ? [...links][0] : null,
    kind: "digest",
  };
}

function topicLink(rows: OutboxRow[]): string {
  const first = rows[0];
  switch (first.kind) {
    case "list_add":
    case "list_check":
      return `oboje://list?id=${first.list_id ?? ""}`;
    case "expense":
      return "oboje://expenses";
    case "settle":
      return "oboje://settle";
    case "event_add":
    case "event_move":
      return rows.length === 1 && first.entity_id
        ? `oboje://calendar?event=${first.entity_id}`
        : "oboje://calendar";
  }
}

/** The sentence for rows of one kind on one list. */
function topicBody(rows: OutboxRow[], who: string, lang: Lang): string {
  const n = rows.length;
  const first = rows[0];
  const item = clip(first.label);
  const list = clip(first.list_name, 30) || (lang === "hr" ? "popis" : "list");
  const amount = formatAmount(first.amount, first.currency, lang);
  const total = formatAmount(
    rows.reduce((s, r) => s + (r.amount ?? 0), 0),
    first.currency,
    lang,
  );
  const hr = lang === "hr";
  switch (first.kind) {
    case "list_add":
      return hr
        ? n === 1
          ? `${who}: dodano „${item}” na popis ${list}`
          : `${who}: dodano ${n} ${
            hrFew(n) ? "stavke" : "stavki"
          } na popis ${list}`
        : n === 1
        ? `${who} added ${item} to ${list}`
        : `${who} added ${n} items to ${list}`;
    case "list_check":
      return hr
        ? n === 1
          ? `${who}: označeno „${item}” na popisu ${list}`
          : `${who}: označeno ${n} ${
            hrFew(n) ? "stavke" : "stavki"
          } na popisu ${list}`
        : n === 1
        ? `${who} checked off ${item} on ${list}`
        : `${who} checked off ${n} items on ${list}`;
    case "expense":
      return hr
        ? n === 1
          ? `${who}: novi trošak ${amount}`.trim()
          : `${who}: ${n} ${hrFew(n) ? "nova troška" : "novih troškova"}`
        : n === 1
        ? (amount
          ? `${who} logged an expense of ${amount}`
          : `${who} logged an expense`)
        : `${who} logged ${n} expenses`;
    case "settle":
      return hr
        ? `${who}: poravnanje ${n === 1 ? amount : total}`.trim()
        : `${who} settled up ${n === 1 ? amount : total}`.trim();
    case "event_add":
      return hr
        ? n === 1
          ? `${who}: novi događaj „${item}”`
          : `${who}: ${n} ${hrFew(n) ? "nova" : "novih"} događaja`
        : n === 1
        ? `${who} added ${item} to the calendar`
        : `${who} added ${n} events to the calendar`;
    case "event_move":
      return hr
        ? n === 1
          ? `${who}: promijenjen događaj „${item}”`
          : `${who}: promijenjeno ${n} događaja`
        : n === 1
        ? `${who} changed ${item}`
        : `${who} changed ${n} events`;
  }
}

/** Croatian plural: 1 / 2-4 / the rest (11-14 are "many"). */
function hrPlural(n: number, one: string, few: string, many: string): string {
  if (n % 10 === 1 && n % 100 !== 11) return one;
  return hrFew(n) ? few : many;
}

/** "Groceries, Hardware and 2 more": up to two list names, then a count. */
function listNames(rows: OutboxRow[], lang: Lang): string {
  const names = new Map<string, string>();
  for (const r of rows) {
    if (!names.has(r.list_id ?? "")) {
      names.set(
        r.list_id ?? "",
        clip(r.list_name, 24) || (lang === "hr" ? "popis" : "list"),
      );
    }
  }
  const all = [...names.values()];
  const shown = all.slice(0, 2).join(", ");
  const more = all.length - 2;
  if (more <= 0) return shown;
  return lang === "hr" ? `${shown} i još ${more}` : `${shown} and ${more} more`;
}

/** The body of a mixed digest: "5 items in Groceries, 2 expenses, 1 new
 * event". Each kind present contributes one short phrase. */
function digestBody(rows: OutboxRow[], lang: Lang): string {
  const hr = lang === "hr";
  const of = (kind: Kind) => rows.filter((r) => r.kind === kind);
  const parts: string[] = [];

  const added = of("list_add");
  if (added.length > 0) {
    const n = added.length;
    const where = listNames(added, lang);
    parts.push(
      hr
        ? `${n} ${hrPlural(n, "stavka", "stavke", "stavki")} na popisu ${where}`
        : `${n} ${n === 1 ? "item" : "items"} in ${where}`,
    );
  }
  const checked = of("list_check");
  if (checked.length > 0) {
    const n = checked.length;
    const where = listNames(checked, lang);
    parts.push(
      hr
        ? `${n} ${
          hrPlural(n, "označena stavka", "označene stavke", "označenih stavki")
        } na popisu ${where}`
        : `${n} checked off in ${where}`,
    );
  }
  const expenses = of("expense");
  if (expenses.length > 0) {
    const n = expenses.length;
    parts.push(
      hr
        ? `${n} ${hrPlural(n, "trošak", "troška", "troškova")}`
        : `${n} ${n === 1 ? "expense" : "expenses"}`,
    );
  }
  const settles = of("settle");
  if (settles.length > 0) {
    const total = formatAmount(
      settles.reduce((s, r) => s + (r.amount ?? 0), 0),
      settles[0].currency,
      lang,
    );
    parts.push(`${hr ? "poravnanje" : "settled up"} ${total}`.trim());
  }
  const events = of("event_add");
  if (events.length > 0) {
    const n = events.length;
    parts.push(
      hr
        ? `${n} ${
          hrPlural(n, "novi događaj", "nova događaja", "novih događaja")
        }`
        : `${n} new ${n === 1 ? "event" : "events"}`,
    );
  }
  const moved = of("event_move");
  if (moved.length > 0) {
    const n = moved.length;
    parts.push(
      hr
        ? `${n} ${
          hrPlural(
            n,
            "promijenjen događaj",
            "promijenjena događaja",
            "promijenjenih događaja",
          )
        }`
        : `${n} ${n === 1 ? "event" : "events"} changed`,
    );
  }
  const text = parts.join(", ");
  return text.charAt(0).toUpperCase() + text.slice(1);
}
