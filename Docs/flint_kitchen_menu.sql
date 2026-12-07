-- Flint kitchen menu (from Docs/Flint Word.docx)
-- Tables: c_groups (f_class=2) / c_goods / c_menu (f_print1=kit)
-- Goods: 75, groups: 12
-- BAR IS NOT TOUCHED. --force only removes previous kitchen (f_class=2).
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
START TRANSACTION;

-- Remove previous kitchen only (f_class = 2)
DELETE mm FROM c_menu mm INNER JOIN c_goods g ON g.f_id = mm.f_dish INNER JOIN c_groups gr ON gr.f_id = g.f_group WHERE gr.f_class = 2;
DELETE sl FROM c_stoplist sl INNER JOIN c_goods g ON g.f_id = sl.f_dish INNER JOIN c_groups gr ON gr.f_id = g.f_group WHERE gr.f_class = 2;
DELETE gi FROM c_goods_images gi INNER JOIN c_goods g ON g.f_id = gi.f_id INNER JOIN c_groups gr ON gr.f_id = g.f_group WHERE gr.f_class = 2;
DELETE ms FROM c_goods_multiscancode ms INNER JOIN c_goods g ON g.f_id = ms.f_goods INNER JOIN c_groups gr ON gr.f_id = g.f_group WHERE gr.f_class = 2;
DELETE cc FROM c_goods_complectation cc INNER JOIN c_goods g ON g.f_id = cc.f_base INNER JOIN c_groups gr ON gr.f_id = g.f_group WHERE gr.f_class = 2;
DELETE g FROM c_goods g INNER JOIN c_groups gr ON gr.f_id = g.f_group WHERE gr.f_class = 2;
DELETE FROM c_groups WHERE f_class = 2;

-- Ensure menu id=1
INSERT INTO c_menu_names (f_id, f_name, f_dateStart, f_dateEnd, f_comment, f_enabled) SELECT 1, 'Հիմնական', CURRENT_DATE(), DATE_ADD(CURRENT_DATE(), INTERVAL 10 YEAR), '', 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM c_menu_names WHERE f_id=1);

-- Ensure store id=1
INSERT INTO c_storages (f_id, f_name) SELECT 1, 'Պահեստ' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM c_storages WHERE f_id=1);

-- Ensure unit id=1
INSERT INTO c_units (f_id, f_name, f_fullname) SELECT 1, 'հատ', 'հատ' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM c_units WHERE f_id=1);

-- Service printer 'kit'
INSERT INTO d_printers (f_name) SELECT 'kit' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM d_printers WHERE f_name='kit');

-- Kitchen groups (f_class=2)
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order, f_class) VALUES ('Նախուտեստ', 1, '56.10', 10, 2);
SET @kit_1 = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order, f_class) VALUES ('Բրուսկետտա', 1, '56.10', 20, 2);
SET @kit_2 = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order, f_class) VALUES ('Աղցան', 1, '56.10', 30, 2);
SET @kit_3 = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order, f_class) VALUES ('Ապուր', 1, '56.10', 40, 2);
SET @kit_4 = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order, f_class) VALUES ('Պաստա', 1, '56.10', 50, 2);
SET @kit_5 = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order, f_class) VALUES ('Տաք ուտեստներ', 1, '56.10', 60, 2);
SET @kit_6 = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order, f_class) VALUES ('Ծովամթերք', 1, '56.10', 70, 2);
SET @kit_7 = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order, f_class) VALUES ('Խավարտ', 1, '56.10', 80, 2);
SET @kit_8 = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order, f_class) VALUES ('Պիցցաներ', 1, '56.10', 90, 2);
SET @kit_9 = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order, f_class) VALUES ('Բուրգերներ և սենդվիչներ', 1, '56.10', 100, 2);
SET @kit_10 = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order, f_class) VALUES ('Բաո', 1, '56.10', 110, 2);
SET @kit_11 = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order, f_class) VALUES ('Սոուսներ', 1, '56.10', 120, 2);
SET @kit_12 = LAST_INSERT_ID();

-- Kitchen goods + menu prices
INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_1, 1, 'Հաց', 1000.00, 0, 1, 1, 10, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1000.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_1, 1, 'Պանրի տեսականի', 5500.00, 0, 1, 1, 20, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 5500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_1, 1, 'Մսամթերքի տեսականի', 6800.00, 0, 1, 1, 30, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 6800.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_1, 1, 'Ձիթապտուղ օրեգանոյով', 2500.00, 0, 1, 1, 40, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_1, 1, 'Կեսար ռոլլ', 3200.00, 0, 1, 1, 50, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3200.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_1, 1, 'Կծու հավի ռոլլ', 3500.00, 0, 1, 1, 60, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_1, 1, 'Մոցարելլայի ձողիկներ', 2500.00, 0, 1, 1, 70, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_1, 1, 'Բուֆալո թևիկներ', 3100.00, 0, 1, 1, 80, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3100.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_1, 1, 'Հավի սթրիփս', 2500.00, 0, 1, 1, 90, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_2, 1, 'Բրուսկետտա լոլիկով', 2500.00, 0, 1, 1, 100, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_2, 1, 'Բրուսկետտա մոցարելլայով', 2700.00, 0, 1, 1, 110, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2700.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_2, 1, 'Բրուսկետտա սաղմոնով', 3500.00, 0, 1, 1, 120, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_2, 1, 'Բրուսկետտա սնկով', 2800.00, 0, 1, 1, 130, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2800.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_2, 1, 'Բրուսկետտա ծովախեցգետնով', 3200.00, 0, 1, 1, 140, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3200.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_2, 1, 'Բրուսկետտա սմբուկով', 3300.00, 0, 1, 1, 150, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3300.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_3, 1, 'Կապրեզե', 3300.00, 0, 1, 1, 160, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3300.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_3, 1, 'Կեսար ծովախեցգետնով', 4200.00, 0, 1, 1, 170, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4200.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_3, 1, 'Կեսար հավով', 3500.00, 0, 1, 1, 180, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_3, 1, 'Ծովախեցգետին և ավոկադո', 4500.00, 0, 1, 1, 190, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_3, 1, 'Հունական', 2900.00, 0, 1, 1, 200, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2900.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_4, 1, 'Տոմ Յամ', 4400.00, 0, 1, 1, 210, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4400.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_4, 1, 'Սնկով կրեմ-ապուր', 2800.00, 0, 1, 1, 220, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2800.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_4, 1, 'Հավով ապուր', 2800.00, 0, 1, 1, 230, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2800.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_5, 1, 'Կարբոնարա', 3800.00, 0, 1, 1, 240, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3800.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_5, 1, 'Ֆետուչինի Ալֆրեդո', 3500.00, 0, 1, 1, 250, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_5, 1, 'Ծովախեցգետնով', 4400.00, 0, 1, 1, 260, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4400.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_5, 1, 'Արաբիատա', 2800.00, 0, 1, 1, 270, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2800.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_5, 1, 'Ֆորմաջի', 3900.00, 0, 1, 1, 280, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3900.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_5, 1, 'Հավ և սունկ', 3600.00, 0, 1, 1, 290, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3600.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_5, 1, 'Հավ և պեստո', 3800.00, 0, 1, 1, 300, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3800.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_6, 1, 'Հավ սնկով և սերուցքային սոուսով', 3600.00, 0, 1, 1, 310, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3600.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_6, 1, 'Հավ տերյակի', 3800.00, 0, 1, 1, 320, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3800.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_6, 1, 'Տավարի սթեյք', 6500.00, 0, 1, 1, 330, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 6500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_6, 1, 'BBQ խոզի մատեր', 5500.00, 0, 1, 1, 340, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 5500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_6, 1, 'Հավ քեսադիլյա', 3500.00, 0, 1, 1, 350, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_7, 1, 'Ծովախեցգետնի տեմպուրա', 3800.00, 0, 1, 1, 360, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3800.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_7, 1, 'Ծովախեցգետին սխտորով', 4200.00, 0, 1, 1, 370, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4200.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_7, 1, 'Սաղմոն սթեյք', 5300.00, 0, 1, 1, 380, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 5300.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_7, 1, 'Սաղմոն սերուցքային սոուսով', 5100.00, 0, 1, 1, 390, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 5100.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_7, 1, 'Միդիա սերուցքային սոուսով', 3500.00, 0, 1, 1, 400, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_8, 1, 'Կարտոֆիլ ֆրի', 1500.00, 0, 1, 1, 410, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_8, 1, 'Կարտոֆիլ գյուղական', 1500.00, 0, 1, 1, 420, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_8, 1, 'Կարտոֆիլի խյուս', 1700.00, 0, 1, 1, 430, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1700.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_8, 1, 'Գրիլ բանջարեղեն', 2700.00, 0, 1, 1, 440, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2700.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_8, 1, 'Բրոկկոլի', 1800.00, 0, 1, 1, 450, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1800.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_8, 1, 'Ծնեբեկ', 2500.00, 0, 1, 1, 460, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_8, 1, 'Բրինձ բասմաթի', 1800.00, 0, 1, 1, 470, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1800.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_9, 1, 'Մարգարիտա', 2800.00, 0, 1, 1, 480, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2800.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_9, 1, 'Պեպպերոնի', 3300.00, 0, 1, 1, 490, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3300.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_9, 1, 'Չորս պանիր', 3900.00, 0, 1, 1, 500, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3900.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_9, 1, 'Հավ և սունկ', 3800.00, 0, 1, 1, 510, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3800.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_9, 1, 'BBQ', 3600.00, 0, 1, 1, 520, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3600.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_9, 1, 'Հավայան', 4100.00, 0, 1, 1, 530, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4100.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_10, 1, 'Կլասիկ բուրգեր', 3200.00, 0, 1, 1, 540, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3200.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_10, 1, 'Բուրգեր բեկոնով', 3400.00, 0, 1, 1, 550, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3400.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_10, 1, 'Հավի բուրգեր', 2900.00, 0, 1, 1, 560, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2900.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_10, 1, 'Քլաբ սենդվիչ', 3100.00, 0, 1, 1, 570, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3100.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_10, 1, 'Խոզապուխտով և պանրով սենդվիչ', 3300.00, 0, 1, 1, 580, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3300.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_10, 1, 'Թունայով սենդվիչ', 4300.00, 0, 1, 1, 590, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4300.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_10, 1, 'BBQ բուրգեր', 4200.00, 0, 1, 1, 600, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4200.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_11, 1, 'Բաո հավի մսով', 2900.00, 0, 1, 1, 610, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2900.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_11, 1, 'Բաո հորթի մսով', 3400.00, 0, 1, 1, 620, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3400.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_11, 1, 'Բաո ծովախեցգետնով', 3900.00, 0, 1, 1, 630, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3900.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_11, 1, 'Բաո բանջարեղեն', 2800.00, 0, 1, 1, 640, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2800.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_12, 1, 'Ranch սոուս', 700.00, 0, 1, 1, 650, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 700.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_12, 1, 'BBQ սոուս', 700.00, 0, 1, 1, 660, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 700.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_12, 1, 'Buffalo սոուս', 700.00, 0, 1, 1, 670, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 700.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_12, 1, 'Չեդդեր սոուս', 700.00, 0, 1, 1, 680, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 700.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_12, 1, 'Սալսա սոուս', 700.00, 0, 1, 1, 690, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 700.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_12, 1, 'Սխտորային սոուս', 500.00, 0, 1, 1, 700, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_12, 1, 'Քաղցր չիլի սոուս', 700.00, 0, 1, 1, 710, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 700.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_12, 1, 'Թարթար սոուս', 500.00, 0, 1, 1, 720, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_12, 1, 'Ձաձիկի սոուս', 500.00, 0, 1, 1, 730, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_12, 1, 'Կետչուպ', 500.00, 0, 1, 1, 740, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 500.00, 1, 'kit', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @kit_12, 1, 'Մայոնեզ', 500.00, 0, 1, 1, 750, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 500.00, 1, 'kit', '', 1, 0);

INSERT INTO s_app (f_app, f_version) VALUES ('menu', '1') ON DUPLICATE KEY UPDATE f_version = CAST(CAST(f_version AS UNSIGNED) + 1 AS CHAR);

COMMIT;
SET FOREIGN_KEY_CHECKS = 1;

SELECT 'bar_groups' AS t, COUNT(*) AS c FROM c_groups WHERE f_class IS NULL OR f_class <> 2 UNION ALL SELECT 'kit_groups', COUNT(*) FROM c_groups WHERE f_class = 2 UNION ALL SELECT 'goods', COUNT(*) FROM c_goods UNION ALL SELECT 'menu', COUNT(*) FROM c_menu;