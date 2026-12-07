-- 263: текущая версия. Новые изменения схемы дописывать выше этой строки.
-- Пока dbMigrationApplyUpTo() < 263, FrontDesk этот файл не выполняет.
-- Когда попросят «одним скриптом» — отдать содержимое этого файла целиком.

-- Ensure 261/262 objects (version marker can be ahead of schema on some DBs)
CREATE TABLE IF NOT EXISTS c_qrmenu_sections (
  f_id INT NOT NULL AUTO_INCREMENT,
  f_num INT NOT NULL COMMENT 'visible section number for editors',
  f_name VARCHAR(255) NOT NULL COMMENT 'default / hy name',
  f_order INT NOT NULL DEFAULT 0 COMMENT 'sort: lower first',
  PRIMARY KEY (f_id),
  UNIQUE KEY uq_qrmenu_sections_num (f_num),
  KEY idx_qrmenu_sections_order (f_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS c_qrmenu_sections_tr (
  f_section_id INT NOT NULL,
  f_lang VARCHAR(8) NOT NULL,
  f_name VARCHAR(255) NOT NULL,
  PRIMARY KEY (f_section_id, f_lang),
  KEY idx_qrmenu_sections_tr_lang (f_lang)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE c_groups
  ADD COLUMN IF NOT EXISTS f_qr_layout VARCHAR(8) NOT NULL DEFAULT 'grid'
  COMMENT 'QR menu: list|grid' AFTER f_order;

ALTER TABLE c_groups
  ADD COLUMN IF NOT EXISTS f_qr_section INT NULL
  COMMENT 'c_qrmenu_sections.f_id'
  AFTER f_qr_layout;

-- QR presentation blocks (section → blocks → items); layout lives here, not on c_groups
CREATE TABLE IF NOT EXISTS c_qrmenu_blocks (
  f_id INT NOT NULL AUTO_INCREMENT,
  f_section_id INT NULL COMMENT 'c_qrmenu_sections.f_id, NULL/0 = unassigned',
  f_type VARCHAR(16) NOT NULL DEFAULT 'grid' COMMENT 'grid|list|pricelist|package',
  f_name VARCHAR(255) NOT NULL DEFAULT '' COMMENT 'default / hy title',
  f_order INT NOT NULL DEFAULT 0,
  f_columns TINYINT NOT NULL DEFAULT 1 COMMENT '1|2|3 columns inside package/list board',
  f_price_mode VARCHAR(16) NOT NULL DEFAULT 'none' COMMENT 'package: none|fixed|range',
  f_price DECIMAL(14,2) NULL,
  f_price_min DECIMAL(14,2) NULL,
  f_price_max DECIMAL(14,2) NULL,
  f_image_webp VARCHAR(512) NULL,
  f_image_jpeg VARCHAR(512) NULL,
  f_data LONGTEXT NULL,
  PRIMARY KEY (f_id),
  KEY idx_qrmenu_blocks_section_order (f_section_id, f_order),
  KEY idx_qrmenu_blocks_type (f_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS c_qrmenu_blocks_tr (
  f_block_id INT NOT NULL,
  f_lang VARCHAR(8) NOT NULL,
  f_name VARCHAR(255) NOT NULL,
  PRIMARY KEY (f_block_id, f_lang),
  KEY idx_qrmenu_blocks_tr_lang (f_lang)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS c_qrmenu_block_items (
  f_id INT NOT NULL AUTO_INCREMENT,
  f_block_id INT NOT NULL,
  f_kind VARCHAR(16) NOT NULL DEFAULT 'dish' COMMENT 'dish|header|text',
  f_qrmenu_id INT NULL COMMENT 'c_qrmenu.f_id when kind=dish',
  f_dish INT NULL COMMENT 'c_goods.f_id denormalized',
  f_name VARCHAR(255) NOT NULL DEFAULT '' COMMENT 'header/text/override hy',
  f_queue INT NOT NULL DEFAULT 0,
  f_price_mode VARCHAR(16) NOT NULL DEFAULT 'from_menu' COMMENT 'from_menu|fixed|dual|range',
  f_price DECIMAL(14,2) NULL,
  f_price_min DECIMAL(14,2) NULL,
  f_price_max DECIMAL(14,2) NULL,
  PRIMARY KEY (f_id),
  KEY idx_qrmenu_block_items_block_queue (f_block_id, f_queue),
  KEY idx_qrmenu_block_items_qrmenu (f_qrmenu_id),
  KEY idx_qrmenu_block_items_dish (f_dish)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS c_qrmenu_block_items_tr (
  f_item_id INT NOT NULL,
  f_lang VARCHAR(8) NOT NULL,
  f_name VARCHAR(255) NOT NULL,
  PRIMARY KEY (f_item_id, f_lang),
  KEY idx_qrmenu_block_items_tr_lang (f_lang)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Seed: one block per goods group that has published QR dishes (idempotent if blocks already exist)
INSERT INTO c_qrmenu_blocks (f_section_id, f_type, f_name, f_order, f_columns, f_price_mode)
SELECT
  NULLIF(gr.f_qr_section, 0),
  CASE WHEN LOWER(COALESCE(NULLIF(TRIM(gr.f_qr_layout), ''), 'grid')) = 'list' THEN 'list' ELSE 'grid' END,
  COALESCE(NULLIF(TRIM(gr.f_name), ''), CONCAT('Group ', gr.f_id)),
  COALESCE(gr.f_order, 0),
  1,
  'none'
FROM c_groups gr
WHERE EXISTS (
  SELECT 1 FROM c_qrmenu q
  INNER JOIN c_goods g ON g.f_id = q.f_dish
  WHERE q.f_enabled = 1 AND COALESCE(g.f_group, q.f_group) = gr.f_id
)
AND NOT EXISTS (
  SELECT 1 FROM c_qrmenu_blocks b
  WHERE b.f_name = COALESCE(NULLIF(TRIM(gr.f_name), ''), CONCAT('Group ', gr.f_id))
    AND COALESCE(b.f_section_id, 0) = COALESCE(NULLIF(gr.f_qr_section, 0), 0)
    AND b.f_type IN ('grid', 'list')
);

INSERT INTO c_qrmenu_block_items (f_block_id, f_kind, f_qrmenu_id, f_dish, f_name, f_queue, f_price_mode)
SELECT
  b.f_id,
  'dish',
  q.f_id,
  q.f_dish,
  '',
  COALESCE(q.f_queue, 0),
  'from_menu'
FROM c_qrmenu q
INNER JOIN c_goods g ON g.f_id = q.f_dish
INNER JOIN c_groups gr ON gr.f_id = COALESCE(g.f_group, q.f_group)
INNER JOIN c_qrmenu_blocks b
  ON b.f_name = COALESCE(NULLIF(TRIM(gr.f_name), ''), CONCAT('Group ', gr.f_id))
 AND COALESCE(b.f_section_id, 0) = COALESCE(NULLIF(gr.f_qr_section, 0), 0)
 AND b.f_type IN ('grid', 'list')
WHERE q.f_enabled = 1
  AND NOT EXISTS (
    SELECT 1 FROM c_qrmenu_block_items bi
    WHERE bi.f_block_id = b.f_id AND bi.f_qrmenu_id = q.f_id
  );

-- Package board: show disc bullets before item names (1=yes, 0=no)
ALTER TABLE c_qrmenu_blocks
  ADD COLUMN IF NOT EXISTS f_show_bullets TINYINT(1) NOT NULL DEFAULT 1
  COMMENT 'package: 1=disc bullets before names'
  AFTER f_columns;

UPDATE s_app SET f_version = '263' WHERE LOWER(f_app) = 'db';
