// Pure helpers for apple-auth (no network, no Deno APIs beyond WebCrypto).

export const APPLE_AUDIENCE = "https://appleid.apple.com";
export const APPLE_TOKEN_URL = "https://appleid.apple.com/auth/token";
export const APPLE_REVOKE_URL = "https://appleid.apple.com/auth/revoke";

/** Client secret lifetime. Apple allows up to 6 months; 5 minutes suffices. */
export const SECRET_TTL_SECONDS = 5 * 60;

export function base64Url(data: Uint8Array | string): string {
  const bytes = typeof data === "string"
    ? new TextEncoder().encode(data)
    : data;
  let bin = "";
  for (const b of bytes) bin += String.fromCharCode(b);
  return btoa(bin).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

/** Decodes a PKCS8 PEM ("-----BEGIN PRIVATE KEY-----") to DER bytes. */
export function pemToDer(pem: string): Uint8Array<ArrayBuffer> {
  const body = pem
    .replace(/-----BEGIN [A-Z ]+-----/g, "")
    .replace(/-----END [A-Z ]+-----/g, "")
    .replace(/\\n/g, "")
    .replace(/\s+/g, "");
  const bin = atob(body);
  const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
  return out;
}

/**
 * Converts an ASN.1 DER ECDSA signature (SEQUENCE of two INTEGERs) to the
 * raw r||s form JWT ES256 needs. A signature that is already raw
 * (`size * 2` bytes, which is what WebCrypto returns) is returned as is.
 */
export function derToRawSignature(sig: Uint8Array, size = 32): Uint8Array {
  if (sig.length === size * 2 && sig[0] !== 0x30) return sig;
  let i = 0;
  if (sig[i++] !== 0x30) throw new Error("bad DER signature");
  if (sig[i] & 0x80) i += 1 + (sig[i] & 0x7f);
  else i += 1;
  const readInt = (): Uint8Array => {
    if (sig[i++] !== 0x02) throw new Error("bad DER integer");
    const len = sig[i++];
    let v = sig.slice(i, i + len);
    i += len;
    while (v.length > size && v[0] === 0) v = v.slice(1);
    if (v.length > size) throw new Error("integer too long");
    const padded = new Uint8Array(size);
    padded.set(v, size - v.length);
    return padded;
  };
  const r = readInt();
  const s = readInt();
  const out = new Uint8Array(size * 2);
  out.set(r, 0);
  out.set(s, size);
  return out;
}

export interface SecretConfig {
  teamId: string;
  clientId: string;
  keyId: string;
}

/** The unsigned `header.payload` part of the client secret JWT. */
export function buildSigningInput(
  cfg: SecretConfig,
  nowSeconds: number,
): string {
  const header = { alg: "ES256", kid: cfg.keyId, typ: "JWT" };
  const claims = {
    iss: cfg.teamId,
    iat: nowSeconds,
    exp: nowSeconds + SECRET_TTL_SECONDS,
    aud: APPLE_AUDIENCE,
    sub: cfg.clientId,
  };
  return `${base64Url(JSON.stringify(header))}.${
    base64Url(JSON.stringify(claims))
  }`;
}

/** Signs the client secret with the .p8 key (PKCS8 PEM). */
export async function buildClientSecret(
  cfg: SecretConfig,
  pem: string,
  nowSeconds = Math.floor(Date.now() / 1000),
): Promise<string> {
  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToDer(pem),
    { name: "ECDSA", namedCurve: "P-256" },
    false,
    ["sign"],
  );
  const input = buildSigningInput(cfg, nowSeconds);
  const sig = new Uint8Array(
    await crypto.subtle.sign(
      { name: "ECDSA", hash: "SHA-256" },
      key,
      new TextEncoder().encode(input),
    ),
  );
  return `${input}.${base64Url(derToRawSignature(sig))}`;
}

/** application/x-www-form-urlencoded body. */
export function formEncode(fields: Record<string, string>): string {
  return Object.entries(fields)
    .map(([k, v]) => `${encodeURIComponent(k)}=${encodeURIComponent(v)}`)
    .join("&");
}
