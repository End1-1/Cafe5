-- Index for COGS period average / historical stock by document date.
ALTER TABLE store_document
    ADD INDEX idx_store_document_status_date (f_status, f_doc_date);

-- store_document.f_status: 1 = сохранён с проведением, 2 = черновик (вместо прежнего 0).
INSERT IGNORE INTO store_statuses (f_id) VALUES (2);

UPDATE store_document
SET f_status = 2
WHERE f_status = 0;

UPDATE l_dictionary
SET f_dict_id = 2
WHERE f_dict = 'store_statuses'
  AND f_dict_id = 0;

DELETE FROM store_statuses WHERE f_id = 0;

-- 270: закрыт. Новые изменения — в 271.sql.

UPDATE s_app SET f_version = '270' WHERE LOWER(f_app) = 'db';
