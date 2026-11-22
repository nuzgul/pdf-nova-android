// node --test test/vault.test.ts — Vault Sync routes bound to the PDF NOVA account, against a real SQLite
// (node:sqlite) standing in for D1, with Google's JWKS stubbed by a locally generated RSA key.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { DatabaseSync } from 'node:sqlite';
import { vault, purgeStaleChunks } from '../src/vault.ts';
import { handleAccount } from '../src/account.ts';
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
const claims = (uid: string) => {
  const now = Math.floor(Date.now() / 1000);
  return { iss: `https://securetoken.google.com/${PROJECT}`, aud: PROJECT, sub: uid, user_id: uid, iat: now, auth_time: now, exp: now + 3600, firebase: { sign_in_provider: 'password' } };
};
async function idToken(uid: string) {
  const h = enc({ alg: 'RS256', kid: 'k1' });
  const p = enc(claims(uid));
  const s = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', kp.privateKey, new TextEncoder().encode(`${h}.${p}`));
  return `${h}.${p}.${b64url(new Uint8Array(s))}`;
}
/** What the Firebase Auth emulator issues: unsigned. */
const emulatorToken = (uid: string) => `${enc({ alg: 'none', typ: 'JWT' })}.${enc(claims(uid))}.`;

// D1 facade over node:sqlite (prepare/bind/first/all/run, batch, RETURNING).
function d1() {
  const db = new DatabaseSync(':memory:');
  db.exec(readFileSync(new URL('../vault_schema.sql', import.meta.url), 'utf8'));
  db.exec(readFileSync(new URL('../account_schema.sql', import.meta.url), 'utf8'));
  db.exec(readFileSync(new URL('../rewards_schema.sql', import.meta.url), 'utf8')); // same D1: account deletion erases reward rows too
  const prep = (sql: string) => ({
    bind: (...args: unknown[]) => ({
      first: async () => db.prepare(sql).get(...(args as never[])) ?? null,
      all: async () => ({ results: db.prepare(sql).all(...(args as never[])) }),
      run: async () => ({ meta: { changes: Number(db.prepare(sql).run(...(args as never[])).changes) } }),
    }),
  });
  return { raw: db, d1: { prepare: prep, batch: async (list: { run: () => Promise<unknown> }[]) => { const out = []; for (const s of list) out.push(await s.run()); return out; } } as unknown as D1Database };
}

const store = d1();
const env = { VAULT_DB: store.d1, FIREBASE_PROJECT_ID: PROJECT };
const BASE = 'https://pdf-nova-api.example.workers.dev';

async function call(method: string, path: string, opts: { token?: string | null; uid?: string; device?: string; body?: unknown; bytes?: Uint8Array; base?: string; env?: Record<string, unknown> } = {}) {
  const headers: Record<string, string> = {};
  const token = opts.token !== undefined ? opts.token : opts.uid ? await idToken(opts.uid) : null;
  if (token) headers.authorization = `Bearer ${token}`;
  if (opts.device) headers['x-vault-token'] = opts.device;
  const url = new URL(`${opts.base ?? BASE}${path}`);
  const body = opts.bytes ?? (opts.body === undefined ? undefined : JSON.stringify(opts.body));
  const res = (await vault(new Request(url, { method, headers, body }), (opts.env ?? env) as never, url))!;
  const type = res.headers.get('content-type') ?? '';
  return { status: res.status, body: type.includes('json') ? ((await res.json()) as Record<string, any>) : new Uint8Array(await res.arrayBuffer()) } as { status: number; body: any };
}

const rnd = (n: number) => crypto.getRandomValues(new Uint8Array(n));
const authKey = (seed: number) => Buffer.from(new Uint8Array(32).fill(seed)).toString('base64');
let n = 0;
const vaultId = () => `vault${String(++n).padStart(8, '0')}`;

test('no account → 401, no Firebase project → 503, nothing created', async () => {
  const id = vaultId();
  assert.equal((await call('POST', '/v1/vault/create', { body: { vault_id: id, auth: authKey(1) } })).status, 401);
  assert.equal((await call('POST', '/v1/vault/create', { token: 'a.b.c', body: { vault_id: id, auth: authKey(1) } })).status, 401);
  assert.equal((await call('POST', '/v1/vault/create', { uid: 'alice', body: { vault_id: id, auth: authKey(1) }, env: { VAULT_DB: store.d1 } })).status, 503);
  assert.equal(store.raw.prepare('SELECT COUNT(*) AS n FROM vaults WHERE id = ?').get(id)!.n, 0);
});

test('create → owner; the device token alone is not enough; another account is refused even with the code', async () => {
  const id = vaultId();
  const c = await call('POST', '/v1/vault/create', { uid: 'alice', body: { vault_id: id, auth: authKey(2), device_name: 'Phone A' } });
  assert.equal(c.status, 200);
  const dev = c.body.token as string;
  assert.equal(store.raw.prepare('SELECT owner_uid FROM vaults WHERE id = ?').get(id)!.owner_uid, 'alice');
  assert.equal((await call('GET', '/v1/vault/status', { uid: 'alice', device: dev })).status, 200);
  assert.equal((await call('GET', '/v1/vault/status', { device: dev })).status, 401, 'signed out: no account token');
  assert.equal((await call('GET', '/v1/vault/status', { uid: 'bob', device: dev })).body.error, 'wrong_account');
  assert.equal((await call('POST', '/v1/vault/join', { uid: 'bob', body: { vault_id: id, auth: authKey(2) } })).body.error, 'wrong_account');
  assert.equal((await call('POST', '/v1/vault/join', { uid: 'alice', body: { vault_id: id, auth: authKey(9) } })).status, 403);
  const j = await call('POST', '/v1/vault/join', { uid: 'alice', body: { vault_id: id, auth: authKey(2), device_name: 'Phone B' } });
  assert.equal(j.status, 200);
  const devices = await call('GET', '/v1/vault/devices', { uid: 'alice', device: j.body.token });
  assert.deepEqual(devices.body.devices.map((d: any) => [d.name, d.current]), [['Phone A', false], ['Phone B', true]]);
  // A removes B: B's session is gone (device_revoked), A keeps working.
  assert.equal((await call('DELETE', `/v1/vault/devices/${j.body.device_id}`, { uid: 'alice', device: dev })).status, 200);
  assert.equal((await call('GET', '/v1/vault/status', { uid: 'alice', device: j.body.token })).body.error, 'device_revoked');
  assert.equal((await call('GET', '/v1/vault/status', { uid: 'alice', device: dev })).status, 200);
});

test('encrypted chunks: upload, commit, change feed, download; stale base version → 409', async () => {
  const id = vaultId();
  const dev = (await call('POST', '/v1/vault/create', { uid: 'carol', body: { vault_id: id, auth: authKey(3) } })).body.token;
  const chunk = rnd(5000);
  assert.equal((await call('PUT', '/v1/vault/items/item0001/uploads/upload001/chunks/0', { uid: 'carol', device: dev, bytes: chunk })).status, 204);
  const commit = await call('POST', '/v1/vault/items/item0001/commit', { uid: 'carol', device: dev, body: { base_version: 0, meta: 'sealed-meta', upload_id: 'upload001', chunks: 1 } });
  assert.equal(commit.status, 200);
  assert.equal(commit.body.version, 1);
  const feed = await call('GET', '/v1/vault/changes?since=0', { uid: 'carol', device: dev });
  assert.deepEqual(feed.body.items.map((i: any) => [i.id, i.version, i.size]), [['item0001', 1, 5000]]);
  const got = await call('GET', '/v1/vault/items/item0001/chunks/0', { uid: 'carol', device: dev });
  assert.deepEqual(Array.from(got.body as Uint8Array), Array.from(chunk));
  const stale = await call('POST', '/v1/vault/items/item0001/commit', { uid: 'carol', device: dev, body: { base_version: 0, meta: 'other' } });
  assert.equal(stale.status, 409);
  assert.equal((await call('GET', '/v1/vault/items/item0001/chunks/0', { uid: 'dave', device: dev })).status, 403, 'other account cannot read');
});

test('an account owns at most 3 vaults', async () => {
  for (let i = 0; i < 3; i++) assert.equal((await call('POST', '/v1/vault/create', { uid: 'erin', body: { vault_id: vaultId(), auth: authKey(4) } })).status, 200);
  assert.equal((await call('POST', '/v1/vault/create', { uid: 'erin', body: { vault_id: vaultId(), auth: authKey(4) } })).body.error, 'vault_limit');
});

test('a vault from before accounts is claimed by the first account, then refused to others', async () => {
  const id = vaultId();
  store.raw.prepare('INSERT INTO vaults (id, auth_hash, created_at, seq, bytes) VALUES (?, ?, 0, 0, 0)').run(id, Buffer.from(await crypto.subtle.digest('SHA-256', new Uint8Array(32).fill(5))).toString('base64'));
  assert.equal((await call('POST', '/v1/vault/join', { uid: 'frank', body: { vault_id: id, auth: authKey(5) } })).status, 200);
  assert.equal(store.raw.prepare('SELECT owner_uid FROM vaults WHERE id = ?').get(id)!.owner_uid, 'frank');
  assert.equal((await call('POST', '/v1/vault/join', { uid: 'grace', body: { vault_id: id, auth: authKey(5) } })).body.error, 'wrong_account');
});

test('deleting the account erases its vaults (devices, items, chunks) and nobody else’s', async () => {
  const mine = vaultId(), theirs = vaultId();
  const dev = (await call('POST', '/v1/vault/create', { uid: 'heidi', body: { vault_id: mine, auth: authKey(6) } })).body.token;
  await call('PUT', '/v1/vault/items/item0002/uploads/upload002/chunks/0', { uid: 'heidi', device: dev, bytes: rnd(100) });
  await call('POST', '/v1/vault/items/item0002/commit', { uid: 'heidi', device: dev, body: { base_version: 0, meta: 'm', upload_id: 'upload002', chunks: 1 } });
  await call('POST', '/v1/vault/create', { uid: 'ivan', body: { vault_id: theirs, auth: authKey(7) } });
  const del = await handleAccount(new Request(`${BASE}/v1/account/me`, { method: 'DELETE', headers: { authorization: `Bearer ${await idToken('heidi')}` } }), env, '/v1/account/me');
  assert.equal(del!.status, 200);
  const count = (table: string, col: string, id: string) => store.raw.prepare(`SELECT COUNT(*) AS n FROM ${table} WHERE ${col} = ?`).get(id)!.n;
  assert.deepEqual([count('vaults', 'id', mine), count('devices', 'vault_id', mine), count('items', 'vault_id', mine), count('chunks', 'vault_id', mine)], [0, 0, 0, 0]);
  assert.equal(count('vaults', 'id', theirs), 1);
  assert.equal((await call('GET', '/v1/vault/status', { uid: 'heidi', device: dev })).body.error, 'device_revoked');
});

test('Auth emulator tokens: only with FIREBASE_AUTH_EMULATOR_HOST AND a local address', async () => {
  const emuEnv = { ...env, FIREBASE_AUTH_EMULATOR_HOST: '127.0.0.1:9099' };
  const body = () => ({ vault_id: vaultId(), auth: authKey(8) });
  const t = emulatorToken('emu-user');
  assert.equal((await call('POST', '/v1/vault/create', { token: t, body: body(), base: 'http://127.0.0.1:8787', env: emuEnv })).status, 200);
  assert.equal((await call('POST', '/v1/vault/create', { token: t, body: body(), base: 'http://10.0.2.2:8787', env: emuEnv })).status, 200);
  assert.equal((await call('POST', '/v1/vault/create', { token: t, body: body(), base: 'http://127.0.0.1:8787' })).status, 401, 'var not set');
  assert.equal((await call('POST', '/v1/vault/create', { token: t, body: body(), env: emuEnv })).status, 401, 'public hostname');
  const forged = `${enc({ alg: 'none' })}.${enc({ ...claims('x'), aud: 'other-project' })}.`;
  assert.equal((await call('POST', '/v1/vault/create', { token: forged, body: body(), base: 'http://127.0.0.1:8787', env: emuEnv })).status, 401, 'claims still checked');
});

test('staged uploads count against the vault quota; the database size limit stops uploads; stale uploads are purged (audit SEC-2)', async () => {
  const id = vaultId();
  const dev = (await call('POST', '/v1/vault/create', { uid: 'quota', body: { vault_id: id, auth: authKey(6) } })).body.token;
  const small = { ...env, VAULT_MAX_BYTES: '10000' };
  const put = (upload: string, e: Record<string, unknown> = small) => call('PUT', `/v1/vault/items/item0009/uploads/${upload}/chunks/0`, { uid: 'quota', device: dev, bytes: rnd(4000), env: e });
  assert.equal((await put('upload0a1')).status, 204);
  assert.equal((await put('upload0b2')).status, 204);
  const full = await put('upload0c3');
  assert.equal(full.status, 413, 'never-committed uploads used to be free: 3 × 4000 > 10000');
  assert.equal(full.body.error, 'vault full');
  // The whole D1 near its limit (D1 reports size_after on every query): no new chunk, whatever the vault quota.
  const near = { ...env, VAULT_DB_MAX_BYTES: '1000000', VAULT_DB: { ...store.d1, prepare: (sql: string) => {
    const st = store.d1.prepare(sql);
    return { bind: (...a: unknown[]) => { const b = st.bind(...a); return { ...b, all: async () => ({ ...(await b.all()), meta: { size_after: 999_000 } }) }; } };
  } } };
  const refused = await put('upload0d4', near);
  assert.equal(refused.status, 413);
  assert.equal(refused.body.error, 'storage full');
  // A day later the never-committed chunks are gone; committed content stays.
  assert.equal((await call('PUT', '/v1/vault/items/item0010/uploads/upload0e5/chunks/0', { uid: 'quota', device: dev, bytes: rnd(100) })).status, 204);
  assert.equal((await call('POST', '/v1/vault/items/item0010/commit', { uid: 'quota', device: dev, body: { base_version: 0, meta: 'm', upload_id: 'upload0e5', chunks: 1 } })).status, 200);
  await purgeStaleChunks(store.d1, Date.now() + 25 * 3600_000);
  const left = store.raw.prepare('SELECT upload_id FROM chunks WHERE vault_id = ? ORDER BY upload_id').all(id).map((r: any) => r.upload_id);
  assert.deepEqual(left, ['upload0e5']);
});

test('an upload refused as "vault full" frees its staged chunks: a smaller document fits at once (audit 2026-11-21)', async () => {
  const id = vaultId();
  const dev = (await call('POST', '/v1/vault/create', { uid: 'quota2', body: { vault_id: id, auth: authKey(7) } })).body.token;
  const small = { ...env, VAULT_MAX_BYTES: '10000' };
  const put = (item: string, upload: string, idx: number, n: number) => call('PUT', `/v1/vault/items/${item}/uploads/${upload}/chunks/${idx}`, { uid: 'quota2', device: dev, bytes: rnd(n), env: small });
  assert.equal((await put('item0031', 'upload3a1', 0, 4000)).status, 204);
  assert.equal((await put('item0031', 'upload3a1', 1, 4000)).status, 204);
  assert.equal((await put('item0031', 'upload3a1', 2, 4000)).status, 413, 'the big document does not fit');
  assert.equal((await put('item0032', 'upload3b2', 0, 3000)).status, 204, 'its staged chunks no longer count');
});

test('an account\'s vaults share one byte cap; other accounts are unaffected (audit SEC2-2)', async () => {
  const mk = async (uid: string, seed: number) => {
    const id = vaultId();
    const dev = (await call('POST', '/v1/vault/create', { uid, body: { vault_id: id, auth: authKey(seed) } })).body.token;
    return dev as string;
  };
  const capped = { ...env, VAULT_MAX_BYTES: '10000', ACCOUNT_VAULT_MAX_BYTES: '6000' };
  const put = (uid: string, dev: string, upload: string) => call('PUT', `/v1/vault/items/item0020/uploads/${upload}/chunks/0`, { uid, device: dev, bytes: rnd(4000), env: capped });
  const a1 = await mk('capA', 11), a2 = await mk('capA', 12), b1 = await mk('capB', 13);
  assert.equal((await put('capA', a1, 'upload1a1')).status, 204);
  const over = await put('capA', a2, 'upload2a2'); // 2nd vault: under its own 10000 quota, over the account's 6000
  assert.equal(over.status, 413);
  assert.equal(over.body.error, 'vault full');
  assert.equal((await put('capB', b1, 'upload3b3')).status, 204);
});
