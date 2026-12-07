-- 264: текущая версия. Новые изменения схемы дописывать выше этой строки.
-- Пока dbMigrationApplyUpTo() < 264, FrontDesk этот файл не выполняет.
-- Когда попросят «одним скриптом» — отдать содержимое этого файла целиком.

-- Repair: QR sections (261/262) if version was advanced without creating them
CREATE TABLE IF NOT EXISTS c_qrmenu_sections (
  f_id INT NOT NULL AUTO_INCREMENT,
  f_num INT NOT NULL COMMENT 'visible section number for editors',
  f_name VARCHAR(255) NOT NULL COMMENT 'default / hy name',
  f_order INT NOT NULL DEFAULT 0 COMMENT 'sort: lower first',
  PRIMARY KEY (f_id),
  UNIQUE KEY uq_qrmenu_sections_num (f_num),
  KEY idx_qrmenu_sections_order (f_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE c_qrmenu_sections
  ADD COLUMN IF NOT EXISTS f_enabled INT NOT NULL DEFAULT 1
  COMMENT '1=show section on QR site, 0=hide'
  AFTER f_order;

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

UPDATE s_app SET f_version = '264' WHERE LOWER(f_app) = 'db';
