import { assert, assertEquals, assertRejects } from "jsr:@std/assert@1";
import {
  base64Url,
  buildClientSecret,
  buildSigningInput,
  derToRawSignature,
  formEncode,
  pemToDer,
} from "./logic.ts";

const cfg = { teamId: "TEAM", clientId: "dev.example.app", keyId: "KEY1" };

function decode(part: string): Record<string, unknown> {
  const b64 = part.replace(/-/g, "+").replace(/_/g, "/");
  return JSON.parse(atob(b64));
}

Deno.test("base64Url has no padding or unsafe chars", () => {
  assertEquals(base64Url(new Uint8Array([251, 255, 254])), "-__-");
  assertEquals(base64Url("a"), "YQ");
});

Deno.test("signing input carries kid and claims", () => {
  const [h, c] = buildSigningInput(cfg, 1000).split(".");
  assertEquals(decode(h), { alg: "ES256", kid: "KEY1", typ: "JWT" });
  assertEquals(decode(c), {
    iss: "TEAM",
    iat: 1000,
    exp: 1300,
    aud: "https://appleid.apple.com",
    sub: "dev.example.app",
  });
});

Deno.test("DER signature converts to padded raw r||s", () => {
  const r = new Uint8Array(32).fill(0x80);
  const s = new Uint8Array([1, 2, 3]);
  const der = new Uint8Array([
    0x30,
    2 + 33 + 2 + 3,
    0x02,
    33,
    0,
    ...r,
    0x02,
    3,
    ...s,
  ]);
  const raw = derToRawSignature(der);
  assertEquals(raw.length, 64);
  assertEquals(raw.slice(0, 32), r);
  assertEquals(raw.slice(32, 61), new Uint8Array(29));
  assertEquals(raw.slice(61), s);
});

Deno.test("raw signature passes through, garbage throws", () => {
  const raw = new Uint8Array(64).fill(7);
  assertEquals(derToRawSignature(raw), raw);
  try {
    derToRawSignature(new Uint8Array([1, 2, 3]));
    assert(false);
  } catch (e) {
    assertEquals((e as Error).message, "bad DER signature");
  }
});

Deno.test("formEncode escapes values", () => {
  assertEquals(formEncode({ a: "b c", d: "e&f=" }), "a=b%20c&d=e%26f%3D");
});

Deno.test("client secret signs and verifies with the public key", async () => {
  const pair = await crypto.subtle.generateKey(
    { name: "ECDSA", namedCurve: "P-256" },
    true,
    ["sign", "verify"],
  );
  const der = new Uint8Array(
    await crypto.subtle.exportKey("pkcs8", pair.privateKey),
  );
  let bin = "";
  for (const b of der) bin += String.fromCharCode(b);
  const pem = `-----BEGIN PRIVATE KEY-----\n${
    btoa(bin).replace(/(.{64})/g, "$1\n")
  }\n-----END PRIVATE KEY-----\n`;
  assertEquals(pemToDer(pem), der);

  const jwt = await buildClientSecret(cfg, pem, 2000);
  const [h, c, s] = jwt.split(".");
  const sig = Uint8Array.from(
    atob(s.replace(/-/g, "+").replace(/_/g, "/")),
    (ch) => ch.charCodeAt(0),
  );
  assertEquals(sig.length, 64);
  const ok = await crypto.subtle.verify(
    { name: "ECDSA", hash: "SHA-256" },
    pair.publicKey,
    sig,
    new TextEncoder().encode(`${h}.${c}`),
  );
  assert(ok);
});

Deno.test("a non-key PEM is rejected", async () => {
  await assertRejects(() => buildClientSecret(cfg, "garbage", 1));
});
