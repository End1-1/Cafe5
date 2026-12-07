-- Salary payment line: cashbox per employee (0 = not from cashbox)
ALTER TABLE s_salary
  ADD COLUMN IF NOT EXISTS f_cashbox_id INT NOT NULL DEFAULT 0 AFTER f_amount_debit;

UPDATE s_app SET f_version = '260' WHERE LOWER(f_app) = 'db';
