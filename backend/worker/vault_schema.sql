-- PDF NOVA Vault Sync (D1). New database: npx wrangler d1 execute pdfnova-vault --remote --file vault_schema.sql
-- A database created before accounts (no vaults.owner_uid): run vault_account_migration.sql once instead.
CREATE TABLE IF NOT EXISTS vaults (
  id TEXT PRIMARY KEY,
  auth_hash TEXT NOT NULL,        -- SHA-256 of the auth key derived on the devices (never the vault key)
  created_at INTEGER NOT NULL,
  seq INTEGER NOT NULL DEFAULT 0, -- change counter
  bytes INTEGER NOT NULL DEFAULT 0,
  owner_uid TEXT                  -- Firebase uid of the PDF NOVA account that owns the vault
);
CREATE INDEX IF NOT EXISTS vaults_owner ON vaults (owner_uid);
CREATE TABLE IF NOT EXISTS devices (
  id TEXT PRIMARY KEY,
  vault_id TEXT NOT NULL,
  name TEXT NOT NULL,
  token_hash TEXT NOT NULL UNIQUE, -- SHA-256 of the device session token
  created_at INTEGER NOT NULL,
  last_seen INTEGER NOT NULL,
  revoked INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS devices_vault ON devices (vault_id);
CREATE TABLE IF NOT EXISTS items (
  vault_id TEXT NOT NULL,
  id TEXT NOT NULL,
  version INTEGER NOT NULL,
  seq INTEGER NOT NULL,
  deleted INTEGER NOT NULL DEFAULT 0,
  meta TEXT,                      -- encrypted on the device (name, folder, dates…)
  size INTEGER NOT NULL DEFAULT 0,
  chunks INTEGER NOT NULL DEFAULT 0,
  upload_id TEXT,
  updated_at INTEGER NOT NULL,
  device_id TEXT,
  PRIMARY KEY (vault_id, id)
);
CREATE INDEX IF NOT EXISTS items_seq ON items (vault_id, seq);
CREATE TABLE IF NOT EXISTS chunks (
  vault_id TEXT NOT NULL,
  item_id TEXT NOT NULL,
  upload_id TEXT NOT NULL,
  idx INTEGER NOT NULL,
  data BLOB NOT NULL,             -- AES-256-GCM ciphertext (nonce + data + tag)
  created_at INTEGER NOT NULL,
  PRIMARY KEY (vault_id, item_id, upload_id, idx)
);
