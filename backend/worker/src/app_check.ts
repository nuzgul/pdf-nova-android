// Firebase App Check for the app's /v1 calls: the app sends `X-Firebase-AppCheck` (lib/core/auth/app_check.dart), an
// RS256 JWT that Firebase issues after Play Integrity (Play build) or a registered debug token (QA build). Checks, per
// https://firebase.google.com/docs/app-check/custom-resource-backend:
//   header: alg RS256, typ JWT, kid in the App Check JWKS (cached up to 6 h, as Firebase recommends)
//   payload: iss = https://firebaseappcheck.googleapis.com/<project number>, aud contains projects/<project number>,
//            exp in the future, sub (the Firebase app id) non-empty
// Vars: FIREBASE_PROJECT_NUMBER turns the check on; APP_CHECK_APP_IDS (comma-separated Firebase app ids, optional)
// limits accepted tokens to those apps ("invalid:foreign_app" otherwise: e.g. a QA build's fixed debug token can't
// pass for the Play app, audit 2026-11-05 SEC3-1); APP_CHECK_ENFORCE "true" refuses missing / invalid tokens (401
// app_check), anything else = monitor mode: the outcome only goes into the request log line ("appcheck=…").
// Enforced, a JWKS outage refuses too (fail closed); the keys are cached for 6 h, so only a long one matters.
import { TokenError, SKEW_S, b64urlBytes, b64urlJson, fetchJwks, keyFor, type JwksFetcher } from './firebase_auth.ts';

export const APP_CHECK_JWKS_URL = 'https://firebaseappcheck.googleapis.com/v1/jwks';
const MAX_CACHE_S = 6 * 3600;

export interface AppCheckEnv {
  FIREBASE_PROJECT_NUMBER?: string;
  APP_CHECK_ENFORCE?: string;
  APP_CHECK_APP_IDS?: string;
}

/** Verifies an App Check token; returns the Firebase app id it was issued to. Throws [TokenError]. */
export async function verifyAppCheckToken(token: string, projectNumber: string, opts: { fetcher?: JwksFetcher; nowS?: number } = {}): Promise<string> {
  const parts = token.split('.');
  if (parts.length !== 3) throw new TokenError('malformed token');
  const header = b64urlJson(parts[0]);
  const p = b64urlJson(parts[1]);
  if (header.alg !== 'RS256') throw new TokenError('bad alg');
  if (header.typ !== 'JWT') throw new TokenError('bad typ');
  if (typeof header.kid !== 'string') throw new TokenError('missing kid');
  const now = opts.nowS ?? Math.floor(Date.now() / 1000);
  if (p.iss !== `https://firebaseappcheck.googleapis.com/${projectNumber}`) throw new TokenError('bad iss');
  if (!(Array.isArray(p.aud) ? p.aud : [p.aud]).includes(`projects/${projectNumber}`)) throw new TokenError('bad aud');
  if (typeof p.exp !== 'number' || p.exp + SKEW_S <= now) throw new TokenError('expired');
  if (typeof p.sub !== 'string' || p.sub.length === 0) throw new TokenError('bad sub');
  const fetcher = opts.fetcher ?? (async () => {
    const j = await fetchJwks(APP_CHECK_JWKS_URL);
    return { keys: j.keys, maxAgeS: Math.min(j.maxAgeS, MAX_CACHE_S) };
  });
  const key = await keyFor(APP_CHECK_JWKS_URL, header.kid, now, fetcher);
  const ok = await crypto.subtle.verify('RSASSA-PKCS1-v1_5', key, b64urlBytes(parts[2]), new TextEncoder().encode(`${parts[0]}.${parts[1]}`));
  if (!ok) throw new TokenError('bad signature');
  return p.sub;
}

/**
 * The request's App Check outcome for the log ("ok", "missing", "invalid:<reason>"; "" when the check is off) and
 * whether to refuse it (enforce mode only).
 */
export async function appCheck(req: Request, env: AppCheckEnv, opts: { fetcher?: JwksFetcher; nowS?: number } = {}): Promise<{ outcome: string; refuse: boolean }> {
  if (!env.FIREBASE_PROJECT_NUMBER) return { outcome: '', refuse: false };
  const enforce = env.APP_CHECK_ENFORCE === 'true';
  const token = req.headers.get('x-firebase-appcheck');
  if (!token) return { outcome: 'missing', refuse: enforce };
  try {
    const app = await verifyAppCheckToken(token, env.FIREBASE_PROJECT_NUMBER, opts);
    const allowed = (env.APP_CHECK_APP_IDS ?? '').split(',').map((a) => a.trim()).filter(Boolean);
    if (allowed.length && !allowed.includes(app)) return { outcome: 'invalid:foreign_app', refuse: enforce };
    return { outcome: 'ok', refuse: false };
  } catch (e) {
    // TokenError messages are fixed short phrases (never token content); anything else is a JWKS fetch failure.
    return { outcome: `invalid:${e instanceof TokenError ? e.message.replace(/ /g, '_') : 'jwks_unavailable'}`, refuse: enforce };
  }
}
