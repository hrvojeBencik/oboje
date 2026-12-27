// Pure parts of notify-partner (no I/O), unit-tested in logic_test.ts.

export type Kind =
  | "list_add"
  | "list_check"
  | "expense"
  | "settle"
  | "event_add"
  | "event_move"
  | "thanks";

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
  /** Absent on rows saved before thank-yous existed: counts as on. */
  thanks?: boolean;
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
  thanks: true,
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
    case "thanks":
      return prefs.thanks !== false;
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

export type Lang = "en" | "hr" | "de" | "es" | "fr" | "it" | "pt" | "tr";

const LANGS: readonly Lang[] = [
  "en",
  "hr",
  "de",
  "es",
  "fr",
  "it",
  "pt",
  "tr",
];

/** The app's language for a device locale such as "de_AT" or "pt-BR": its
 * language part when supported, else English. */
export function langOf(locale: string | null | undefined): Lang {
  const code = (locale ?? "").toLowerCase().split(/[-_]/)[0];
  return LANGS.find((l) => l === code) ?? "en";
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

const NUMBER_LOCALE: Record<Lang, string> = {
  en: "en-US",
  hr: "hr-HR",
  de: "de-DE",
  es: "es-ES",
  fr: "fr-FR",
  it: "it-IT",
  pt: "pt-BR",
  tr: "tr-TR",
};

export function formatAmount(
  minor: number | null,
  currency: string | null,
  lang: Lang,
): string {
  if (minor == null) return "";
  const cur = (currency ?? "").toUpperCase();
  const digits = ZERO_DECIMAL.has(cur) ? 0 : 2;
  const value = Math.abs(minor) / Math.pow(10, digits);
  const num = value.toLocaleString(NUMBER_LOCALE[lang], {
    minimumFractionDigits: digits,
    maximumFractionDigits: digits,
  });
  return cur ? `${num} ${cur}` : num;
}

/** Croatian: 2-4 "few", others "many" (n >= 2 only here). */
function hrFew(n: number): boolean {
  return n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14);
}

/** Croatian plural: 1 / 2-4 / the rest (11-14 are "many"). */
function hrPlural(n: number, one: string, few: string, many: string): string {
  if (n % 10 === 1 && n % 100 !== 11) return one;
  return hrFew(n) ? few : many;
}

/** Wording of one language. [n] is always >= 1; the plural rule is each
 * language's own (all but Croatian only tell 1 from the rest; Turkish
 * not even that). [who] is the actor's first name, [amount] may be "". */
interface Words {
  /** Stand-in for the actor's name when it is unknown. */
  partner: string;
  /** Stand-in for a list without a name. */
  list: string;
  listAdd(who: string, n: number, item: string, list: string): string;
  listCheck(who: string, n: number, item: string, list: string): string;
  expense(who: string, n: number, amount: string): string;
  settle(who: string, amount: string): string;
  eventAdd(who: string, n: number, item: string): string;
  eventMove(who: string, n: number, item: string): string;
  /** A thank-you; [item] may be "" (nothing to name), n >= 1. */
  thanks(who: string, n: number, item: string): string;
  /** "Groceries, Hardware" + 2 -> "Groceries, Hardware and 2 more". */
  more(shown: string, count: number): string;
  /** Phrases of a mixed digest; [where] is the list names. */
  digest: {
    added(n: number, where: string): string;
    checked(n: number, where: string): string;
    expenses(n: number): string;
    settled(total: string): string;
    events(n: number): string;
    moved(n: number): string;
    thanks(n: number): string;
  };
}

const sp = (a: string, b: string) => b ? `${a} ${b}` : a;

const EN: Words = {
  partner: "Your partner",
  list: "list",
  listAdd: (who, n, item, list) =>
    n === 1
      ? `${who} added ${item} to ${list}`
      : `${who} added ${n} items to ${list}`,
  listCheck: (who, n, item, list) =>
    n === 1
      ? `${who} checked off ${item} on ${list}`
      : `${who} checked off ${n} items on ${list}`,
  expense: (who, n, amount) =>
    n === 1
      ? (amount
        ? `${who} logged an expense of ${amount}`
        : `${who} logged an expense`)
      : `${who} logged ${n} expenses`,
  settle: (who, amount) => sp(`${who} settled up`, amount),
  eventAdd: (who, n, item) =>
    n === 1
      ? `${who} added ${item} to the calendar`
      : `${who} added ${n} events to the calendar`,
  eventMove: (who, n, item) =>
    n === 1 ? `${who} changed ${item}` : `${who} changed ${n} events`,
  thanks: (who, n, item) =>
    n === 1
      ? (item ? `${who} says thanks for ${item} ♥` : `${who} says thanks ♥`)
      : `${who} sent you ${n} thank-yous ♥`,
  more: (shown, count) => `${shown} and ${count} more`,
  digest: {
    added: (n, w) => `${n} ${n === 1 ? "item" : "items"} in ${w}`,
    checked: (n, w) => `${n} checked off in ${w}`,
    expenses: (n) => `${n} ${n === 1 ? "expense" : "expenses"}`,
    settled: (t) => sp("settled up", t),
    events: (n) => `${n} new ${n === 1 ? "event" : "events"}`,
    moved: (n) => `${n} ${n === 1 ? "event" : "events"} changed`,
    thanks: (n) => `${n} ${n === 1 ? "thank-you" : "thank-yous"}`,
  },
};

const HR: Words = {
  partner: "Partner",
  list: "popis",
  listAdd: (who, n, item, list) =>
    n === 1
      ? `${who}: dodano „${item}” na popis ${list}`
      : `${who}: dodano ${n} ${
        hrFew(n) ? "stavke" : "stavki"
      } na popis ${list}`,
  listCheck: (who, n, item, list) =>
    n === 1
      ? `${who}: označeno „${item}” na popisu ${list}`
      : `${who}: označeno ${n} ${
        hrFew(n) ? "stavke" : "stavki"
      } na popisu ${list}`,
  expense: (who, n, amount) =>
    n === 1
      ? sp(`${who}: novi trošak`, amount)
      : `${who}: ${n} ${hrFew(n) ? "nova troška" : "novih troškova"}`,
  settle: (who, amount) => sp(`${who}: poravnanje`, amount),
  eventAdd: (who, n, item) =>
    n === 1
      ? `${who}: novi događaj „${item}”`
      : `${who}: ${n} ${hrFew(n) ? "nova" : "novih"} događaja`,
  eventMove: (who, n, item) =>
    n === 1
      ? `${who}: promijenjen događaj „${item}”`
      : `${who}: promijenjeno ${n} događaja`,
  thanks: (who, n, item) =>
    n === 1
      ? (item
        ? `${who} ti zahvaljuje na „${item}” ♥`
        : `${who} ti zahvaljuje ♥`)
      : `${who}: ${n} ${hrFew(n) ? "zahvale" : "zahvala"} ♥`,
  more: (shown, count) => `${shown} i još ${count}`,
  digest: {
    added: (n, w) =>
      `${n} ${hrPlural(n, "stavka", "stavke", "stavki")} na popisu ${w}`,
    checked: (n, w) =>
      `${n} ${
        hrPlural(n, "označena stavka", "označene stavke", "označenih stavki")
      } na popisu ${w}`,
    expenses: (n) => `${n} ${hrPlural(n, "trošak", "troška", "troškova")}`,
    settled: (t) => sp("poravnanje", t),
    events: (n) =>
      `${n} ${hrPlural(n, "novi događaj", "nova događaja", "novih događaja")}`,
    moved: (n) =>
      `${n} ${
        hrPlural(
          n,
          "promijenjen događaj",
          "promijenjena događaja",
          "promijenjenih događaja",
        )
      }`,
    thanks: (n) => `${n} ${hrPlural(n, "zahvala", "zahvale", "zahvala")}`,
  },
};

const DE: Words = {
  partner: "Dein Partner",
  list: "Liste",
  listAdd: (who, n, item, list) =>
    n === 1
      ? `${who} hat ${item} zu ${list} hinzugefügt`
      : `${who} hat ${n} Einträge zu ${list} hinzugefügt`,
  listCheck: (who, n, item, list) =>
    n === 1
      ? `${who} hat ${item} in ${list} abgehakt`
      : `${who} hat ${n} Einträge in ${list} abgehakt`,
  expense: (who, n, amount) =>
    n === 1
      ? (amount
        ? `${who} hat eine Ausgabe von ${amount} erfasst`
        : `${who} hat eine Ausgabe erfasst`)
      : `${who} hat ${n} Ausgaben erfasst`,
  settle: (who, amount) =>
    amount ? `${who} hat ${amount} ausgeglichen` : `${who} hat abgerechnet`,
  eventAdd: (who, n, item) =>
    n === 1
      ? `${who} hat ${item} zum Kalender hinzugefügt`
      : `${who} hat ${n} Termine zum Kalender hinzugefügt`,
  eventMove: (who, n, item) =>
    n === 1
      ? `${who} hat ${item} geändert`
      : `${who} hat ${n} Termine geändert`,
  thanks: (who, n, item) =>
    n === 1
      ? (item ? `${who} sagt Danke für ${item} ♥` : `${who} sagt Danke ♥`)
      : `${who} hat dir ${n}-mal Danke gesagt ♥`,
  more: (shown, count) => `${shown} und ${count} weitere`,
  digest: {
    added: (n, w) => `${n} ${n === 1 ? "Eintrag" : "Einträge"} in ${w}`,
    checked: (n, w) => `${n} abgehakt in ${w}`,
    expenses: (n) => `${n} ${n === 1 ? "Ausgabe" : "Ausgaben"}`,
    settled: (t) => sp("abgerechnet", t),
    events: (n) => `${n} ${n === 1 ? "neuer Termin" : "neue Termine"}`,
    moved: (n) => `${n} ${n === 1 ? "Termin" : "Termine"} geändert`,
    thanks: (n) => `${n} ${n === 1 ? "Danke" : "Dankeschöns"}`,
  },
};

const ES: Words = {
  partner: "La otra persona",
  list: "lista",
  listAdd: (who, n, item, list) =>
    n === 1
      ? `${who} añadió ${item} a ${list}`
      : `${who} añadió ${n} elementos a ${list}`,
  listCheck: (who, n, item, list) =>
    n === 1
      ? `${who} marcó ${item} en ${list}`
      : `${who} marcó ${n} elementos en ${list}`,
  expense: (who, n, amount) =>
    n === 1
      ? (amount
        ? `${who} registró un gasto de ${amount}`
        : `${who} registró un gasto`)
      : `${who} registró ${n} gastos`,
  settle: (who, amount) =>
    amount ? `${who} saldó cuentas: ${amount}` : `${who} saldó cuentas`,
  eventAdd: (who, n, item) =>
    n === 1
      ? `${who} añadió ${item} al calendario`
      : `${who} añadió ${n} eventos al calendario`,
  eventMove: (who, n, item) =>
    n === 1 ? `${who} cambió ${item}` : `${who} cambió ${n} eventos`,
  thanks: (who, n, item) =>
    n === 1
      ? (item
        ? `${who} te da las gracias por ${item} ♥`
        : `${who} te da las gracias ♥`)
      : `${who} te dio las gracias ${n} veces ♥`,
  more: (shown, count) => `${shown} y ${count} más`,
  digest: {
    added: (n, w) => `${n} ${n === 1 ? "elemento" : "elementos"} en ${w}`,
    checked: (n, w) => `${n} ${n === 1 ? "marcado" : "marcados"} en ${w}`,
    expenses: (n) => `${n} ${n === 1 ? "gasto" : "gastos"}`,
    settled: (t) => sp("cuentas saldadas:", t),
    events: (n) => `${n} ${n === 1 ? "evento nuevo" : "eventos nuevos"}`,
    moved: (n) => `${n} ${n === 1 ? "evento cambiado" : "eventos cambiados"}`,
    thanks: (n) => `${n} ${n === 1 ? "agradecimiento" : "agradecimientos"}`,
  },
};

const FR: Words = {
  partner: "Ton partenaire",
  list: "liste",
  listAdd: (who, n, item, list) =>
    n === 1
      ? `${who} a ajouté ${item} à ${list}`
      : `${who} a ajouté ${n} éléments à ${list}`,
  listCheck: (who, n, item, list) =>
    n === 1
      ? `${who} a coché ${item} dans ${list}`
      : `${who} a coché ${n} éléments dans ${list}`,
  expense: (who, n, amount) =>
    n === 1
      ? (amount
        ? `${who} a ajouté une dépense de ${amount}`
        : `${who} a ajouté une dépense`)
      : `${who} a ajouté ${n} dépenses`,
  settle: (who, amount) =>
    amount ? `${who} a réglé ${amount}` : `${who} a réglé les comptes`,
  eventAdd: (who, n, item) =>
    n === 1
      ? `${who} a ajouté ${item} à l’agenda`
      : `${who} a ajouté ${n} événements à l’agenda`,
  eventMove: (who, n, item) =>
    n === 1 ? `${who} a modifié ${item}` : `${who} a modifié ${n} événements`,
  thanks: (who, n, item) =>
    n === 1
      ? (item ? `${who} te remercie pour ${item} ♥` : `${who} te remercie ♥`)
      : `${who} t’a remercié ${n} fois ♥`,
  more: (shown, count) => `${shown} et ${count} autre${count === 1 ? "" : "s"}`,
  digest: {
    added: (n, w) => `${n} ${n === 1 ? "élément" : "éléments"} dans ${w}`,
    checked: (n, w) => `${n} ${n === 1 ? "coché" : "cochés"} dans ${w}`,
    expenses: (n) => `${n} ${n === 1 ? "dépense" : "dépenses"}`,
    settled: (t) => sp("réglé", t),
    events: (n) =>
      `${n} ${n === 1 ? "nouvel événement" : "nouveaux événements"}`,
    moved: (n) =>
      `${n} ${n === 1 ? "événement modifié" : "événements modifiés"}`,
    thanks: (n) => `${n} ${n === 1 ? "remerciement" : "remerciements"}`,
  },
};

const IT: Words = {
  partner: "Il tuo partner",
  list: "lista",
  listAdd: (who, n, item, list) =>
    n === 1
      ? `${who} ha aggiunto ${item} a ${list}`
      : `${who} ha aggiunto ${n} voci a ${list}`,
  listCheck: (who, n, item, list) =>
    n === 1
      ? `${who} ha completato ${item} in ${list}`
      : `${who} ha completato ${n} voci in ${list}`,
  expense: (who, n, amount) =>
    n === 1
      ? (amount
        ? `${who} ha registrato una spesa di ${amount}`
        : `${who} ha registrato una spesa`)
      : `${who} ha registrato ${n} spese`,
  settle: (who, amount) =>
    amount ? `${who} ha saldato ${amount}` : `${who} ha saldato i conti`,
  eventAdd: (who, n, item) =>
    n === 1
      ? `${who} ha aggiunto ${item} al calendario`
      : `${who} ha aggiunto ${n} eventi al calendario`,
  eventMove: (who, n, item) =>
    n === 1
      ? `${who} ha modificato ${item}`
      : `${who} ha modificato ${n} eventi`,
  thanks: (who, n, item) =>
    n === 1
      ? (item ? `${who} ti ringrazia per ${item} ♥` : `${who} ti ringrazia ♥`)
      : `${who} ti ha ringraziato ${n} volte ♥`,
  more: (shown, count) =>
    count === 1 ? `${shown} e un’altra` : `${shown} e altre ${count}`,
  digest: {
    added: (n, w) => `${n} ${n === 1 ? "voce" : "voci"} in ${w}`,
    checked: (n, w) => `${n} ${n === 1 ? "completata" : "completate"} in ${w}`,
    expenses: (n) => `${n} ${n === 1 ? "spesa" : "spese"}`,
    settled: (t) => sp("saldato", t),
    events: (n) => `${n} ${n === 1 ? "nuovo evento" : "nuovi eventi"}`,
    moved: (n) => `${n} ${n === 1 ? "evento modificato" : "eventi modificati"}`,
    thanks: (n) => `${n} ${n === 1 ? "ringraziamento" : "ringraziamenti"}`,
  },
};

const PT: Words = {
  partner: "Parceiro(a)",
  list: "lista",
  listAdd: (who, n, item, list) =>
    n === 1
      ? `${who} adicionou ${item} a ${list}`
      : `${who} adicionou ${n} itens a ${list}`,
  listCheck: (who, n, item, list) =>
    n === 1
      ? `${who} marcou ${item} em ${list}`
      : `${who} marcou ${n} itens em ${list}`,
  expense: (who, n, amount) =>
    n === 1
      ? (amount
        ? `${who} registrou uma despesa de ${amount}`
        : `${who} registrou uma despesa`)
      : `${who} registrou ${n} despesas`,
  settle: (who, amount) =>
    amount ? `${who} acertou ${amount}` : `${who} acertou as contas`,
  eventAdd: (who, n, item) =>
    n === 1
      ? `${who} adicionou ${item} à agenda`
      : `${who} adicionou ${n} eventos à agenda`,
  eventMove: (who, n, item) =>
    n === 1 ? `${who} alterou ${item}` : `${who} alterou ${n} eventos`,
  thanks: (who, n, item) =>
    n === 1
      ? (item ? `${who} agradece por ${item} ♥` : `${who} agradece ♥`)
      : `${who} agradeceu ${n} vezes ♥`,
  more: (shown, count) => `${shown} e mais ${count}`,
  digest: {
    added: (n, w) => `${n} ${n === 1 ? "item" : "itens"} em ${w}`,
    checked: (n, w) => `${n} ${n === 1 ? "marcado" : "marcados"} em ${w}`,
    expenses: (n) => `${n} ${n === 1 ? "despesa" : "despesas"}`,
    settled: (t) => sp("acerto de", t),
    events: (n) => `${n} ${n === 1 ? "novo evento" : "novos eventos"}`,
    moved: (n) => `${n} ${n === 1 ? "evento alterado" : "eventos alterados"}`,
    thanks: (n) => `${n} ${n === 1 ? "agradecimento" : "agradecimentos"}`,
  },
};

// Turkish has no plural after a number and puts the verb last.
const TR: Words = {
  partner: "Partnerin",
  list: "liste",
  listAdd: (who, n, item, list) =>
    n === 1
      ? `${who}, ${list} listesine ${item} ekledi`
      : `${who}, ${list} listesine ${n} öğe ekledi`,
  listCheck: (who, n, item, list) =>
    n === 1
      ? `${who}, ${list} listesinde ${item} öğesini işaretledi`
      : `${who}, ${list} listesinde ${n} öğeyi işaretledi`,
  expense: (who, n, amount) =>
    n === 1
      ? (amount
        ? `${who} ${amount} tutarında harcama ekledi`
        : `${who} harcama ekledi`)
      : `${who} ${n} harcama ekledi`,
  settle: (who, amount) =>
    sp(who, amount ? `${amount} hesaplaştı` : "hesaplaştı"),
  eventAdd: (who, n, item) =>
    n === 1
      ? `${who}, takvime ${item} ekledi`
      : `${who}, takvime ${n} etkinlik ekledi`,
  eventMove: (who, n, item) =>
    n === 1
      ? `${who}, ${item} etkinliğini değiştirdi`
      : `${who}, ${n} etkinliği değiştirdi`,
  thanks: (who, n, item) =>
    n === 1
      ? (item
        ? `${who}, ${item} için teşekkür ediyor ♥`
        : `${who} teşekkür ediyor ♥`)
      : `${who} sana ${n} kez teşekkür etti ♥`,
  more: (shown, count) => `${shown} ve ${count} liste daha`,
  digest: {
    added: (n, w) => `${n} öğe: ${w}`,
    checked: (n, w) => `${n} öğe işaretlendi: ${w}`,
    expenses: (n) => `${n} harcama`,
    settled: (t) => sp(t, "hesaplaşma"),
    events: (n) => `${n} yeni etkinlik`,
    moved: (n) => `${n} etkinlik değişti`,
    thanks: (n) => `${n} teşekkür`,
  },
};

const WORDS: Record<Lang, Words> = {
  en: EN,
  hr: HR,
  de: DE,
  es: ES,
  fr: FR,
  it: IT,
  pt: PT,
  tr: TR,
};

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
  const who = actorName || WORDS[lang].partner;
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
    case "thanks":
      return "oboje://home";
    case "event_add":
    case "event_move":
      return rows.length === 1 && first.entity_id
        ? `oboje://calendar?event=${first.entity_id}`
        : "oboje://calendar";
  }
}

/** The sentence for rows of one kind on one list. */
function topicBody(rows: OutboxRow[], who: string, lang: Lang): string {
  const w = WORDS[lang];
  const n = rows.length;
  const first = rows[0];
  const item = clip(first.label);
  const list = clip(first.list_name, 30) || w.list;
  const amount = formatAmount(first.amount, first.currency, lang);
  const total = formatAmount(
    rows.reduce((s, r) => s + (r.amount ?? 0), 0),
    first.currency,
    lang,
  );
  switch (first.kind) {
    case "list_add":
      return w.listAdd(who, n, item, list);
    case "list_check":
      return w.listCheck(who, n, item, list);
    case "expense":
      return w.expense(who, n, amount);
    case "settle":
      return w.settle(who, n === 1 ? amount : total);
    case "event_add":
      return w.eventAdd(who, n, item);
    case "event_move":
      return w.eventMove(who, n, item);
    case "thanks":
      return w.thanks(who, n, item);
  }
}

/** "Groceries, Hardware and 2 more": up to two list names, then a count. */
function listNames(rows: OutboxRow[], lang: Lang): string {
  const w = WORDS[lang];
  const names = new Map<string, string>();
  for (const r of rows) {
    if (!names.has(r.list_id ?? "")) {
      names.set(r.list_id ?? "", clip(r.list_name, 24) || w.list);
    }
  }
  const all = [...names.values()];
  const shown = all.slice(0, 2).join(", ");
  const more = all.length - 2;
  return more <= 0 ? shown : w.more(shown, more);
}

/** The body of a mixed digest: "5 items in Groceries, 2 expenses, 1 new
 * event". Each kind present contributes one short phrase. */
function digestBody(rows: OutboxRow[], lang: Lang): string {
  const d = WORDS[lang].digest;
  const of = (kind: Kind) => rows.filter((r) => r.kind === kind);
  const parts: string[] = [];

  const added = of("list_add");
  if (added.length > 0) {
    parts.push(d.added(added.length, listNames(added, lang)));
  }
  const checked = of("list_check");
  if (checked.length > 0) {
    parts.push(d.checked(checked.length, listNames(checked, lang)));
  }
  const expenses = of("expense");
  if (expenses.length > 0) parts.push(d.expenses(expenses.length));
  const settles = of("settle");
  if (settles.length > 0) {
    parts.push(
      d.settled(
        formatAmount(
          settles.reduce((s, r) => s + (r.amount ?? 0), 0),
          settles[0].currency,
          lang,
        ),
      ),
    );
  }
  const events = of("event_add");
  if (events.length > 0) parts.push(d.events(events.length));
  const moved = of("event_move");
  if (moved.length > 0) parts.push(d.moved(moved.length));
  const thanks = of("thanks");
  if (thanks.length > 0) parts.push(d.thanks(thanks.length));
  const text = parts.join(", ");
  return text.charAt(0).toUpperCase() + text.slice(1);
}
