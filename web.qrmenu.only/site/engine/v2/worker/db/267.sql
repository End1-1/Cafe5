-- 267: накопление закрыто — новые изменения в 268.sql.
-- Пока dbMigrationApplyUpTo() < 267, FrontDesk этот файл не выполняет.
-- Когда попросят «одним скриптом» — отдать содержимое этого файла целиком.

-- Salary accrual: dish sales base used for percent (shown in FrontDesk column)
ALTER TABLE s_salary
  ADD COLUMN IF NOT EXISTS f_dish_taxable_base DECIMAL(14,2) NOT NULL DEFAULT 0 AFTER f_calculated;

-- Salary: grant cancel-payment (904) and manual bonus/fine (905) to groups that already have Payment (903)
INSERT INTO s_user_access (f_group, f_key, f_value)
SELECT DISTINCT a.f_group, 904, 1
FROM s_user_access a
WHERE a.f_key = 903 AND a.f_value = 1
  AND NOT EXISTS (
      SELECT 1 FROM s_user_access x
      WHERE x.f_group = a.f_group AND x.f_key = 904 AND x.f_value = 1
  );

INSERT INTO s_user_access (f_group, f_key, f_value)
SELECT DISTINCT a.f_group, 905, 1
FROM s_user_access a
WHERE a.f_key = 903 AND a.f_value = 1
  AND NOT EXISTS (
      SELECT 1 FROM s_user_access x
      WHERE x.f_group = a.f_group AND x.f_key = 905 AND x.f_value = 1
  );

UPDATE s_app SET f_version = '267' WHERE LOWER(f_app) = 'db';
