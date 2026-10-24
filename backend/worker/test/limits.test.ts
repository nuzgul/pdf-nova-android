// node --test test/limits.test.ts — per-IP limits of the account and vault routes.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { routeLimit, type RateLimiter } from '../src/limits.ts';

const req = (ip: string) => new Request('https://api.test/x', { headers: { 'cf-connecting-ip': ip } });

test('uses the Cloudflare binding when present, keyed by IP, with Retry-After', async () => {
  const keys: string[] = [];
  const deny: RateLimiter = { limit: async ({ key }) => (keys.push(key), { success: false }) };
  const res = await routeLimit(req('1.2.3.4'), { VAULT_LIMITER: deny }, '/v1/vault/feed');
  assert.equal(res?.status, 429);
  assert.equal(res?.headers.get('retry-after'), '60');
  assert.deepEqual(keys, ['1.2.3.4']);
});

test('other routes are not limited here', async () => {
  const deny: RateLimiter = { limit: async () => ({ success: false }) };
  assert.equal(await routeLimit(req('1.2.3.4'), { ACCOUNT_LIMITER: deny, VAULT_LIMITER: deny }, '/v1/ai/ask'), null);
  assert.equal(await routeLimit(req('1.2.3.4'), { ACCOUNT_LIMITER: deny, VAULT_LIMITER: deny }, '/v1/rewards/guest'), null);
});

test('without a binding: 60 account calls per minute per IP, other IPs unaffected', async () => {
  for (let i = 0; i < 60; i++) assert.equal(await routeLimit(req('5.5.5.5'), {}, '/v1/account/me'), null);
  assert.equal((await routeLimit(req('5.5.5.5'), {}, '/v1/account/me'))?.status, 429);
  assert.equal(await routeLimit(req('6.6.6.6'), {}, '/v1/account/me'), null);
  // The vault budget is separate (and larger).
  assert.equal(await routeLimit(req('5.5.5.5'), {}, '/v1/vault/feed'), null);
});

test('IPv6 callers are keyed by their /64, IPv4 by address', async () => {
  const { ipKey } = await import('../src/limits.ts');
  assert.equal(ipKey(req('2001:db8:1:2::1')), '2001:db8:1:2::/64');
  assert.equal(ipKey(req('2001:0DB8:0001:0002:aaaa:bbbb:cccc:dddd')), '2001:db8:1:2::/64');
  assert.equal(ipKey(req('2001:db8::5')), '2001:db8:0:0::/64');
  assert.equal(ipKey(req('::ffff:1.2.3.4')), '1.2.3.4');
  assert.equal(ipKey(req('1.2.3.4')), '1.2.3.4');
  const keys: string[] = [];
  const deny: RateLimiter = { limit: async ({ key }) => (keys.push(key), { success: false }) };
  await routeLimit(req('2001:db8:1:2::9'), { VAULT_LIMITER: deny }, '/v1/vault/feed');
  assert.deepEqual(keys, ['2001:db8:1:2::/64']);
});
