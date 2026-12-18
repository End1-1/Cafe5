-- 273: текущая версия. Новые изменения схемы дописывать выше финального UPDATE s_app.
-- Первоначальный баланс в cash_debts (долги поставщиков и клиентов).
ALTER TABLE cash_debts ADD COLUMN IF NOT EXISTS f_is_opening INT NOT NULL DEFAULT 0;
-- Пока dbMigrationApplyUpTo() < 273, FrontDesk этот файл не выполняет.
-- Когда попросят «одним скриптом» — отдать содержимое этого файла целиком.

UPDATE s_app SET f_version = '273' WHERE LOWER(f_app) = 'db';
