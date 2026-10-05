-- PDF NOVA optional account (Firebase uid). Apply: npx wrangler d1 execute pdfnova-vault --remote --file account_schema.sql
CREATE TABLE IF NOT EXISTS account_entitlements (
  uid TEXT PRIMARY KEY,
  product_id TEXT NOT NULL,
  purchase_token TEXT NOT NULL UNIQUE,
  status TEXT NOT NULL,          -- verified | rejected | error | unverified
  expires_at INTEGER,            -- ms epoch, NULL for one-time purchases
  checked_at INTEGER NOT NULL    -- ms epoch of the last Play check
);

CREATE TABLE IF NOT EXISTS account_prefs (
  uid TEXT PRIMARY KEY,
  prefs TEXT NOT NULL,           -- small JSON object (<= 16 KB)
  updated_at INTEGER NOT NULL
);
