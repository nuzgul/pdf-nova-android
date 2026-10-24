// node --test test/account.test.ts — account routes against a real SQLite (node:sqlite) standing in for D1,
// with Google's JWKS endpoint stubbed by a locally generated RSA key.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { DatabaseSync } from 'node:sqlite';
import { handleAccount, proOf } from '../src/account.ts';
import { resetJwksCache, SECURETOKEN_JWKS_URL } from '../src/firebase_auth.ts';

const PROJECT = 'demo-pdfnova';
const alg = { name: 'RSASSA-PKCS1-v1_5', modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: 'SHA-256' };
const kp = await crypto.subtle.generateKey(alg, true, ['sign', 'verify']);
const jwk = { ...(await crypto.subtle.exportKey('jwk', kp.publicKey)), kid: 'k1' };

const realFetch = globalThis.fetch;
globalThis.fetch = (async (input: RequestInfo | URL, init?: RequestInit) => {
  if (String(input) === SECURETOKEN_JWKS_URL) return new Response(JSON.stringify({ keys: [jwk] }), { headers: { 'cache-control': 'max-age=3600' } });
  return realFetch(input, init);
}) as typeof fetch;
resetJwksCache();

const b64url = (b: Uint8Array) => Buffer.from(b).toString('base64url');
const enc = (o: unknown) => b64url(new TextEncoder().encode(JSON.stringify(o)));
async function idToken(uid: string, signedInSecondsAgo = 0) {
  const now = Math.floor(Date.now() / 1000);
  const authTime = now - signedInSecondsAgo;
  const h = enc({ alg: 'RS256', kid: 'k1' });
  const p = enc({ iss: `https://securetoken.google.com/${PROJECT}`, aud: PROJECT, sub: uid, iat: now, auth_time: authTime, exp: now + 3600, email: `${uid}@example.com`, email_verified: true, firebase: { sign_in_provider: 'password' } });
  const s = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', kp.privateKey, new TextEncoder().encode(`${h}.${p}`));
  return `${h}.${p}.${b64url(new Uint8Array(s))}`;
}

// Minimal D1 facade over node:sqlite.
function d1() {
  const db = new DatabaseSync(':memory:');
  db.exec(readFileSync(new URL('../vault_schema.sql', import.meta.url), 'utf8')); // same D1 database
  db.exec(readFileSync(new URL('../account_schema.sql', import.meta.url), 'utf8'));
  db.exec(readFileSync(new URL('../rewards_schema.sql', import.meta.url), 'utf8'));
  const prep = (sql: string) => ({
    bind: (...args: unknown[]) => ({
      first: async () => db.prepare(sql).get(...(args as never[])) ?? null,
      run: async () => db.prepare(sql).run(...(args as never[])),
    }),
  });
  return { prepare: prep, batch: async (list: { run: () => Promise<unknown> }[]) => Promise.all(list.map((s) => s.run())) } as unknown as D1Database;
}

const env = { VAULT_DB: d1(), FIREBASE_PROJECT_ID: PROJECT };
async function call(method: string, path: string, uid: string | null, body?: unknown) {
  const headers: Record<string, string> = {};
  if (uid) headers.authorization = `Bearer ${await idToken(uid)}`;
  const res = (await handleAccount(new Request(`https://w${path}`, { method, headers, body: body === undefined ? undefined : JSON.stringify(body) }), env, path))!;
  return { status: res.status, body: (await res.json()) as Record<string, any> };
}

test('non-account paths fall through', async () => {
  assert.equal(await handleAccount(new Request('https://w/v1/vault/x'), env, '/v1/vault/x'), null);
});

test('missing or bad token -> 401', async () => {
  assert.equal((await call('GET', '/v1/account/me', null)).status, 401);
  const res = await handleAccount(new Request('https://w/v1/account/me', { headers: { authorization: 'Bearer a.b.c' } }), env, '/v1/account/me');
  assert.equal(res!.status, 401);
});

test('unconfigured project -> 503', async () => {
  const res = await handleAccount(new Request('https://w/v1/account/me'), { VAULT_DB: env.VAULT_DB }, '/v1/account/me');
  assert.equal(res!.status, 503);
});

test('me reports profile and no entitlement', async () => {
  const r = await call('GET', '/v1/account/me', 'alice');
  assert.equal(r.status, 200);
  assert.equal(r.body.uid, 'alice');
  assert.equal(r.body.email, 'alice@example.com');
  assert.deepEqual(r.body.entitlement, { pro: false, status: 'none' });
});

test('unverified purchase is stored but grants nothing; token cannot move to another uid', async () => {
  const r = await call('POST', '/v1/account/entitlement', 'alice', { productId: 'pdf_nova_pro_yearly', purchaseToken: 'tok-1' });
  assert.equal(r.status, 200);
  assert.equal(r.body.entitlement.pro, false);
  assert.equal(r.body.entitlement.status, 'unverified');
  assert.equal((await call('POST', '/v1/account/entitlement', 'bob', { productId: 'pdf_nova_pro_yearly', purchaseToken: 'tok-1' })).status, 409);
  assert.equal((await call('POST', '/v1/account/entitlement', 'alice', { productId: '' })).status, 400);
});

test('prefs round trip, validation and size limit', async () => {
  assert.deepEqual((await call('GET', '/v1/account/prefs', 'carol')).body.prefs, {});
  assert.equal((await call('PUT', '/v1/account/prefs', 'carol', { prefs: { theme: 'dark', locale: 'fr' } })).status, 200);
  assert.deepEqual((await call('GET', '/v1/account/prefs', 'carol')).body.prefs, { theme: 'dark', locale: 'fr' });
  assert.equal((await call('PUT', '/v1/account/prefs', 'carol', { prefs: [1, 2] })).status, 400);
  assert.equal((await call('PUT', '/v1/account/prefs', 'carol', { prefs: { big: 'x'.repeat(17000) } })).status, 413);
  assert.deepEqual((await call('GET', '/v1/account/prefs', 'dave')).body.prefs, {}); // other users see nothing
});

test('DELETE me erases the rows, rewarded-ad rows included (audit SEC-5)', async () => {
  await call('PUT', '/v1/account/prefs', 'erin', { prefs: { a: 1 } });
  await call('POST', '/v1/account/entitlement', 'erin', { productId: 'pdf_nova_pro_yearly', purchaseToken: 'tok-erin' });
  const db = env.VAULT_DB;
  await db.prepare("INSERT INTO reward_intents (nonce, subject, user_id, kind, status, created_at, expires_at) VALUES ('n-erin', 'u:erin', 'x', 'ai', 'claimed', 1, 2)").bind().run();
  await db.prepare("INSERT INTO ai_unlocks (id, subject, uses_left, expires_at) VALUES ('ul-erin', 'u:erin', 1, 9)").bind().run();
  await db.prepare("INSERT INTO rate_limits (key, \"window\", count) VALUES ('ai:u:erin', 1, 1)").bind().run();
  assert.equal((await call('DELETE', '/v1/account/me', 'erin')).status, 200);
  assert.deepEqual((await call('GET', '/v1/account/prefs', 'erin')).body.prefs, {});
  assert.equal((await call('GET', '/v1/account/me', 'erin')).body.entitlement.status, 'none');
  for (const [table, col] of [['reward_intents', 'subject'], ['ai_unlocks', 'subject']]) {
    assert.equal(((await db.prepare(`SELECT COUNT(*) AS n FROM ${table} WHERE ${col} = 'u:erin'`).bind().first()) as { n: number }).n, 0, table);
  }
  assert.equal(((await db.prepare("SELECT COUNT(*) AS n FROM rate_limits WHERE key = 'ai:u:erin'").bind().first()) as { n: number }).n, 0);
});

test('only the Pro products can be linked', async () => {
  assert.equal((await call('POST', '/v1/account/entitlement', 'alice', { productId: 'coins_100', purchaseToken: 'tok-x' })).status, 400);
});

test('DELETE me needs a recent sign-in (re-authentication): an hour-old session is refused, nothing erased', async () => {
  await call('PUT', '/v1/account/prefs', 'frank', { prefs: { keep: true } });
  const old = await idToken('frank', 3600);
  const res = await handleAccount(new Request('https://w/v1/account/me', { method: 'DELETE', headers: { authorization: `Bearer ${old}` } }), env, '/v1/account/me');
  assert.equal(res!.status, 403);
  assert.equal(((await res!.json()) as { error: string }).error, 'recent_login_required');
  assert.deepEqual((await call('GET', '/v1/account/prefs', 'frank')).body.prefs, { keep: true });
  assert.equal((await call('DELETE', '/v1/account/me', 'frank')).status, 200, 'fresh sign-in → allowed');
});

test('unknown account route -> 404', async () => {
  assert.equal((await call('GET', '/v1/account/nope', 'alice')).status, 404);
});

test('Pro-only AI: the signed-in account counts only with a Play-verified, unexpired entitlement', async () => {
  const ai = async (uid: string) => proOf(new Request('https://w/v1/ai/study', { method: 'POST', headers: { authorization: `Bearer ${await idToken(uid)}` } }), env);
  const put = (uid: string, status: string, expiresAt: number | null) =>
    env.VAULT_DB.prepare('INSERT INTO account_entitlements (uid, product_id, purchase_token, status, expires_at, checked_at) VALUES (?1, ?2, ?3, ?4, ?5, ?6)').bind(uid, 'pdf_nova_pro_yearly', `t-${uid}`, status, expiresAt, Date.now()).run();
  await put('pro-user', 'verified', Date.now() + 86400e3);
  await put('lapsed-user', 'verified', Date.now() - 1000);
  await put('claimed-user', 'unverified', null);
  assert.equal(await ai('pro-user'), true);
  assert.equal(await ai('lapsed-user'), false, 'expired / refunded');
  assert.equal(await ai('claimed-user'), false, 'stored but never confirmed by Play');
  assert.equal(await ai('nobody'), false);
  assert.equal(await proOf(new Request('https://w/v1/ai/study', { method: 'POST', headers: { authorization: 'Bearer a.b.c' } }), env), false, 'forged token');
});
