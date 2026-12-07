-- 266: закрыта. Новые изменения — в 267.sql.
-- Пока dbMigrationApplyUpTo() < 266, FrontDesk этот файл не выполняет.

-- websale: separate cashboxes per payment method (cash / card / idram)
ALTER TABLE external_api_key
  ADD COLUMN IF NOT EXISTS f_cashbox_cash_id INT NOT NULL DEFAULT 0
  COMMENT 'Online sales cashbox for cash'
  AFTER f_store_id;

ALTER TABLE external_api_key
  ADD COLUMN IF NOT EXISTS f_cashbox_card_id INT NOT NULL DEFAULT 0
  COMMENT 'Online sales cashbox for card'
  AFTER f_cashbox_cash_id;

ALTER TABLE external_api_key
  ADD COLUMN IF NOT EXISTS f_cashbox_idram_id INT NOT NULL DEFAULT 0
  COMMENT 'Online sales cashbox for Idram'
  AFTER f_cashbox_card_id;

ALTER TABLE external_api_key
  ADD COLUMN IF NOT EXISTS f_cashbox_telcell_id INT NOT NULL DEFAULT 0
  COMMENT 'Online sales cashbox for Telcell'
  AFTER f_cashbox_idram_id;

-- Seed from legacy single f_cashbox_id when new columns are empty
UPDATE external_api_key
SET f_cashbox_cash_id = f_cashbox_id,
    f_cashbox_card_id = f_cashbox_id,
    f_cashbox_idram_id = f_cashbox_id,
    f_cashbox_telcell_id = f_cashbox_id
WHERE f_partner = 'websale'
  AND f_cashbox_id > 0
  AND f_cashbox_cash_id = 0
  AND f_cashbox_card_id = 0
  AND f_cashbox_idram_id = 0
  AND f_cashbox_telcell_id = 0;

UPDATE s_app SET f_version = '266' WHERE LOWER(f_app) = 'db';
