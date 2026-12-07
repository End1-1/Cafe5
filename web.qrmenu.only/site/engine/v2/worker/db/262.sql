-- 262: текущая версия. Новые изменения схемы дописывать выше этой строки.
-- Пока dbMigrationApplyUpTo() < 262, FrontDesk этот файл не выполняет.
-- Когда попросят «одним скриптом» — отдать содержимое этого файла целиком.

-- Section name translations (hy lives on c_qrmenu_sections.f_name)
CREATE TABLE IF NOT EXISTS c_qrmenu_sections_tr (
  f_section_id INT NOT NULL,
  f_lang VARCHAR(8) NOT NULL,
  f_name VARCHAR(255) NOT NULL,
  PRIMARY KEY (f_section_id, f_lang),
  KEY idx_qrmenu_sections_tr_lang (f_lang)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

UPDATE s_app SET f_version = '262' WHERE LOWER(f_app) = 'db';
