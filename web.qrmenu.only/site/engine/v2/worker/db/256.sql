-- 256: первая автоматическая миграция. Изменений схемы нет.
UPDATE s_app SET f_version = '256' WHERE LOWER(f_app) = 'db';
