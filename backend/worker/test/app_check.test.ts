// node --test test/app_check.test.ts — Firebase App Check tokens (src/app_check.ts) and the /v1 gate in src/index.ts.
import { test, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { verifyAppCheckToken, appCheck, APP_CHECK_JWKS_URL } from '../src/app_check.ts';
import { resetJwksCache, TokenError } from '../src/firebase_auth.ts';
import worker from '../src/index.ts';

const NUMBER = '123456789012';
const APP_ID = '1:123456789012:android:abc123';
const NOW = 1_800_000_000;
const alg = { name: 'RSASSA-PKCS1-v1_5', modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: 'SHA-256' };
const good = await crypto.subtle.generateKey(alg, true, ['sign', 'verify']);
const other = await crypto.subtle.generateKey(alg, true, ['sign', 'verify']);
const jwk = { ...(await crypto.subtle.exportKey('jwk', good.publicKey)), kid: 'ac1' };

// The App Check JWKS endpoint, as Google serves it (long max-age: the verifier caps it to 6 h).
let fetches = 0;
const realFetch = globalThis.fetch;
globalThis.fetch = (async (input: RequestInfo | URL, init?: RequestInit) => {
  if (String(input) === APP_CHECK_JWKS_URL) return fetches++, new Response(JSON.stringify({ keys: [jwk] }), { headers: { 'cache-control': 'public, max-age=86400' } });
  return realFetch(input, init);
}) as typeof fetch;

const b64url = (b: Uint8Array) => Buffer.from(b).toString('base64url');
const enc = (o: unknown) => b64url(new TextEncoder().encode(JSON.stringify(o)));

async function sign(over: Record<string, unknown> = {}, head: Record<string, unknown> = {}, key: CryptoKey = good.privateKey) {
  const h = enc({ alg: 'RS256', typ: 'JWT', kid: 'ac1', ...head });
  const b = enc({ iss: `https://firebaseappcheck.googleapis.com/${NUMBER}`, aud: [`projects/${NUMBER}`, 'projects/demo-pdfnova'], sub: APP_ID, iat: NOW - 10, exp: NOW + 3600, ...over });
  const sig = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', key, new TextEncoder().encode(`${h}.${b}`));
  return `${h}.${b}.${b64url(new Uint8Array(sig))}`;
}

beforeEach(() => {
  resetJwksCache();
  fetches = 0;
});

test('accepts a genuine token and returns the app id; keys cached (at most 6 h)', async () => {
  const t = await sign({ exp: NOW + 7 * 3600 });
  assert.equal(await verifyAppCheckToken(t, NUMBER, { nowS: NOW }), APP_ID);
  assert.equal(await verifyAppCheckToken(t, NUMBER, { nowS: NOW + 6 * 3600 - 1 }), APP_ID);
  assert.equal(fetches, 1);
  await verifyAppCheckToken(t, NUMBER, { nowS: NOW + 6 * 3600 + 1 });
  assert.equal(fetches, 2, 'refetched after 6 h although Google said 24 h');
});

test('refuses forged, foreign, expired and malformed tokens', async () => {
  const cases: [string, string][] = [
    [await sign({}, {}, other.privateKey), 'bad signature'],
    [await sign({ iss: 'https://firebaseappcheck.googleapis.com/999' }), 'bad iss'],
    [await sign({ aud: ['projects/999'] }), 'bad aud'],
    [await sign({ aud: `projects/${NUMBER}` }), ''], // a single string audience is still the project
    [await sign({ exp: NOW - 120 }), 'expired'],
    [await sign({ sub: '' }), 'bad sub'],
    [await sign({}, { alg: 'HS256' }), 'bad alg'],
    [await sign({}, { typ: 'JOSE' }), 'bad typ'],
    [await sign({}, { kid: 'nope' }), 'unknown kid'],
    ['a.b', 'malformed token'],
    ['@@.@@.@@', 'malformed token'],
  ];
  for (const [t, why] of cases) {
    if (!why) {
      assert.equal(await verifyAppCheckToken(t, NUMBER, { nowS: NOW }), APP_ID);
      continue;
    }
    await assert.rejects(verifyAppCheckToken(t, NUMBER, { nowS: NOW }), (e) => e instanceof TokenError && e.message === why, why);
  }
});

test('monitor mode logs the outcome and never refuses; enforce refuses missing / invalid; off without a project number', async () => {
  const req = (token?: string) => new Request('https://api.test/v1/ai/summarize', { method: 'POST', headers: token ? { 'x-firebase-appcheck': token } : {} });
  const monitor = { FIREBASE_PROJECT_NUMBER: NUMBER };
  const enforce = { FIREBASE_PROJECT_NUMBER: NUMBER, APP_CHECK_ENFORCE: 'true' };
  const t = await sign();
  assert.deepEqual(await appCheck(req(t), monitor, { nowS: NOW }), { outcome: 'ok', refuse: false });
  assert.deepEqual(await appCheck(req(), monitor), { outcome: 'missing', refuse: false });
  assert.deepEqual(await appCheck(req('x.y.z'), monitor), { outcome: 'invalid:malformed_token', refuse: false });
  assert.deepEqual(await appCheck(req(t), enforce, { nowS: NOW }), { outcome: 'ok', refuse: false });
  assert.deepEqual(await appCheck(req(), enforce), { outcome: 'missing', refuse: true });
  assert.deepEqual(await appCheck(req(await sign({ exp: NOW - 120 })), enforce, { nowS: NOW }), { outcome: 'invalid:expired', refuse: true });
  assert.deepEqual(await appCheck(req(), {}), { outcome: '', refuse: false });
  // App allowlist (SEC3-1): another app of the project (e.g. the QA build) is refused when enforced, logged otherwise.
  const only = (ids: string, e: Record<string, string>) => ({ ...e, APP_CHECK_APP_IDS: ids });
  assert.deepEqual(await appCheck(req(t), only(` 1:x:android:other , ${APP_ID}`, enforce), { nowS: NOW }), { outcome: 'ok', refuse: false });
  assert.deepEqual(await appCheck(req(t), only('1:x:android:other', enforce), { nowS: NOW }), { outcome: 'invalid:foreign_app', refuse: true });
  assert.deepEqual(await appCheck(req(t), only('1:x:android:other', monitor), { nowS: NOW }), { outcome: 'invalid:foreign_app', refuse: false });
});

test('the Worker gates every app route when enforced, but not /healthz or AdMob\'s SSV callback', async () => {
  const env = { FIREBASE_PROJECT_NUMBER: NUMBER, APP_CHECK_ENFORCE: 'true' } as never;
  const get = (path: string, headers: Record<string, string> = {}) => worker.fetch(new Request(`https://api.test${path}`, { headers }), env);
  const caps = await get('/v1/convert/capabilities');
  assert.equal(caps.status, 401);
  assert.deepEqual(await caps.json(), { error: 'app_check' });
  assert.equal((await get('/healthz')).status, 200);
  assert.notDeepEqual(await (await get('/v1/admob/ssv?ad_network=1')).json().catch(() => null), { error: 'app_check' });
  // A real token (exp far ahead: the Worker checks against the real clock).
  const live = await sign({ exp: Math.floor(Date.now() / 1000) + 3600 });
  assert.equal((await get('/v1/convert/capabilities', { 'x-firebase-appcheck': live })).status, 200);
  // Monitor mode (the deployed default): the same missing token goes through.
  assert.equal((await worker.fetch(new Request('https://api.test/v1/convert/capabilities'), { FIREBASE_PROJECT_NUMBER: NUMBER } as never)).status, 200);
});
