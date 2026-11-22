// PDF NOVA Vault Sync: end-to-end encrypted document sync between a user's devices.
//
// The server only ever sees ciphertext. Each device derives two keys from the vault key it holds (created on the
// first device, given to the next one as the vault code): an encryption key that never leaves the device, and an
// auth key whose SHA-256 is stored here to admit new devices. Admitted devices get a random session token (stored
// hashed) that can be revoked. Documents are uploaded as encrypted chunks (AES-256-GCM on the device), committed
// with optimistic versioning (409 on a concurrent change), and listed as a change feed ordered by a per-vault
// sequence number.
//
// Every vault request also needs the signed-in PDF NOVA account: `Authorization: Bearer <Firebase ID token>`
// (verified like the account routes) — the device session token travels in `X-Vault-Token`. A vault belongs to the
// account that created it (vaults.owner_uid): other accounts get 403 even with the right vault code or a device
// token, and deleting the account deletes its vaults (account.ts).
//
// Storage: D1 (binding VAULT_DB). Chunks are at most 2 MB each (D1 row limit); a vault holds at most VAULT_MAX_BYTES
// counting staged uploads, an account owns at most MAX_VAULTS_PER_ACCOUNT vaults holding ACCOUNT_VAULT_MAX_BYTES together, and uploads stop when the whole
// database reaches VAULT_DB_MAX_BYTES (the same D1 holds accounts and rewards: a full D1 would break every write).
// Abandoned uploads are purged daily (purgeStaleChunks). Schema: ../vault_schema.sql (+ vault_account_migration.sql).

import { claimsOf, type AccountEnv } from "./account.ts";

export interface VaultEnv extends AccountEnv {
  VAULT_DB?: D1Database;
  VAULT_MAX_BYTES?: string; // default 100 MB per vault (D1 free plan: 500 MB per database)
  VAULT_DB_MAX_BYTES?: string; // default 400 MB: no new chunk once the database is this big
  ACCOUNT_VAULT_MAX_BYTES?: string; // default 150 MB over all of an account's vaults (< half of the database limit: two accounts cannot fill it)
}

const MAX_VAULTS_PER_ACCOUNT = 3;

const MAX_CHUNK = 2_000_000;
const MAX_CHUNKS = 200;
const STALE_UPLOAD_MS = 24 * 3600_000;

/** Daily (scheduled): chunks of uploads that were never committed, older than a day. Committed content is the
 *  chunk set an item's upload_id points to and is never touched. */
export async function purgeStaleChunks(db: D1Database, now = Date.now()): Promise<void> {
  await db
    .prepare("DELETE FROM chunks WHERE created_at < ? AND NOT EXISTS (SELECT 1 FROM items i WHERE i.vault_id = chunks.vault_id AND i.id = chunks.item_id AND i.upload_id = chunks.upload_id)")
    .bind(now - STALE_UPLOAD_MS)
    .run();
}

const json = (status: number, body: unknown) => new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json", "cache-control": "no-store" } });

const b64 = (bytes: ArrayBuffer | Uint8Array) => btoa(String.fromCharCode(...new Uint8Array(bytes)));
function unb64(s: string): Uint8Array | null {
  try {
    const bin = atob(s.replace(/-/g, "+").replace(/_/g, "/"));
    return Uint8Array.from(bin, (c) => c.charCodeAt(0));
  } catch {
    return null;
  }
}
const sha256 = async (bytes: Uint8Array) => b64(await crypto.subtle.digest("SHA-256", bytes));
const enc = new TextEncoder();
const randomToken = () => {
  const t = new Uint8Array(32);
  crypto.getRandomValues(t);
  return b64(t).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
};

/** Equal-time comparison of two base64 strings. */
function same(a: string, b: string): boolean {
  const x = enc.encode(a), y = enc.encode(b);
  if (x.length !== y.length) return false;
  let d = 0;
  for (let i = 0; i < x.length; i++) d |= x[i] ^ y[i];
  return d === 0;
}

const ID = /^[A-Za-z0-9_-]{8,64}$/;

interface Device {
  id: string;
  vault_id: string;
  name: string;
  owner_uid: string | null;
}

/** The device of the `X-Vault-Token` session (not revoked), with its vault's owner. */
async function device(db: D1Database, req: Request): Promise<Device | null> {
  const token = (req.headers.get("x-vault-token") ?? "").trim();
  if (token.length < 20) return null;
  const hash = await sha256(enc.encode(token));
  const d = await db.prepare("SELECT d.id, d.vault_id, d.name, v.owner_uid FROM devices d JOIN vaults v ON v.id = d.vault_id WHERE d.token_hash = ? AND d.revoked = 0").bind(hash).first<Device>();
  if (d) await db.prepare("UPDATE devices SET last_seen = ? WHERE id = ?").bind(Date.now(), d.id).run();
  return d;
}

/** A vault made before accounts existed (owner_uid NULL) is claimed by the first account that uses it. */
async function ownedBy(db: D1Database, vaultId: string, owner: string | null, uid: string): Promise<boolean> {
  if (owner === uid) return true;
  if (owner !== null) return false;
  const r = await db.prepare("UPDATE vaults SET owner_uid = ? WHERE id = ? AND owner_uid IS NULL").bind(uid, vaultId).run();
  return r.meta.changes === 1;
}

async function body(req: Request): Promise<Record<string, unknown> | null> {
  try {
    const t = await req.text();
    if (t.length > 64_000) return null;
    const j = JSON.parse(t);
    return j && typeof j === "object" ? j : null;
  } catch {
    return null;
  }
}

async function admit(db: D1Database, vaultId: string, name: string): Promise<Response> {
  const token = randomToken();
  const id = crypto.randomUUID();
  const now = Date.now();
  await db.prepare("INSERT INTO devices (id, vault_id, name, token_hash, created_at, last_seen, revoked) VALUES (?, ?, ?, ?, ?, ?, 0)").bind(id, vaultId, name.slice(0, 60), await sha256(enc.encode(token)), now, now).run();
  return json(200, { device_id: id, token });
}

/** Handles /v1/vault/*; null when the path is not a vault route. */
export async function vault(req: Request, env: VaultEnv, url: URL): Promise<Response | null> {
  const path = url.pathname;
  if (!path.startsWith("/v1/vault")) return null;
  const db = env.VAULT_DB;
  if (!db) return json(503, { error: "vault storage not configured" });
  const maxBytes = Number(env.VAULT_MAX_BYTES || 100_000_000);

  // ---------------------------------------------------------------- the signed-in account (every route)
  const account = await claimsOf(req, env); // 503 account_not_configured · 401 unauthenticated / invalid_token
  if (account instanceof Response) return account;
  const uid = account.uid;

  // ---------------------------------------------------------------- create / join (vault auth key)
  if (req.method === "POST" && (path === "/v1/vault/create" || path === "/v1/vault/join")) {
    const b = await body(req);
    const vaultId = String(b?.vault_id ?? ""), auth = unb64(String(b?.auth ?? "")), name = String(b?.device_name ?? "Device");
    if (!ID.test(vaultId) || !auth || auth.length !== 32) return json(400, { error: "bad request" });
    const authHash = await sha256(auth);
    const existing = await db.prepare("SELECT auth_hash, owner_uid FROM vaults WHERE id = ?").bind(vaultId).first<{ auth_hash: string; owner_uid: string | null }>();
    if (path === "/v1/vault/create") {
      if (existing) return json(409, { error: "vault exists" });
      const owned = await db.prepare("SELECT COUNT(*) AS n FROM vaults WHERE owner_uid = ?").bind(uid).first<{ n: number }>();
      if ((owned?.n ?? 0) >= MAX_VAULTS_PER_ACCOUNT) return json(409, { error: "vault_limit" });
      await db.prepare("INSERT INTO vaults (id, auth_hash, created_at, seq, bytes, owner_uid) VALUES (?, ?, ?, 0, 0, ?)").bind(vaultId, authHash, Date.now(), uid).run();
      return admit(db, vaultId, name);
    }
    if (!existing) return json(404, { error: "no such vault" });
    if (!same(existing.auth_hash, authHash)) return json(403, { error: "wrong vault code" });
    if (!(await ownedBy(db, vaultId, existing.owner_uid, uid))) return json(403, { error: "wrong_account" });
    return admit(db, vaultId, name);
  }

  // ---------------------------------------------------------------- everything else: a device session of this account
  const dev = await device(db, req);
  if (!dev) return json(401, { error: "device_revoked" });
  if (!(await ownedBy(db, dev.vault_id, dev.owner_uid, uid))) return json(403, { error: "wrong_account" });
  const v = dev.vault_id;

  if (req.method === "GET" && path === "/v1/vault/status") {
    const s = await db.prepare("SELECT seq, bytes FROM vaults WHERE id = ?").bind(v).first<{ seq: number; bytes: number }>();
    const n = await db.prepare("SELECT COUNT(*) AS n FROM items WHERE vault_id = ? AND deleted = 0").bind(v).first<{ n: number }>();
    return json(200, { seq: s?.seq ?? 0, bytes: s?.bytes ?? 0, max_bytes: maxBytes, items: n?.n ?? 0, device_id: dev.id });
  }

  if (req.method === "GET" && path === "/v1/vault/devices") {
    const r = await db.prepare("SELECT id, name, created_at, last_seen FROM devices WHERE vault_id = ? AND revoked = 0 ORDER BY created_at").bind(v).all();
    return json(200, { devices: r.results.map((d) => ({ ...d, current: d.id === dev.id })) });
  }

  let m = path.match(/^\/v1\/vault\/devices\/([A-Za-z0-9-]{8,64})$/);
  if (req.method === "DELETE" && m) {
    await db.prepare("UPDATE devices SET revoked = 1 WHERE id = ? AND vault_id = ?").bind(m[1], v).run();
    return json(200, { ok: true });
  }

  if (req.method === "POST" && path === "/v1/vault/destroy") {
    await db.batch([
      db.prepare("DELETE FROM chunks WHERE vault_id = ?").bind(v),
      db.prepare("DELETE FROM items WHERE vault_id = ?").bind(v),
      db.prepare("DELETE FROM devices WHERE vault_id = ?").bind(v),
      db.prepare("DELETE FROM vaults WHERE id = ?").bind(v),
    ]);
    return json(200, { ok: true });
  }

  if (req.method === "GET" && path === "/v1/vault/changes") {
    const since = Math.max(0, Number(url.searchParams.get("since") ?? 0) || 0);
    const limit = Math.min(500, Math.max(1, Number(url.searchParams.get("limit") ?? 200) || 200));
    const r = await db.prepare("SELECT id, version, seq, deleted, meta, size, chunks, updated_at, device_id FROM items WHERE vault_id = ? AND seq > ? ORDER BY seq LIMIT ?").bind(v, since, limit + 1).all();
    const rows = r.results.slice(0, limit);
    const cursor = rows.length ? (rows[rows.length - 1].seq as number) : since;
    return json(200, { items: rows, cursor, more: r.results.length > limit });
  }

  // PUT /v1/vault/items/:id/uploads/:upload/chunks/:idx   (staged until commit)
  m = path.match(/^\/v1\/vault\/items\/([A-Za-z0-9_-]{8,64})\/uploads\/([A-Za-z0-9_-]{8,64})\/chunks\/(\d{1,3})$/);
  if (req.method === "PUT" && m) {
    const idx = Number(m[3]);
    if (idx >= MAX_CHUNKS) return json(400, { error: "too many chunks" });
    const data = new Uint8Array(await req.arrayBuffer());
    if (data.length === 0 || data.length > MAX_CHUNK) return json(413, { error: "chunk size" });
    // Everything the vault stores, staged uploads included: uploads that are never committed must count too.
    // ponytail: sums the vault's chunk rows per PUT (D1 rows read); keep a running total if vaults get large.
    const s = await db.prepare("SELECT COALESCE(SUM(LENGTH(data)), 0) AS bytes FROM chunks WHERE vault_id = ?").bind(v).all<{ bytes: number }>();
    // An upload that can't finish: its staged chunks go now. They counted against the quota for a day, and every other
    // upload was refused meanwhile, small ones included (audit 2026-11-21).
    const full = async () => {
      await db.prepare("DELETE FROM chunks WHERE vault_id = ? AND item_id = ? AND upload_id = ?").bind(v, m![1], m![2]).run();
      return json(413, { error: "vault full" });
    };
    if ((s.results[0]?.bytes ?? 0) + data.length > maxBytes) return full();
    // All vaults of the owning account. ponytail: SUM-then-INSERT is not atomic; parallel chunk uploads can overshoot
    // by up to (parallel PUTs) x 2 MB. Exact accounting would need a counter row updated in the same batch.
    const a = await db.prepare("SELECT COALESCE(SUM(LENGTH(c.data)), 0) AS bytes FROM chunks c JOIN vaults o ON o.id = c.vault_id WHERE o.owner_uid = ?").bind(uid).first<{ bytes: number }>();
    if ((a?.bytes ?? 0) + data.length > Number(env.ACCOUNT_VAULT_MAX_BYTES || 150_000_000)) return full();
    if ((s.meta?.size_after ?? 0) + data.length > Number(env.VAULT_DB_MAX_BYTES || 400_000_000)) {
      console.log("[pdf-nova] vault upload refused: database near its size limit");
      return json(413, { error: "storage full" });
    }
    await db.prepare("INSERT OR REPLACE INTO chunks (vault_id, item_id, upload_id, idx, data, created_at) VALUES (?, ?, ?, ?, ?, ?)").bind(v, m[1], m[2], idx, data, Date.now()).run();
    return new Response(null, { status: 204 });
  }

  // POST /v1/vault/items/:id/commit {upload_id?, base_version, chunks, meta}  (no upload_id: metadata only)
  // POST /v1/vault/items/:id/delete {base_version}
  // Optimistic versioning: the first statement only applies when the item is still at base_version (atomic in
  // the batch); otherwise 409 with the current version and nothing else changes for the item.
  m = path.match(/^\/v1\/vault\/items\/([A-Za-z0-9_-]{8,64})\/(commit|delete)$/);
  if (req.method === "POST" && m) {
    const itemId = m[1], b = await body(req);
    if (!b) return json(400, { error: "bad request" });
    const base = Math.max(0, Number(b.base_version ?? 0) || 0);
    const now = Date.now();
    // The feed's sequence number is taken inside the commit's batch (one transaction): taken before it, a reader could
    // move its cursor past a commit still being written and never see it (audit 2026-11-21).
    const version = base + 1;
    const nextSeq = "(SELECT seq FROM vaults WHERE id = ?)";
    let first: D1PreparedStatement;
    if (m[2] === "delete") {
      first = db.prepare(`UPDATE items SET version = ?, seq = ${nextSeq}, deleted = 1, meta = NULL, size = 0, chunks = 0, upload_id = NULL, updated_at = ?, device_id = ? WHERE vault_id = ? AND id = ? AND version = ?`).bind(version, v, now, dev.id, v, itemId, base);
    } else {
      const meta = String(b.meta ?? "");
      if (!meta || meta.length > 32_000) return json(400, { error: "meta" });
      if (b.upload_id == null) {
        // Metadata only (rename, folder…): the content stays.
        first = db.prepare(`UPDATE items SET version = ?, seq = ${nextSeq}, meta = ?, updated_at = ?, device_id = ? WHERE vault_id = ? AND id = ? AND version = ? AND deleted = 0 AND upload_id IS NOT NULL`).bind(version, v, meta, now, dev.id, v, itemId, base);
      } else {
        const upload = String(b.upload_id);
        if (!ID.test(upload)) return json(400, { error: "upload" });
        const chunks = Number(b.chunks ?? 0);
        const staged = await db.prepare("SELECT COUNT(*) AS n, COALESCE(SUM(LENGTH(data)), 0) AS bytes FROM chunks WHERE vault_id = ? AND item_id = ? AND upload_id = ?").bind(v, itemId, upload).first<{ n: number; bytes: number }>();
        if (!chunks || staged?.n !== chunks) return json(400, { error: "missing chunks", staged: staged?.n ?? 0 });
        first = db
          .prepare(
            `INSERT INTO items (vault_id, id, version, seq, deleted, meta, size, chunks, upload_id, updated_at, device_id) VALUES (?, ?, ?, ${nextSeq}, 0, ?, ?, ?, ?, ?, ?) ` +
              "ON CONFLICT(vault_id, id) DO UPDATE SET version = excluded.version, seq = excluded.seq, deleted = 0, meta = excluded.meta, size = excluded.size, chunks = excluded.chunks, upload_id = excluded.upload_id, updated_at = excluded.updated_at, device_id = excluded.device_id WHERE items.version = ?",
          )
          .bind(v, itemId, version, v, meta, staged.bytes, chunks, upload, now, dev.id, base);
        if (base === 0) {
          // A new item must not exist yet (the upsert's WHERE only guards updates).
          const exists = await db.prepare("SELECT version FROM items WHERE vault_id = ? AND id = ?").bind(v, itemId).first<{ version: number }>();
          if (exists) return json(409, { error: "conflict", version: exists.version });
        }
      }
    }
    const results = await db.batch([
      db.prepare("UPDATE vaults SET seq = seq + 1 WHERE id = ?").bind(v),
      first,
      // Only the item's current content is kept (a commit that lost a race leaves the winner's chunks alone).
      db.prepare("DELETE FROM chunks WHERE vault_id = ? AND item_id = ? AND upload_id IS NOT (SELECT upload_id FROM items WHERE vault_id = ? AND id = ?) AND created_at < ?").bind(v, itemId, v, itemId, now + 1),
      db.prepare("UPDATE vaults SET bytes = (SELECT COALESCE(SUM(size), 0) FROM items WHERE vault_id = ? AND deleted = 0) WHERE id = ?").bind(v, v),
      // Staged chunks of abandoned uploads (older than a day) are cleaned up as we go.
      db.prepare("DELETE FROM chunks WHERE vault_id = ? AND created_at < ? AND upload_id NOT IN (SELECT upload_id FROM items WHERE vault_id = ? AND upload_id IS NOT NULL)").bind(v, now - STALE_UPLOAD_MS, v),
    ]);
    if (!results[0].meta.changes) return json(404, { error: "no such vault" });
    if (!results[1].meta.changes) {
      const cur = await db.prepare("SELECT version FROM items WHERE vault_id = ? AND id = ?").bind(v, itemId).first<{ version: number }>();
      if (!cur && m[2] === "delete") return json(404, { error: "no such item" });
      return json(409, { error: "conflict", version: cur?.version ?? 0 });
    }
    const done = await db.prepare("SELECT seq FROM items WHERE vault_id = ? AND id = ?").bind(v, itemId).first<{ seq: number }>();
    return json(200, { version, seq: done?.seq ?? 0 });
  }

  // GET /v1/vault/items/:id/chunks/:idx  (current content)
  m = path.match(/^\/v1\/vault\/items\/([A-Za-z0-9_-]{8,64})\/chunks\/(\d{1,3})$/);
  if (req.method === "GET" && m) {
    const cur = await db.prepare("SELECT version, upload_id FROM items WHERE vault_id = ? AND id = ? AND deleted = 0").bind(v, m[1]).first<{ version: number; upload_id: string }>();
    if (!cur) return json(404, { error: "no such item" });
    const c = await db.prepare("SELECT data FROM chunks WHERE vault_id = ? AND item_id = ? AND upload_id = ? AND idx = ?").bind(v, m[1], cur.upload_id, Number(m[2])).first<{ data: ArrayBuffer | number[] }>();
    if (!c) return json(404, { error: "no such chunk" });
    const data = c.data instanceof ArrayBuffer ? new Uint8Array(c.data) : Uint8Array.from(c.data as number[]);
    return new Response(data, { status: 200, headers: { "content-type": "application/octet-stream", "x-vault-version": String(cur.version), "cache-control": "no-store" } });
  }

  return json(404, { error: "not found" });
}
