-- 272: закрытая версия. Новые изменения — в 273.sql.
-- Пока dbMigrationApplyUpTo() < 272, FrontDesk этот файл не выполняет.

-- Work table for set-based FIFO in sf_store2_output (MariaDB FUNCTION cannot use TEMPORARY TABLE).
CREATE TABLE IF NOT EXISTS store_fifo_alloc (
    f_doc CHAR(36) COLLATE latin1_general_ci NOT NULL,
    f_row_id CHAR(36) COLLATE latin1_general_ci NOT NULL,
    f_batch_id CHAR(36) COLLATE latin1_general_ci NOT NULL,
    f_item_id INT NOT NULL,
    f_qty DECIMAL(14, 4) NOT NULL,
    f_price DECIMAL(14, 2) NOT NULL,
    KEY idx_fifo_alloc_doc (f_doc),
    KEY idx_fifo_alloc_batch (f_batch_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

UPDATE s_app SET f_version = '272' WHERE LOWER(f_app) = 'db';
