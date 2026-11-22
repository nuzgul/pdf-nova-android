// PDF NOVA account routes. Every route needs `Authorization: Bearer <Firebase ID token>`,
// verified locally against Google's JWKS (firebase_auth.ts) — the Worker holds no Firebase secret.
//
//   GET    /v1/account/me           -> profile from the token + server entitlement
//   DELETE /v1/account/me           -> erase this account's server-side rows (entitlement, prefs, owned vaults)
//   POST   /v1/account/entitlement  {productId, purchaseToken} -> link a Play purchase to the uid
//   GET    /v1/account/prefs        -> {prefs, updatedAt}
//   PUT    /v1/account/prefs        {prefs} (JSON object, <= 16 KB)

import { verifyFirebaseIdToken, emulatorAllowed, TokenError, type FirebaseClaims } from './firebase_auth.ts';
import { verifyPlayPurchase, type PlayCheck } from './play.ts';
import { admobUserId } from './rewards.ts';

export interface AccountEnv {
  VAULT_DB?: D1Database;
  /** Firebase project id (also the token audience). */
  FIREBASE_PROJECT_ID?: string;
  /** Google Play service-account JSON key (secret). Without it purchases are stored unverified and grant nothing cross-device. */
  PLAY_SERVICE_ACCOUNT_JSON?: string;
  /** Android package that owns the purchases. */
  PLAY_PACKAGE_NAME?: string;
  /** Local development only (`wrangler dev --var FIREBASE_AUTH_EMULATOR_HOST:127.0.0.1:9099`): see emulatorAllowed. */
  FIREBASE_AUTH_EMULATOR_HOST?: string;
  /** Rewards HMAC key (rewards.ts): account deletion also erases the uid's rewarded-ad rows. */
  GUEST_TOKEN_SECRET?: string;
}

const MAX_PREFS = 16 * 1024;
/** Deleting the account needs a sign-in (or re-authentication) at most this many seconds old. */
const RECENT_LOGIN_S = 300;

const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { 'content-type': 'application/json', 'cache-control': 'no-store' } });

/** The verified account of `Authorization: Bearer <Firebase ID token>`, or the error response. Also used by Vault Sync. */
export async function claimsOf(req: Request, env: AccountEnv): Promise<FirebaseClaims | Response> {
  if (!env.FIREBASE_PROJECT_ID) return json({ error: 'account_not_configured' }, 503);
  const m = /^Bearer (.+)$/.exec(req.headers.get('authorization') ?? '');
  if (!m) return json({ error: 'unauthenticated' }, 401);
  try {
    return await verifyFirebaseIdToken(m[1], env.FIREBASE_PROJECT_ID, { emulator: emulatorAllowed(env.FIREBASE_AUTH_EMULATOR_HOST, new URL(req.url)) });
  } catch (e) {
    if (e instanceof TokenError) return json({ error: 'invalid_token', reason: e.message === 'expired' ? 'expired' : 'invalid' }, 401);
    throw e;
  }
}

interface EntRow {
  product_id: string;
  purchase_token: string;
  status: string;
  expires_at: number | null;
  checked_at: number;
}

/** Pro only when Google Play confirmed the purchase and it has not lapsed. */
function entitlementOf(row: EntRow | null, nowMs: number) {
  if (!row) return { pro: false, status: 'none' };
  const live = row.status === 'verified' && (row.expires_at == null || row.expires_at > nowMs);
  return { pro: live, status: live ? 'verified' : row.status === 'verified' ? 'expired' : row.status, productId: row.product_id, expiresAt: row.expires_at, checkedAt: row.checked_at };
}

/** The app's Pro products (lib/core/config/app_config.dart). */
const PRO_PRODUCTS = new Set(['pdf_nova_pro_monthly', 'pdf_nova_pro_yearly', 'pdf_nova_pro_lifetime']);
/** A linked purchase is asked to Google Play again when its last answer is this old. */
const RECHECK_MS = 24 * 3600_000;

/** The account's entitlement row, asked to Google Play again when Play's last answer is a day old or the paid period
 *  has ended: renewals extend it, refunds / revocations / lapses end it (link time alone is not proof forever; a
 *  refunded Lifetime used to stay Pro). A failed check (Play unreachable) keeps the row as it was. */
// ponytail: polled re-check on read; Real-time developer notifications (Pub/Sub) + Voided Purchases API if refunds must end Pro within the day.
export async function freshEntitlement(db: D1Database, env: AccountEnv, uid: string, now = Date.now()): Promise<EntRow | null> {
  const row = await db.prepare('SELECT product_id, purchase_token, status, expires_at, checked_at FROM account_entitlements WHERE uid = ?').bind(uid).first<EntRow>();
  if (!row || !env.PLAY_SERVICE_ACCOUNT_JSON || !env.PLAY_PACKAGE_NAME) return row;
  // Rejected is asked again once a day too: a subscription back from account hold (payment fixed) keeps its purchase
  // token, and was never checked again (audit 2026-11-21).
  if (row.status === 'rejected' && now - row.checked_at < RECHECK_MS) return row;
  if (now - row.checked_at < RECHECK_MS && (row.expires_at == null || row.expires_at > now)) return row;
  const check = await verifyPlayPurchase(env.PLAY_SERVICE_ACCOUNT_JSON, env.PLAY_PACKAGE_NAME, row.product_id, row.purchase_token);
  if (check.status === 'error') return row;
  await db
    .prepare('UPDATE account_entitlements SET status = ?1, expires_at = ?2, checked_at = ?3 WHERE uid = ?4 AND purchase_token = ?5')
    .bind(check.status, check.expiresAt, now, uid, row.purchase_token)
    .run();
  return { ...row, status: check.status, expires_at: check.expiresAt, checked_at: now };
}
// ponytail: per-isolate cache of Play's answer (10 min), so a study session asks Google once, not per request.
const playAnswers = new Map<string, { pro: boolean; until: number }>();

/** Pro for the backend's Pro-only AI tasks, decided here and never on the app's word: this device's Play purchase
 *  (x-pdfnova-pro-product + x-pdfnova-pro-token, checked with the Play Developer API), else the signed-in account's
 *  Play-verified entitlement (Authorization: Bearer <Firebase ID token>). */
export async function proOf(req: Request, env: AccountEnv): Promise<boolean> {
  const now = Date.now();
  const productId = req.headers.get('x-pdfnova-pro-product') ?? '';
  const token = req.headers.get('x-pdfnova-pro-token') ?? '';
  if (PRO_PRODUCTS.has(productId) && token && token.length <= 4096 && env.PLAY_SERVICE_ACCOUNT_JSON && env.PLAY_PACKAGE_NAME) {
    const key = `${productId} ${token}`;
    let hit = playAnswers.get(key);
    if (!hit || hit.until < now) {
      const check = await verifyPlayPurchase(env.PLAY_SERVICE_ACCOUNT_JSON, env.PLAY_PACKAGE_NAME, productId, token);
      hit = { pro: check.status === 'verified', until: Math.min(now + 600_000, check.expiresAt ?? Infinity) };
      if (check.status !== 'error') {
        if (playAnswers.size > 1000) playAnswers.clear();
        playAnswers.set(key, hit);
      }
    }
    if (hit.pro) return true;
  }
  if (!req.headers.has('authorization') || !env.VAULT_DB) return false;
  const c = await claimsOf(req, env);
  if (c instanceof Response) return false;
  return entitlementOf(await freshEntitlement(env.VAULT_DB, env, c.uid, now), now).pro;
}

export async function handleAccount(req: Request, env: AccountEnv, path: string): Promise<Response | null> {
  if (!path.startsWith('/v1/account/')) return null;
  const c = await claimsOf(req, env);
  if (c instanceof Response) return c;
  const db = env.VAULT_DB;
  if (!db) return json({ error: 'account_not_configured' }, 503);
  const now = Date.now();

  if (path === '/v1/account/me' && req.method === 'GET') {
    const row = await freshEntitlement(db, env, c.uid, now);
    return json({ uid: c.uid, email: c.email ?? null, emailVerified: c.emailVerified, name: c.name ?? null, provider: c.signInProvider ?? null, entitlement: entitlementOf(row, now) });
  }

  if (path === '/v1/account/me' && req.method === 'DELETE') {
    // Destructive: only right after the user proved it is them (the app re-authenticates first; auth_time is the
    // time of that sign-in, a token refresh does not change it).
    if (Math.floor(now / 1000) - c.authTime > RECENT_LOGIN_S) return json({ error: 'recent_login_required' }, 403);
    // Everything the server keeps for this uid: entitlement, prefs, the Vault Sync vaults it owns (ciphertext) and its
    // rewarded-ad rows (subject u:<uid>; AdMob saw only the HMAC user id).
    const owned = '(SELECT id FROM vaults WHERE owner_uid = ?)';
    const subject = `u:${c.uid}`;
    const admobId = env.GUEST_TOKEN_SECRET ? await admobUserId(env.GUEST_TOKEN_SECRET, subject) : null;
    await db.batch([
      db.prepare('DELETE FROM reward_intents WHERE subject = ?').bind(subject),
      db.prepare('DELETE FROM ai_progress WHERE subject = ?').bind(subject),
      db.prepare('DELETE FROM ai_unlocks WHERE subject = ?').bind(subject),
      db.prepare('DELETE FROM rate_limits WHERE key IN (?1, ?2)').bind(`ai:${subject}`, `intent:${subject}`),
      ...(admobId ? [db.prepare('DELETE FROM ad_reward_transactions WHERE user_id = ?').bind(admobId)] : []),
      db.prepare('DELETE FROM account_entitlements WHERE uid = ?').bind(c.uid),
      db.prepare('DELETE FROM account_prefs WHERE uid = ?').bind(c.uid),
      db.prepare(`DELETE FROM chunks WHERE vault_id IN ${owned}`).bind(c.uid),
      db.prepare(`DELETE FROM items WHERE vault_id IN ${owned}`).bind(c.uid),
      db.prepare(`DELETE FROM devices WHERE vault_id IN ${owned}`).bind(c.uid),
      db.prepare('DELETE FROM vaults WHERE owner_uid = ?').bind(c.uid),
    ]);
    return json({ deleted: true });
  }

  if (path === '/v1/account/entitlement' && req.method === 'POST') {
    const body = (await req.json().catch(() => null)) as { productId?: unknown; purchaseToken?: unknown } | null;
    const productId = body?.productId;
    const token = body?.purchaseToken;
    if (typeof productId !== 'string' || typeof token !== 'string' || !PRO_PRODUCTS.has(productId) || !token || token.length > 4096) return json({ error: 'bad_request' }, 400);
    // A purchase token belongs to one account: re-linking it elsewhere is refused.
    const owner = await db.prepare('SELECT uid FROM account_entitlements WHERE purchase_token = ?').bind(token).first<{ uid: string }>();
    if (owner && owner.uid !== c.uid) return json({ error: 'purchase_linked_to_another_account' }, 409);

    let check: PlayCheck = { status: 'unverified', expiresAt: null };
    if (env.PLAY_SERVICE_ACCOUNT_JSON && env.PLAY_PACKAGE_NAME) {
      check = await verifyPlayPurchase(env.PLAY_SERVICE_ACCOUNT_JSON, env.PLAY_PACKAGE_NAME, productId, token);
    }
    // Play unreachable: a confirmed entitlement is not downgraded by a failed check (it is re-asked later).
    const current = check.status === 'error' ? await db.prepare('SELECT status FROM account_entitlements WHERE uid = ?').bind(c.uid).first<{ status: string }>() : null;
    if (current?.status !== 'verified') {
      await db
        .prepare(
          `INSERT INTO account_entitlements (uid, product_id, purchase_token, status, expires_at, checked_at) VALUES (?1, ?2, ?3, ?4, ?5, ?6)
           ON CONFLICT(uid) DO UPDATE SET product_id = ?2, purchase_token = ?3, status = ?4, expires_at = ?5, checked_at = ?6`,
        )
        .bind(c.uid, productId, token, check.status, check.expiresAt, now)
        .run();
    }
    const row = await db.prepare('SELECT product_id, purchase_token, status, expires_at, checked_at FROM account_entitlements WHERE uid = ?').bind(c.uid).first<EntRow>();
    return json({ entitlement: entitlementOf(row, now) });
  }

  if (path === '/v1/account/prefs' && req.method === 'GET') {
    const row = await db.prepare('SELECT prefs, updated_at FROM account_prefs WHERE uid = ?').bind(c.uid).first<{ prefs: string; updated_at: number }>();
    return json({ prefs: row ? JSON.parse(row.prefs) : {}, updatedAt: row?.updated_at ?? null });
  }

  if (path === '/v1/account/prefs' && req.method === 'PUT') {
    const raw = await req.text();
    if (raw.length > MAX_PREFS) return json({ error: 'too_large' }, 413);
    let prefs: unknown;
    try {
      prefs = (JSON.parse(raw) as { prefs?: unknown }).prefs;
    } catch {
      return json({ error: 'bad_request' }, 400);
    }
    if (typeof prefs !== 'object' || prefs === null || Array.isArray(prefs)) return json({ error: 'bad_request' }, 400);
    await db
      .prepare('INSERT INTO account_prefs (uid, prefs, updated_at) VALUES (?1, ?2, ?3) ON CONFLICT(uid) DO UPDATE SET prefs = ?2, updated_at = ?3')
      .bind(c.uid, JSON.stringify(prefs), now)
      .run();
    return json({ updatedAt: now });
  }

  return json({ error: 'not_found' }, 404);
}
