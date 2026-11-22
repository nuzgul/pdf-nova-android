// Rewarded ads with AdMob server-side verification (SSV). Contract: docs/ads/SSV_PROTOCOL.md.
//
//   POST /v1/rewards/guest   -> { guestToken }                          (no auth, 10/h per IP)
//   POST /v1/rewards/intent  { kind } -> { nonce, userId, expiresAt }   (auth, 30/h per subject)
//   GET  /v1/admob/ssv?...&signature=…&key_id=…                         (AdMob's signed callback)
//   POST /v1/rewards/claim   { nonce } -> { status, … }                 (auth, same subject)
// Auth: `Bearer <Firebase ID token>` (subject u:<uid>) or `Guest <guestToken>` (subject g:<id>).
// Signatures follow https://developers.google.com/admob/android/ssv: message = raw query up to "&signature=",
// signature = web-safe base64 DER ECDSA P-256/SHA-256, keys from verifier-keys.json (cached ≤ 24 h).
// Idempotency is in D1 (primary keys + conditional UPDATEs). Logs: transaction id prefix only.

import { claimsOf, type AccountEnv } from './account.ts';
import { ipKey } from './limits.ts';

export interface RewardsEnv extends AccountEnv {
  /** HMAC key for guest tokens and the opaque AdMob user ids (wrangler secret). */
  GUEST_TOKEN_SECRET?: string;
  /** JSON {"<numeric ad unit id>": "documents" | "ai"}. */
  ADMOB_REWARDED_UNITS?: string;
  /** JSON {"documents": {"item", "amount"}, "ai": {"item", "amount"}} — must match the AdMob ad unit settings. */
  ADMOB_REWARDS?: string;
  /** "true" = Free users need an AI unlock for /v1/ai (only with Play credentials, see aiUnlockRequired). */
  REQUIRE_AI_UNLOCK?: string;
  /** /v1/ai requests per hour per account / guest (else per hashed IP); default 30. */
  AI_HOURLY_PER_USER?: string;
  /** /v1/ai requests per hour per network (IPv4 address / IPv6 /64), whatever the token; default 120 (carrier NAT). */
  AI_HOURLY_PER_IP?: string;
  /** /v1/ai requests per hour for the whole service (the bill's ceiling); default 3000. */
  AI_HOURLY_GLOBAL?: string;
  /** /v1/convert requests per hour per account / guest (else per hashed IP); default 10. */
  CONVERT_HOURLY_PER_USER?: string;
  /** /v1/convert requests per 30-day window for the whole service (Adobe free tier: 500); default 400. */
  CONVERT_MONTHLY_MAX?: string;
}

export const ADMOB_KEYS_URL = 'https://www.gstatic.com/admob/reward/verifier-keys.json';
const KINDS = ['documents', 'ai'] as const;
type Kind = (typeof KINDS)[number];
const MIN = 60_000;
const HOUR = 60 * MIN;
const INTENT_TTL = 30 * MIN;
const AI_WINDOW = HOUR;
const AI_UNLOCK_TTL = HOUR;
/** Guest tokens older than this are refused (the app fetches a new one on 401). */
const GUEST_TTL_S = 30 * 24 * 3600;

const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { 'content-type': 'application/json', 'cache-control': 'no-store' } });
const enc = new TextEncoder();
const b64url = (b: ArrayBuffer | Uint8Array) => btoa(String.fromCharCode(...new Uint8Array(b))).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
function fromB64(s: string): Uint8Array {
  const t = s.replace(/-/g, '+').replace(/_/g, '/').replace(/=+$/, '');
  return Uint8Array.from(atob(t + '==='.slice((t.length + 3) % 4)), (c) => c.charCodeAt(0));
}
const randomId = () => b64url(crypto.getRandomValues(new Uint8Array(16)));

// --------------------------------------------------------------------------------------------- guest tokens + ids

const hmacKey = (secret: string) => crypto.subtle.importKey('raw', enc.encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign', 'verify']);
const hmac = async (secret: string, msg: string) => b64url(await crypto.subtle.sign('HMAC', await hmacKey(secret), enc.encode(msg)));

/** The opaque user id AdMob sees: no uid, no e-mail. */
export const admobUserId = async (secret: string, subject: string) => (await hmac(secret, `admob:${subject}`)).slice(0, 22);

async function guestOf(token: string, secret: string): Promise<string | null> {
  const [body, sig, extra] = token.split('.');
  if (!body || !sig || extra !== undefined) return null;
  try {
    if (!(await crypto.subtle.verify('HMAC', await hmacKey(secret), fromB64(sig), enc.encode(body)))) return null;
    const { g, iat } = JSON.parse(new TextDecoder().decode(fromB64(body))) as { g?: unknown; iat?: unknown };
    if (typeof iat !== 'number' || Date.now() / 1000 - iat > GUEST_TTL_S) return null;
    return typeof g === 'string' && /^[A-Za-z0-9_-]{22}$/.test(g) ? g : null;
  } catch {
    return null;
  }
}

/** u:<uid> or g:<guest id> from the Authorization header, or the error response. */
async function subjectOf(req: Request, env: RewardsEnv, secret: string): Promise<string | Response> {
  const h = req.headers.get('authorization') ?? '';
  if (h.startsWith('Guest ')) {
    const g = await guestOf(h.slice(6), secret);
    return g ? `g:${g}` : json({ error: 'invalid_token' }, 401);
  }
  const c = await claimsOf(req, env);
  return c instanceof Response ? c : `u:${c.uid}`;
}

// --------------------------------------------------------------------------------------------- rate limits (D1)

/** Fixed window (one hour unless `windowMs`) per key; true while under `limit`. */
async function allow(db: D1Database, key: string, limit: number, windowMs = HOUR): Promise<boolean> {
  const w = Math.floor(Date.now() / windowMs);
  const row = await db
    .prepare('INSERT INTO rate_limits (key, "window", count) VALUES (?1, ?2, 1) ON CONFLICT(key) DO UPDATE SET count = CASE WHEN "window" = ?2 THEN count + 1 ELSE 1 END, "window" = ?2 RETURNING count')
    .bind(key, w)
    .first<{ count: number }>();
  return (row?.count ?? 0) <= limit;
}

// --------------------------------------------------------------------------------------------- AdMob signature

type AdmobKey = { keyId: number | string; base64: string };
let keyCache: { keys: Map<string, CryptoKey>; until: number } | null = null;
let lastForced = 0;

/** Test hook. */
export function resetAdmobKeyCache(): void {
  keyCache = null;
  lastForced = 0;
}

/** verifier-keys.json through the Cache API (24 h) when present (Workers), else straight from Google. */
async function fetchAdmobKeys(force: boolean): Promise<AdmobKey[]> {
  const cache = (globalThis as { caches?: { default?: Cache } }).caches?.default;
  let res = !force && cache ? await cache.match(ADMOB_KEYS_URL) : undefined;
  if (!res) {
    const fresh = await fetch(ADMOB_KEYS_URL);
    if (!fresh.ok) throw new Error(`admob keys ${fresh.status}`);
    const text = await fresh.text();
    if (cache) await cache.put(ADMOB_KEYS_URL, new Response(text, { headers: { 'content-type': 'application/json', 'cache-control': 'max-age=86400' } }));
    res = new Response(text);
  }
  return ((await res.json()) as { keys?: AdmobKey[] }).keys ?? [];
}

async function admobKey(keyId: string): Promise<CryptoKey | null> {
  const now = Date.now();
  for (const force of [false, true]) {
    // Unknown key_id (Google rotated keys): refetch once, at most once a minute so junk ids cannot force fetches.
    if (force) {
      if (now - lastForced < MIN) break;
      lastForced = now;
    }
    if (!keyCache || keyCache.until <= now || force) {
      const keys = new Map<string, CryptoKey>();
      for (const k of await fetchAdmobKeys(force)) {
        try {
          keys.set(String(k.keyId), await crypto.subtle.importKey('spki', fromB64(k.base64), { name: 'ECDSA', namedCurve: 'P-256' }, false, ['verify']));
        } catch {
          // skip a key we cannot read
        }
      }
      keyCache = { keys, until: now + 24 * HOUR };
    }
    const key = keyCache.keys.get(keyId);
    if (key) return key;
  }
  return null;
}

/** ASN.1 DER SEQUENCE{INTEGER r, INTEGER s} -> r||s (32 bytes each), the form WebCrypto verifies. */
export function derToP1363(der: Uint8Array): Uint8Array | null {
  let i = 0;
  if (der[i++] !== 0x30) return null;
  let len = der[i++];
  if (len === 0x81) len = der[i++];
  else if (len > 0x7f) return null;
  if (i + len !== der.length) return null;
  const out = new Uint8Array(64);
  for (const at of [0, 32]) {
    if (der[i++] !== 0x02) return null;
    const n = der[i++];
    let v = der.subarray(i, i + n);
    i += n;
    if (v.length !== n || n === 0) return null;
    while (v.length > 32 && v[0] === 0) v = v.subarray(1);
    if (v.length > 32) return null;
    out.set(v, at + 32 - v.length);
  }
  return i === der.length ? out : null;
}

/** The signed callback's parameters, or null when the signature is missing or wrong. */
async function verifiedQuery(rawUrl: string): Promise<URLSearchParams | null> {
  const q = rawUrl.slice(rawUrl.indexOf('?') + 1).split('#')[0];
  const at = q.indexOf('&signature=');
  if (!rawUrl.includes('?') || at < 0) return null;
  // Only the signed part is data; after the signature AdMob appends key_id and nothing else is read.
  const params = new URLSearchParams(q.slice(0, at));
  const keyId = new URLSearchParams(q.slice(at + 1)).get('key_id');
  const sigRaw = /&signature=([^&]*)/.exec(q)![1];
  if (!keyId || !sigRaw) return null;
  try {
    const sig = derToP1363(fromB64(decodeURIComponent(sigRaw)));
    const key = sig && (await admobKey(keyId));
    if (!sig || !key) return null;
    return (await crypto.subtle.verify({ name: 'ECDSA', hash: 'SHA-256' }, key, sig, enc.encode(q.slice(0, at)))) ? params : null;
  } catch {
    return null;
  }
}

// --------------------------------------------------------------------------------------------- config

function config(env: RewardsEnv): { units: Record<string, Kind>; rewards: Record<Kind, { item: string; amount: number }> } {
  const units: Record<string, Kind> = {};
  for (const [id, kind] of Object.entries(JSON.parse(env.ADMOB_REWARDED_UNITS || '{}') as Record<string, string>)) {
    if ((KINDS as readonly string[]).includes(kind)) units[id.split('/').pop()!] = kind as Kind;
  }
  return { units, rewards: JSON.parse(env.ADMOB_REWARDS || '{}') };
}

// --------------------------------------------------------------------------------------------- SSV callback

async function ssv(req: Request, env: RewardsEnv, db: D1Database): Promise<Response> {
  const p = await verifiedQuery(req.url);
  if (!p) return json({ error: 'bad_signature' }, 403); // nothing stored
  const tid = p.get('transaction_id') ?? '';
  if (!tid || tid.length > 200) return json({ error: 'bad_request' }, 400);
  const now = Date.now();
  const { units, rewards } = config(env);
  const adUnit = (p.get('ad_unit') ?? '').split('/').pop()!;
  const kind = units[adUnit] ?? null;
  const item = p.get('reward_item') ?? '';
  const amount = Number(p.get('reward_amount'));
  const nonce = p.get('custom_data') || null;
  const userId = p.get('user_id') ?? '';
  const want = kind ? rewards[kind] : undefined;
  let [status, reason]: [string, string | null] = !nonce
    ? ['test', null] // AdMob console test callback: signed, but no intent
    : !kind
      ? ['rejected', 'unknown_ad_unit']
      : !want || want.item !== item || want.amount !== amount
        ? ['rejected', 'reward_mismatch']
        : !(Number(p.get('timestamp')) <= now + 10 * MIN)
          ? ['rejected', 'future_timestamp']
          : ['pending', null];

  const ins = await db
    .prepare('INSERT OR IGNORE INTO ad_reward_transactions (transaction_id, nonce, user_id, ad_unit, reward_item, reward_amount, kind, status, reason, created_at) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10)')
    .bind(tid, nonce, userId, adUnit, item, Number.isFinite(amount) ? amount : null, kind, status, reason, now)
    .run();
  if (ins.meta.changes !== 1) {
    const row = await db.prepare('SELECT status FROM ad_reward_transactions WHERE transaction_id = ?').bind(tid).first<{ status: string }>();
    // Already decided: nothing again. A row still "pending" is an earlier attempt that stopped half-way: finish it
    // (the intent UPDATE below is conditional, so this cannot verify twice).
    if (row?.status !== 'pending') return log(tid, 'duplicate'), json({ ok: true, status: 'duplicate' });
  }
  if (status === 'pending') {
    const v = await db
      .prepare("UPDATE reward_intents SET status = 'verified', transaction_id = ?1 WHERE nonce = ?2 AND status = 'pending' AND expires_at > ?3 AND user_id = ?4 AND kind = ?5")
      .bind(tid, nonce, now, userId, kind)
      .run();
    if (v.meta.changes === 1) {
      await db.prepare("UPDATE ad_reward_transactions SET status = 'verified', reason = NULL, verified_at = ?2 WHERE transaction_id = ?1").bind(tid, now).run();
      status = 'verified';
    } else {
      await db.prepare("UPDATE ad_reward_transactions SET status = 'rejected', reason = 'intent_mismatch' WHERE transaction_id = ?1 AND status = 'pending'").bind(tid).run();
      [status, reason] = ['rejected', 'intent_mismatch'];
    }
  }
  // Tell the waiting app now instead of letting it poll to the timeout (only that user's own pending intent).
  if (status === 'rejected' && nonce) {
    await db.prepare("UPDATE reward_intents SET status = 'rejected', transaction_id = ?1 WHERE nonce = ?2 AND status = 'pending' AND user_id = ?3").bind(tid, nonce, userId).run();
  }
  log(tid, reason ? `${status} ${reason}` : status);
  return json({ ok: true, status }); // a valid signature always gets 200 (AdMob retries anything else)
}

const log = (tid: string, what: string) => console.log(`[pdf-nova] ssv ${tid.slice(0, 8)}… ${what}`);

// --------------------------------------------------------------------------------------------- claim

async function claim(db: D1Database, subject: string, nonce: string, env: RewardsEnv): Promise<Response> {
  const now = Date.now();
  const it = await db.prepare('SELECT kind, status, expires_at FROM reward_intents WHERE nonce = ? AND subject = ?').bind(nonce, subject).first<{ kind: Kind; status: string; expires_at: number }>();
  if (!it) return json({ status: 'rejected' });
  if (it.status === 'pending') {
    if (it.expires_at > now) return json({ status: 'pending' });
    await db.prepare("UPDATE reward_intents SET status = 'expired' WHERE nonce = ? AND status = 'pending'").bind(nonce).run();
    return json({ status: 'rejected' });
  }
  // Already claimed (by this subject: the SELECT is per subject): the app lost the answer, so replay the grant.
  if (it.status === 'claimed') return replay(db, nonce, it.kind, env);
  if (it.status !== 'verified') return json({ status: 'rejected' });
  const u = await db.prepare("UPDATE reward_intents SET status = 'claimed' WHERE nonce = ? AND status = 'verified'").bind(nonce).run();
  if (u.meta.changes !== 1) return replay(db, nonce, it.kind, env); // a parallel claim won
  if (it.kind === 'documents') return replay(db, nonce, it.kind, env);

  // AI: the 2nd claimed AI ad within 60 min of the first creates one unlock (1 use, 60 min).
  const pr = await db
    .prepare(
      `INSERT INTO ai_progress (subject, steps, window_start) VALUES (?1, 1, ?2) ON CONFLICT(subject) DO UPDATE SET
         steps = CASE WHEN steps = 0 OR window_start <= ?2 - ?3 THEN 1 ELSE steps + 1 END,
         window_start = CASE WHEN steps = 0 OR window_start <= ?2 - ?3 THEN ?2 ELSE window_start END
       RETURNING steps`,
    )
    .bind(subject, now, AI_WINDOW)
    .first<{ steps: number }>();
  const step = pr?.steps ?? 1;
  let unlocked = false;
  if (step >= 2) {
    const take = await db.prepare('UPDATE ai_progress SET steps = 0 WHERE subject = ? AND steps >= 2').bind(subject).run();
    if (take.meta.changes === 1) {
      // The unlock's id is the claimed nonce: replay() finds it (nonces are random and claimed once).
      await db.prepare('INSERT INTO ai_unlocks (id, subject, uses_left, expires_at) VALUES (?, ?, 1, ?)').bind(nonce, subject, now + AI_UNLOCK_TTL).run();
      unlocked = true;
    }
  }
  return json({ status: 'granted', kind: 'ai', step: Math.min(step, 2), unlocked });
}

/** The grant of an already-claimed nonce, rebuilt without granting anything: documents are a fixed amount; an AI claim
 *  was the unlocking 2nd ad when an unlock carries its nonce as id, else the 1st. */
// ponytail: an AI claim that lost the unlock race (two parallel 2nd ads) replays as step 1; store the grant if that matters.
async function replay(db: D1Database, nonce: string, kind: Kind, env: RewardsEnv): Promise<Response> {
  if (kind === 'documents') return json({ status: 'granted', kind: 'documents', credits: config(env).rewards.documents?.amount ?? 3 });
  const unlocked = !!(await db.prepare('SELECT 1 AS x FROM ai_unlocks WHERE id = ?').bind(nonce).first());
  return json({ status: 'granted', kind: 'ai', step: unlocked ? 2 : 1, unlocked });
}

// --------------------------------------------------------------------------------------------- AI unlock (for /v1/ai)

/** Enforced only with REQUIRE_AI_UNLOCK="true" AND Play credentials (Pro must be provable server-side first). */
export const aiUnlockRequired = (env: RewardsEnv) => env.REQUIRE_AI_UNLOCK === 'true' && !!env.PLAY_SERVICE_ACCOUNT_JSON && !!env.PLAY_PACKAGE_NAME;

/** One unlock pays for one user action, and an action sends many requests (map-reduce summary, translate chunks,
 *  regenerate): a spent unlock (uses_left 0) admits the subject's requests until this long after it was taken. */
const AI_ACTION_WINDOW = 10 * 60_000;

/** Admits a Free AI request: inside the window of an unlock taken for this action, or by taking the subject's next live
 *  unlock. `refund` = the unlock this request took (for refundAiUnlock), null when it rode an action's window; the
 *  whole result is null when the subject has no unlock. */
export async function consumeAiUnlock(req: Request, env: RewardsEnv): Promise<{ refund: string | null } | null> {
  const db = env.VAULT_DB;
  if (!db || !env.GUEST_TOKEN_SECRET || !req.headers.has('authorization')) return null;
  const subject = await subjectOf(req, env, env.GUEST_TOKEN_SECRET);
  if (subject instanceof Response) return null;
  const now = Date.now();
  const active = await db.prepare('SELECT id FROM ai_unlocks WHERE subject = ? AND uses_left = 0 AND expires_at > ? LIMIT 1').bind(subject, now).first();
  if (active) return { refund: null };
  const row = await db
    .prepare('UPDATE ai_unlocks SET uses_left = uses_left - 1, expires_at = ?3 WHERE id = (SELECT id FROM ai_unlocks WHERE subject = ?1 AND uses_left > 0 AND expires_at > ?2 ORDER BY expires_at LIMIT 1) AND uses_left > 0 RETURNING id')
    .bind(subject, now, now + AI_ACTION_WINDOW)
    .first<{ id: string }>();
  return row ? { refund: row.id } : null;
}

/** The caller's budget keys: its network (HMAC of IPv4 / IPv6 /64) and its subject (account / guest token, else the
 *  network). A token that cannot be read counts as anonymous. */
async function budgetSubject(req: Request, env: RewardsEnv, secret: string): Promise<{ net: string; who: string }> {
  const net = `ip:${await hmac(secret, `ip:${ipKey(req)}`)}`;
  let who = net;
  if (req.headers.has('authorization')) {
    try {
      const s = await subjectOf(req, env, secret);
      if (typeof s === 'string') who = s;
    } catch {
      // unreadable token (or JWKS unreachable): anonymous
    }
  } else {
    // Pro on this device sends its Play purchase, not an account token: that purchase is its own budget key (audit
    // 2026-11-21: Pro users shared 30 requests an hour with every anonymous caller of their carrier NAT). Not checked
    // here, but like a fresh guest token it gains nothing: the per-network cap still applies.
    const pro = req.headers.get('x-pdfnova-pro-token');
    if (pro && pro.length <= 4096) who = `pro:${await hmac(secret, `pro:${pro}`)}`;
  }
  return { net, who };
}

/** Hourly AI caps in D1, shared by every isolate (launch roadmap: cost and abuse control at scale): per subject
 *  (account / guest token, else the HMAC of the network), per network whatever the token (new guest tokens must not
 *  multiply the budget) and one budget for the whole service. 'user' / 'global' when over. A token that cannot be read
 *  counts as anonymous, never as uncapped. Fails open only on a database error (logged): an outage of the counters
 *  must not take AI down, and Groq / Workers AI keep their own account limits. */
// ponytail: 'ai:*' is one hot row; move the global budget to a Durable Object if AI traffic outgrows a D1 row.
export async function aiBudget(req: Request, env: RewardsEnv): Promise<'ok' | 'user' | 'global'> {
  const db = env.VAULT_DB, secret = env.GUEST_TOKEN_SECRET;
  if (!db || !secret) return 'ok';
  const { net, who } = await budgetSubject(req, env, secret);
  try {
    if (!(await allow(db, `ai:${who}`, Number(env.AI_HOURLY_PER_USER || 30)))) return 'user';
    if (who !== net && !(await allow(db, `ai:${net}`, Number(env.AI_HOURLY_PER_IP || 120)))) return 'user';
    if (!(await allow(db, 'ai:*', Number(env.AI_HOURLY_GLOBAL || 3000)))) return 'global';
    return 'ok';
  } catch (e) {
    console.log(`[pdf-nova] ai budget check failed: ${(e as Error).name}`);
    return 'ok';
  }
}

/** /v1/convert caps in D1 (each conversion spends Adobe's 500/month): per subject per hour and one 30-day budget for
 *  the whole service. 'user' / 'global' when over. Fails open only on a database error, like aiBudget. */
export async function convertBudget(req: Request, env: RewardsEnv): Promise<'ok' | 'user' | 'global'> {
  const db = env.VAULT_DB, secret = env.GUEST_TOKEN_SECRET;
  if (!db || !secret) return 'ok';
  const { who } = await budgetSubject(req, env, secret);
  try {
    if (!(await allow(db, `convert:${who}`, Number(env.CONVERT_HOURLY_PER_USER || 10)))) return 'user';
    // Its window is a 30-day number, so purgeRewardRows keeps this one row.
    if (!(await allow(db, 'convert:month', Number(env.CONVERT_MONTHLY_MAX || 400), 30 * 24 * HOUR))) return 'global';
    return 'ok';
  } catch (e) {
    console.log(`[pdf-nova] convert budget check failed: ${(e as Error).name}`);
    return 'ok';
  }
}

/** Daily (scheduled): rows nobody reads any more — finished or expired intents, past rate-limit windows, spent AI
 *  unlocks and progress. ad_reward_transactions stay (the record of every verified reward). */
export async function purgeRewardRows(db: D1Database, now = Date.now()): Promise<void> {
  const day = 24 * HOUR;
  await db.batch([
    db.prepare('DELETE FROM reward_intents WHERE expires_at < ?').bind(now - day),
    db.prepare(`DELETE FROM rate_limits WHERE "window" < ? AND key != 'convert:month'`).bind(Math.floor(now / HOUR) - 24),
    db.prepare('DELETE FROM ai_unlocks WHERE expires_at < ?').bind(now - day),
    db.prepare('DELETE FROM ai_progress WHERE window_start < ?').bind(now - day),
  ]);
}

/** Gives the use back when the AI request that took it failed upstream (a fresh hour, as a new unlock). */
export async function refundAiUnlock(env: RewardsEnv, id: string): Promise<void> {
  await env.VAULT_DB?.prepare('UPDATE ai_unlocks SET uses_left = uses_left + 1, expires_at = ? WHERE id = ?').bind(Date.now() + AI_UNLOCK_TTL, id).run();
}

// --------------------------------------------------------------------------------------------- routes

export async function handleRewards(req: Request, env: RewardsEnv, url: URL): Promise<Response | null> {
  const path = url.pathname;
  if (!path.startsWith('/v1/rewards/') && path !== '/v1/admob/ssv') return null;
  const db = env.VAULT_DB;
  const secret = env.GUEST_TOKEN_SECRET;
  if (!db || !secret) return json({ error: 'rewards_not_configured' }, 503);

  if (path === '/v1/admob/ssv' && req.method === 'GET') return ssv(req, env, db);
  if (req.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);

  if (path === '/v1/rewards/guest') {
    // 60 an hour per network: a carrier NAT puts many phones behind one IPv4 (10 refused real installs, audit 2026-11-21);
    // the AI and intent caps per network bound what extra tokens could get.
    if (!(await allow(db, `guest:${await hmac(secret, `ip:${ipKey(req)}`)}`, 60))) return json({ error: 'rate_limited' }, 429);
    const body = b64url(enc.encode(JSON.stringify({ g: randomId(), iat: Math.floor(Date.now() / 1000) })));
    return json({ guestToken: `${body}.${await hmac(secret, body)}` });
  }

  const subject = await subjectOf(req, env, secret);
  if (subject instanceof Response) return subject;
  const body = (await req.json().catch(() => null)) as { kind?: unknown; nonce?: unknown } | null;

  if (path === '/v1/rewards/intent') {
    const kind = body?.kind;
    if (typeof kind !== 'string' || !(KINDS as readonly string[]).includes(kind)) return json({ error: 'bad_request' }, 400);
    if (!(await allow(db, `intent:${subject}`, 30))) return json({ error: 'rate_limited' }, 429);
    const nonce = randomId();
    const userId = await admobUserId(secret, subject);
    const now = Date.now();
    await db
      .prepare("INSERT INTO reward_intents (nonce, subject, user_id, kind, status, created_at, expires_at) VALUES (?, ?, ?, ?, 'pending', ?, ?)")
      .bind(nonce, subject, userId, kind, now, now + INTENT_TTL)
      .run();
    return json({ nonce, userId, expiresAt: now + INTENT_TTL });
  }

  if (path === '/v1/rewards/claim') {
    const nonce = body?.nonce;
    if (typeof nonce !== 'string' || !nonce || nonce.length > 64) return json({ error: 'bad_request' }, 400);
    return claim(db, subject, nonce, env);
  }

  return json({ error: 'not_found' }, 404);
}
