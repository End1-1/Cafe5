-- Soft-cancel for long async jobs (client sets f_cancel=1; worker stops between units).
ALTER TABLE async_job
    ADD COLUMN f_cancel INT NOT NULL DEFAULT 0 AFTER f_status;

-- 271: закрыт. Новые изменения — в 272.sql.

UPDATE s_app SET f_version = '271' WHERE LOWER(f_app) = 'db';
