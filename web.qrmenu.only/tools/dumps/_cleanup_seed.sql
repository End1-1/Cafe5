SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS=0;

-- sessions / logs / jobs
TRUNCATE TABLE s_login_session;
TRUNCATE TABLE s_web_log;
TRUNCATE TABLE s_cache;
TRUNCATE TABLE s_notifications;
TRUNCATE TABLE s_draft;
TRUNCATE TABLE log;
TRUNCATE TABLE async_job;
TRUNCATE TABLE a_result;
TRUNCATE TABLE store_calc_queue;
TRUNCATE TABLE store_job_progress;

-- documents / warehouse history
TRUNCATE TABLE a_header;
TRUNCATE TABLE a_header_cash;
TRUNCATE TABLE a_header_paid;
TRUNCATE TABLE a_header_payment;
TRUNCATE TABLE a_header_shop2partner;
TRUNCATE TABLE a_header_shop2partneraccept;
TRUNCATE TABLE a_header_sr;
TRUNCATE TABLE a_header_store;
TRUNCATE TABLE a_store;
TRUNCATE TABLE a_store_current;
TRUNCATE TABLE a_store_dish_waste;
TRUNCATE TABLE a_store_draft;
TRUNCATE TABLE a_store_inventory;
TRUNCATE TABLE a_store_reserve;
TRUNCATE TABLE a_store_sale;
TRUNCATE TABLE a_store_temp;
TRUNCATE TABLE a_store_valid;
TRUNCATE TABLE a_calc_price;
TRUNCATE TABLE a_comments;
TRUNCATE TABLE a_complectation_additions;

-- sales / orders
TRUNCATE TABLE o_header;
TRUNCATE TABLE o_header_flags;
TRUNCATE TABLE o_header_hotel;
TRUNCATE TABLE o_header_hotel_date;
TRUNCATE TABLE o_header_options;
TRUNCATE TABLE o_header_progress;
TRUNCATE TABLE o_body;
TRUNCATE TABLE o_body_process;
TRUNCATE TABLE o_goods;
TRUNCATE TABLE o_goods_loading;
TRUNCATE TABLE o_goods_process;
TRUNCATE TABLE o_goods_serial;
TRUNCATE TABLE o_draft_sale;
TRUNCATE TABLE o_draft_sale_body;
TRUNCATE TABLE o_draft_sound;
TRUNCATE TABLE o_package;
TRUNCATE TABLE o_preorder;
TRUNCATE TABLE o_prepaid;
TRUNCATE TABLE o_qr;
TRUNCATE TABLE o_tax;
TRUNCATE TABLE o_tax_debug;
TRUNCATE TABLE o_tax_log;
TRUNCATE TABLE o_waiterserver_debug;
TRUNCATE TABLE o_additional;
TRUNCATE TABLE o_daily_counter;
TRUNCATE TABLE guest_order_idempotency;
TRUNCATE TABLE guest_order_round;
TRUNCATE TABLE order_tracking_poll;

-- cash ops history (keep cash_box / cash_operations_types)
TRUNCATE TABLE cash_operations;
TRUNCATE TABLE cash_session;
TRUNCATE TABLE cash_debts;
TRUNCATE TABLE cash_discrepancy;
TRUNCATE TABLE e_cash;

-- store docs
TRUNCATE TABLE store_document;
TRUNCATE TABLE store_inventory_document;
TRUNCATE TABLE store_inventory_user;
TRUNCATE TABLE store_moves;
TRUNCATE TABLE store_stock;
TRUNCATE TABLE store_user;

-- bonuses / debts history
TRUNCATE TABLE b_accumulate_ops;
TRUNCATE TABLE b_clients_debts;
TRUNCATE TABLE b_discount_ops;
TRUNCATE TABLE b_gift_card_history;
TRUNCATE TABLE b_gift_card_ops;
TRUNCATE TABLE b_history;
TRUNCATE TABLE b_marks;

-- salary history (keep rules)
TRUNCATE TABLE s_salary;
TRUNCATE TABLE s_salary_attendance;
TRUNCATE TABLE s_salary_inout;
TRUNCATE TABLE s_salary_payment;
TRUNCATE TABLE s_salary_payment_doc;
TRUNCATE TABLE s_salary_shift;
TRUNCATE TABLE s_attendance;

-- manufacturing runtime
TRUNCATE TABLE mf_daily_process;
TRUNCATE TABLE mf_daily_workers;
TRUNCATE TABLE mf_process;
TRUNCATE TABLE mf_process_details;
TRUNCATE TABLE mf_process_details_done;
TRUNCATE TABLE mf_tasks;
TRUNCATE TABLE mf_tasks_output;
TRUNCATE TABLE mf_task_stage;
TRUNCATE TABLE mf_task_workshop;

-- other runtime
TRUNCATE TABLE remotedb_sql;
TRUNCATE TABLE s_receipt_print;
TRUNCATE TABLE droid_message;
TRUNCATE TABLE users_elina_day_end;
TRUNCATE TABLE op_body;
TRUNCATE TABLE op_header;
TRUNCATE TABLE p_preorder_body;
TRUNCATE TABLE p_preorder_header;
TRUNCATE TABLE c_stoplist;
TRUNCATE TABLE d_stoplist;
TRUNCATE TABLE d_qr_list;

-- ararix demo clutter
TRUNCATE TABLE ararix_menu;
TRUNCATE TABLE ararix_menu_tr;
TRUNCATE TABLE ararix_restaurants;
TRUNCATE TABLE ararix_restaurant_groups;
TRUNCATE TABLE ararix_sessions;
TRUNCATE TABLE ararix_otp;
TRUNCATE TABLE ararix_payment_cards;
TRUNCATE TABLE ararix_clients;

-- partners: keep categories/groups/states, clear partners list
TRUNCATE TABLE c_partners;
TRUNCATE TABLE c_goods_partner;

-- goods extras not needed for seed (except elite goods stay in c_goods)
TRUNCATE TABLE c_goods_images;
TRUNCATE TABLE c_goods_prices;
TRUNCATE TABLE c_goods_price_order;
TRUNCATE TABLE c_goods_prop_log;
TRUNCATE TABLE c_goods_multiscancode;
TRUNCATE TABLE c_goods_option;
TRUNCATE TABLE c_goods_packaging;
TRUNCATE TABLE c_goods_special_prices;
TRUNCATE TABLE c_goods_complectation;
TRUNCATE TABLE c_goods_waste;
TRUNCATE TABLE c_goods_comment;
TRUNCATE TABLE c_goods_scancode;
TRUNCATE TABLE c_goods_scancode_counter;
TRUNCATE TABLE c_goods_size;
TRUNCATE TABLE c_goods_sizes;
TRUNCATE TABLE c_goods_model;
TRUNCATE TABLE c_goods_classes;
TRUNCATE TABLE c_goods_predefined_list;

-- legacy d_* menus (not Elite c_*)
TRUNCATE TABLE d_menu;
TRUNCATE TABLE d_dish;
TRUNCATE TABLE d_dish_set;
TRUNCATE TABLE d_dish_comment;
TRUNCATE TABLE d_image;
TRUNCATE TABLE d_package;
TRUNCATE TABLE d_package_list;
TRUNCATE TABLE d_recipes;
TRUNCATE TABLE d_special;
TRUNCATE TABLE d_translator;

-- Keep only menu id=7 / Elite goods+groups
DELETE FROM c_qrmenu WHERE f_menu <> 7;
DELETE FROM c_menu WHERE f_menu <> 7;
DELETE FROM c_menu_names_tr WHERE f_menu_id <> 7;
DELETE FROM c_menu_names WHERE f_id <> 7;

DELETE FROM c_goods_tr WHERE f_goods_id NOT IN (SELECT f_id FROM (SELECT f_id FROM c_goods WHERE f_data LIKE '%"elite_import"%') x);
DELETE FROM c_goods WHERE f_data IS NULL OR f_data NOT LIKE '%"elite_import"%';
DELETE FROM c_groups_tr WHERE f_group_id NOT IN (SELECT f_id FROM (SELECT f_id FROM c_groups WHERE f_data LIKE '%"elite_import"%') x);
DELETE FROM c_groups WHERE f_data IS NULL OR f_data NOT LIKE '%"elite_import"%';

-- optional: clear photos of users / fingerprints keep access
TRUNCATE TABLE s_user_photo;
TRUNCATE TABLE s_user_fingerprint;
TRUNCATE TABLE s_working_sessions;
TRUNCATE TABLE s_car;
TRUNCATE TABLE s_activation;
TRUNCATE TABLE s_images;
TRUNCATE TABLE s_syncronize_in;

SET FOREIGN_KEY_CHECKS=1;

SELECT 'menu_names' AS t, COUNT(*) AS c FROM c_menu_names
UNION ALL SELECT 'menu', COUNT(*) FROM c_menu
UNION ALL SELECT 'goods', COUNT(*) FROM c_goods
UNION ALL SELECT 'groups', COUNT(*) FROM c_groups
UNION ALL SELECT 'qrmenu', COUNT(*) FROM c_qrmenu
UNION ALL SELECT 'settings', COUNT(*) FROM s_settings_values
UNION ALL SELECT 'users', COUNT(*) FROM s_user
UNION ALL SELECT 'headers', COUNT(*) FROM o_header
UNION ALL SELECT 'a_store', COUNT(*) FROM a_store;