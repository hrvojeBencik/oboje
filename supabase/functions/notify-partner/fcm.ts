// FCM HTTP v1 client (service account JWT -> OAuth token -> messages:send).

export interface ServiceAccount {
  client_email: string;
  private_key: string;
  project_id?: string;
}

export const FCM_PROJECT_ID = "oboje-app";

function b64url(data: ArrayBuffer | string): string {
  const bytes = typeof data === "string"
    ? new TextEncoder().encode(data)
    : new Uint8Array(data);
  let s = "";
  for (const b of bytes) s += String.fromCharCode(b);
  return btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

async function signJwt(sa: ServiceAccount, nowS: number): Promise<string> {
  const header = b64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claims = b64url(JSON.stringify({
    iss: sa.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    iat: nowS,
    exp: nowS + 3600,
  }));
  const pem = sa.private_key
    .replace(/-----(BEGIN|END) PRIVATE KEY-----/g, "")
    .replace(/\s+/g, "");
  const der = Uint8Array.from(atob(pem), (c) => c.charCodeAt(0));
  const key = await crypto.subtle.importKey(
    "pkcs8",
    der,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const sig = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    new TextEncoder().encode(`${header}.${claims}`),
  );
  return `${header}.${claims}.${b64url(sig)}`;
}

export async function getAccessToken(sa: ServiceAccount): Promise<string> {
  const jwt = await signJwt(sa, Math.floor(Date.now() / 1000));
  const res = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: jwt,
    }),
  });
  if (!res.ok) throw new Error(`FCM auth failed: ${res.status}`);
  return (await res.json()).access_token as string;
}

export type SendResult = "ok" | "unregistered" | "error";

export interface Notification {
  title: string;
  body: string;
  /** Deep link, or null to just open the app. */
  link: string | null;
  kind: string;
  /** Replaces an earlier notification with the same tag on the device. */
  tag: string;
}

/** True when an FCM error body means the token is dead. */
export function isUnregistered(status: number, body: unknown): boolean {
  const err = (body as { error?: { status?: string; details?: unknown[] } })
    ?.error;
  if (!err) return false;
  if (err.status === "NOT_FOUND") return true;
  const details = (err.details ?? []) as { errorCode?: string }[];
  return details.some((d) => d.errorCode === "UNREGISTERED") ||
    (status === 404);
}

export async function sendMessage(
  accessToken: string,
  token: string,
  n: Notification,
): Promise<SendResult> {
  const res = await fetch(
    `https://fcm.googleapis.com/v1/projects/${FCM_PROJECT_ID}/messages:send`,
    {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${accessToken}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        message: {
          token,
          notification: { title: n.title, body: n.body },
          data: n.link ? { link: n.link, kind: n.kind } : { kind: n.kind },
          android: { notification: { tag: n.tag } },
          apns: {
            headers: { "apns-collapse-id": n.tag.slice(0, 64) },
            payload: { aps: { sound: "default", "thread-id": n.tag } },
          },
        },
      }),
    },
  );
  if (res.ok) return "ok";
  let body: unknown = null;
  try {
    body = await res.json();
  } catch (_) { /* no body */ }
  return isUnregistered(res.status, body) ? "unregistered" : "error";
}
