-- Vault Sync bound to the PDF NOVA account (round 6). Additive: run ONCE on a database created from the older
-- vault_schema.sql (a second run fails with "duplicate column name", harmless):
--   npx wrangler d1 execute pdfnova-vault --remote --file vault_account_migration.sql
-- Existing vaults keep owner_uid NULL; the first signed-in account that uses one claims it (vault.ts ownedBy).
ALTER TABLE vaults ADD COLUMN owner_uid TEXT;
CREATE INDEX IF NOT EXISTS vaults_owner ON vaults (owner_uid);
