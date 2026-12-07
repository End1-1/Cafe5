-- Flint menu import (from Docs/flint.xlsx)
-- Tables: c_groups / c_goods / c_menu  (FrontDesk Товары + Waiter)
-- Goods: 75, groups: 13, type=1
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
START TRANSACTION;

-- --force: wipe menu goods/groups
DELETE FROM c_menu;
DELETE FROM c_stoplist;
DELETE FROM c_goods_complectation;
DELETE FROM c_goods_images;
DELETE FROM c_goods_multiscancode;
DELETE FROM c_goods;
DELETE FROM c_groups;

-- Ensure menu id=1
INSERT INTO c_menu_names (f_id, f_name, f_dateStart, f_dateEnd, f_comment, f_enabled) SELECT 1, 'Հիմնական', CURRENT_DATE(), DATE_ADD(CURRENT_DATE(), INTERVAL 10 YEAR), '', 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM c_menu_names WHERE f_id=1);

-- Ensure store id=1
INSERT INTO c_storages (f_id, f_name) SELECT 1, 'Պահեստ' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM c_storages WHERE f_id=1);

-- Ensure unit id=1 (piece)
INSERT INTO c_units (f_id, f_name, f_fullname) SELECT 1, 'հատ', 'հատ' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM c_units WHERE f_id=1);

-- Service printer 'Bar'
INSERT INTO d_printers (f_name) SELECT 'Bar' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM d_printers WHERE f_name='Bar');

-- Groups (c_groups)
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order) VALUES ('Cocktail', 1, '56.10', 10);
SET @g_cocktail = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order) VALUES ('Coffee', 1, '56.10', 20);
SET @g_coffee = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order) VALUES ('Soft drinks / Beer', 1, '56.10', 30);
SET @g_soft_drinks_beer = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order) VALUES ('Tea', 1, '56.10', 40);
SET @g_tea = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order) VALUES ('Fresh juice', 1, '56.10', 50);
SET @g_fresh_juice = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order) VALUES ('Vermouth', 1, '56.10', 60);
SET @g_vermouth = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order) VALUES ('Bitter & Amaro', 1, '56.10', 70);
SET @g_bitter_amaro = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order) VALUES ('Gin', 1, '56.10', 80);
SET @g_gin = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order) VALUES ('Rum', 1, '56.10', 90);
SET @g_rum = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order) VALUES ('Tequila', 1, '56.10', 100);
SET @g_tequila = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order) VALUES ('Vodka', 1, '56.10', 110);
SET @g_vodka = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order) VALUES ('Cognac / Brandy', 1, '56.10', 120);
SET @g_cognac_brandy = LAST_INSERT_ID();
INSERT INTO c_groups (f_name, f_taxdept, f_adgcode, f_order) VALUES ('Whisky/Whiskey', 1, '56.10', 130);
SET @g_whisky_whiskey = LAST_INSERT_ID();

-- Goods (c_goods) + menu prices (c_menu)
INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Spritz', 3200.00, 0, 1, 1, 10, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3200.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Champagne Cocktail', 3500.00, 0, 1, 1, 20, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Americano Cocktail', 2800.00, 0, 1, 1, 30, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2800.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Dry Martini', 3500.00, 0, 1, 1, 40, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Espresso Martini', 3300.00, 0, 1, 1, 50, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3300.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Moscow Mule', 3200.00, 0, 1, 1, 60, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3200.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Paloma', 4200.00, 0, 1, 1, 70, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4200.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Margarita', 3600.00, 0, 1, 1, 80, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3600.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Martinez', 3600.00, 0, 1, 1, 90, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3600.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Negroni', 3800.00, 0, 1, 1, 100, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3800.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Long Island', 4500.00, 0, 1, 1, 110, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Daiquiri', 3300.00, 0, 1, 1, 120, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3300.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Mai-Tai', 3600.00, 0, 1, 1, 130, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3600.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Old Fashioned', 3700.00, 0, 1, 1, 140, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3700.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Boulevardier', 4700.00, 0, 1, 1, 150, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4700.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cocktail, 1, 'Whiskey Sour', 4100.00, 0, 1, 1, 160, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4100.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_coffee, 1, 'Espresso', 1500.00, 0, 1, 1, 170, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_coffee, 1, 'Double Espresso', 1700.00, 0, 1, 1, 180, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1700.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_coffee, 1, 'Americano', 1500.00, 0, 1, 1, 190, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_coffee, 1, 'Affogato', 1900.00, 0, 1, 1, 200, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1900.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_coffee, 1, 'Cappuccino', 1800.00, 0, 1, 1, 210, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1800.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_coffee, 1, 'Latte', 1900.00, 0, 1, 1, 220, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1900.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_coffee, 1, 'Latte Aroma', 2100.00, 0, 1, 1, 230, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2100.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_coffee, 1, 'Armenian Coffee', 2000.00, 0, 1, 1, 240, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2000.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_coffee, 1, 'Flat White', 2200.00, 0, 1, 1, 250, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2200.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_coffee, 1, 'Bumble', 2500.00, 0, 1, 1, 260, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_coffee, 1, 'Espresso Tonic', 2500.00, 0, 1, 1, 270, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_soft_drinks_beer, 1, 'Corona 0.33lt', 2200.00, 0, 1, 1, 280, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2200.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_soft_drinks_beer, 1, 'Dargett Pilsner/Waizen 0.33lt', 2200.00, 0, 1, 1, 290, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2200.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_soft_drinks_beer, 1, 'Water', 800.00, 0, 1, 1, 300, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 800.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_soft_drinks_beer, 1, 'Mineral water', 800.00, 0, 1, 1, 310, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 800.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_soft_drinks_beer, 1, 'Coca Cola/Fanta/Sprite', 800.00, 0, 1, 1, 320, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 800.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_soft_drinks_beer, 1, 'Tonic', 1500.00, 0, 1, 1, 330, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_soft_drinks_beer, 1, 'Red bull', 1500.00, 0, 1, 1, 340, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_tea, 1, 'Assam', 1800.00, 0, 1, 1, 350, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1800.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_tea, 1, 'Earl Grey', 1800.00, 0, 1, 1, 360, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1800.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_tea, 1, 'Pu-Er', 2800.00, 0, 1, 1, 370, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2800.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_tea, 1, 'Jasmin', 1800.00, 0, 1, 1, 380, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1800.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_tea, 1, 'Armenian blend', 1500.00, 0, 1, 1, 390, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_tea, 1, 'Ginger lemon', 2200.00, 0, 1, 1, 400, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2200.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_tea, 1, 'Citrus', 2500.00, 0, 1, 1, 410, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_tea, 1, 'Berry', 2500.00, 0, 1, 1, 420, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_tea, 1, 'Sea bucktorn', 2500.00, 0, 1, 1, 430, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_fresh_juice, 1, 'Grapefruit', 2700.00, 0, 1, 1, 440, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2700.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_fresh_juice, 1, 'Orange', 2700.00, 0, 1, 1, 450, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2700.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_fresh_juice, 1, 'Carrot', 2200.00, 0, 1, 1, 460, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2200.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_vermouth, 1, 'Martini Bianco 50ml', 2700.00, 0, 1, 1, 470, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2700.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_vermouth, 1, 'Martini Rosso 50ml', 2700.00, 0, 1, 1, 480, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2700.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_vermouth, 1, 'Martini Fiero 50ml', 2900.00, 0, 1, 1, 490, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2900.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_bitter_amaro, 1, 'Select 50ml', 2700.00, 0, 1, 1, 500, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2700.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_bitter_amaro, 1, 'Aperol 50ml', 3000.00, 0, 1, 1, 510, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3000.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_bitter_amaro, 1, 'Campari 50ml', 3200.00, 0, 1, 1, 520, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3200.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_gin, 1, 'Bombay Sapphire London Dry 50ml', 3200.00, 0, 1, 1, 530, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3200.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_gin, 1, 'Beefeater London Dry 50ml', 2200.00, 0, 1, 1, 540, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2200.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_gin, 1, 'Monkey 47 50ml', 4200.00, 0, 1, 1, 550, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4200.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_rum, 1, 'Havana Club 7 Y.O 50ml', 4500.00, 0, 1, 1, 560, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_rum, 1, 'Bacardi Carta Negra 50ml', 3600.00, 0, 1, 1, 570, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3600.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_rum, 1, 'Bacardi Blanco 50ml', 3600.00, 0, 1, 1, 580, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3600.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_tequila, 1, 'Olmeca silver 50ml', 3500.00, 0, 1, 1, 590, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_tequila, 1, 'Olmeca gold 50ml', 3700.00, 0, 1, 1, 600, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3700.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_vodka, 1, 'Ohanyan ice 50ml', 1800.00, 0, 1, 1, 610, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 1800.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_vodka, 1, 'Finlandia 50ml', 2200.00, 0, 1, 1, 620, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2200.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_vodka, 1, 'Absalyut 50ml', 2500.00, 0, 1, 1, 630, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cognac_brandy, 1, 'Ararat Ani 7 Y.O 50ml', 3200.00, 0, 1, 1, 640, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3200.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cognac_brandy, 1, 'Ararat Akhtamar 10 Y.O 50ml', 4300.00, 0, 1, 1, 650, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4300.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cognac_brandy, 1, 'Ararat Nairi 20 Y.O 50ml', 8000.00, 0, 1, 1, 660, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 8000.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cognac_brandy, 1, 'Ararat Apricot 50ml', 2800.00, 0, 1, 1, 670, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2800.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_cognac_brandy, 1, 'Ararat Coffee 50ml', 2800.00, 0, 1, 1, 680, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 2800.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_whisky_whiskey, 1, 'The Macallan 12 Y.O 50ml', 8000.00, 0, 1, 1, 690, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 8000.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_whisky_whiskey, 1, 'Monkey Shoulder 50ml', 5500.00, 0, 1, 1, 700, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 5500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_whisky_whiskey, 1, 'Johnnie Walker Black 50ml', 4500.00, 0, 1, 1, 710, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_whisky_whiskey, 1, 'Johnnie Walker Double Black 50ml', 4200.00, 0, 1, 1, 720, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4200.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_whisky_whiskey, 1, 'Chivas 12 Y.O 50ml', 4500.00, 0, 1, 1, 730, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_whisky_whiskey, 1, 'Jameson 50ml', 3500.00, 0, 1, 1, 740, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 3500.00, 1, 'Bar', '', 1, 0);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_lastinputprice, f_enabled, f_service, f_queue, f_color, f_candiscount, f_data) VALUES (1, @g_whisky_whiskey, 1, 'Jack Daniel''s 50ml', 4200.00, 0, 1, 1, 750, -1, 1, '{"f_count_service":true,"f_count_discount":true}');
SET @goods_id = LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state, f_recent) VALUES (1, @goods_id, 4200.00, 1, 'Bar', '', 1, 0);

-- Bump menu cache version
INSERT INTO s_app (f_app, f_version) VALUES ('menu', '1') ON DUPLICATE KEY UPDATE f_version = CAST(CAST(f_version AS UNSIGNED) + 1 AS CHAR);

COMMIT;
SET FOREIGN_KEY_CHECKS = 1;

SELECT 'groups' AS t, COUNT(*) AS c FROM c_groups UNION ALL SELECT 'goods', COUNT(*) FROM c_goods UNION ALL SELECT 'menu', COUNT(*) FROM c_menu;