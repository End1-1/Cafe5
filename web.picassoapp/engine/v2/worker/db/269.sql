-- 269: закрыт. Новые изменения — в 270.sql.

-- c_partners.f_category: 1 general, 2 supplier, 3 customer (align dictionary with table names / runtime).
UPDATE c_partners_category SET f_name = 'General' WHERE f_id = 1;
UPDATE c_partners_category SET f_name = 'Supplier' WHERE f_id = 2;
UPDATE c_partners_category SET f_name = 'Customer' WHERE f_id = 3;

UPDATE l_dictionary SET f_value = 'Общий' WHERE f_dict = 'c_partners_category' AND f_dict_id = 1 AND f_lang = 'ru';
UPDATE l_dictionary SET f_value = 'Поставщик' WHERE f_dict = 'c_partners_category' AND f_dict_id = 2 AND f_lang = 'ru';
UPDATE l_dictionary SET f_value = 'Клиент' WHERE f_dict = 'c_partners_category' AND f_dict_id = 3 AND f_lang = 'ru';

UPDATE l_dictionary SET f_value = 'Ընդհանուր' WHERE f_dict = 'c_partners_category' AND f_dict_id = 1 AND f_lang = 'hy';
UPDATE l_dictionary SET f_value = 'Մատակարար' WHERE f_dict = 'c_partners_category' AND f_dict_id = 2 AND f_lang = 'hy';
UPDATE l_dictionary SET f_value = 'Հաճախորդ' WHERE f_dict = 'c_partners_category' AND f_dict_id = 3 AND f_lang = 'hy';

INSERT IGNORE INTO l_dictionary (f_dict, f_dict_id, f_lang, f_value) VALUES
    ('c_partners_category', 1, 'en', 'General'),
    ('c_partners_category', 2, 'en', 'Supplier'),
    ('c_partners_category', 3, 'en', 'Customer');

UPDATE s_app SET f_version = '269' WHERE LOWER(f_app) = 'db';
