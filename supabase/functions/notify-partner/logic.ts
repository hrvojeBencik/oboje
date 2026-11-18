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
  kind: Kind;
  listId: string | null;
  rows: OutboxRow[];
}

/** Rows that belong in one notification share recipient, actor, kind and list. */
export function groupKey(r: OutboxRow): string {
  return [r.recipient_id, r.actor_id, r.kind, r.list_id ?? "-"].join("|");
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
      g = {
        key,
        recipientId: r.recipient_id,
        actorId: r.actor_id,
        kind: r.kind,
        listId: r.list_id,
        rows: [],
      };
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
  link: string;
}

/** Text and deep link for one group. [actorName] is already a first name. */
export function buildMessage(
  g: Group,
  actorName: string,
  lang: Lang,
): Message {
  const n = g.rows.length;
  const first = g.rows[0];
  const who = actorName || (lang === "hr" ? "Partner" : "Your partner");
  const item = clip(first.label);
  const list = clip(first.list_name, 30) || (lang === "hr" ? "popis" : "list");
  const amount = formatAmount(first.amount, first.currency, lang);
  const total = formatAmount(
    g.rows.reduce((s, r) => s + (r.amount ?? 0), 0),
    first.currency,
    lang,
  );
  const hr = lang === "hr";
  let body: string;
  let link: string;
  switch (g.kind) {
    case "list_add":
      body = hr
        ? n === 1
          ? `${who}: dodano „${item}” na popis ${list}`
          : `${who}: dodano ${n} ${
            hrFew(n) ? "stavke" : "stavki"
          } na popis ${list}`
        : n === 1
        ? `${who} added ${item} to ${list}`
        : `${who} added ${n} items to ${list}`;
      link = `oboje://list?id=${g.listId ?? ""}`;
      break;
    case "list_check":
      body = hr
        ? n === 1
          ? `${who}: označeno „${item}” na popisu ${list}`
          : `${who}: označeno ${n} ${
            hrFew(n) ? "stavke" : "stavki"
          } na popisu ${list}`
        : n === 1
        ? `${who} checked off ${item} on ${list}`
        : `${who} checked off ${n} items on ${list}`;
      link = `oboje://list?id=${g.listId ?? ""}`;
      break;
    case "expense":
      body = hr
        ? n === 1
          ? `${who}: novi trošak ${amount}`.trim()
          : `${who}: ${n} ${hrFew(n) ? "nova troška" : "novih troškova"}`
        : n === 1
        ? (amount
          ? `${who} logged an expense of ${amount}`
          : `${who} logged an expense`)
        : `${who} logged ${n} expenses`;
      link = "oboje://expenses";
      break;
    case "settle":
      body = hr
        ? `${who}: poravnanje ${n === 1 ? amount : total}`.trim()
        : `${who} settled up ${n === 1 ? amount : total}`.trim();
      link = "oboje://settle";
      break;
    case "event_add":
      body = hr
        ? n === 1
          ? `${who}: novi događaj „${item}”`
          : `${who}: ${n} ${hrFew(n) ? "nova" : "novih"} događaja`
        : n === 1
        ? `${who} added ${item} to the calendar`
        : `${who} added ${n} events to the calendar`;
      link = n === 1 && first.entity_id
        ? `oboje://calendar?event=${first.entity_id}`
        : "oboje://calendar";
      break;
    case "event_move":
      body = hr
        ? n === 1
          ? `${who}: promijenjen događaj „${item}”`
          : `${who}: promijenjeno ${n} događaja`
        : n === 1
        ? `${who} changed ${item}`
        : `${who} changed ${n} events`;
      link = n === 1 && first.entity_id
        ? `oboje://calendar?event=${first.entity_id}`
        : "oboje://calendar";
      break;
  }
  return { title: "Oboje", body, link };
}
