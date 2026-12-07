-- 257: текущая версия. Новые изменения схемы дописывать выше этой строки.

ALTER TABLE s_user ADD COLUMN IF NOT EXISTS f_birthday DATE NULL;
ALTER TABLE s_user ADD COLUMN IF NOT EXISTS f_email VARCHAR(128) NULL;

UPDATE s_app SET f_version = '257' WHERE LOWER(f_app) = 'db';
