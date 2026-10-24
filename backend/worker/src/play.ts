// Google Play Developer API purchase check, authenticated with a service-account key
// (secret PLAY_SERVICE_ACCOUNT_JSON; the account needs "View financial data" in Play Console).

export interface PlayCheck {
  /** verified = Play says purchased/active; rejected = Play says not owned; error = could not ask Play; unverified = no credentials. */
  status: 'verified' | 'rejected' | 'error' | 'unverified';
  expiresAt: number | null;
}

const API = 'https://androidpublisher.googleapis.com/androidpublisher/v3/applications';

let tokenCache: { token: string; until: number } | null = null;

function pemToDer(pem: string): ArrayBuffer {
  const b64 = pem.replace(/-----[^-]+-----/g, '').replace(/\s+/g, '');
  const bin = atob(b64);
  const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
  return out.buffer;
}

const b64url = (data: ArrayBuffer | string) => {
  const bytes = typeof data === 'string' ? new TextEncoder().encode(data) : new Uint8Array(data);
  let s = '';
  for (const b of bytes) s += String.fromCharCode(b);
  return btoa(s).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
};

async function accessToken(saJson: string): Promise<string> {
  const nowS = Math.floor(Date.now() / 1000);
  if (tokenCache && tokenCache.until > nowS + 60) return tokenCache.token;
  const sa = JSON.parse(saJson) as { client_email: string; private_key: string; token_uri?: string };
  const aud = sa.token_uri ?? 'https://oauth2.googleapis.com/token';
  const unsigned = `${b64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }))}.${b64url(
    JSON.stringify({ iss: sa.client_email, scope: 'https://www.googleapis.com/auth/androidpublisher', aud, iat: nowS, exp: nowS + 3600 }),
  )}`;
  const key = await crypto.subtle.importKey('pkcs8', pemToDer(sa.private_key), { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' }, false, ['sign']);
  const sig = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', key, new TextEncoder().encode(unsigned));
  const res = await fetch(aud, {
    method: 'POST',
    headers: { 'content-type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({ grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer', assertion: `${unsigned}.${b64url(sig)}` }),
  });
  if (!res.ok) throw new Error(`play oauth ${res.status}`);
  const t = (await res.json()) as { access_token: string; expires_in: number };
  tokenCache = { token: t.access_token, until: nowS + t.expires_in };
  return t.access_token;
}

/** Subscriptions first (subscriptionsv2), then one-time products. */
export async function verifyPlayPurchase(saJson: string, pkg: string, productId: string, purchaseToken: string): Promise<PlayCheck> {
  try {
    const auth = { authorization: `Bearer ${await accessToken(saJson)}` };
    const sub = await fetch(`${API}/${encodeURIComponent(pkg)}/purchases/subscriptionsv2/tokens/${encodeURIComponent(purchaseToken)}`, { headers: auth });
    // Google failing is not "not owned": a 5xx / 429 must not fall through to the products check and read as rejected.
    if (sub.status >= 500 || sub.status === 429) return { status: 'error', expiresAt: null };
    if (sub.ok) {
      const s = (await sub.json()) as { subscriptionState?: string; lineItems?: { productId?: string; expiryTime?: string }[] };
      // The token must be for the claimed product: a token of another subscription in the same app proves nothing.
      const item = s.lineItems?.find((l) => l.productId === productId);
      if (!item) return { status: 'rejected', expiresAt: null };
      const expiresAt = item.expiryTime ? Date.parse(item.expiryTime) : null;
      // CANCELED = auto-renew off but paid until expiry; refunds / revocations end as EXPIRED.
      const active = ['SUBSCRIPTION_STATE_ACTIVE', 'SUBSCRIPTION_STATE_IN_GRACE_PERIOD', 'SUBSCRIPTION_STATE_CANCELED'].includes(s.subscriptionState ?? '');
      return { status: active && (expiresAt == null || expiresAt > Date.now()) ? 'verified' : 'rejected', expiresAt };
    }
    const prod = await fetch(`${API}/${encodeURIComponent(pkg)}/purchases/products/${encodeURIComponent(productId)}/tokens/${encodeURIComponent(purchaseToken)}`, { headers: auth });
    if (prod.ok) {
      const p = (await prod.json()) as { purchaseState?: number };
      return { status: p.purchaseState === 0 ? 'verified' : 'rejected', expiresAt: null };
    }
    return { status: prod.status === 404 || prod.status === 400 || prod.status === 410 ? 'rejected' : 'error', expiresAt: null };
  } catch {
    return { status: 'error', expiresAt: null };
  }
}
