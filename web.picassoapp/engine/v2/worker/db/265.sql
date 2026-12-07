-- 265: закрыта. Новые изменения — в 266.sql.
-- Пока dbMigrationApplyUpTo() < 265, FrontDesk этот файл не выполняет.

-- QR menu general settings (key/value). Languages: lang_hy|lang_ru|lang_en = 1|0
CREATE TABLE IF NOT EXISTS c_qrmenu_settings (
  f_key VARCHAR(64) NOT NULL,
  f_value VARCHAR(255) NOT NULL DEFAULT '',
  PRIMARY KEY (f_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO c_qrmenu_settings (f_key, f_value) VALUES
  ('lang_hy', '1'),
  ('lang_ru', '1'),
  ('lang_en', '1')
ON DUPLICATE KEY UPDATE f_key = f_key;

-- QR section: show as top navigation link (content still visible when Show=1)
ALTER TABLE c_qrmenu_sections
  ADD COLUMN IF NOT EXISTS f_show_in_menu INT NOT NULL DEFAULT 1
  COMMENT '1=link in top nav, 0=no nav link'
  AFTER f_enabled;

-- websale API keys: dedicated cashbox / store / table for online sales (not Shop workstation)
ALTER TABLE external_api_key
  ADD COLUMN IF NOT EXISTS f_cashbox_id INT NOT NULL DEFAULT 0
  COMMENT 'Online sales cashbox (independent from Shop)'
  AFTER f_table_id;

ALTER TABLE external_api_key
  ADD COLUMN IF NOT EXISTS f_store_id INT NOT NULL DEFAULT 0
  COMMENT 'Store to write off online sale goods'
  AFTER f_cashbox_id;

-- Salary cash ops: link payout to employee for cancel-payment without rewriting the day
ALTER TABLE cash_operations
  ADD COLUMN IF NOT EXISTS f_staff INT NOT NULL DEFAULT 0
  COMMENT 's_user.f_id for salary payouts; 0 = not tied to staff'
  AFTER f_user;

UPDATE s_app SET f_version = '265' WHERE LOWER(f_app) = 'db';
