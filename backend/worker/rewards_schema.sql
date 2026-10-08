-- PDF NOVA rewarded ads, server-side verification (docs/ads/SSV_PROTOCOL.md). Same D1 as the vault.
-- Apply: npx wrangler d1 execute pdfnova-vault --remote --file rewards_schema.sql
-- Times are ms epoch. Idempotency lives in the primary keys + conditional UPDATEs, never in Worker memory.
CREATE TABLE IF NOT EXISTS reward_intents (
  nonce TEXT PRIMARY KEY,          -- 128-bit random, base64url; sent to AdMob as custom_data
  subject TEXT NOT NULL,           -- u:<firebase uid> | g:<guest id>
  user_id TEXT NOT NULL,           -- opaque id sent to AdMob as user_id
  kind TEXT NOT NULL,              -- documents | ai
  status TEXT NOT NULL,            -- pending | verified | claimed | rejected | expired
  created_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL,
  transaction_id TEXT
);
CREATE INDEX IF NOT EXISTS reward_intents_subject ON reward_intents (subject);

CREATE TABLE IF NOT EXISTS ad_reward_transactions (
  transaction_id TEXT PRIMARY KEY, -- AdMob's unique id per reward: a retried callback cannot grant twice
  nonce TEXT,
  user_id TEXT,
  ad_unit TEXT,
  reward_item TEXT,
  reward_amount INTEGER,
  kind TEXT,
  status TEXT NOT NULL,            -- pending | verified | rejected | test
  reason TEXT,
  created_at INTEGER NOT NULL,
  verified_at INTEGER
);

CREATE TABLE IF NOT EXISTS ai_progress (
  subject TEXT PRIMARY KEY,
  steps INTEGER NOT NULL,          -- claimed AI ads in the current 60 min window
  window_start INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS ai_unlocks (
  id TEXT PRIMARY KEY,
  subject TEXT NOT NULL,
  uses_left INTEGER NOT NULL,
  expires_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS ai_unlocks_subject ON ai_unlocks (subject);

CREATE TABLE IF NOT EXISTS rate_limits (
  key TEXT PRIMARY KEY,            -- <scope>:<hmac of ip | subject>
  "window" INTEGER NOT NULL,       -- hour number (ms epoch / 3600000)
  count INTEGER NOT NULL
);
