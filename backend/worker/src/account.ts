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

export async function handleAccount(req: Request, env: AccountEnv, path: string): Promise<Response | null> {
  if (!path.startsWith('/v1/account/')) return null;
  const c = await claimsOf(req, env);
  if (c instanceof Response) return c;
  const db = env.VAULT_DB;
  if (!db) return json({ error: 'account_not_configured' }, 503);
  const now = Date.now();

  if (path === '/v1/account/me' && req.method === 'GET') {
    const row = await db.prepare('SELECT product_id, status, expires_at, checked_at FROM account_entitlements WHERE uid = ?').bind(c.uid).first<EntRow>();
    return json({ uid: c.uid, email: c.email ?? null, emailVerified: c.emailVerified, name: c.name ?? null, provider: c.signInProvider ?? null, entitlement: entitlementOf(row, now) });
  }

  if (path === '/v1/account/me' && req.method === 'DELETE') {
    // Destructive: only right after the user proved it is them (the app re-authenticates first; auth_time is the
    // time of that sign-in, a token refresh does not change it).
    if (Math.floor(now / 1000) - c.authTime > RECENT_LOGIN_S) return json({ error: 'recent_login_required' }, 403);
    // Everything the server keeps for this uid: entitlement, prefs and the Vault Sync vaults it owns (ciphertext).
    const owned = '(SELECT id FROM vaults WHERE owner_uid = ?)';
    await db.batch([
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
    if (typeof productId !== 'string' || typeof token !== 'string' || !productId || !token || productId.length > 200 || token.length > 4096) return json({ error: 'bad_request' }, 400);
    // A purchase token belongs to one account: re-linking it elsewhere is refused.
    const owner = await db.prepare('SELECT uid FROM account_entitlements WHERE purchase_token = ?').bind(token).first<{ uid: string }>();
    if (owner && owner.uid !== c.uid) return json({ error: 'purchase_linked_to_another_account' }, 409);

    let check: PlayCheck = { status: 'unverified', expiresAt: null };
    if (env.PLAY_SERVICE_ACCOUNT_JSON && env.PLAY_PACKAGE_NAME) {
      check = await verifyPlayPurchase(env.PLAY_SERVICE_ACCOUNT_JSON, env.PLAY_PACKAGE_NAME, productId, token);
    }
    await db
      .prepare(
        `INSERT INTO account_entitlements (uid, product_id, purchase_token, status, expires_at, checked_at) VALUES (?1, ?2, ?3, ?4, ?5, ?6)
         ON CONFLICT(uid) DO UPDATE SET product_id = ?2, purchase_token = ?3, status = ?4, expires_at = ?5, checked_at = ?6`,
      )
      .bind(c.uid, productId, token, check.status, check.expiresAt, now)
      .run();
    const row = await db.prepare('SELECT product_id, status, expires_at, checked_at FROM account_entitlements WHERE uid = ?').bind(c.uid).first<EntRow>();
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
