// Per-IP request limits. Production uses Cloudflare's Rate Limiting bindings (wrangler.jsonc "ratelimits":
// counted per Cloudflare location, shared by every isolate there); without a binding (tests, wrangler dev) a
// best-effort per-isolate window is used instead.

export interface RateLimiter {
  limit(options: { key: string }): Promise<{ success: boolean }>;
}

export interface LimitsEnv {
  ACCOUNT_LIMITER?: RateLimiter;
  VAULT_LIMITER?: RateLimiter;
}

// Generous per IP: many phones share one carrier IP (CGNAT). Keep in sync with wrangler.jsonc.
const ACCOUNT_PER_MINUTE = 60; // profile, prefs, entitlement, delete: a few calls per session
const VAULT_PER_MINUTE = 600; // a sync uploads / downloads one request per encrypted chunk

const hits = new Map<string, number[]>();

/** Sliding one-minute window per key, in this isolate only. */
export function allow(key: string, perMinute = 20): boolean {
  const now = Date.now();
  const list = (hits.get(key) ?? []).filter((t) => now - t < 60_000);
  if (list.length >= perMinute) return false;
  list.push(now);
  hits.set(key, list);
  return true;
}

/** 429 when the caller's IP is over the limit of the account or vault routes; null otherwise (and for other paths). */
export async function routeLimit(req: Request, env: LimitsEnv, path: string): Promise<Response | null> {
  const group = path.startsWith("/v1/vault") ? "vault" : path.startsWith("/v1/account") ? "account" : null;
  if (!group) return null;
  const ip = req.headers.get("cf-connecting-ip") ?? "?";
  const limiter = group === "vault" ? env.VAULT_LIMITER : env.ACCOUNT_LIMITER;
  const ok = limiter
    ? (await limiter.limit({ key: ip })).success
    : allow(`${group}:${ip}`, group === "vault" ? VAULT_PER_MINUTE : ACCOUNT_PER_MINUTE);
  if (ok) return null;
  return new Response(JSON.stringify({ error: "rate limited" }), {
    status: 429,
    headers: { "content-type": "application/json", "retry-after": "60" },
  });
}
