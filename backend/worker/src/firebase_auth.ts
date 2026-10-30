// Firebase Authentication ID token verification for the Worker (no Admin SDK:
// it does not run on Workers). Follows Google's documented checks:
// https://firebase.google.com/docs/auth/admin/verify-id-tokens#verify_id_tokens_using_a_third-party_jwt_library
//   header: alg RS256, kid present in Google's securetoken JWKS
//   payload: exp in the future, iat and auth_time in the past, aud = project id,
//            iss = https://securetoken.google.com/<project id>, sub non-empty (<= 128 chars)

export const SECURETOKEN_JWKS_URL = 'https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com';

/** Clock skew tolerated on exp / iat / auth_time, in seconds. */
export const SKEW_S = 60;

export interface FirebaseClaims {
  uid: string;
  email?: string;
  emailVerified: boolean;
  name?: string;
  /** firebase.sign_in_provider, e.g. "password", "google.com", "microsoft.com". */
  signInProvider?: string;
  authTime: number;
  exp: number;
}

export class TokenError extends Error {}

type Jwk = JsonWebKey & { kid?: string };
export type JwksFetcher = () => Promise<{ keys: Jwk[]; maxAgeS: number }>;

// One key set per JWKS URL (Firebase Auth ID tokens here, App Check tokens in app_check.ts).
const caches = new Map<string, { keys: Map<string, CryptoKey>; until: number }>();
const lastForced = new Map<string, number>();

/** Test hook: forget the cached keys. */
export function resetJwksCache(): void {
  caches.clear();
  lastForced.clear();
}

export async function fetchJwks(url: string): Promise<{ keys: Jwk[]; maxAgeS: number }> {
  const res = await fetch(url);
  if (!res.ok) throw new TokenError(`jwks fetch ${res.status}`);
  const maxAge = /max-age=(\d+)/.exec(res.headers.get('cache-control') ?? '');
  const body = (await res.json()) as { keys: Jwk[] };
  return { keys: body.keys, maxAgeS: maxAge ? Number(maxAge[1]) : 3600 };
}

export async function keyFor(url: string, kid: string, nowS: number, fetcher: JwksFetcher): Promise<CryptoKey> {
  // Refetch when expired, or once when an unknown kid shows up (Google rotated keys early) —
  // at most once a minute so junk kids cannot turn every request into a JWKS fetch.
  for (let attempt = 0; attempt < 2; attempt++) {
    const forced = attempt === 1;
    if (forced) {
      if (nowS - (lastForced.get(url) ?? 0) < 60) break;
      lastForced.set(url, nowS);
    }
    let cache = caches.get(url);
    if (!cache || cache.until <= nowS || forced) {
      const { keys, maxAgeS } = await fetcher();
      const map = new Map<string, CryptoKey>();
      for (const jwk of keys) {
        if (!jwk.kid || jwk.kty !== 'RSA') continue;
        const { kid: id, ...rest } = jwk;
        map.set(id, await crypto.subtle.importKey('jwk', { ...rest, alg: 'RS256', ext: true }, { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' }, false, ['verify']));
      }
      cache = { keys: map, until: nowS + maxAgeS };
      caches.set(url, cache);
    }
    const key = cache.keys.get(kid);
    if (key) return key;
  }
  throw new TokenError('unknown kid');
}

/** Throws [TokenError] on bad base64: any other error would escape the callers' TokenError handling (and skip the
 *  AI caps, which treat an unexpected error as an outage). */
export function b64urlBytes(s: string): Uint8Array {
  const b64 = s.replace(/-/g, '+').replace(/_/g, '/') + '==='.slice((s.length + 3) % 4);
  let bin: string;
  try {
    bin = atob(b64);
  } catch {
    throw new TokenError('malformed token');
  }
  const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
  return out;
}

export function b64urlJson(s: string): Record<string, unknown> {
  try {
    return JSON.parse(new TextDecoder().decode(b64urlBytes(s)));
  } catch {
    throw new TokenError('malformed token');
  }
}

/**
 * True only for local development against the Firebase Auth emulator: the FIREBASE_AUTH_EMULATOR_HOST var is set
 * (never in wrangler.jsonc — pass it with `wrangler dev --var`) AND the request reached the Worker on a local
 * address. A deployed Worker is only reachable through its public hostname, so it never accepts emulator tokens,
 * even if the var were set by mistake.
 */
export function emulatorAllowed(emulatorHost: string | undefined, url: URL): boolean {
  return !!emulatorHost && ['localhost', '127.0.0.1', '10.0.2.2', '[::1]'].includes(url.hostname);
}

/**
 * Verifies a Firebase ID token and returns its claims; throws [TokenError] on any failure.
 * `fetcher` and `nowS` exist for tests. `emulator` (see [emulatorAllowed]) also accepts the Auth emulator's unsigned
 * tokens (alg "none"); every claim is still checked.
 */
export async function verifyFirebaseIdToken(token: string, projectId: string, opts: { fetcher?: JwksFetcher; nowS?: number; emulator?: boolean } = {}): Promise<FirebaseClaims> {
  if (!projectId) throw new TokenError('FIREBASE_PROJECT_ID not configured');
  const parts = token.split('.');
  if (parts.length !== 3) throw new TokenError('malformed token');
  const header = b64urlJson(parts[0]);
  const p = b64urlJson(parts[1]);
  const unsigned = opts.emulator === true && header.alg === 'none';
  if (header.alg !== 'RS256' && !unsigned) throw new TokenError('bad alg');
  if (typeof header.kid !== 'string' && !unsigned) throw new TokenError('missing kid');

  const now = opts.nowS ?? Math.floor(Date.now() / 1000);
  if (p.aud !== projectId) throw new TokenError('bad aud');
  if (p.iss !== `https://securetoken.google.com/${projectId}`) throw new TokenError('bad iss');
  if (typeof p.sub !== 'string' || p.sub.length === 0 || p.sub.length > 128) throw new TokenError('bad sub');
  if (typeof p.exp !== 'number' || p.exp + SKEW_S <= now) throw new TokenError('expired');
  if (typeof p.iat !== 'number' || p.iat - SKEW_S > now) throw new TokenError('bad iat');
  if (typeof p.auth_time !== 'number' || p.auth_time - SKEW_S > now) throw new TokenError('bad auth_time');

  if (!unsigned) {
    const key = await keyFor(SECURETOKEN_JWKS_URL, header.kid as string, now, opts.fetcher ?? (() => fetchJwks(SECURETOKEN_JWKS_URL)));
    const ok = await crypto.subtle.verify('RSASSA-PKCS1-v1_5', key, b64urlBytes(parts[2]), new TextEncoder().encode(`${parts[0]}.${parts[1]}`));
    if (!ok) throw new TokenError('bad signature');
  }

  const fb = (p.firebase ?? {}) as { sign_in_provider?: string };
  return {
    uid: p.sub,
    email: typeof p.email === 'string' ? p.email : undefined,
    emailVerified: p.email_verified === true,
    name: typeof p.name === 'string' ? p.name : undefined,
    signInProvider: fb.sign_in_provider,
    authTime: p.auth_time,
    exp: p.exp,
  };
}
