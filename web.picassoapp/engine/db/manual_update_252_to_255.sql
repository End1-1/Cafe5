-- Manual migrations from run_update.php: versions 252 .. 255
-- Source: web.picassoapp/engine/db/run_update.php
--
-- BEFORE RUN:
--   SELECT f_version FROM s_app WHERE LOWER(f_app)='db';
-- f_version < 252: run the whole file.
-- f_version = 252: start at the v253 block. Do not run v252 again.
--   v252 drops cash_payment_types and rewrites cash_box.
-- f_version = 253: start at the v254 block.
-- f_version = 254: start at the v255 block.
-- f_version >= 255: run only the store_job_progress CREATE at the end of v255.
--   CREATE TABLE IF NOT EXISTS is safe to repeat. Do not re-run v252.
--
-- NOT included:
--   - engine/v2/worker/sp/*.sql stored procedures
--   - guest seats (f_guest_no / f_guest_seats): JSON only, no schema change
--
-- After success:
--   SELECT f_version FROM s_app WHERE LOWER(f_app)='db';  -- expect 255
/* ========== v252 ========== */
update s_app set f_version = '252' where lower(f_app)='db';
CREATE TABLE IF NOT EXISTS c_goods_prop_log (
    f_id INT PRIMARY KEY AUTO_INCREMENT,
    f_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    f_user INT NOT NULL DEFAULT 0,
    f_rolled TINYINT NOT NULL DEFAULT 0,
    f_rolled_date DATETIME NULL,
    f_rolled_user INT NULL,
    f_data JSON NULL,
    KEY idx_goods_prop_log_date (f_date),
    KEY idx_goods_prop_log_rolled (f_rolled)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS guest_order_round (
    f_id CHAR(36) NOT NULL PRIMARY KEY,
    f_header CHAR(36) NOT NULL,
    f_table_id INT NOT NULL DEFAULT 0,
    f_seq INT NOT NULL,
    f_public_token CHAR(48) NOT NULL,
    f_appended TINYINT NOT NULL DEFAULT 0,
    f_created DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_guest_round_token (f_public_token),
    UNIQUE KEY uq_guest_round_header_seq (f_header, f_seq),
    KEY idx_guest_round_header (f_header),
    KEY idx_guest_round_table (f_table_id)
) ENGINE=InnoDB;
ALTER TABLE guest_order_idempotency ADD COLUMN IF NOT EXISTS f_round_id CHAR(36) NULL;
ALTER TABLE cash_payment_types ADD COLUMN IF NOT EXISTS f_show_in_cashbox TINYINT NOT NULL DEFAULT 0;
CREATE TABLE IF NOT EXISTS o_goods_serial (
    f_id INT PRIMARY KEY AUTO_INCREMENT,
    f_header CHAR(36) NOT NULL,
    f_row CHAR(36) NOT NULL,
    f_goods INT NOT NULL,
    f_serial VARCHAR(128) NOT NULL,
    f_date DATE NULL,
    f_partner INT NULL,
    f_returned TINYINT NOT NULL DEFAULT 0,
    KEY idx_goods_serial_header (f_header),
    KEY idx_goods_serial_row (f_row),
    KEY idx_goods_serial_serial (f_serial)
) ENGINE=InnoDB;
ALTER TABLE s_settings_values MODIFY COLUMN f_value TEXT NULL;
ALTER TABLE cash_payment_types ADD COLUMN IF NOT EXISTS f_is_cash TINYINT NOT NULL DEFAULT 0;
ALTER TABLE cash_box ADD COLUMN IF NOT EXISTS f_payment_type_id INT NOT NULL DEFAULT 1;
SET sql_safe_updates = 0;
ALTER TABLE cash_box ADD COLUMN IF NOT EXISTS f_waiter TINYINT NOT NULL DEFAULT 1;
ALTER TABLE cash_box ADD COLUMN IF NOT EXISTS f_require_partner TINYINT NOT NULL DEFAULT 1;
ALTER TABLE cash_box ADD COLUMN IF NOT EXISTS f_show_in_cashbox TINYINT NOT NULL DEFAULT 0;
ALTER TABLE cash_box ADD COLUMN IF NOT EXISTS f_is_cash TINYINT NOT NULL DEFAULT 0;
UPDATE cash_payment_types p
LEFT JOIN cash_payment_types marked ON COALESCE(marked.f_is_cash, 0) <> 0
SET p.f_is_cash = 1
WHERE p.f_id = 1 AND marked.f_id IS NULL;
INSERT INTO cash_box (f_name, f_currency_id, f_payment_type_id)
SELECT COALESCE(NULLIF(TRIM(p.f_name), ''), (
    SELECT d.f_value FROM l_dictionary d
    WHERE d.f_dict = 'cash_payment_types' AND d.f_dict_id = p.f_id AND d.f_lang = 'hy'
    LIMIT 1
), ''), 1, p.f_id
FROM cash_payment_types p
WHERE NOT EXISTS (SELECT 1 FROM cash_box c WHERE c.f_payment_type_id = p.f_id);
UPDATE cash_operations SET f_affects_float = 1 WHERE f_payment_type_id = 1 AND f_affects_float = 0;
UPDATE cash_operations op
INNER JOIN (
    SELECT f_payment_type_id, MIN(f_id) AS f_id
    FROM cash_box
    GROUP BY f_payment_type_id
) dst ON dst.f_payment_type_id = IFNULL(op.f_payment_type_id, 1)
LEFT JOIN cash_box src ON src.f_id = op.f_cashbox_id
SET op.f_cashbox_id = dst.f_id
WHERE src.f_id IS NULL OR IFNULL(src.f_payment_type_id, 1) <> IFNULL(op.f_payment_type_id, 1);
ALTER TABLE cash_operations DROP COLUMN IF EXISTS f_payment_type_id;
UPDATE cash_operations t
INNER JOIN cash_box c ON c.f_id = t.f_cashbox_id
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET t.f_cashbox_id = c.f_payment_type_id
WHERE t.f_cashbox_id > 0 AND t.f_cashbox_id <> c.f_payment_type_id;
UPDATE cash_session t
INNER JOIN cash_box c ON c.f_id = t.f_cashbox_id
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET t.f_cashbox_id = c.f_payment_type_id
WHERE t.f_cashbox_id > 0 AND t.f_cashbox_id <> c.f_payment_type_id;
UPDATE cash_discrepancy t
INNER JOIN cash_box c ON c.f_id = t.f_cashbox_id
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET t.f_cashbox_id = c.f_payment_type_id
WHERE t.f_cashbox_id > 0 AND t.f_cashbox_id <> c.f_payment_type_id;
UPDATE s_salary_payment_doc t
INNER JOIN cash_box c ON c.f_id = t.f_cashbox_id
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET t.f_cashbox_id = c.f_payment_type_id
WHERE t.f_cashbox_id > 0 AND t.f_cashbox_id <> c.f_payment_type_id;
UPDATE o_header t
INNER JOIN cash_box c ON c.f_id = t.f_cashbox_id
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET t.f_cashbox_id = c.f_payment_type_id
WHERE t.f_cashbox_id > 0 AND t.f_cashbox_id <> c.f_payment_type_id;
UPDATE s_salary_payment_doc SET f_payment_type_id = f_cashbox_id WHERE f_cashbox_id > 0;
UPDATE workstations w
INNER JOIN cash_box c ON c.f_id = CAST(JSON_UNQUOTE(JSON_EXTRACT(w.f_config, '$.f_cashbox_id')) AS UNSIGNED)
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET w.f_config = JSON_SET(w.f_config, '$.f_cashbox_id', c.f_payment_type_id)
WHERE JSON_VALID(w.f_config)
  AND CAST(JSON_UNQUOTE(JSON_EXTRACT(w.f_config, '$.f_cashbox_id')) AS UNSIGNED) > 0
  AND CAST(JSON_UNQUOTE(JSON_EXTRACT(w.f_config, '$.f_cashbox_id')) AS UNSIGNED) <> c.f_payment_type_id;
UPDATE o_header h
INNER JOIN cash_box c ON c.f_id = CAST(JSON_UNQUOTE(JSON_EXTRACT(h.f_data, '$.f_cashbox_id')) AS UNSIGNED)
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET h.f_data = JSON_SET(h.f_data, '$.f_cashbox_id', c.f_payment_type_id)
WHERE JSON_VALID(h.f_data)
  AND CAST(JSON_UNQUOTE(JSON_EXTRACT(h.f_data, '$.f_cashbox_id')) AS UNSIGNED) > 0
  AND CAST(JSON_UNQUOTE(JSON_EXTRACT(h.f_data, '$.f_cashbox_id')) AS UNSIGNED) <> c.f_payment_type_id;
UPDATE store_document d
INNER JOIN cash_box c ON c.f_id = CAST(JSON_UNQUOTE(JSON_EXTRACT(d.f_data, '$.cashbox_id')) AS UNSIGNED)
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET d.f_data = JSON_SET(d.f_data, '$.cashbox_id', c.f_payment_type_id)
WHERE JSON_VALID(d.f_data)
  AND CAST(JSON_UNQUOTE(JSON_EXTRACT(d.f_data, '$.cashbox_id')) AS UNSIGNED) > 0
  AND CAST(JSON_UNQUOTE(JSON_EXTRACT(d.f_data, '$.cashbox_id')) AS UNSIGNED) <> c.f_payment_type_id;
UPDATE cash_session s
INNER JOIN (
    SELECT f_cashbox_id, MAX(f_id) AS keep_id
    FROM cash_session
    WHERE f_state = 1
    GROUP BY f_cashbox_id
    HAVING COUNT(*) > 1
) k ON k.f_cashbox_id = s.f_cashbox_id AND s.f_id <> k.keep_id
SET s.f_state = 2, s.f_date_close = IFNULL(s.f_date_close, NOW())
WHERE s.f_state = 1;
DROP TEMPORARY TABLE IF EXISTS tmp_cash_method;
CREATE TEMPORARY TABLE tmp_cash_method AS
SELECT p.f_id,
       COALESCE(NULLIF(TRIM(p.f_name), ''), (
           SELECT d.f_value FROM l_dictionary d
           WHERE d.f_dict = 'cash_payment_types' AND d.f_dict_id = p.f_id AND d.f_lang = 'hy'
           LIMIT 1
       )) AS f_name,
       COALESCE(p.f_waiter, 1) AS f_waiter,
       COALESCE(p.f_require_partner, 1) AS f_require_partner,
       COALESCE(p.f_show_in_cashbox, 0) AS f_show_in_cashbox,
       COALESCE(p.f_is_cash, 0) AS f_is_cash,
       COALESCE((
           SELECT c.f_currency_id FROM cash_box c
           WHERE c.f_payment_type_id = p.f_id
           ORDER BY c.f_id
           LIMIT 1
       ), 1) AS f_currency_id
FROM cash_payment_types p;
DELETE FROM cash_box WHERE EXISTS (SELECT 1 FROM cash_payment_types);
INSERT INTO cash_box (f_id, f_name, f_currency_id, f_payment_type_id, f_waiter, f_require_partner, f_show_in_cashbox, f_is_cash)
SELECT f_id, COALESCE(f_name, ''), f_currency_id, f_id, f_waiter, f_require_partner,
       IF(f_id = 1, 1, f_show_in_cashbox),
       IF(f_id = 1, 1, f_is_cash)
FROM tmp_cash_method;
DROP TEMPORARY TABLE IF EXISTS tmp_cash_method;
ALTER TABLE cash_box DROP COLUMN IF EXISTS f_payment_type_id;
INSERT IGNORE INTO cash_box (f_id, f_name, f_currency_id, f_waiter, f_require_partner, f_show_in_cashbox, f_is_cash) VALUES
    (1, 'Կանխիկ', 1, 1, 1, 1, 1),
    (2, 'Քարտ', 1, 1, 1, 0, 0),
    (3, 'Փոխանցում', 1, 1, 1, 0, 0),
    (4, 'Իդրամ', 1, 1, 1, 0, 0),
    (5, '', 1, 1, 1, 0, 0),
    (6, '', 1, 1, 1, 0, 0),
    (7, 'ԹելՍել', 1, 1, 1, 0, 0),
    (8, '', 1, 1, 1, 0, 0),
    (9, '', 1, 1, 1, 0, 0),
    (10, 'Փոխանցում 2', 1, 1, 1, 0, 0),
    (11, 'Փոխանցում 3', 1, 1, 1, 0, 0);
UPDATE cash_box SET f_is_cash = 1, f_show_in_cashbox = 1 WHERE f_id = 1;
UPDATE cash_box c
INNER JOIN l_dictionary d ON d.f_dict = 'cash_payment_types' AND d.f_dict_id = c.f_id AND d.f_lang = 'hy'
SET c.f_name = d.f_value
WHERE TRIM(COALESCE(c.f_name, '')) = '';
ALTER TABLE cash_box AUTO_INCREMENT = 12;
DROP TABLE IF EXISTS cash_payment_types;
UPDATE cash_operations op
INNER JOIN store_document sd ON sd.f_id = op.f_order_id AND sd.f_doc_type = 1
SET op.f_datetime = TIMESTAMP(
        DATE(op.f_datetime),
        TIME(COALESCE(
            STR_TO_DATE(JSON_UNQUOTE(JSON_EXTRACT(sd.f_data, '$.create_date')), '%d/%m/%Y %H:%i:%s'),
            STR_TO_DATE(JSON_UNQUOTE(JSON_EXTRACT(sd.f_data, '$.create_date')), '%Y-%m-%d %H:%i:%s'),
            op.f_datetime
        ))
    )
WHERE op.f_operation_type = 3
  AND TIME(op.f_datetime) = '00:00:00'
  AND JSON_EXTRACT(sd.f_data, '$.create_date') IS NOT NULL
  AND JSON_UNQUOTE(JSON_EXTRACT(sd.f_data, '$.create_date')) <> '';
CREATE TABLE IF NOT EXISTS guest_table_signal (
    f_id CHAR(36) NOT NULL PRIMARY KEY,
    f_table_id INT NOT NULL,
    f_header CHAR(36) NOT NULL DEFAULT '',
    f_kind VARCHAR(16) NOT NULL,
    f_state TINYINT NOT NULL DEFAULT 1,
    f_created DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    f_closed DATETIME NULL,
    KEY idx_guest_signal_open (f_table_id, f_state, f_kind)
) ENGINE=InnoDB;

/* ========== v253 ========== */
update s_app set f_version = '253' where lower(f_app)='db';
ALTER TABLE cash_box ADD COLUMN IF NOT EXISTS f_fiscal_tender TINYINT NOT NULL DEFAULT 0;
UPDATE cash_box SET f_fiscal_tender = 1 WHERE f_id = 1;
UPDATE cash_box SET f_fiscal_tender = 2 WHERE f_id = 2;
UPDATE cash_box SET f_fiscal_tender = 4 WHERE f_id = 4;
UPDATE cash_box SET f_fiscal_tender = 7 WHERE f_id = 7;
UPDATE cash_box SET f_fiscal_tender = 9 WHERE f_id = 9;
ALTER TABLE cash_box ADD COLUMN IF NOT EXISTS f_queue INT NOT NULL DEFAULT 0;

/* ========== v254 ========== */
update s_app set f_version = '254' where lower(f_app)='db';

/* ========== v255 ========== */
update s_app set f_version = '255' where lower(f_app)='db';
ALTER TABLE s_user ADD COLUMN IF NOT EXISTS f_login_window TINYINT NOT NULL DEFAULT 0;
UPDATE s_user u
INNER JOIN s_db_access a ON a.f_user = u.f_id AND a.f_permit = 1
SET u.f_login_window = 1
WHERE COALESCE(u.f_login_window, 0) = 0;
CREATE TABLE IF NOT EXISTS store_job_progress (
    f_id CHAR(36) NOT NULL PRIMARY KEY,
    f_stage VARCHAR(16) NOT NULL DEFAULT '',
    f_done INT NOT NULL DEFAULT 0,
    f_total INT NOT NULL DEFAULT 0,
    f_sub_done INT NOT NULL DEFAULT 0,
    f_sub_total INT NOT NULL DEFAULT 0
) ENGINE=MyISAM;


