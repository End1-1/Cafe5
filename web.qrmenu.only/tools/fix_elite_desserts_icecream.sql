-- Elite: split ice cream + pastry, publish carafe lemonades
SET NAMES utf8mb4;

DELETE FROM c_goods_tr WHERE f_goods_id = 0;
DELETE FROM c_qrmenu WHERE f_id = 106 OR f_dish = 0;

-- Chocolate already renamed on 900407; ensure name
UPDATE c_goods SET f_name = 'ՇՈԿՈԼԱԴԵ ՊԱՂՊԱՂԱԿ  /200ԳՐ/' WHERE f_id = 900407;
UPDATE c_goods_tr SET f_name = 'ՇՈԿՈԼԱԴԵ ՊԱՂՊԱՂԱԿ  /200ԳՐ/' WHERE f_goods_id = 900407;

-- Vanilla ice cream
INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_enabled, f_data)
VALUES (1, 98, 5, 'ՎԱՆԻԼԱՅԻՆ ՊԱՂՊԱՂԱԿ  /200ԳՐ/', 1.24, 1, '{"elite_import":1,"from":"split_ice_cream"}');
SET @vanilla := LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_store, f_print1, f_print2, f_state)
VALUES (7, @vanilla, 1000, NULL, NULL, NULL, 1);
INSERT INTO c_goods_tr (f_goods_id, f_lang, f_name, f_description) VALUES
(@vanilla, 'en', 'ՎԱՆԻԼԱՅԻՆ ՊԱՂՊԱՂԱԿ  /200ԳՐ/', NULL),
(@vanilla, 'ru', 'ՎԱՆԻԼԱՅԻՆ ՊԱՂՊԱՂԱԿ  /200ԳՐ/', NULL);
INSERT INTO c_qrmenu (f_menu, f_dish, f_group, f_price, f_queue, f_layout, f_enabled)
VALUES (7, @vanilla, 98, 1000, 0, 'grid', 1);

-- Pastry / desserts (900404 already ԷՍԿԻՄՈ)
INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_enabled, f_data)
VALUES (1, 98, 1, 'ԹՌՉՆԻ ԿԱԹ', 400, 1, '{"elite_import":1,"from":"split_pastry"}');
SET @d1 := LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_state) VALUES (7, @d1, 1500, 1);
INSERT INTO c_goods_tr (f_goods_id, f_lang, f_name) VALUES (@d1, 'en', 'ԹՌՉՆԻ ԿԱԹ'), (@d1, 'ru', 'ԹՌՉՆԻ ԿԱԹ');
INSERT INTO c_qrmenu (f_menu, f_dish, f_group, f_price, f_queue, f_layout, f_enabled)
VALUES (7, @d1, 98, 1500, 0, 'grid', 1);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_enabled, f_data)
VALUES (1, 98, 1, 'ԽՐՃԻԹ', 400, 1, '{"elite_import":1,"from":"split_pastry"}');
SET @d2 := LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_state) VALUES (7, @d2, 1500, 1);
INSERT INTO c_goods_tr (f_goods_id, f_lang, f_name) VALUES (@d2, 'en', 'ԽՐՃԻԹ'), (@d2, 'ru', 'ԽՐՃԻԹ');
INSERT INTO c_qrmenu (f_menu, f_dish, f_group, f_price, f_queue, f_layout, f_enabled)
VALUES (7, @d2, 98, 1500, 0, 'grid', 1);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_enabled, f_data)
VALUES (1, 98, 1, 'ՄԵՂՐԱՅԻՆ', 400, 1, '{"elite_import":1,"from":"split_pastry"}');
SET @d3 := LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_state) VALUES (7, @d3, 1500, 1);
INSERT INTO c_goods_tr (f_goods_id, f_lang, f_name) VALUES (@d3, 'en', 'ՄԵՂՐԱՅԻՆ'), (@d3, 'ru', 'ՄԵՂՐԱՅԻՆ');
INSERT INTO c_qrmenu (f_menu, f_dish, f_group, f_price, f_queue, f_layout, f_enabled)
VALUES (7, @d3, 98, 1500, 0, 'grid', 1);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_enabled, f_data)
VALUES (1, 98, 1, 'ՄԻԿԱԴՈ', 400, 1, '{"elite_import":1,"from":"split_pastry"}');
SET @d4 := LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_state) VALUES (7, @d4, 1500, 1);
INSERT INTO c_goods_tr (f_goods_id, f_lang, f_name) VALUES (@d4, 'en', 'ՄԻԿԱԴՈ'), (@d4, 'ru', 'ՄԻԿԱԴՈ');
INSERT INTO c_qrmenu (f_menu, f_dish, f_group, f_price, f_queue, f_layout, f_enabled)
VALUES (7, @d4, 98, 1500, 0, 'grid', 1);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_enabled, f_data)
VALUES (1, 98, 1, 'ՍՆԻԿԵՐՍ', 400, 1, '{"elite_import":1,"from":"split_pastry"}');
SET @d5 := LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_state) VALUES (7, @d5, 1500, 1);
INSERT INTO c_goods_tr (f_goods_id, f_lang, f_name) VALUES (@d5, 'en', 'ՍՆԻԿԵՐՍ'), (@d5, 'ru', 'ՍՆԻԿԵՐՍ');
INSERT INTO c_qrmenu (f_menu, f_dish, f_group, f_price, f_queue, f_layout, f_enabled)
VALUES (7, @d5, 98, 1500, 0, 'grid', 1);

INSERT INTO c_goods (f_type, f_group, f_unit, f_name, f_saleprice, f_enabled, f_data)
VALUES (1, 98, 1, 'ՕՐԵՈ', 400, 1, '{"elite_import":1,"from":"split_pastry"}');
SET @d6 := LAST_INSERT_ID();
INSERT INTO c_menu (f_menu, f_dish, f_price, f_state) VALUES (7, @d6, 1500, 1);
INSERT INTO c_goods_tr (f_goods_id, f_lang, f_name) VALUES (@d6, 'en', 'ՕՐԵՈ'), (@d6, 'ru', 'ՕՐԵՈ');
INSERT INTO c_qrmenu (f_menu, f_dish, f_group, f_price, f_queue, f_layout, f_enabled)
VALUES (7, @d6, 98, 1500, 0, 'grid', 1);

-- Publish carafe lemonades into qrmenu (images attached next)
INSERT INTO c_qrmenu (f_menu, f_dish, f_group, f_price, f_queue, f_layout, f_enabled)
SELECT 7, g.f_id, g.f_group, mm.f_price, 0, 'grid', 1
FROM c_goods g
JOIN c_menu mm ON mm.f_dish = g.f_id AND mm.f_menu = 7
WHERE g.f_group = 105 AND g.f_name LIKE '%ԳՐԱՖԻՆ%'
  AND NOT EXISTS (SELECT 1 FROM c_qrmenu q WHERE q.f_dish = g.f_id);

SELECT g.f_id, g.f_name, q.f_id AS qr_id
FROM c_goods g
LEFT JOIN c_qrmenu q ON q.f_dish = g.f_id
WHERE g.f_name IN (
  'ՎԱՆԻԼԱՅԻՆ ՊԱՂՊԱՂԱԿ  /200ԳՐ/',
  'ԷՍԿԻՄՈ','ԹՌՉՆԻ ԿԱԹ','ԽՐՃԻԹ','ՄԵՂՐԱՅԻՆ','ՄԻԿԱԴՈ','ՍՆԻԿԵՐՍ','ՕՐԵՈ',
  'ՇՈԿՈԼԱԴԵ ՊԱՂՊԱՂԱԿ  /200ԳՐ/'
)
OR (g.f_group = 105 AND g.f_name LIKE '%ԳՐԱՖԻՆ%')
ORDER BY g.f_name;
