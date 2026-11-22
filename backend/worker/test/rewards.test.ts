// node --test test/rewards.test.ts — rewarded-ad SSV (docs/ads/SSV_PROTOCOL.md) against a real SQLite (node:sqlite)
// standing in for D1. AdMob's verifier keys are stubbed with locally generated P-256 keys; callbacks are signed the
// way AdMob signs them (DER ECDSA SHA-256 over the query up to "&signature=", web-safe base64), since Google
// publishes no test vector. Firebase's JWKS is stubbed with a local RSA key.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { DatabaseSync } from 'node:sqlite';
import { generateKeyPairSync, sign, type KeyObject } from 'node:crypto';
import { handleRewards, resetAdmobKeyCache, admobUserId, derToP1363, purgeRewardRows, ADMOB_KEYS_URL } from '../src/rewards.ts';
import { resetJwksCache, SECURETOKEN_JWKS_URL } from '../src/firebase_auth.ts';
import worker from '../src/index.ts';

const PROJECT = 'demo-pdfnova';
const SECRET = 'test-guest-secret';
const DOCS_UNIT = '8866381352';
const AI_UNIT = '5048049137';

// ---------------------------------------------------------------- Firebase ID tokens
const rsa = await crypto.subtle.generateKey({ name: 'RSASSA-PKCS1-v1_5', modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: 'SHA-256' }, true, ['sign', 'verify']);
const jwk = { ...(await crypto.subtle.exportKey('jwk', rsa.publicKey)), kid: 'k1' };
const b64url = (b: Uint8Array) => Buffer.from(b).toString('base64url');
const enc = (o: unknown) => b64url(new TextEncoder().encode(JSON.stringify(o)));
async function idToken(uid: string) {
  const now = Math.floor(Date.now() / 1000);
  const h = enc({ alg: 'RS256', kid: 'k1' });
  const p = enc({ iss: `https://securetoken.google.com/${PROJECT}`, aud: PROJECT, sub: uid, iat: now, auth_time: now, exp: now + 3600, firebase: { sign_in_provider: 'password' } });
  const s = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', rsa.privateKey, new TextEncoder().encode(`${h}.${p}`));
  return `${h}.${p}.${b64url(new Uint8Array(s))}`;
}

// ---------------------------------------------------------------- AdMob verifier keys (stub of verifier-keys.json)
const ec = () => generateKeyPairSync('ec', { namedCurve: 'prime256v1' });
const k1 = ec();
const k2 = ec();
const published = (id: number, k: { publicKey: KeyObject }) => ({ keyId: id, pem: k.publicKey.export({ type: 'spki', format: 'pem' }), base64: k.publicKey.export({ type: 'spki', format: 'der' }).toString('base64') });
let servedKeys = [published(1, k1)];
let keyFetches = 0;

const realFetch = globalThis.fetch;
globalThis.fetch = (async (input: RequestInfo | URL, init?: RequestInit) => {
  if (String(input) === SECURETOKEN_JWKS_URL) return new Response(JSON.stringify({ keys: [jwk] }), { headers: { 'cache-control': 'max-age=3600' } });
  if (String(input) === ADMOB_KEYS_URL) return keyFetches++, new Response(JSON.stringify({ keys: servedKeys }));
  if (/adobe/.test(String(input))) return new Response('{}', { status: 503 }); // conversion engine: never the real one
  return realFetch(input, init);
}) as typeof fetch;
resetJwksCache();

// ---------------------------------------------------------------- D1 facade over node:sqlite
const raw = new DatabaseSync(':memory:');
for (const f of ['vault_schema.sql', 'account_schema.sql', 'rewards_schema.sql']) raw.exec(readFileSync(new URL(`../${f}`, import.meta.url), 'utf8'));
const prep = (sql: string) => ({
  bind: (...args: unknown[]) => ({
    first: async () => raw.prepare(sql).get(...(args as never[])) ?? null,
    all: async () => ({ results: raw.prepare(sql).all(...(args as never[])) }),
    run: async () => ({ meta: { changes: Number(raw.prepare(sql).run(...(args as never[])).changes) } }),
  }),
});
const VAULT_DB = { prepare: prep, batch: async (l: { run: () => Promise<unknown> }[]) => { const o = []; for (const s of l) o.push(await s.run()); return o; } } as unknown as D1Database;
const env = {
  VAULT_DB,
  FIREBASE_PROJECT_ID: PROJECT,
  GUEST_TOKEN_SECRET: SECRET,
  ADMOB_REWARDED_UNITS: JSON.stringify({ [DOCS_UNIT]: 'documents', [AI_UNIT]: 'ai' }),
  ADMOB_REWARDS: JSON.stringify({ documents: { item: 'documents', amount: 3 }, ai: { item: 'ai_step', amount: 1 } }),
  REQUIRE_AI_UNLOCK: 'false',
};
const txn = (id: string) => raw.prepare('SELECT * FROM ad_reward_transactions WHERE transaction_id = ?').get(id) as Record<string, any> | undefined;

// ---------------------------------------------------------------- helpers
const BASE = 'https://pdf-nova-api.example.workers.dev';
type Auth = { uid: string } | { guest: string } | null;
async function call(path: string, auth: Auth, body?: unknown, headers: Record<string, string> = {}, e: Record<string, unknown> = env) {
  if (auth && 'uid' in auth) headers.authorization = `Bearer ${await idToken(auth.uid)}`;
  if (auth && 'guest' in auth) headers.authorization = `Guest ${auth.guest}`;
  const url = new URL(BASE + path);
  const res = (await handleRewards(new Request(url, { method: 'POST', headers, body: body === undefined ? undefined : JSON.stringify(body) }), e, url))!;
  return { status: res.status, body: (await res.json()) as Record<string, any> };
}
async function intent(auth: Auth, kind: 'documents' | 'ai') {
  const r = await call('/v1/rewards/intent', auth, { kind });
  assert.equal(r.status, 200, JSON.stringify(r.body));
  return r.body as { nonce: string; userId: string; expiresAt: number };
}
const claim = (auth: Auth, nonce: string) => call('/v1/rewards/claim', auth, { nonce }).then((r) => r.body);

let seq = 0;
/** AdMob's callback: parameters in alphabetical order, then signature and key_id last. */
function callbackUrl(o: { unit?: string; nonce?: string; userId?: string; item?: string; amount?: number; tid?: string; ts?: number; key?: { privateKey: KeyObject }; keyId?: string | number; tamper?: (q: string) => string }) {
  const params: [string, string | undefined][] = [
    ['ad_network', '5450213213286189855'],
    ['ad_unit', o.unit ?? DOCS_UNIT],
    ['custom_data', o.nonce],
    ['reward_amount', String(o.amount ?? 3)],
    ['reward_item', o.item ?? 'documents'],
    ['timestamp', String(o.ts ?? Date.now())],
    ['transaction_id', o.tid ?? `${(++seq).toString(16).padStart(8, '0')}c0ffee${Date.now().toString(16)}`],
    ['user_id', o.userId],
  ];
  const message = params.filter(([, v]) => v !== undefined).map(([k, v]) => `${k}=${encodeURIComponent(v!)}`).join('&');
  const sig = sign('sha256', Buffer.from(message), (o.key ?? k1).privateKey).toString('base64url'); // DER, web-safe
  const q = `${message}&signature=${sig}&key_id=${o.keyId ?? 1}`;
  return `${BASE}/v1/admob/ssv?${o.tamper ? o.tamper(q) : q}`;
}
async function callback(url: string) {
  const res = (await handleRewards(new Request(url), env, new URL(url)))!;
  return { status: res.status, body: (await res.json()) as Record<string, any> };
}
const tidOf = (url: string) => new URL(url).searchParams.get('transaction_id')!;
let ip = 0;
async function guest() {
  const r = await call('/v1/rewards/guest', null, undefined, { 'cf-connecting-ip': `10.0.0.${++ip}` });
  assert.equal(r.status, 200);
  return r.body.guestToken as string;
}

// ---------------------------------------------------------------- tests

test('DER -> P1363 conversion handles the leading-zero and short-integer forms', () => {
  const r = new Uint8Array(33).fill(0x80);
  r[0] = 0;
  const s = new Uint8Array(31).fill(1);
  const der = new Uint8Array([0x30, 2 + 33 + 2 + 31, 0x02, 33, ...r, 0x02, 31, ...s]);
  const out = derToP1363(der)!;
  assert.deepEqual(out.subarray(0, 32), r.subarray(1));
  assert.equal(out[32], 0);
  assert.deepEqual(out.subarray(33), s);
  assert.equal(derToP1363(der.subarray(0, der.length - 1)), null, 'truncated');
  assert.equal(derToP1363(new Uint8Array(64)), null, 'raw r||s is not DER');
});

test('valid SSV -> verified; the claim grants 3 documents once; a retry replays that grant', async () => {
  const g = { guest: await guest() };
  const it = await intent(g, 'documents');
  assert.match(it.nonce, /^[A-Za-z0-9_-]{22}$/);
  assert.equal(it.userId, await admobUserId(SECRET, `g:${JSON.parse(Buffer.from(g.guest.split('.')[0], 'base64url').toString()).g}`));
  assert.deepEqual(await claim(g, it.nonce), { status: 'pending' }, 'claim before the callback');
  const url = callbackUrl({ nonce: it.nonce, userId: it.userId });
  const r = await callback(url);
  assert.equal(r.status, 200);
  assert.equal(r.body.status, 'verified');
  assert.equal(txn(tidOf(url))!.status, 'verified');
  assert.deepEqual(await claim(g, it.nonce), { status: 'granted', kind: 'documents', credits: 3 });
  assert.deepEqual(await claim(g, it.nonce), { status: 'granted', kind: 'documents', credits: 3 }, 'a retry replays the grant');
});

test('a lost claim answer is replayed to the same subject only, never granted twice', async () => {
  const me = { uid: 'replayer' }, other = { uid: 'other-replayer' };
  const docs = await intent(me, 'documents');
  assert.equal((await callback(callbackUrl({ nonce: docs.nonce, userId: docs.userId }))).body.status, 'verified');
  const first = await claim(me, docs.nonce);
  assert.deepEqual(first, { status: 'granted', kind: 'documents', credits: 3 });
  assert.deepEqual(await claim(me, docs.nonce), first, 'same subject: the original grant again');
  assert.deepEqual(await claim(other, docs.nonce), { status: 'rejected' }, 'another subject gets nothing');
  const st = (n: string) => (raw.prepare('SELECT status FROM reward_intents WHERE nonce = ?').get(n) as { status: string }).status;
  assert.equal(st(docs.nonce), 'claimed');

  const ai = async () => {
    const it = await intent(me, 'ai');
    assert.equal((await callback(callbackUrl({ nonce: it.nonce, userId: it.userId, unit: AI_UNIT, item: 'ai_step', amount: 1 }))).body.status, 'verified');
    return it.nonce;
  };
  const progress = () => (raw.prepare("SELECT steps FROM ai_progress WHERE subject = 'u:replayer'").get() as { steps: number }).steps;
  const unlocks = () => (raw.prepare("SELECT COUNT(*) AS n FROM ai_unlocks WHERE subject = 'u:replayer'").get() as { n: number }).n;
  const a1 = await ai();
  const g1 = await claim(me, a1);
  assert.deepEqual(g1, { status: 'granted', kind: 'ai', step: 1, unlocked: false });
  assert.deepEqual(await claim(me, a1), g1);
  assert.equal(progress(), 1, 'a replay is not a second AI step');
  const a2 = await ai();
  const g2 = await claim(me, a2);
  assert.deepEqual(g2, { status: 'granted', kind: 'ai', step: 2, unlocked: true });
  assert.deepEqual(await claim(me, a2), g2);
  assert.deepEqual(await claim(me, a1), g1, 'an older claim still replays its own grant');
  assert.deepEqual(await claim(other, a2), { status: 'rejected' });
  assert.equal(unlocks(), 1, 'one unlock, however often it is replayed');
  assert.equal(progress(), 0);
});

test('signed-in users are their own subject; another user cannot claim their nonce', async () => {
  const it = await intent({ uid: 'alice' }, 'documents');
  assert.notEqual(it.userId, (await intent({ uid: 'bob' }, 'documents')).userId);
  assert.ok(!it.userId.includes('alice'));
  assert.equal((await callback(callbackUrl({ nonce: it.nonce, userId: it.userId }))).body.status, 'verified');
  assert.deepEqual(await claim({ uid: 'bob' }, it.nonce), { status: 'rejected' }, 'bob cannot take alice’s reward');
  assert.equal((await claim({ uid: 'alice' }, it.nonce)).status, 'granted');
});

test('duplicate transaction_id -> 200 but no second grant', async () => {
  const g = { guest: await guest() };
  const a = await intent(g, 'documents');
  const url = callbackUrl({ nonce: a.nonce, userId: a.userId });
  assert.equal((await callback(url)).body.status, 'verified');
  const again = await callback(url); // AdMob retry
  assert.equal(again.status, 200);
  assert.equal(again.body.status, 'duplicate');
  // Same transaction replayed onto a fresh intent: still nothing.
  const b = await intent(g, 'documents');
  const replay = await callback(callbackUrl({ nonce: b.nonce, userId: b.userId, tid: tidOf(url) }));
  assert.equal(replay.body.status, 'duplicate');
  assert.equal((await claim(g, a.nonce)).status, 'granted');
  assert.deepEqual(await claim(g, b.nonce), { status: 'pending' });
  assert.equal(txn(tidOf(url))!.nonce, a.nonce);
});

test('invalid / missing signature -> 403 and nothing stored', async () => {
  const g = { guest: await guest() };
  const it = await intent(g, 'documents');
  const cases = [
    callbackUrl({ nonce: it.nonce, userId: it.userId, tid: 'bad1', tamper: (q) => q.replace('reward_amount=3', 'reward_amount=30') }),
    callbackUrl({ nonce: it.nonce, userId: it.userId, tid: 'bad2', key: k2 }), // signed with a key that is not key 1
    callbackUrl({ nonce: it.nonce, userId: it.userId, tid: 'bad3', tamper: (q) => q.replace(/&signature=[^&]*/, '&signature=AAAA') }),
    callbackUrl({ nonce: it.nonce, userId: it.userId, tid: 'bad4', tamper: (q) => q.replace(/&signature=[^&]*/, '') }),
    callbackUrl({ nonce: it.nonce, userId: it.userId, tid: 'bad5', tamper: (q) => q.replace(/&key_id=.*/, '') }),
  ];
  for (const url of cases) {
    const r = await callback(url);
    assert.equal(r.status, 403, url);
    assert.equal(txn(tidOf(url)), undefined);
  }
  assert.equal((await callback(`${BASE}/v1/admob/ssv`)).status, 403);
  assert.deepEqual(await claim(g, it.nonce), { status: 'pending' });
});

test('unknown key_id -> verifier keys refetched once; still unknown -> 403', async () => {
  resetAdmobKeyCache();
  servedKeys = [published(1, k1)];
  const g = { guest: await guest() };
  const a = await intent(g, 'documents');
  assert.equal((await callback(callbackUrl({ nonce: a.nonce, userId: a.userId }))).body.status, 'verified');
  const before = keyFetches;
  servedKeys = [published(1, k1), published(2, k2)]; // Google rotated in key 2
  const b = await intent(g, 'documents');
  const r = await callback(callbackUrl({ nonce: b.nonce, userId: b.userId, key: k2, keyId: 2 }));
  assert.equal(r.body.status, 'verified');
  assert.equal(keyFetches, before + 1);
  const c = await intent(g, 'documents');
  assert.equal((await callback(callbackUrl({ nonce: c.nonce, userId: c.userId, key: k2, keyId: 999 }))).status, 403);
  assert.equal(keyFetches, before + 1, 'junk key ids cannot force a fetch per request');
});

test('wrong ad unit -> rejected', async () => {
  const g = { guest: await guest() };
  const it = await intent(g, 'documents');
  const url = callbackUrl({ nonce: it.nonce, userId: it.userId, unit: '1234567890' });
  const r = await callback(url);
  assert.equal(r.status, 200);
  assert.equal(r.body.status, 'rejected');
  assert.equal(txn(tidOf(url))!.reason, 'unknown_ad_unit');
  assert.deepEqual(await claim(g, it.nonce), { status: 'rejected' });
});

test('the AI unit cannot pay a documents intent (kind mismatch)', async () => {
  const g = { guest: await guest() };
  const it = await intent(g, 'documents');
  const r = await callback(callbackUrl({ nonce: it.nonce, userId: it.userId, unit: `ca-app-pub-1/${AI_UNIT}`, item: 'ai_step', amount: 1 }));
  assert.equal(r.body.status, 'rejected');
  assert.deepEqual(await claim(g, it.nonce), { status: 'rejected' });
});

test('wrong reward item or amount -> rejected', async () => {
  const g = { guest: await guest() };
  for (const bad of [{ item: 'coins' }, { amount: 30 }]) {
    const it = await intent(g, 'documents');
    const url = callbackUrl({ nonce: it.nonce, userId: it.userId, ...bad });
    assert.equal((await callback(url)).body.status, 'rejected');
    assert.equal(txn(tidOf(url))!.reason, 'reward_mismatch');
    assert.deepEqual(await claim(g, it.nonce), { status: 'rejected' });
  }
});

test('timestamp far in the future -> rejected', async () => {
  const g = { guest: await guest() };
  const it = await intent(g, 'documents');
  const url = callbackUrl({ nonce: it.nonce, userId: it.userId, ts: Date.now() + 11 * 60_000 });
  assert.equal((await callback(url)).body.status, 'rejected');
  assert.equal(txn(tidOf(url))!.reason, 'future_timestamp');
});

test('expired nonce -> rejected; another user’s nonce -> rejected without touching that user’s intent', async () => {
  const g = { guest: await guest() };
  const old = await intent(g, 'documents');
  raw.prepare('UPDATE reward_intents SET expires_at = ? WHERE nonce = ?').run(Date.now() - 1, old.nonce);
  const url = callbackUrl({ nonce: old.nonce, userId: old.userId });
  assert.equal((await callback(url)).body.status, 'rejected');
  assert.equal(txn(tidOf(url))!.reason, 'intent_mismatch');
  assert.deepEqual(await claim(g, old.nonce), { status: 'rejected' });

  const victim = await intent({ uid: 'victim' }, 'documents');
  const thief = await intent({ uid: 'thief' }, 'documents');
  const r = await callback(callbackUrl({ nonce: victim.nonce, userId: thief.userId }));
  assert.equal(r.body.status, 'rejected');
  assert.deepEqual(await claim({ uid: 'victim' }, victim.nonce), { status: 'pending' });
  assert.deepEqual(await claim({ uid: 'thief' }, victim.nonce), { status: 'rejected' });
  // An expired intent that never got its callback is reported rejected by the claim.
  const late = await intent({ uid: 'victim' }, 'documents');
  raw.prepare('UPDATE reward_intents SET expires_at = ? WHERE nonce = ?').run(Date.now() - 1, late.nonce);
  assert.deepEqual(await claim({ uid: 'victim' }, late.nonce), { status: 'rejected' });
});

test('AdMob console test callback (valid signature, no custom_data / user_id) -> 200 stored as test', async () => {
  const url = callbackUrl({ unit: '1234567890', item: 'Reward', amount: 1 });
  const r = await callback(url);
  assert.equal(r.status, 200);
  assert.equal(txn(tidOf(url))!.status, 'test');
});

test('guest tokens: tampered / foreign / malformed -> 401; missing secret -> 503', async () => {
  const t = await guest();
  const [body, sig] = t.split('.');
  const forged = Buffer.from(JSON.stringify({ g: 'AAAAAAAAAAAAAAAAAAAAAA', iat: 1 })).toString('base64url');
  for (const bad of [`${forged}.${sig}`, `${body}.${sig.slice(0, -2)}AA`, `${body}`, `${body}.${sig}.x`, 'garbage']) {
    assert.equal((await call('/v1/rewards/intent', { guest: bad }, { kind: 'documents' })).status, 401, bad);
  }
  assert.equal((await call('/v1/rewards/intent', { guest: t }, { kind: 'documents' }, {}, { ...env, GUEST_TOKEN_SECRET: 'other' })).status, 401, 'signed with another secret');
  assert.equal((await call('/v1/rewards/intent', null, { kind: 'documents' })).status, 401);
  assert.equal((await call('/v1/rewards/intent', { guest: t }, { kind: 'coins' })).status, 400);
  assert.equal((await call('/v1/rewards/guest', null, undefined, {}, { ...env, GUEST_TOKEN_SECRET: undefined })).status, 503);
});

test('rate limits: 60 guest tokens per hour per IP (carrier NAT), 30 intents per hour per subject', async () => {
  const h = { 'cf-connecting-ip': '192.0.2.77' };
  for (let i = 0; i < 60; i++) assert.equal((await call('/v1/rewards/guest', null, undefined, { ...h })).status, 200);
  assert.equal((await call('/v1/rewards/guest', null, undefined, { ...h })).status, 429);
  assert.equal((await call('/v1/rewards/guest', null, undefined, { 'cf-connecting-ip': '192.0.2.78' })).status, 200, 'other IP unaffected');
  const g = { guest: await guest() };
  for (let i = 0; i < 30; i++) assert.equal((await call('/v1/rewards/intent', g, { kind: 'ai' })).status, 200);
  assert.equal((await call('/v1/rewards/intent', g, { kind: 'ai' })).status, 429);
  assert.equal((await call('/v1/rewards/intent', { guest: await guest() }, { kind: 'ai' })).status, 200, 'other subject unaffected');
});

test('AI: two verified AI claims -> one unlock; /v1/ai consumes it only when enforcement is on', async () => {
  const g = { guest: await guest() };
  const step = async () => {
    const it = await intent(g, 'ai');
    assert.equal((await callback(callbackUrl({ nonce: it.nonce, userId: it.userId, unit: AI_UNIT, item: 'ai_step', amount: 1 }))).body.status, 'verified');
    return claim(g, it.nonce);
  };
  assert.deepEqual(await step(), { status: 'granted', kind: 'ai', step: 1, unlocked: false });
  assert.deepEqual(await step(), { status: 'granted', kind: 'ai', step: 2, unlocked: true });
  assert.deepEqual(await step(), { status: 'granted', kind: 'ai', step: 1, unlocked: false }, 'next pair starts over');

  let aiCalls = 0;
  let aiFails = false;
  const AI = { run: async () => { aiCalls++; if (aiFails) throw new Error('down'); return { response: '{"summary":"ok"}' }; } };
  const play = { PLAY_SERVICE_ACCOUNT_JSON: '{}', PLAY_PACKAGE_NAME: 'com.pdfnova.app' };
  const ai = (auth: string, e: Record<string, unknown>) =>
    worker.fetch(new Request(`${BASE}/v1/ai/summarize`, { method: 'POST', headers: { 'content-type': 'application/json', authorization: auth, 'cf-connecting-ip': '198.51.100.1' }, body: JSON.stringify({ chunks: ['x'] }) }), { ...env, AI, ...e } as never);
  const on = { REQUIRE_AI_UNLOCK: 'true', ...play };

  assert.equal((await ai(`Guest ${g.guest}`, { REQUIRE_AI_UNLOCK: 'true' })).status, 200, 'no Play credentials -> not enforced');
  assert.equal((await ai(`Guest ${g.guest}`, play)).status, 200, 'flag off -> not enforced');
  assert.equal(raw.prepare('SELECT uses_left FROM ai_unlocks WHERE subject LIKE ?').get('g:%')!.uses_left, 1, 'nothing consumed while off');

  aiFails = true;
  assert.equal((await ai(`Guest ${g.guest}`, on)).status, 502);
  aiFails = false;
  const calls = aiCalls;
  assert.equal((await ai(`Guest ${g.guest}`, on)).status, 200, 'unlock refunded after the failure, used now');
  assert.equal(aiCalls, calls + 1);
  assert.equal((await ai(`Guest ${g.guest}`, on)).status, 200, 'the same action (chunks, regenerate) rides the unlock for 10 min');
  assert.equal(raw.prepare('SELECT uses_left FROM ai_unlocks WHERE subject LIKE ?').get('g:%')!.uses_left, 0);
  raw.prepare("UPDATE ai_unlocks SET expires_at = 1 WHERE subject LIKE 'g:%'").run(); // the action's window is over
  const r = await ai(`Guest ${g.guest}`, on);
  assert.equal(r.status, 402, 'one action only');
  assert.equal(((await r.json()) as { error: string }).error, 'ai_unlock_required');
  assert.equal(aiCalls, calls + 2, 'the AI is not called without an unlock');
  assert.equal((await ai(`Guest ${await guest()}`, on)).status, 402, 'another guest has no unlock');
});

test('AI hourly caps: per user, then for the whole service; nothing is spent once over (launch roadmap)', async () => {
  const AI = { run: async () => ({ response: '{"summary":"ok"}' }) };
  const caps = { AI_HOURLY_PER_USER: '2', AI_HOURLY_GLOBAL: '5' };
  const ai = (auth: string | null, ip: string) =>
    worker.fetch(new Request(`${BASE}/v1/ai/summarize`, { method: 'POST', headers: { 'content-type': 'application/json', ...(auth ? { authorization: auth } : {}), 'cf-connecting-ip': ip }, body: JSON.stringify({ chunks: ['x'] }) }), { ...env, AI, ...caps } as never);
  raw.prepare("DELETE FROM rate_limits WHERE key LIKE 'ai:%'").run();
  const a = `Guest ${await guest()}`;
  assert.equal((await ai(a, '203.0.113.1')).status, 200);
  assert.equal((await ai(a, '203.0.113.2')).status, 200, 'the same guest from another IP still counts as one user');
  const over = await ai(a, '203.0.113.3');
  assert.equal(over.status, 429);
  assert.equal(((await over.json()) as { error: string }).error, 'ai_hourly_limit');
  assert.ok(Number(over.headers.get('retry-after')) > 0 && Number(over.headers.get('retry-after')) <= 3600);
  assert.equal((await ai(null, '203.0.113.9')).status, 200, 'no account: counted per IP');
  assert.equal((await ai(null, '203.0.113.9')).status, 200);
  assert.equal((await ai(null, '203.0.113.9')).status, 429, 'same IP over its cap');
  // global: 5 per hour, 4 counted so far (a×2, ip×2; refused requests do not reach the global counter)
  assert.equal((await ai(`Guest ${await guest()}`, '203.0.113.20')).status, 200);
  const busy = await ai(`Guest ${await guest()}`, '203.0.113.21');
  assert.equal(busy.status, 429);
  assert.equal(((await busy.json()) as { error: string }).error, 'ai_busy');
  raw.prepare("DELETE FROM rate_limits WHERE key LIKE 'ai:%'").run();
});

test('AI caps cannot be dodged: fresh guest tokens share one network cap, an unreadable token counts as anonymous (audit SEC-1, SEC-3)', async () => {
  const AI = { run: async () => ({ response: '{"summary":"ok"}' }) };
  const ai = (auth: string, ip: string, caps: Record<string, string>) =>
    worker.fetch(new Request(`${BASE}/v1/ai/summarize`, { method: 'POST', headers: { 'content-type': 'application/json', authorization: auth, 'cf-connecting-ip': ip }, body: JSON.stringify({ chunks: ['x'] }) }), { ...env, AI, ...caps } as never);
  raw.prepare("DELETE FROM rate_limits WHERE key LIKE 'ai:%'").run();
  const perNet = { AI_HOURLY_PER_USER: '5', AI_HOURLY_PER_IP: '2', AI_HOURLY_GLOBAL: '100' };
  assert.equal((await ai(`Guest ${await guest()}`, '2001:db8:7:7::1', perNet)).status, 200);
  assert.equal((await ai(`Guest ${await guest()}`, '2001:db8:7:7::2', perNet)).status, 200);
  assert.equal((await ai(`Guest ${await guest()}`, '2001:db8:7:7::3', perNet)).status, 429, 'a third fresh guest on the same /64');
  assert.equal((await ai(`Guest ${await guest()}`, '2001:db8:7:8::1', perNet)).status, 200, 'another network is unaffected');
  // A real kid and claims with a junk signature used to throw past the TokenError handling: caps skipped.
  const [h, pl] = (await idToken('forger')).split('.');
  const forged = `Bearer ${h}.${pl}.A`;
  const perUser = { AI_HOURLY_PER_USER: '1', AI_HOURLY_GLOBAL: '100' };
  assert.equal((await ai(forged, '198.51.100.7', perUser)).status, 200);
  assert.equal((await ai(forged, '198.51.100.7', perUser)).status, 429, 'counted under its network, not uncapped');
  raw.prepare("DELETE FROM rate_limits WHERE key LIKE 'ai:%'").run();
});

test('Pro on this device (Play purchase headers, no account token) has its own AI budget, not the anonymous IP one (audit 2026-11-21)', async () => {
  const AI = { run: async () => ({ response: '{"summary":"ok"}' }) };
  const caps = { AI_HOURLY_PER_USER: '1', AI_HOURLY_PER_IP: '10', AI_HOURLY_GLOBAL: '100' };
  const ai = (headers: Record<string, string>) =>
    worker.fetch(new Request(`${BASE}/v1/ai/summarize`, { method: 'POST', headers: { 'content-type': 'application/json', 'cf-connecting-ip': '192.0.2.77', ...headers }, body: JSON.stringify({ chunks: ['x'] }) }), { ...env, AI, ...caps } as never);
  raw.prepare("DELETE FROM rate_limits WHERE key LIKE 'ai:%'").run();
  assert.equal((await ai({})).status, 200, 'an anonymous caller on the NAT used the IP budget');
  assert.equal((await ai({ 'x-pdfnova-pro-product': 'pdf_nova_pro_yearly', 'x-pdfnova-pro-token': 'play-token-1' })).status, 200, 'the Pro user is not refused');
  assert.equal((await ai({ 'x-pdfnova-pro-product': 'pdf_nova_pro_yearly', 'x-pdfnova-pro-token': 'play-token-1' })).status, 429, 'its own budget still has a cap');
  raw.prepare("DELETE FROM rate_limits WHERE key LIKE 'ai:%'").run();
});

test('guest tokens expire after 30 days (audit SEC-6)', async () => {
  const body = Buffer.from(JSON.stringify({ g: 'BBBBBBBBBBBBBBBBBBBBBB', iat: Math.floor(Date.now() / 1000) - 31 * 24 * 3600 })).toString('base64url');
  const { createHmac } = await import('node:crypto');
  const old = `${body}.${createHmac('sha256', SECRET).update(body).digest('base64url')}`;
  assert.equal((await call('/v1/rewards/intent', { guest: old }, { kind: 'documents' })).status, 401);
  const fresh = Buffer.from(JSON.stringify({ g: 'BBBBBBBBBBBBBBBBBBBBBB', iat: Math.floor(Date.now() / 1000) })).toString('base64url');
  const ok = `${fresh}.${createHmac('sha256', SECRET).update(fresh).digest('base64url')}`;
  assert.equal((await call('/v1/rewards/intent', { guest: ok }, { kind: 'documents' })).status, 200, 'same id, fresh token: accepted');
});

test('daily purge drops finished intents, past rate-limit windows and spent unlocks, keeps live ones', async () => {
  const now = Date.now(), H = 3600_000;
  raw.prepare("INSERT INTO reward_intents (nonce, subject, user_id, kind, status, created_at, expires_at) VALUES ('old-n', 's', 'u', 'ai', 'claimed', 0, ?), ('live-n', 's', 'u', 'ai', 'pending', 0, ?)").run(now - 2 * 24 * H, now + H);
  raw.prepare(`INSERT INTO rate_limits (key, "window", count) VALUES ('old-k', ?, 1), ('live-k', ?, 1)`).run(Math.floor(now / H) - 30, Math.floor(now / H));
  raw.prepare("INSERT INTO ai_unlocks (id, subject, uses_left, expires_at) VALUES ('old-u', 's', 0, ?), ('live-u', 's', 1, ?)").run(now - 2 * 24 * H, now + H);
  await purgeRewardRows(VAULT_DB, now);
  assert.deepEqual(raw.prepare("SELECT nonce FROM reward_intents WHERE nonce IN ('old-n', 'live-n')").all().map((r: any) => r.nonce), ['live-n']);
  assert.deepEqual(raw.prepare("SELECT key FROM rate_limits WHERE key IN ('old-k', 'live-k')").all().map((r: any) => r.key), ['live-k']);
  assert.deepEqual(raw.prepare("SELECT id FROM ai_unlocks WHERE id IN ('old-u', 'live-u')").all().map((r: any) => r.id), ['live-u']);
});

test('/v1/convert: oversize content-length is refused before parsing; per-subject hourly and global monthly caps (audit SEC2-3)', async () => {
  const adobe = { ...env, ADOBE_CLIENT_ID: 'id', ADOBE_CLIENT_SECRET: 's', MAX_CONVERT_BYTES: '1000' };
  const upload = () => {
    const f = new FormData();
    f.append('files', new File([new Uint8Array(10)], 'a.docx'));
    return f;
  };
  const conv = (auth: string, e: Record<string, unknown>, headers: Record<string, string> = {}, body: BodyInit = 'not multipart') =>
    worker.fetch(new Request(`${BASE}/v1/convert?to=pdf`, { method: 'POST', headers: { ...(typeof body === 'string' ? { 'content-type': 'application/json' } : {}), authorization: auth, 'cf-connecting-ip': '203.0.113.50', ...headers }, body }), e as never);
  raw.prepare("DELETE FROM rate_limits WHERE key LIKE 'convert:%'").run();
  const a = `Guest ${await guest()}`;
  assert.equal((await conv(a, adobe, { 'content-length': '5000' })).status, 413, 'declared size over the max: no formData()');
  // Audit 2026-11-21: requests that can't be converted (no upload, wrong type) are refused before the budget; they
  // used to empty it.
  const cap = { ...adobe, CONVERT_HOURLY_PER_USER: '2' };
  for (let i = 0; i < 3; i++) assert.notEqual((await conv(a, cap)).status, 429);
  assert.equal(raw.prepare("SELECT COUNT(*) AS n FROM rate_limits WHERE key LIKE 'convert:%'").get()!.n, 0, 'junk is never charged');
  // Real uploads: 2 allowed per hour, the 3rd is 429 (the engine itself fails here: it is stubbed).
  for (let i = 0; i < 2; i++) assert.notEqual((await conv(a, cap, {}, upload())).status, 429);
  assert.equal((await conv(a, cap, {}, upload())).status, 429);
  // Global monthly budget.
  const b = `Guest ${await guest()}`;
  const month = { ...adobe, CONVERT_MONTHLY_MAX: '2' };
  const r = await conv(b, month, {}, upload());
  assert.equal(r.status === 429, true, 'the month row already counts the 2 uploads above');
  assert.equal(((await r.json()) as { error: string }).error, 'conversion quota reached');
});
