// Pure helpers for purge-spaces.

/** Storage API accepts about 1000 paths per remove(); stay below it. */
export const REMOVE_CHUNK = 500;

export function chunk<T>(items: T[], size = REMOVE_CHUNK): T[][] {
  if (size < 1) throw new Error("chunk size must be >= 1");
  const out: T[][] = [];
  for (let i = 0; i < items.length; i += size) {
    out.push(items.slice(i, i + size));
  }
  return out;
}

/** Non-empty, de-duplicated storage paths. */
export function cleanPaths(rows: { storage_path: string | null }[]): string[] {
  const set = new Set<string>();
  for (const r of rows) {
    if (r.storage_path && r.storage_path.trim() !== "") set.add(r.storage_path);
  }
  return [...set];
}
