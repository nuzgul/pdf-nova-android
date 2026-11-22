// node --test test/play.test.ts — Play Developer API check with a stubbed Google (no real service account).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { verifyPlayPurchase } from '../src/play.ts';
import { proOf, freshEntitlement } from '../src/account.ts';
import { readFileSync } from 'node:fs';
import { DatabaseSync } from 'node:sqlite';

const kp = await crypto.subtle.generateKey({ name: 'RSASSA-PKCS1-v1_5', modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: 'SHA-256' }, true, ['sign', 'verify']);
const pkcs8 = Buffer.from(await crypto.subtle.exportKey('pkcs8', kp.privateKey)).toString('base64');
const SA = JSON.stringify({ client_email: 'play-verifier@demo.iam.gserviceaccount.com', private_key: `-----BEGIN PRIVATE KEY-----\n${pkcs8}\n-----END PRIVATE KEY-----\n` });

let play: (url: string) => Response;
let tokenCalls = 0;
globalThis.fetch = (async (input: RequestInfo | URL, init?: RequestInit) => {
  const url = String(input);
  if (url === 'https://oauth2.googleapis.com/token') {
    tokenCalls++;
    const form = new URLSearchParams(String(init!.body));
    assert.equal(form.get('grant_type'), 'urn:ietf:params:oauth:grant-type:jwt-bearer');
    const [h, p, s] = form.get('assertion')!.split('.');
    const ok = await crypto.subtle.verify('RSASSA-PKCS1-v1_5', kp.publicKey, Buffer.from(s, 'base64url'), new TextEncoder().encode(`${h}.${p}`));
    assert.ok(ok, 'assertion signed with the service-account key');
    assert.equal(JSON.parse(Buffer.from(p, 'base64url').toString()).scope, 'https://www.googleapis.com/auth/androidpublisher');
    return new Response(JSON.stringify({ access_token: 'at', expires_in: 3600 }));
  }
  assert.equal((init?.headers as Record<string, string>).authorization, 'Bearer at');
  return play(url);
}) as typeof fetch;

const future = new Date(Date.now() + 86400e3).toISOString();

test('active subscription -> verified with expiry (access token cached)', async () => {
  play = (u) => (u.includes('subscriptionsv2') ? new Response(JSON.stringify({ subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE', lineItems: [{ productId: 'pdf_nova_pro_yearly', expiryTime: future }] })) : new Response('', { status: 404 }));
  const r = await verifyPlayPurchase(SA, 'com.pdfnova.app', 'pdf_nova_pro_yearly', 'tok');
  assert.equal(r.status, 'verified');
  assert.equal(r.expiresAt, Date.parse(future));
  await verifyPlayPurchase(SA, 'com.pdfnova.app', 'pdf_nova_pro_yearly', 'tok');
  assert.equal(tokenCalls, 1);
});

test('expired subscription -> rejected', async () => {
  play = () => new Response(JSON.stringify({ subscriptionState: 'SUBSCRIPTION_STATE_EXPIRED', lineItems: [{ productId: 'p', expiryTime: '2020-01-01T00:00:00Z' }] }));
  assert.equal((await verifyPlayPurchase(SA, 'com.pdfnova.app', 'p', 'tok')).status, 'rejected');
});

test('lifetime product purchased -> verified; unknown token -> rejected; Google down -> error', async () => {
  play = (u) => (u.includes('/purchases/products/pdf_nova_pro_lifetime/') ? new Response(JSON.stringify({ purchaseState: 0 })) : new Response('', { status: 404 }));
  assert.deepEqual(await verifyPlayPurchase(SA, 'com.pdfnova.app', 'pdf_nova_pro_lifetime', 'tok'), { status: 'verified', expiresAt: null });
  play = () => new Response('', { status: 404 });
  assert.equal((await verifyPlayPurchase(SA, 'com.pdfnova.app', 'pdf_nova_pro_lifetime', 'tok')).status, 'rejected');
  play = () => new Response('', { status: 503 });
  assert.equal((await verifyPlayPurchase(SA, 'com.pdfnova.app', 'pdf_nova_pro_lifetime', 'tok')).status, 'error');
});

test('a subscription token of another product proves nothing -> rejected', async () => {
  play = () => new Response(JSON.stringify({ subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE', lineItems: [{ productId: 'other_sub', expiryTime: future }] }));
  assert.equal((await verifyPlayPurchase(SA, 'com.pdfnova.app', 'pdf_nova_pro_yearly', 'tok')).status, 'rejected');
});

test('Pro-only AI: Play purchase headers are checked with Google (cached), never taken on the app word', async () => {
  const env = { PLAY_SERVICE_ACCOUNT_JSON: SA, PLAY_PACKAGE_NAME: 'com.pdfnova.app' };
  const req = (product: string, token: string) => new Request('https://w/v1/ai/study', { method: 'POST', headers: { 'x-pdfnova-pro-product': product, 'x-pdfnova-pro-token': token } });
  let calls = 0;
  play = (u) => (calls++, u.includes('subscriptionsv2') && u.endsWith('/good') ? new Response(JSON.stringify({ subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE', lineItems: [{ productId: 'pdf_nova_pro_monthly', expiryTime: future }] })) : new Response('', { status: 404 }));
  assert.equal(await proOf(req('pdf_nova_pro_monthly', 'good'), env), true);
  assert.equal(await proOf(req('pdf_nova_pro_monthly', 'good'), env), true);
  assert.equal(calls, 1, 'second request answered from the cache');
  assert.equal(await proOf(req('pdf_nova_pro_monthly', 'forged'), env), false, 'Play does not know the token');
  assert.equal(await proOf(req('some_other_product', 'good'), env), false, 'not a Pro product');
  assert.equal(await proOf(new Request('https://w/v1/ai/study', { method: 'POST' }), env), false, 'no proof');
  assert.equal(await proOf(req('pdf_nova_pro_monthly', 'good2'), {}), false, 'no Play credentials: nothing verified');
});

test('Google failing on subscriptionsv2 is an error, never "not owned" (audit BILL-10)', async () => {
  play = (u) => new Response('', { status: u.includes('subscriptionsv2') ? 503 : 404 });
  assert.equal((await verifyPlayPurchase(SA, 'com.pdfnova.android', 'pdf_nova_pro_yearly', 'tok')).status, 'error');
});

test('a linked purchase is asked to Play again once a day / after its period: refunds end Pro, renewals extend it (audit BILL-1)', async () => {
  const raw = new DatabaseSync(':memory:');
  raw.exec(readFileSync(new URL('../account_schema.sql', import.meta.url), 'utf8'));
  const db = {
    prepare: (sql: string) => ({
      bind: (...a: unknown[]) => ({ first: async () => raw.prepare(sql).get(...(a as never[])) ?? null, run: async () => raw.prepare(sql).run(...(a as never[])) }),
    }),
  } as unknown as D1Database;
  const env = { PLAY_SERVICE_ACCOUNT_JSON: SA, PLAY_PACKAGE_NAME: 'com.pdfnova.android' };
  const now = Date.now();
  const put = (uid: string, product: string, expiresAt: number | null, checkedAt: number) =>
    raw.prepare("INSERT INTO account_entitlements (uid, product_id, purchase_token, status, expires_at, checked_at) VALUES (?, ?, ?, 'verified', ?, ?)").run(uid, product, `t-${uid}`, expiresAt, checkedAt);
  let calls = 0;
  put('fresh', 'pdf_nova_pro_lifetime', null, now - 3600e3);
  play = () => (calls++, new Response('', { status: 500 }));
  assert.equal((await freshEntitlement(db, env, 'fresh', now))!.status, 'verified');
  assert.equal(calls, 0, 'checked an hour ago: Play is not asked');

  put('refunded', 'pdf_nova_pro_lifetime', null, now - 2 * 86400e3);
  play = (u) => (u.includes('/purchases/products/') ? new Response(JSON.stringify({ purchaseState: 1 })) : new Response('', { status: 404 }));
  assert.equal((await freshEntitlement(db, env, 'refunded', now))!.status, 'rejected');
  assert.equal((raw.prepare("SELECT status FROM account_entitlements WHERE uid = 'refunded'").get() as { status: string }).status, 'rejected', 'stored');

  put('outage', 'pdf_nova_pro_lifetime', null, now - 2 * 86400e3);
  play = () => new Response('', { status: 503 });
  assert.equal((await freshEntitlement(db, env, 'outage', now))!.status, 'verified', 'Play down: the row is kept');

  put('renewed', 'pdf_nova_pro_monthly', now - 1000, now - 3600e3);
  play = (u) => (u.includes('subscriptionsv2') ? new Response(JSON.stringify({ subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE', lineItems: [{ productId: 'pdf_nova_pro_monthly', expiryTime: future }] })) : new Response('', { status: 404 }));
  const r = (await freshEntitlement(db, env, 'renewed', now))!;
  assert.equal(r.status, 'verified');
  assert.equal(r.expires_at, Date.parse(future), 'period ended: asked again, renewal extends it');

  // Audit 2026-11-21: a rejected row was never asked again (account hold recovered with the same token).
  raw.prepare("INSERT INTO account_entitlements (uid, product_id, purchase_token, status, expires_at, checked_at) VALUES ('held', 'pdf_nova_pro_monthly', 't-held', 'rejected', ?, ?)").run(now - 86400e3, now - 3600e3);
  calls = 0;
  play = (u) => (calls++, u.includes('subscriptionsv2') ? new Response(JSON.stringify({ subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE', lineItems: [{ productId: 'pdf_nova_pro_monthly', expiryTime: future }] })) : new Response('', { status: 404 }));
  assert.equal((await freshEntitlement(db, env, 'held', now))!.status, 'rejected', 'checked an hour ago: not asked');
  assert.equal(calls, 0);
  assert.equal((await freshEntitlement(db, env, 'held', now + 86400e3))!.status, 'verified', 'a day later: asked, recovered');
});
