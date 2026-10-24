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

/** The caller as a rate-limit key: an IPv4 address as is, an IPv6 address by its /64 (one subscriber gets a whole
 *  /64, so per-address keys would give unlimited buckets). */
export function ipKey(req: Request): string {
  const ip = req.headers.get("cf-connecting-ip") ?? "?";
  if (!ip.includes(":") || ip.includes(".")) return ip.slice(ip.lastIndexOf(":") + 1); // IPv4 (also ::ffff:a.b.c.d)
  const [head, tail] = ip.toLowerCase().split("::");
  const h = head ? head.split(":") : [];
  const t = tail ? tail.split(":") : [];
  const full = tail === undefined ? h : [...h, ...Array(Math.max(0, 8 - h.length - t.length)).fill("0"), ...t];
  return `${full.slice(0, 4).map((x) => x.replace(/^0+(?=.)/, "")).join(":")}::/64`;
}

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
  const ip = ipKey(req);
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
