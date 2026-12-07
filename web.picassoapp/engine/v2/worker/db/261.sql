-- 261: текущая версия. Новые изменения схемы дописывать выше этой строки.
-- Пока dbMigrationApplyUpTo() < 261, FrontDesk этот файл не выполняет.
-- Когда попросят «одним скриптом» — отдать содержимое этого файла целиком.

-- QR menu sections (hierarchy: section → group → dish)
CREATE TABLE IF NOT EXISTS c_qrmenu_sections (
  f_id INT NOT NULL AUTO_INCREMENT,
  f_num INT NOT NULL COMMENT 'visible section number for editors',
  f_name VARCHAR(255) NOT NULL COMMENT 'default / hy name',
  f_order INT NOT NULL DEFAULT 0 COMMENT 'sort: lower first',
  PRIMARY KEY (f_id),
  UNIQUE KEY uq_qrmenu_sections_num (f_num),
  KEY idx_qrmenu_sections_order (f_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- QR group layout first, then section (f_qr_section AFTER f_qr_layout)
ALTER TABLE c_groups
  ADD COLUMN IF NOT EXISTS f_qr_layout VARCHAR(8) NOT NULL DEFAULT 'grid'
  COMMENT 'QR menu: list|grid' AFTER f_order;

ALTER TABLE c_groups
  ADD COLUMN IF NOT EXISTS f_qr_section INT NULL
  COMMENT 'c_qrmenu_sections.f_id'
  AFTER f_qr_layout;

-- Fiscal machine: optional working hours; Waiter warns before fiscal print when outside
ALTER TABLE fiscal_machine
  ADD COLUMN IF NOT EXISTS f_work_hours TINYINT(1) NOT NULL DEFAULT 0
  COMMENT '1 = warn if current time is outside f_work_from..f_work_to'
  AFTER f_auto_fiscal;
ALTER TABLE fiscal_machine
  ADD COLUMN IF NOT EXISTS f_work_from TIME NULL
  COMMENT 'Fiscal working hours start (HH:MM:SS)'
  AFTER f_work_hours;
ALTER TABLE fiscal_machine
  ADD COLUMN IF NOT EXISTS f_work_to TIME NULL
  COMMENT 'Fiscal working hours end (HH:MM:SS), inclusive'
  AFTER f_work_from;

-- Waiter: auto-start hourly payment when opening a free table
ALTER TABLE h_tables
  ADD COLUMN IF NOT EXISTS f_hourly_start_on_open TINYINT(1) NOT NULL DEFAULT 0
  COMMENT 'Ask to open bill and start hourly on table enter'
  AFTER f_hourly_price;

-- QR menu: published subset for online VIP menu (paths to files, not blobs)
CREATE TABLE IF NOT EXISTS c_qrmenu (
  f_id INT NOT NULL AUTO_INCREMENT,
  f_menu INT NOT NULL COMMENT 'source c_menu_names.f_id',
  f_dish INT NOT NULL COMMENT 'c_goods.f_id',
  f_group INT NULL COMMENT 'denormalized c_goods.f_group',
  f_price DECIMAL(14,2) NOT NULL DEFAULT 0,
  f_queue INT NULL DEFAULT 0,
  f_layout VARCHAR(8) NOT NULL DEFAULT 'grid',
  f_enabled TINYINT NOT NULL DEFAULT 1,
  f_image_avif VARCHAR(512) NULL,
  f_image_webp VARCHAR(512) NULL,
  f_image_jpeg VARCHAR(512) NULL,
  f_thumb_webp VARCHAR(512) NULL,
  f_thumb_jpeg VARCHAR(512) NULL,
  f_image_w INT NULL,
  f_image_h INT NULL,
  f_data LONGTEXT NULL,
  PRIMARY KEY (f_id),
  UNIQUE KEY uq_qrmenu_dish (f_dish),
  KEY idx_qrmenu_menu (f_menu),
  KEY idx_qrmenu_group (f_group),
  KEY idx_qrmenu_enabled_queue (f_enabled, f_queue)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Seed from current published dishes: list only if every dish in group is list
UPDATE c_groups gr
INNER JOIN (
  SELECT COALESCE(g.f_group, q.f_group) AS gid,
         CASE
           WHEN SUM(CASE WHEN q.f_layout = 'list' THEN 1 ELSE 0 END) > 0
            AND SUM(CASE WHEN q.f_layout <> 'list' THEN 1 ELSE 0 END) = 0
           THEN 'list'
           ELSE 'grid'
         END AS lay
  FROM c_qrmenu q
  INNER JOIN c_goods g ON g.f_id = q.f_dish
  WHERE q.f_enabled = 1
  GROUP BY COALESCE(g.f_group, q.f_group)
) x ON x.gid = gr.f_id
SET gr.f_qr_layout = x.lay;

UPDATE s_app SET f_version = '261' WHERE LOWER(f_app) = 'db';
