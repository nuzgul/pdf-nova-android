// node --test test/firebase_auth.test.ts   (Node >= 22.6 strips the types natively)
import { test, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { verifyFirebaseIdToken, resetJwksCache, TokenError } from '../src/firebase_auth.ts';

const PROJECT = 'demo-pdfnova';
const NOW = 1_800_000_000;
const alg = { name: 'RSASSA-PKCS1-v1_5', modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: 'SHA-256' };
const good = await crypto.subtle.generateKey(alg, true, ['sign', 'verify']);
const other = await crypto.subtle.generateKey(alg, true, ['sign', 'verify']);
const goodJwk = { ...(await crypto.subtle.exportKey('jwk', good.publicKey)), kid: 'k1' };

let fetches = 0;
const fetcher = async () => {
  fetches++;
  return { keys: [goodJwk], maxAgeS: 3600 };
};

const b64url = (b: Uint8Array) => Buffer.from(b).toString('base64url');
const enc = (o: unknown) => b64url(new TextEncoder().encode(JSON.stringify(o)));

async function sign(payload: Record<string, unknown>, opts: { kid?: string; alg?: string; key?: CryptoKey } = {}) {
  const head = enc({ alg: opts.alg ?? 'RS256', kid: opts.kid ?? 'k1', typ: 'JWT' });
  const body = enc(payload);
  const sig = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', opts.key ?? good.privateKey, new TextEncoder().encode(`${head}.${body}`));
  return `${head}.${body}.${b64url(new Uint8Array(sig))}`;
}

const claims = (over: Record<string, unknown> = {}) => ({
  iss: `https://securetoken.google.com/${PROJECT}`,
  aud: PROJECT,
  sub: 'uid-123',
  iat: NOW - 10,
  auth_time: NOW - 100,
  exp: NOW + 3500,
  email: 'a@example.com',
  email_verified: true,
  firebase: { sign_in_provider: 'password' },
  ...over,
});

const verify = (t: string, nowS = NOW) => verifyFirebaseIdToken(t, PROJECT, { fetcher, nowS });

beforeEach(() => {
  resetJwksCache();
  fetches = 0;
});

test('accepts a valid token and maps claims', async () => {
  const c = await verify(await sign(claims()));
  assert.equal(c.uid, 'uid-123');
  assert.equal(c.email, 'a@example.com');
  assert.equal(c.emailVerified, true);
  assert.equal(c.signInProvider, 'password');
});

test('caches the JWKS', async () => {
  const t = await sign(claims({ exp: NOW + 7200 }));
  await verify(t);
  await verify(t);
  assert.equal(fetches, 1);
  await verify(t, NOW + 3601); // cache expired -> one refetch
  assert.equal(fetches, 2);
});

const rejects = (name: string, make: () => Promise<string>, why: RegExp, nowS = NOW) =>
  test(`rejects ${name}`, async () => {
    await assert.rejects(verify(await make(), nowS), (e: unknown) => e instanceof TokenError && why.test((e as Error).message));
  });

rejects('an expired token', () => sign(claims({ exp: NOW - 61 })), /expired/);
rejects('a token issued in the future', () => sign(claims({ iat: NOW + 120 })), /iat/);
rejects('a future auth_time', () => sign(claims({ auth_time: NOW + 120 })), /auth_time/);
rejects('another project (aud)', () => sign(claims({ aud: 'someone-else' })), /aud/);
rejects('a wrong issuer', () => sign(claims({ iss: 'https://evil.example/demo-pdfnova' })), /iss/);
rejects('an empty sub', () => sign(claims({ sub: '' })), /sub/);
rejects('a forged signature', () => sign(claims(), { key: other.privateKey }), /signature/);
rejects('an unknown kid', () => sign(claims(), { kid: 'nope' }), /kid/);
rejects('alg none (emulator style unsigned token)', async () => `${enc({ alg: 'none', kid: 'k1' })}.${enc(claims())}.`, /alg/);
rejects('garbage', async () => 'not.a.jwt', /malformed/);
// A TokenError, not a DOMException: anything else escaped claimsOf and turned the AI caps off (audit SEC-1).
rejects('a signature that is not base64', async () => (await sign(claims())).replace(/[^.]+$/, 'A'), /malformed/);

test('tampered payload fails the signature', async () => {
  const t = await sign(claims());
  const [h, , s] = t.split('.');
  await assert.rejects(verify(`${h}.${enc(claims({ sub: 'admin' }))}.${s}`), /signature/);
});

test('unknown kid forces at most one refetch per minute', async () => {
  const t = await sign(claims(), { kid: 'rotated' });
  await assert.rejects(verify(t));
  await assert.rejects(verify(t));
  assert.equal(fetches, 2); // initial + one forced refetch; second call is rate-limited
});

test('missing project id is refused', async () => {
  await assert.rejects(verifyFirebaseIdToken(await sign(claims()), '', { fetcher, nowS: NOW }), /FIREBASE_PROJECT_ID/);
});
