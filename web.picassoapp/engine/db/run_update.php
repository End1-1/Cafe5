<?php
# @2025 Kudryashov Vasili 
# Created 2025-06-07 23:18:15
# Last modified 2025-12-12 14:13:54
#
# Структура файла простая. Не добавлять ничего другого.
# 1. Вверху — только пересоздание функций из engine/v2/worker/sp.
# 2. Дальше — версии: $v и $sql[$v]. В блоке версии только SQL этой версии.
# 3. Цикл выполняет версии новее s_app.f_version и на этом файл заканчивается.
# Не писать после цикла отдельные try, проверки «если колонки нет» и повтор того же SQL.
# Если версия уже прошла, правку в неё не дописывать отдельным кодом: она выполняется один раз.

define('APP', true);

require_once __DIR__ . '/../config.php';
require_once __DIR__ . '/../functions/db.php';

#update stored procedures
$folder = __DIR__ . '/../v2/worker/sp';
$pdo = new PDO("mysql:host=127.0.0.1;dbname={$dbname};charset=utf8", $dbuser, $dbpass);

$skippedFiles = [];
$executedFiles = [];
$errorFiles = [];
foreach (glob("$folder/*.sql") as $filePath) {
    $lines = file($filePath, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
    if (!$lines || strpos(trim($lines[0]), '-- draft') === 0) {
        $skippedFiles[] = $filePath;
        continue;
    }

    $s = file_get_contents($filePath);
    $s = preg_replace('/^delimiter\s+\$\$/mi', '', $s);
    $s = preg_replace('/^delimiter\s+;/mi', '', $s);
    $s = str_replace("DELIMITER $$", "", $s);
    $statements = explode('$$', $s);

    foreach ($statements as $stmt) {
        $stmt = trim($stmt);
        if (!$stmt) continue;

        try {
            $pdo->exec($stmt);
        } catch (PDOException $e) {
            $errorFiles[] = "$filePath: " . $e->getMessage() . "<br>";
        }
    }
    $executedFiles[] = "$filePath ";
}

$db->begin_transaction();

$v = 199;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    alter table h_halls add column f_shift int default 0;
EOD;
$v = 200;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    create table o_goods_loading (f_id int primary key auto_increment, f_date date, f_store int, f_goods int, f_qty float(12,2), f_emarks tinytext);
    alter table o_goods_loading add column f_time time after f_date;
    alter table o_goods_loading add column f_state int after f_time, ADD column f_removed timestamp default current_timestamp on update current_timestamp after f_state;
EOD;

$v = 201;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    ALTER TABLE `o_body` CHANGE COLUMN `f_emarks` `f_emarks` VARCHAR(128) NULL DEFAULT NULL COLLATE 'utf8mb3_general_ci' AFTER `f_reprint`;
EOD;

$v = 202;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    alter table o_goods add f_returnedqty float default 0;
EOD;

$v = 203;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    alter table b_history add column f_date date;
    insert into b_card_types values (9, 'Կանխիկացում');
EOD;

$v = 204;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    alter table s_activation add column f_user int;
EOD;

$v = 205;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    alter table s_user add column f_phone varchar(16);
    create table m_goal_product (f_id integer primary key auto_increment, f_date date, f_status int, f_name tinytext, f_code tinytext, f_width float, f_height float, f_34 int, f_36 int, f_38 int, f_40 int, f_42 int, f_44 int, f_46 int);
    create table m_goal_product_status (f_id integer primary key auto_increment, f_name tinytext);
    INSERT INTO `m_goal_product_status` (`f_id`, `f_name`) VALUES (1, 'Նոր');
    ALTER TABLE `o_body` ADD INDEX `fk_header_state` (`f_state`, `f_header`);
    ALTER TABLE `o_header` ADD INDEX `idx_table_state` (`f_table`, `f_state`);
    ALTER TABLE `o_tax_log` ADD INDEX `idx_taxlog_header` (`f_order`);
    ALTER TABLE `o_tax_log` ADD INDEX `idx_taxlog_header_state` (`f_order`, `f_state`);
    ALTER TABLE `d_recipes` CHANGE COLUMN `f_price` `f_price` FLOAT NULL DEFAULT NULL AFTER `f_qty`;
    INSERT INTO `o_flags` (`f_id`) VALUES (3);
    INSERT INTO `o_flags` (`f_id`) VALUES (4);
    INSERT INTO `o_flags` (`f_id`) VALUES (5);
    UPDATE `o_flags` SET `f_name`='-', `f_enabled`=0, `f_field`='f_3' WHERE  `f_id`=3;
    UPDATE `o_flags` SET `f_name`='-', `f_enabled`=0, `f_field`='f_4' WHERE  `f_id`=4;
    UPDATE `o_flags` SET `f_name`='Կարճ պարտք', `f_enabled`=0, `f_field`='f_5' WHERE  `f_id`=5;
    ALTER TABLE `o_flags` CHANGE COLUMN `f_id` `f_id` INT NOT NULL DEFAULT 0 FIRST, CHANGE COLUMN `f_enabled` `f_enabled` INT NULL DEFAULT NULL AFTER `f_name`;
EOD;

$v = 206;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    ALTER TABLE `b_gift_card_history` ADD COLUMN `f_date` DATE NULL AFTER `f_amount`;
    ALTER TABLE `b_history` CHANGE COLUMN `f_value` `f_value` FLOAT NULL DEFAULT NULL AFTER `f_card`, CHANGE COLUMN `f_data` `f_data` FLOAT NULL DEFAULT NULL AFTER `f_value`;
    ALTER TABLE `b_gift_card_history` ADD COLUMN `f_type` INT NULL AFTER `f_date`;
    create table mf_materials (f_id integer primary key auto_increment, f_name tinytext);
    create table mf_materials_in_actions (f_id integer primary key auto_increment, f_action int, f_material int, f_code char(8), f_qty float, f_comment tinytext);
    alter table m_goal_product drop column f_name, drop column f_code, add column f_product int after f_date;
    create table m_goal_product_material (f_id integer primary key auto_increment, f_product int, f_material int, f_code char(16), f_color char(16), f_qty1 float, f_qty2 float, f_totalqty float, f_qtyperone float, f_colorqty float);
EOD;

$v = 207;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    alter table m_goal_product_material add column f_row int;
    alter table m_goal_product_material add column f_reason int;
    create  table m_goal_product_reason (f_id integer primary key auto_increment, f_name tinytext);
    insert into m_goal_product_reason (f_id, f_name) values (1, 'Գործող'), (2, 'Բռակ'), (3, 'Ուսադկա'), (4, 'Տոչկա'), (5, 'Պակաս');
    insert m_goal_product_status (f_id, f_name) values (2, 'Ավարտած');
    insert m_goal_product_status (f_id, f_name) VALUES (3, 'Չեղարկված');
    ALTER TABLE `m_goal_product` ADD COLUMN `f_image_url` TINYTEXT NULL AFTER `f_46`;
EOD;

$v = 208;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    alter table c_goods add column f_production int default  0;
    ALTER TABLE `c_goods` ADD INDEX `idx_uk_production` (`f_production`);
    drop table mf_materials;
EOD;

$v = 209;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    alter table d_dish add column f_dailyqty float;
    alter table c_goods add column f_autodiscount varchar(16);
    alter table b_cards_discount add column f_number varchar(16);
EOD;


$v = 210;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    alter table o_draft_sale_body add f_emarks varchar(36) collate latin1_general_ci;
    ALTER TABLE `o_draft_sale_body` ADD UNIQUE INDEX `uq_state_emarks` (`f_state`, `f_emarks`);
EOD;


$v = 211;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    ALTER TABLE `s_user_state` CHANGE COLUMN `f_id` `f_id` INT NOT NULL DEFAULT 0 FIRST;
    alter table mf_actions_group add column f_goods_group int ;
    ALTER TABLE `mf_actions_group` CHANGE COLUMN `f_goods_group` `f_goods_group` VARCHAR(8) NULL DEFAULT NULL AFTER `f_data`;
EOD;

$v = 212;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    ALTER TABLE b_card_types ADD COLUMN f_pattern VARCHAR(16);
    INSERT INTO `b_card_types` (`f_id`, `f_name`) VALUES (10, 'Նվեր քարտ');
EOD;

$v = 213;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    delete from m_goal_product_status;
    insert m_goal_product_status (f_id, f_name) VALUES (1, 'Նոր'), (2, 'Ձևարան'), (3, 'Արտադրամաս'), (4, 'Գիծ 1'), (5, 'Գիծ 2'), (6, 'Ավարտաց');
    alter table m_goal_product_material add f_parent int after f_product;
    alter table b_history add column f_comment tinytext;
EOD;


$v = 214;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    ALTER TABLE `c_goods` CHANGE COLUMN `f_model` `f_type` INT(11) NULL DEFAULT NULL AFTER `f_id`;
    ALTER TABLE `c_goods` CHANGE COLUMN `f_group` `f_group` INT(11) NULL DEFAULT NULL AFTER `f_type`;
    alter table c_groups add column f_color int;
    alter table c_groups add column f_parent int after f_id;
    CREATE TABLE `c_menu_names` (
	`f_id` INT(11) NOT NULL AUTO_INCREMENT,
	`f_name` VARCHAR(32) NULL DEFAULT NULL COLLATE 'utf8mb3_general_ci',
	`f_dateStart` DATE NULL DEFAULT NULL,
	`f_dateEnd` DATE NULL DEFAULT NULL,
	`f_comment` VARCHAR(128) NULL DEFAULT NULL COLLATE 'utf8mb3_general_ci',
	`f_enabled` INT(11) NULL DEFAULT NULL,
	PRIMARY KEY (`f_id`) USING BTREE
)
COLLATE='utf8mb3_general_ci'
ENGINE=InnoDB
AUTO_INCREMENT=3
;

CREATE TABLE `c_menu` (
	`f_id` INT(11) NOT NULL AUTO_INCREMENT,
	`f_menu` INT(11) NULL DEFAULT NULL,
	`f_dish` INT(11) NULL DEFAULT NULL,
	`f_price` FLOAT NULL DEFAULT NULL,
	`f_store` INT(11) NULL DEFAULT NULL,
	`f_print1` TINYTEXT NULL DEFAULT NULL COLLATE 'utf8mb3_general_ci',
	`f_print2` TINYTEXT NULL DEFAULT NULL COLLATE 'utf8mb3_general_ci',
	`f_state` INT(11) NULL DEFAULT NULL,
	`f_recent` TINYINT(4) NULL DEFAULT '0',
	PRIMARY KEY (`f_id`) USING BTREE,
	INDEX `fk_cmenu_menu_idx` (`f_menu`) USING BTREE,
	INDEX `fk_cmenu_dish_idx` (`f_dish`) USING BTREE,
	INDEX `fk_cmenu_store_idx` (`f_store`) USING BTREE,
	CONSTRAINT `fk_cmenu_dish` FOREIGN KEY (`f_dish`) REFERENCES `c_goods` (`f_id`) ON UPDATE RESTRICT ON DELETE RESTRICT,
	CONSTRAINT `fk_cmenu_menu` FOREIGN KEY (`f_menu`) REFERENCES `c_menu_names` (`f_id`) ON UPDATE RESTRICT ON DELETE RESTRICT,
	CONSTRAINT `fk_cmenu_store` FOREIGN KEY (`f_store`) REFERENCES `c_storages` (`f_id`) ON UPDATE RESTRICT ON DELETE RESTRICT
)
COLLATE='utf8mb3_general_ci'
ENGINE=InnoDB
AUTO_INCREMENT=2036
;
alter table c_goods add f_color int;
alter table c_goods add f_emark_required int;
INSERT INTO `a_type` (`f_name`, `f_counter`) VALUES ('Վաճառք', 0);
CREATE TABLE `c_stoplist` (
	`f_dish` INT(11) NOT NULL,
	`f_qty` FLOAT NULL DEFAULT NULL,
	PRIMARY KEY (`f_dish`) USING BTREE
)
COLLATE='utf8mb3_general_ci'
ENGINE=InnoDB
;
alter table o_goods add column f_type int after f_header, ADD column f_guest int;
create table o_goods_type (f_id integer primary key auto_increment, f_name tinytext);
alter table o_goods add column f_data json;
alter table o_header add column f_data json;
alter table o_goods add column f_parent int after f_type;
alter table o_goods add column f_state int after f_header;
create table c_goods_type (f_id integer primary key);
create table l_languages (f_id integer primary key, f_name tinytext, f_short char(2));
create table l_dictionary (f_id integer primary key auto_increment, f_dict varchar(16), f_dict_id int, f_lang char(2), f_value char(64));
update c_goods set f_type=1;
create table c_goods_comment (f_id integer primary key auto_increment, f_name tinytext);
alter table c_goods add column f_data json;
ALTER TABLE `o_service_values` CHANGE COLUMN `f_value` `f_value` FLOAT (5,3) NULL DEFAULT NULL AFTER `f_id` ;
EOD;

$v = 215;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    ALTER TABLE `l_dictionary` CHANGE COLUMN `f_dict` `f_dict` VARCHAR(32) NULL DEFAULT NULL COLLATE 'utf8mb4_general_ci' AFTER `f_id`;
    CREATE TABLE workstations (f_id INTEGER PRIMARY KEY AUTO_INCREMENT,f_type INT NULL COMMENT '1 - waiter\n2 - smart\n3 - office\n4 - shop',f_station_account TINYTEXT NULL,f_name TINYTEXT,f_config JSON);
    create table workstations_type (f_id integer primary key);
    insert into workstations_type(f_id) values (1),(2),(3),(4);
    insert into l_dictionary (f_dict, f_dict_id, f_lang, f_value) values ('workstations_type', 1, 'hy', 'Ռեստորան'), ('workstations_type', 1, 'hy', 'Արագ սնունդ'), ('workstations_type', 1, 'hy', 'Մենեջեր'), ('workstations_type', 1, 'hy', 'Խանութ');
    create table cash_box  (f_id integer primary key auto_increment, f_name tinytext);
    create table cash_session (f_id integer primary key auto_increment, f_state int, f_cashbox_id int, f_user_open int, f_user_close int, f_date_open datetime, f_date_close datetime, f_amount_open decimal(12,2), f_amount_fact decimal(12,2), f_amount_expected decimal(12,2), f_amount_difference decimal(12,2));
    create table cash_operations (f_id integer primary key auto_increment, f_session_id int, f_order_id char(36) collate latin1_general_ci, f_user int, f_operation_type int, f_payment_type_id int, f_datetime datetime, f_amount decimal(12,2));
    ALTER TABLE `o_header` CHANGE COLUMN `f_prefix` `f_prefix` VARCHAR(16) NULL DEFAULT NULL COLLATE 'utf8mb3_general_ci' AFTER `f_hallid`;
    alter table o_header add column f_cash_session_id int after f_state;
    DELIMITER $$

    CREATE FUNCTION money_fmt(val DECIMAL(12,2))
    RETURNS VARCHAR(32)
    DETERMINISTIC
    BEGIN
        RETURN TRIM(TRAILING '.00' FROM FORMAT(val, 2));
    END$$


    CREATE FUNCTION date_fmt(d DATETIME)
    RETURNS VARCHAR(10)
    DETERMINISTIC
    BEGIN
        RETURN DATE_FORMAT(d, '%d/%m/%Y');
    END$$


    CREATE FUNCTION datetime_fmt(d DATETIME, mode INT)
    RETURNS VARCHAR(20)
    DETERMINISTIC
    BEGIN
        RETURN CASE
            WHEN mode = 1 THEN DATE_FORMAT(d, '%d/%m/%Y')
            WHEN mode = 2 THEN DATE_FORMAT(d, '%H:%i')
            ELSE DATE_FORMAT(d, '%d/%m/%Y %H:%i')
        END;
    END$$

    DELIMITER ;
EOD;

$v = 216;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    ALTER TABLE `s_salary_payment` ADD COLUMN `f_comment` TINYTEXT NULL AFTER `f_amount`;
    ALTER TABLE `s_salary_attendance` ADD COLUMN `f_comment` TINYTEXT NULL ;
    insert into c_partners_category (f_id) values (2), (3);
    alter table c_partners change column f_legaladdress f_legal_address varchar(255);
    insert into l_dictionary (f_dict, f_dict_id, f_lang, f_value) values ('c_partners_category', 1, 'hy', 'Ընդհանուր'), ('c_partners_category', 2, 'hy', 'Գնորդ'),('c_partners_category', 3, 'hy', 'Մատակարար');
    insert into l_dictionary (f_dict, f_dict_id, f_lang, f_value) values ('c_partners_state', 1, 'hy', 'Գործող'), ('c_partners_state', 2, 'hy', 'Չգործող');
    alter table b_gift_card add column f_valid_until date;
    create table fiscal_machine (f_id integer primary key auto_increment, f_name varchar(255), f_ip varchar(24), f_port int, f_password varchar(16), f_op_pin varchar(16), f_op_pass varchar(16), f_external_pos int, f_default_dept int default 1);
EOD;


$v = 217;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    create table store_document (f_id char(36) primary key collate latin1_general_ci, f_user_id char(8), f_status integer, f_doc_type int, f_doc_date datetime, 
        f_store_in int, f_store_out int, f_sum decimal(14,2), f_partner int, f_version int, f_data json);
    create table store_user (f_id char(36) collate latin1_general_ci not null, f_doc char(36) collate latin1_general_ci, f_item_id integer, f_qty decimal(14,4), f_price decimal(14,2), f_total decimal(14,2), 
        f_comment varchar(255),
        primary key (f_id),
        index idx_doc (f_doc));
    create table store_stock (f_id char(36) collate latin1_general_ci not null, f_doc char(36) collate latin1_general_ci, f_doc_row_id char(36) collate latin1_general_ci, f_batch_date datetime, f_expiry_date datetime,
        f_store_id integer, f_item_id integer, f_qty_in decimal(14,4) not null, f_qty_left decimal(14, 4) not null, f_price decimal(14,2),   
        primary key (f_id),
        index idx_fifo (f_store_id, f_item_id, f_qty_left, f_batch_date));
    create table store_moves (f_id char(36) collate latin1_general_ci not null, f_doc char(36) collate latin1_general_ci, f_doc_row_id char(36) collate latin1_general_ci not null, f_batch_id char(36) collate latin1_general_ci not null, 
        f_store_id integer, f_item_id integer, f_qty_in decimal(14,4) not null default 0, f_qty_out decimal(14,4) not null default 0, f_price decimal(14,2), f_total decimal(14,2),
        primary key (f_id),
        index idx_move(f_store_id, f_item_id),
        index idx_batch (f_batch_id),
        index idx_doc_row (f_doc_row_id));
    create table store_statuses (f_id integer primary key);
    insert into store_statuses (f_id) values (0), (1);
    insert into l_dictionary (f_dict, f_dict_id, f_lang, f_value) values ('store_statuses', 0, 'hy', 'Սևագիր'),  ('store_statuses', 1, 'hy', 'Գրանցված');
    create table store_types (f_id integer primary key);
    insert into store_types (f_id) values (1), (2), (3), (4), (5);
    insert into l_dictionary (f_dict, f_dict_id, f_lang, f_value) values 
        ('store_types', 1, 'hy', 'Պահեստի մուտք'),  
        ('store_types', 2, 'hy', 'Պահեստի ելք'), 
        ('store_types', 3, 'hy', 'Պահեստի տեղաշարժ'),
        ('store_types', 4, 'hy', 'Կոմպլեկտավորում'),
        ('store_types', 5, 'hy', 'Ապակոմպլեկտավորում');
    create table store_calc_queue (
        f_id char(36) primary key collate latin1_general_ci,
        f_doc_store_out_id char(36),
        f_doc_sale_id char(36),
        f_row_sale_id char(36),           
        f_store_id integer,               
        f_item_id integer,                
        f_qty decimal(14,4),             
        f_status integer default 0,      
        f_create_date datetime default now(),
        index calc_idx_item_store (f_item_id, f_store_id, f_status), index calc_idx_store_out(f_doc_store_out_id), index calc_idx_sale (f_doc_sale_id)
    );
    alter table store_user add column f_row int;
    alter table store_calc_queue add f_price decimal(14,2);
EOD;


$v = 218;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    create table store_inventory_document (f_id char(36) collate latin1_general_ci, f_date datetime, f_store int, f_data json, f_create_user int, f_create_date datetime);
    create table store_inventory_user (f_id char(36) collate latin1_general_ci, f_doc char(36) collate latin1_general_ci, f_row int, f_item int, f_qty_sys decimal(14,3), f_qty_user decimal(14,3), f_price decimal(14,2));
EOD;

$v = 219;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    insert into workstations_type (f_id) values (5), (6);
    insert into l_dictionary (f_dict, f_dict_id, f_lang, f_value) values  ('workstations_type', 6, 'hy', 'Ավտոլվացում'),('workstations_type', 5, 'hy', 'Ընդհանուր');
    ALTER TABLE `l_dictionary` ADD UNIQUE INDEX `uq_dict_and_id` (`f_dict`, `f_dict_id`, `f_lang`);
EOD;

$v = 220;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    alter table c_groups add f_image char(36) collate latin1_general_ci;
    update h_halls set f_prefix=left(f_prefix, 1);
    alter table h_halls change column f_prefix f_prefix char(1);
    create table o_daily_counter (f_id integer primary key auto_increment, f_cash_session_id int not null, f_department char(1) not null, f_counter int default 0, UNIQUE KEY `idx_date_dept` (`f_cash_session_id`, `f_department`));
    create table o_goods_process (f_id char(36) primary key collate latin1_general_ci, f_header char(36) collate latin1_general_ci, f_status int, f_daily_number char(8), f_data json, 
    index idx_goods_process_status (f_status),  index idx_goods_process_header (f_header));

EOD;

$v = 221;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
   ALTER TABLE `c_goods_multiscancode` ADD CONSTRAINT `fk_multi_goods` FOREIGN KEY (`f_goods`) REFERENCES `c_goods` (`f_id`) ON UPDATE NO ACTION ON DELETE NO ACTION;
   create table s_salary (f_id integer primary key auto_increment, f_date date, f_staff int, f_position int, f_amount_credit decimal(14,2), f_amount_debit decimal(14,2));
   alter table b_clients_debts add column f_credit decimal(24,2) not null default '0.00' after f_amount, add column f_debit decimal(24,2) not null default '0.00' after f_credit;
   alter table cash_operations add column f_cashbox_id int after f_id;
   create table cash_payment_types (f_id int primary key);
   insert into cash_payment_types (f_id) values (1),(2),(3),(4),(7);
   insert into l_dictionary (f_dict, f_dict_id, f_lang, f_value) values
   ('cash_payment_types', 1, 'hy', 'Կանխիկ'), 
   ('cash_payment_types', 2, 'hy', 'Քարտ'),
   ('cash_payment_types', 3, 'hy', 'Փոխանցում'),
   ('cash_payment_types', 4, 'hy', 'Իդրամ'),
   ('cash_payment_types', 7, 'hy', 'ԹելՍել');
   create table cash_debts (f_id integer primary key auto_increment, f_date date, f_partner int, f_doc_type int, f_doc_uuid char(36) collate latin1_general_ci, f_credit decimal(14,2), f_debit decimal(14,2), f_currency_id int);

   insert into c_goods_type (f_id) values (1), (2), (3), (4), (5), (6);
    insert into l_dictionary (f_dict, f_dict_id, f_lang, f_value) values
   ('c_goods_type', 1, 'hy', 'Ապրանք'), 
   ('c_goods_type', 2, 'hy', 'Ուտեստ'),
   ('c_goods_type', 3, 'hy', 'Ծառայություն'),
   ('c_goods_type', 4, 'hy', 'Մոդիֆիկատոր'),
   ('c_goods_type', 5, 'hy', 'Փաթեթ');
   alter table cash_operations add column f_currency_id int default '1', add column f_comment varchar(255);

   ALTER TABLE `cash_operations` 
    DROP COLUMN `f_amount`,
    ADD COLUMN `f_debit` DECIMAL(12,2) NOT NULL DEFAULT '0.00',
    ADD COLUMN `f_credit` DECIMAL(12,2) NOT NULL DEFAULT '0.00';
EOD;

$v = 222;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    ALTER TABLE `o_goods` CHANGE COLUMN `f_parent` `f_parent` CHAR(36) NULL DEFAULT NULL COLLATE 'latin1_general_ci' AFTER `f_type`;
    ALTER TABLE `s_salary` ADD COLUMN `f_type` INT NULL AFTER `f_id`;
    CREATE TABLE `s_attendance` (
    `f_id` INT(11) NOT NULL AUTO_INCREMENT,
    `f_date` DATE NOT NULL,
    `f_worker` INT(11) NOT NULL,
    `f_position` INT(11) NOT NULL,
    `f_in` DATETIME NOT NULL,
    `f_out` DATETIME NULL DEFAULT NULL,
    `f_break_minutes` INT(11) NOT NULL DEFAULT '0', -- Сумма всех перерывов
    `f_state` TINYINT(1) NOT NULL DEFAULT '0',
    `f_comment` VARCHAR(500) NULL DEFAULT NULL,
    PRIMARY KEY (`f_id`),
    INDEX `idx_worker_date` (`f_worker`, `f_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
EOD;

$v = 223;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    alter table o_service_values add column f_comment varchar(64);
    alter table s_salary add column f_fixed decimal(14,2) after f_position, add column f_calculated decimal(14,2) after f_fixed, add column f_bonus decimal(14,2) after f_calculated;
EOD;

$v = 224;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    alter table s_user_group add column f_data json, drop column f_starttime, drop column f_duration;
    CREATE table cash_operations_types (f_id integer primary key auto_increment);
    ALTER TABLE cash_operations_types ADD COLUMN f_comment VARCHAR(32);
EOD;

$v = 225;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    INSERT INTO cash_operations_types (f_id, f_comment) VALUES
    (1, 'Sales Revenue'),
    (2, 'Total Expenses'),
    (3, 'Purchasing Costs'),
    (4, 'Salaries and Wages'),
    (5, 'Debt Recovery'),
    (6, 'Debt Repayment'),
    (7, 'Utilities'),
    (8, 'Cash Shortage'),
    (9, 'Cash Overage')
    ON DUPLICATE KEY UPDATE f_comment = VALUES(f_comment);
    UPDATE cash_operations SET f_operation_type = 5 WHERE f_operation_type = 101;
    UPDATE cash_operations SET f_operation_type = 2 WHERE f_operation_type = 102;
EOD;

$v = 226;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
INSERT INTO `l_dictionary` (`f_dict`, `f_dict_id`, `f_lang`, `f_value`) VALUES ('c_goods_type', 6, 'hy', 'Փաթեթի անդամ');
EOD;

$v = 227;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    INSERT INTO cash_operations_types (f_id, f_comment) VALUES
    (10, 'Delivery Fee')
    ON DUPLICATE KEY UPDATE f_comment = VALUES(f_comment);
EOD;

$v = 228;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    INSERT INTO cash_operations_types (f_id, f_comment) VALUES
    (11, 'Transfer Out'),
    (12, 'Transfer In')
    ON DUPLICATE KEY UPDATE f_comment = VALUES(f_comment);
EOD;

$v = 229;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    UPDATE cash_operations
    SET f_credit = f_debit, f_debit = 0
    WHERE (f_order_id IS NULL OR TRIM(f_order_id) = '')
      AND f_operation_type IN (2, 6, 7, 8)
      AND f_debit > 0
      AND f_credit <= 0;
EOD;

$v = 230;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    CREATE TABLE s_user_fingerprint (
  f_user      INT PRIMARY KEY,
  f_template  MEDIUMBLOB NOT NULL,
  f_size      INT NOT NULL,
  f_updated   DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (f_user) REFERENCES s_user(f_id)
);
EOD;

$v = 231;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    create table b_discount_cards (f_id integer primary key auto_increment, f_code varchar(64), f_client int, f_value float, f_mode int, f_datestart date, f_dateend date, f_number varchar(16), f_active int default 1, index idx_discount_cards_code (f_code));
    create table b_accumulate_cards (f_id integer primary key auto_increment, f_code varchar(64), f_client int, f_value float, f_datestart date, f_dateend date, f_number varchar(16), f_active int default 1, index idx_accumulate_cards_code (f_code));
    create table b_discount_ops (f_id char(36) primary key collate latin1_general_ci, f_order_id char(36) collate latin1_general_ci, f_card_id int null, f_partner_id int null, f_type int, f_factor float, f_amount decimal(14,2), f_date datetime default current_timestamp, f_comment varchar(255), index idx_discount_ops_order (f_order_id), index idx_discount_ops_card (f_card_id));
    create table b_gift_card_ops (f_id char(36) primary key collate latin1_general_ci, f_card_id int, f_order_id char(36) collate latin1_general_ci null, f_amount decimal(14,2), f_op_type varchar(16), f_date datetime default current_timestamp, f_comment varchar(255), index idx_gift_card_ops_card (f_card_id), index idx_gift_card_ops_order (f_order_id));
    create table b_accumulate_ops (f_id char(36) primary key collate latin1_general_ci, f_card_id int, f_order_id char(36) collate latin1_general_ci null, f_amount decimal(14,2), f_op_type varchar(16), f_percent float, f_date datetime default current_timestamp, f_comment varchar(255), index idx_accumulate_ops_card (f_card_id), index idx_accumulate_ops_order (f_order_id));
    insert into b_discount_cards (f_id, f_code, f_client, f_value, f_mode, f_datestart, f_dateend, f_number, f_active) select f_id, f_code, f_client, f_value, f_mode, f_datestart, f_dateend, f_number, f_active from b_cards_discount where coalesce(f_mode, 0) <> 4;
    insert into b_accumulate_cards (f_id, f_code, f_client, f_value, f_datestart, f_dateend, f_number, f_active) select f_id, f_code, f_client, f_value, f_datestart, f_dateend, f_number, f_active from b_cards_discount where f_mode = 4;
    insert into b_gift_card_ops (f_id, f_card_id, f_order_id, f_amount, f_op_type, f_date, f_comment) select uuid(), b.f_id, null, coalesce(bh.f_sum, 0), 'migrate', current_timestamp, 'opening balance' from b_gift_card b inner join (select f_card, sum(f_amount) as f_sum from b_gift_card_history group by f_card) bh on bh.f_card = b.f_id where coalesce(bh.f_sum, 0) <> 0;
    insert into b_accumulate_ops (f_id, f_card_id, f_order_id, f_amount, f_op_type, f_percent, f_date, f_comment) select uuid(), c.f_id, null, coalesce(bh.f_sum, 0), 'migrate', c.f_value, current_timestamp, 'opening balance' from b_accumulate_cards c inner join (select f_card, sum(f_amount) as f_sum from b_gift_card_history group by f_card) bh on bh.f_card = c.f_id where coalesce(bh.f_sum, 0) <> 0;
EOD;

$v = 232;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    insert ignore into c_partners_category (f_id, f_name) values (1, 'General'), (2, 'Buyer'), (3, 'Supplier');
    insert ignore into c_partners_group (f_id, f_name) values (1, 'Main'), (2, 'Retail'), (3, 'Shop');
    insert ignore into l_dictionary (f_dict, f_dict_id, f_lang, f_value) values
        ('c_partners_category', 1, 'hy', 'Ընդհանուր'),
        ('c_partners_category', 2, 'hy', 'Գնորդ'),
        ('c_partners_category', 3, 'hy', 'Մատակարար');
EOD;

$v = 233;
#dont forget update store2_input.sql
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
   create table sys_data (f_id int primary key auto_increment, f_type int, f_data json,KEY idx_sys_data_type (f_type));
   alter table store_document change column f_user_id f_user_id char(16);
   ALTER TABLE store_calc_queue
  ADD INDEX calc_idx_row_sale (f_row_sale_id);
EOD;

$v = 234;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
   ALTER TABLE store_calc_queue ADD INDEX calc_idx_row_sale (f_row_sale_id);
EOD;

$v = 235;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    ALTER TABLE o_tax_log ADD COLUMN f_fiscal_machine_id INT NULL;
EOD;

$v = 236;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
INSERT INTO `l_dictionary` (`f_dict`, `f_dict_id`, `f_lang`, `f_value`) VALUES
('workstations_type', 1, 'ru', 'Ресторан'),
('workstations_type', 2, 'ru', 'Фастфуд'),
('workstations_type', 3, 'ru', 'Менеджер'),
('workstations_type', 4, 'ru', 'Магазин'),
('workstations_type', 5, 'ru', 'Общий'),
('workstations_type', 6, 'ru', 'Автомойка'),

('store_types', 1, 'ru', 'Приход на склад'),
('store_types', 2, 'ru', 'Расход со склада'),
('store_types', 3, 'ru', 'Перемещение'),
('store_types', 4, 'ru', 'Комплектация'),
('store_types', 5, 'ru', 'Разукомплектация'),

('store_statuses', 0, 'ru', 'Черновик'),
('store_statuses', 1, 'ru', 'Проведён'),

('c_partners_state', 1, 'ru', 'Действующий'),
('c_partners_state', 2, 'ru', 'Недействующий'),

('c_partners_category', 1, 'ru', 'Общий'),
('c_partners_category', 2, 'ru', 'Покупатель'),
('c_partners_category', 3, 'ru', 'Поставщик'),

('c_goods_type', 1, 'ru', 'Товар'),
('c_goods_type', 2, 'ru', 'Блюдо'),
('c_goods_type', 3, 'ru', 'Услуга'),
('c_goods_type', 4, 'ru', 'Модификатор'),
('c_goods_type', 5, 'ru', 'Пакет'),
('c_goods_type', 6, 'ru', 'Член пакета'),

('cash_payment_types', 1, 'ru', 'Наличные'),
('cash_payment_types', 2, 'ru', 'Карта'),
('cash_payment_types', 3, 'ru', 'Перевод'),
('cash_payment_types', 4, 'ru', 'Идрам'),
('cash_payment_types', 7, 'ru', 'ТелСелл'),

('cash_operations_types', 1, 'ru', 'Приход от продаж'),
('cash_operations_types', 2, 'ru', 'Общие расходы'),
('cash_operations_types', 3, 'ru', 'Закупки'),
('cash_operations_types', 4, 'ru', 'Зарплата'),
('cash_operations_types', 5, 'ru', 'Погашение долга'),
('cash_operations_types', 6, 'ru', 'Погашение долга клиента'),
('cash_operations_types', 7, 'ru', 'Коммунальные'),
('cash_operations_types', 8, 'ru', 'Недостача'),
('cash_operations_types', 9, 'ru', 'Излишек'),
('cash_operations_types', 10, 'ru', 'Доставка'),
('cash_operations_types', 11, 'ru', 'Расход, перемещение'),
('cash_operations_types', 12, 'ru', 'Приход, перемещение');
EOD;


$v = 237;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
create table if not exists c_goods_country(f_id integer primary key);

EOD;

$v = 238;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';

create table if not exists ararix_restaurants (
    f_id int primary key auto_increment,
    f_name varchar(128) not null,
    f_score int not null default 0,
    f_location point null,
    f_image_url varchar(255) null,
    f_logo_url varchar(255) null,
    f_category varchar(128) null,
    f_eta_min int not null default 55,
    f_db varchar(64) null
);

create table if not exists ararix_goods_groups (
    f_id int primary key auto_increment,
    f_name varchar(128) not null,
    f_image_url varchar(255) null,
    f_sort int not null default 0
);

create table if not exists ararix_goods_country (
    f_id int primary key auto_increment,
    f_name varchar(128) not null,
    f_sort int not null default 0
);

insert ignore into ararix_goods_groups (f_id, f_name, f_sort) values
(1, 'Burger', 1),
(2, 'Pizza', 2);

insert ignore into ararix_goods_country (f_id, f_name, f_sort) values
(1, 'Asian', 1),
(2, 'Caucasus', 2),
(3, 'Europian', 3),
(4, 'Mexican', 4),
(5, 'Japan', 5);

insert into ararix_restaurants (f_name, f_score, f_location, f_category)
select 'McDonald''s', 100, ST_GeomFromText('POINT(44.5121 40.1872)'), 'Fast food'
from dual where not exists (select 1 from ararix_restaurants where f_name = 'McDonald''s');

insert into ararix_restaurants (f_name, f_score, f_location, f_category)
select 'KFC', 90, ST_GeomFromText('POINT(44.5140 40.1850)'), 'Fast food'
from dual where not exists (select 1 from ararix_restaurants where f_name = 'KFC');

insert into ararix_restaurants (f_name, f_score, f_location, f_category)
select 'Pizza Lab', 95, ST_GeomFromText('POINT(44.5100 40.1890)'), 'Pizzeria / Mexican'
from dual where not exists (select 1 from ararix_restaurants where f_name = 'Pizza Lab');

EOD;

$v = 239;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
alter table cash_debts add column if not exists f_comment varchar(255) not null default '';

EOD;

$v = 240;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
alter table ararix_restaurants add column if not exists f_image_url varchar(255) null;
alter table ararix_restaurants add column if not exists f_logo_url varchar(255) null;
alter table ararix_restaurants add column if not exists f_category varchar(128) null;
alter table ararix_restaurants add column if not exists f_eta_min int not null default 55;
alter table ararix_restaurants add column if not exists f_db varchar(64) null;

EOD;

$v = 241;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
CREATE TABLE IF NOT EXISTS ararix_restaurant_nationality (
    f_id INT PRIMARY KEY AUTO_INCREMENT,
    f_name VARCHAR(128) NOT NULL,
    f_sort INT NOT NULL DEFAULT 0
);
INSERT IGNORE INTO ararix_restaurant_nationality (f_id, f_name, f_sort) VALUES
    (1, 'Չինական', 1),
    (2, 'Ճապոնական', 2),
    (3, 'Հնդկական', 3),
    (4, 'Եվրոպական', 4),
    (5, 'Իտալական', 5),
    (6, 'Հայկական', 6),
    (7, 'Վրացական', 7),
    (8, 'Լիբանանյան', 8),
    (9, 'Արաբական', 9),
    (10, 'Թուրքական', 10),
    (11, 'Պարսկական', 11),
    (12, 'Միջերկրածովյան', 12),
    (13, 'Ամերիկյան', 13),
    (14, 'Մեքսիկական', 14);
ALTER TABLE ararix_restaurants ADD COLUMN IF NOT EXISTS f_nationality_id INT NULL;
CREATE INDEX IF NOT EXISTS idx_ararix_restaurants_nationality ON ararix_restaurants (f_nationality_id);

CREATE TABLE IF NOT EXISTS ararix_restaurant_groups (
    f_restaurant_id INT NOT NULL,
    f_group_id INT NOT NULL,
    f_sort INT NOT NULL DEFAULT 0,
    PRIMARY KEY (f_restaurant_id, f_group_id),
    INDEX idx_ararix_rg_group (f_group_id)
);

CREATE TABLE IF NOT EXISTS ararix_menu (
    f_id INT PRIMARY KEY AUTO_INCREMENT,
    f_restaurant_id INT NOT NULL,
    f_group_id INT NOT NULL,
    f_name VARCHAR(128) NOT NULL,
    f_description TEXT NULL,
    f_price DECIMAL(12,2) NOT NULL DEFAULT 0,
    f_image_url VARCHAR(255) NULL,
    f_state TINYINT NOT NULL DEFAULT 1,
    f_sort INT NOT NULL DEFAULT 0,
    f_source_goods_id INT NULL,
    f_source_db VARCHAR(64) NULL,
    f_data JSON NULL,
    INDEX idx_ararix_menu_rest_state (f_restaurant_id, f_state),
    INDEX idx_ararix_menu_group (f_group_id)
);

CREATE TABLE IF NOT EXISTS ararix_goods_groups (
    f_id INT PRIMARY KEY AUTO_INCREMENT,
    f_name VARCHAR(128) NOT NULL,
    f_image_url VARCHAR(255) NULL,
    f_sort INT NOT NULL DEFAULT 0
);
ALTER TABLE ararix_goods_groups ADD COLUMN IF NOT EXISTS f_image_url VARCHAR(255) NULL;
ALTER TABLE ararix_goods_groups ADD COLUMN IF NOT EXISTS f_sort INT NOT NULL DEFAULT 0;

INSERT INTO ararix_goods_groups (f_id, f_name, f_sort) VALUES
    (1, 'Բուրգեր', 1),
    (2, 'Պիցցա', 2),
    (3, 'Սուշի', 3),
    (4, 'Սթեյք', 4),
    (5, 'BBQ', 5),
    (6, 'Ծովամթերք', 6),
    (7, 'Ֆասթֆուդ', 7),
    (8, 'Street Food', 8),
    (9, 'Վեգան', 9),
    (10, 'Վեգետարիանական', 10),
    (11, 'Առողջ սնունդ', 11),
    (12, 'Դեսերտներ / Հացաբուլկեղեն', 12),
    (13, 'Սրճարան / Coffee & Dessert', 13)
ON DUPLICATE KEY UPDATE f_name = VALUES(f_name), f_sort = VALUES(f_sort);

CREATE TABLE IF NOT EXISTS b_discount_ops (
    f_id CHAR(36) PRIMARY KEY COLLATE latin1_general_ci,
    f_order_id CHAR(36) COLLATE latin1_general_ci,
    f_card_id INT NULL,
    f_partner_id INT NULL,
    f_type INT,
    f_factor FLOAT,
    f_amount DECIMAL(14,2),
    f_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    f_comment VARCHAR(255),
    INDEX idx_discount_ops_order (f_order_id),
    INDEX idx_discount_ops_card (f_card_id)
);
CREATE TABLE IF NOT EXISTS b_gift_card_ops (
    f_id CHAR(36) PRIMARY KEY COLLATE latin1_general_ci,
    f_card_id INT,
    f_order_id CHAR(36) COLLATE latin1_general_ci NULL,
    f_amount DECIMAL(14,2),
    f_op_type VARCHAR(16),
    f_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    f_comment VARCHAR(255),
    INDEX idx_gift_card_ops_card (f_card_id),
    INDEX idx_gift_card_ops_order (f_order_id)
);
CREATE TABLE IF NOT EXISTS b_accumulate_ops (
    f_id CHAR(36) PRIMARY KEY COLLATE latin1_general_ci,
    f_card_id INT,
    f_order_id CHAR(36) COLLATE latin1_general_ci NULL,
    f_amount DECIMAL(14,2),
    f_op_type VARCHAR(16),
    f_percent FLOAT,
    f_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    f_comment VARCHAR(255),
    INDEX idx_accumulate_ops_card (f_card_id),
    INDEX idx_accumulate_ops_order (f_order_id)
);

DROP TEMPORARY TABLE IF EXISTS tmp_nat_groups;
CREATE TEMPORARY TABLE tmp_nat_groups (
    f_nationality_id INT NOT NULL,
    f_group_id INT NOT NULL,
    f_sort INT NOT NULL,
    PRIMARY KEY (f_nationality_id, f_group_id)
);
INSERT INTO tmp_nat_groups (f_nationality_id, f_group_id, f_sort) VALUES
(0, 1, 1), (0, 2, 2), (0, 7, 3), (0, 12, 4), (0, 13, 5),
(1, 7, 1), (1, 8, 2), (1, 6, 3), (1, 11, 4), (1, 12, 5),
(2, 3, 1), (2, 6, 2), (2, 11, 3), (2, 12, 4), (2, 13, 5),
(3, 7, 1), (3, 8, 2), (3, 9, 3), (3, 10, 4), (3, 12, 5),
(4, 4, 1), (4, 7, 2), (4, 10, 3), (4, 11, 4), (4, 12, 5), (4, 13, 6),
(5, 2, 1), (5, 7, 2), (5, 10, 3), (5, 12, 4), (5, 13, 5),
(6, 4, 1), (6, 5, 2), (6, 7, 3), (6, 12, 4), (6, 13, 5),
(7, 4, 1), (7, 5, 2), (7, 7, 3), (7, 12, 4), (7, 13, 5),
(8, 8, 1), (8, 10, 2), (8, 11, 3), (8, 12, 4), (8, 13, 5),
(9, 5, 1), (9, 7, 2), (9, 8, 3), (9, 12, 4), (9, 13, 5),
(10, 5, 1), (10, 7, 2), (10, 8, 3), (10, 12, 4), (10, 13, 5),
(11, 4, 1), (11, 7, 2), (11, 10, 3), (11, 12, 4), (11, 13, 5),
(12, 6, 1), (12, 10, 2), (12, 11, 3), (12, 12, 4), (12, 13, 5),
(13, 1, 1), (13, 4, 2), (13, 5, 3), (13, 7, 4), (13, 8, 5),
(14, 1, 1), (14, 5, 2), (14, 7, 3), (14, 8, 4), (14, 12, 5);
INSERT IGNORE INTO ararix_restaurant_groups (f_restaurant_id, f_group_id, f_sort)
SELECT r.f_id, t.f_group_id, t.f_sort
FROM ararix_restaurants r
INNER JOIN tmp_nat_groups t ON t.f_nationality_id = COALESCE(r.f_nationality_id, 0)
WHERE NOT EXISTS (
    SELECT 1 FROM ararix_restaurant_groups rg WHERE rg.f_restaurant_id = r.f_id
);
DROP TEMPORARY TABLE IF EXISTS tmp_dishes;
CREATE TEMPORARY TABLE tmp_dishes (
    f_group_id INT NOT NULL,
    f_idx INT NOT NULL,
    f_name VARCHAR(128) NOT NULL,
    f_price DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (f_group_id, f_idx)
);
INSERT INTO tmp_dishes (f_group_id, f_idx, f_name, f_price) VALUES
(1, 1, 'Classic Burger', 2200),
(1, 2, 'Cheese Burger', 2500),
(1, 3, 'Double Burger', 3200),
(1, 4, 'Bacon Burger', 2900),
(1, 5, 'Chicken Burger', 2400),
(1, 6, 'Veggie Burger', 2300),
(1, 7, 'Smash Burger', 2700),
(2, 1, 'Margherita', 2800),
(2, 2, 'Pepperoni', 3200),
(2, 3, 'Quattro Formaggi', 3500),
(2, 4, 'Capricciosa', 3400),
(2, 5, 'Hawaiian', 3100),
(2, 6, 'Diavola', 3300),
(2, 7, 'Funghi', 3000),
(3, 1, 'Philadelphia Roll', 4200),
(3, 2, 'California Roll', 3800),
(3, 3, 'Salmon Nigiri', 2800),
(3, 4, 'Tuna Roll', 4000),
(3, 5, 'Dragon Roll', 4800),
(3, 6, 'Tempura Roll', 3900),
(3, 7, 'Eel Roll', 4500),
(4, 1, 'Ribeye Steak', 8900),
(4, 2, 'Sirloin Steak', 7500),
(4, 3, 'Filet Mignon', 9800),
(4, 4, 'T-Bone Steak', 9200),
(4, 5, 'Pepper Steak', 8200),
(4, 6, 'BBQ Steak', 8000),
(4, 7, 'Steak Frites', 7800),
(5, 1, 'BBQ Ribs', 6500),
(5, 2, 'Pulled Pork', 4800),
(5, 3, 'Smoked Brisket', 7200),
(5, 4, 'BBQ Chicken', 4200),
(5, 5, 'BBQ Wings', 3500),
(5, 6, 'BBQ Platter', 8500),
(5, 7, 'Sausage Grill', 3900),
(6, 1, 'Grilled Salmon', 6200),
(6, 2, 'Shrimp Pasta', 5400),
(6, 3, 'Fish & Chips', 4200),
(6, 4, 'Seafood Soup', 3800),
(6, 5, 'Calamari', 4100),
(6, 6, 'Lobster Roll', 8900),
(6, 7, 'Mussels Pot', 4700),
(7, 1, 'Combo Meal', 2900),
(7, 2, 'Chicken Nuggets', 2200),
(7, 3, 'Fries Box', 1200),
(7, 4, 'Hot Dog', 1800),
(7, 5, 'Chicken Wrap', 2500),
(7, 6, 'Onion Rings', 1400),
(7, 7, 'Kids Meal', 2000),
(8, 1, 'Shawarma', 2000),
(8, 2, 'Falafel Wrap', 1800),
(8, 3, 'Street Tacos', 2400),
(8, 4, 'Bao Bun', 2200),
(8, 5, 'Corn Dog', 1500),
(8, 6, 'Loaded Fries', 1900),
(8, 7, 'Flatbread', 2100),
(9, 1, 'Buddha Bowl', 3200),
(9, 2, 'Vegan Burger', 2800),
(9, 3, 'Tofu Stir Fry', 3000),
(9, 4, 'Vegan Pasta', 3100),
(9, 5, 'Chickpea Salad', 2600),
(9, 6, 'Avocado Toast', 2400),
(9, 7, 'Vegan Curry', 2900),
(10, 1, 'Caprese', 2800),
(10, 2, 'Veggie Pizza', 3000),
(10, 3, 'Mushroom Risotto', 3500),
(10, 4, 'Greek Salad', 2500),
(10, 5, 'Eggplant Bake', 2900),
(10, 6, 'Cheese Platter', 4200),
(10, 7, 'Veggie Wrap', 2300),
(11, 1, 'Quinoa Bowl', 3200),
(11, 2, 'Grilled Chicken Salad', 3400),
(11, 3, 'Poke Bowl', 4500),
(11, 4, 'Detox Smoothie Bowl', 2800),
(11, 5, 'Turkey Wrap', 2700),
(11, 6, 'Steamed Fish', 4800),
(11, 7, 'Green Salad', 2200),
(12, 1, 'Cheesecake', 2200),
(12, 2, 'Brownie', 1800),
(12, 3, 'Napoleon', 2000),
(12, 4, 'Baklava', 1600),
(12, 5, 'Tiramisu', 2400),
(12, 6, 'Fruit Tart', 2100),
(12, 7, 'Croissant', 1200),
(13, 1, 'Cappuccino', 1200),
(13, 2, 'Latte', 1300),
(13, 3, 'Americano', 900),
(13, 4, 'Espresso', 700),
(13, 5, 'Hot Chocolate', 1400),
(13, 6, 'Iced Coffee', 1500),
(13, 7, 'Tea Set', 1100);
INSERT INTO ararix_menu
    (f_restaurant_id, f_group_id, f_name, f_description, f_price, f_state, f_sort)
SELECT
    rg.f_restaurant_id,
    rg.f_group_id,
    d.f_name,
    '',
    d.f_price + ((rg.f_restaurant_id * 17 + rg.f_group_id * 13 + d.f_idx * 50) % 400),
    1,
    d.f_idx
FROM ararix_restaurant_groups rg
INNER JOIN tmp_dishes d ON d.f_group_id = rg.f_group_id
WHERE d.f_idx <= (3 + ((rg.f_restaurant_id + rg.f_group_id) % 5))
  AND NOT EXISTS (
      SELECT 1
      FROM ararix_menu m
      WHERE m.f_restaurant_id = rg.f_restaurant_id
        AND m.f_group_id = rg.f_group_id
  );
DROP TEMPORARY TABLE IF EXISTS tmp_dishes;
DROP TEMPORARY TABLE IF EXISTS tmp_nat_groups;

EOD;

$v = 242;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
CREATE TABLE IF NOT EXISTS s_languages (
    f_id INT PRIMARY KEY AUTO_INCREMENT,
    f_code VARCHAR(8) NOT NULL,
    f_name VARCHAR(64) NOT NULL,
    f_enabled TINYINT NOT NULL DEFAULT 1,
    f_sort INT NOT NULL DEFAULT 0,
    UNIQUE KEY uq_s_languages_code (f_code)
);
INSERT INTO s_languages (f_code, f_name, f_enabled, f_sort) VALUES
    ('hy', 'Հայերեն', 1, 1),
    ('ru', 'Русский', 1, 2),
    ('en', 'English', 1, 3)
ON DUPLICATE KEY UPDATE f_name = VALUES(f_name), f_enabled = VALUES(f_enabled), f_sort = VALUES(f_sort);

CREATE TABLE IF NOT EXISTS c_goods_tr (
    f_goods_id INT NOT NULL,
    f_lang VARCHAR(8) NOT NULL,
    f_name VARCHAR(255) NOT NULL,
    f_description TEXT NULL,
    PRIMARY KEY (f_goods_id, f_lang),
    KEY idx_c_goods_tr_lang (f_lang)
);
CREATE TABLE IF NOT EXISTS c_groups_tr (
    f_group_id INT NOT NULL,
    f_lang VARCHAR(8) NOT NULL,
    f_name VARCHAR(255) NOT NULL,
    PRIMARY KEY (f_group_id, f_lang),
    KEY idx_c_groups_tr_lang (f_lang)
);
CREATE TABLE IF NOT EXISTS c_menu_names_tr (
    f_menu_id INT NOT NULL,
    f_lang VARCHAR(8) NOT NULL,
    f_name VARCHAR(255) NOT NULL,
    PRIMARY KEY (f_menu_id, f_lang),
    KEY idx_c_menu_names_tr_lang (f_lang)
);

CREATE TABLE IF NOT EXISTS ararix_goods_groups_tr (
    f_group_id INT NOT NULL,
    f_lang VARCHAR(8) NOT NULL,
    f_name VARCHAR(255) NOT NULL,
    PRIMARY KEY (f_group_id, f_lang),
    KEY idx_ararix_goods_groups_tr_lang (f_lang)
);
CREATE TABLE IF NOT EXISTS ararix_menu_tr (
    f_menu_id INT NOT NULL,
    f_lang VARCHAR(8) NOT NULL,
    f_name VARCHAR(255) NOT NULL,
    f_description TEXT NULL,
    PRIMARY KEY (f_menu_id, f_lang),
    KEY idx_ararix_menu_tr_lang (f_lang)
);

EOD;

$v = 243;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    create index if not exists idx_stock_doc on store_stock (f_doc);
    create index if not exists idx_stock_item_date on store_stock (f_store_id, f_item_id, f_batch_date);
    create index if not exists idx_moves_doc on store_moves (f_doc);
    create index if not exists idx_moves_doc_batch on store_moves (f_doc, f_batch_id);
    create index if not exists idx_cash_ops_order on cash_operations (f_order_id);
    create index if not exists idx_cash_debts_doc on cash_debts (f_doc_uuid);
    create index if not exists idx_clients_debts_storedoc on b_clients_debts (f_storedoc);
    create index if not exists idx_clients_debts_order on b_clients_debts (f_order);
EOD;

$v = 244;
$sql[$v] = <<<EOD
    update s_app set f_version = '$v' where lower(f_app)='db';
    UPDATE o_goods SET f_emarks = NULL WHERE f_emarks IS NOT NULL AND TRIM(f_emarks) = '';
    UPDATE o_goods a
        INNER JOIN (
            SELECT f_emarks, MIN(f_id) AS keep_id
            FROM o_goods
            WHERE f_emarks IS NOT NULL AND TRIM(f_emarks) <> ''
            GROUP BY f_emarks
            HAVING COUNT(*) > 1
        ) d ON a.f_emarks = d.f_emarks AND a.f_id <> d.keep_id
    SET a.f_emarks = NULL;
    ALTER TABLE o_goods MODIFY COLUMN f_emarks VARCHAR(255) NULL DEFAULT NULL;
    CREATE UNIQUE INDEX IF NOT EXISTS uq_o_goods_emarks ON o_goods (f_emarks);
    CREATE TABLE IF NOT EXISTS ararix_clients (
        f_id INT PRIMARY KEY AUTO_INCREMENT,
        f_country_code VARCHAR(8) NOT NULL DEFAULT '+374',
        f_phone VARCHAR(32) NOT NULL,
        f_name VARCHAR(128) NULL,
        f_email VARCHAR(128) NULL,
        f_password_hash VARCHAR(255) NULL,
        f_locale VARCHAR(8) NOT NULL DEFAULT 'en',
        f_status INT NOT NULL DEFAULT 1,
        f_avatar_url VARCHAR(255) NULL,
        f_created DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        f_updated DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        UNIQUE KEY uq_ararix_clients_phone (f_country_code, f_phone)
    ) ENGINE=InnoDB;
    CREATE TABLE IF NOT EXISTS ararix_client_addresses (
        f_id INT PRIMARY KEY AUTO_INCREMENT,
        f_client_id INT NOT NULL,
        f_label VARCHAR(128) NOT NULL DEFAULT '',
        f_street VARCHAR(255) NOT NULL DEFAULT '',
        f_lat DOUBLE NOT NULL,
        f_lng DOUBLE NOT NULL,
        f_entrance_lat DOUBLE NULL,
        f_entrance_lng DOUBLE NULL,
        f_building_type VARCHAR(32) NOT NULL DEFAULT 'house',
        f_floor VARCHAR(32) NULL,
        f_door VARCHAR(32) NULL,
        f_comment VARCHAR(512) NULL,
        f_is_active TINYINT NOT NULL DEFAULT 0,
        f_created DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        f_updated DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        KEY idx_ararix_addr_client (f_client_id),
        KEY idx_ararix_addr_active (f_client_id, f_is_active)
    ) ENGINE=InnoDB;
    
EOD;

$v = 245;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
ALTER TABLE fiscal_machine ADD COLUMN IF NOT EXISTS f_idram_ext_pos INT NOT NULL DEFAULT 0;
EOD;

$v = 246;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
ALTER TABLE fiscal_machine ADD COLUMN IF NOT EXISTS f_simple_fiscal TINYINT NOT NULL DEFAULT 0;
ALTER TABLE cash_operations ADD COLUMN IF NOT EXISTS f_affects_float TINYINT NOT NULL DEFAULT 0;
UPDATE cash_operations SET f_affects_float = 1 WHERE f_payment_type_id = 1;
ALTER TABLE o_header ADD COLUMN IF NOT EXISTS f_public_token CHAR(48) NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_o_header_public_token ON o_header (f_public_token);
EOD;

$v = 247;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
ALTER TABLE cash_box ADD COLUMN IF NOT EXISTS f_currency_id INT NOT NULL DEFAULT 1;
ALTER TABLE ararix_restaurants ADD COLUMN IF NOT EXISTS f_image_url VARCHAR(255) NULL;
ALTER TABLE ararix_restaurants ADD COLUMN IF NOT EXISTS f_logo_url VARCHAR(255) NULL;
ALTER TABLE ararix_restaurants ADD COLUMN IF NOT EXISTS f_category VARCHAR(128) NULL;
ALTER TABLE ararix_restaurants ADD COLUMN IF NOT EXISTS f_eta_min INT NOT NULL DEFAULT 55;
ALTER TABLE ararix_restaurants ADD COLUMN IF NOT EXISTS f_db VARCHAR(64) NULL;
ALTER TABLE ararix_goods_groups ADD COLUMN IF NOT EXISTS f_image_url VARCHAR(255) NULL;
ALTER TABLE ararix_goods_groups ADD COLUMN IF NOT EXISTS f_sort INT NOT NULL DEFAULT 0;
ALTER TABLE fiscal_machine ADD COLUMN IF NOT EXISTS f_auto_fiscal TINYINT NOT NULL DEFAULT 0;
EOD;

$v = 248;
$sql[$v] = <<<EOD
ALTER TABLE fiscal_machine ADD COLUMN IF NOT EXISTS f_auto_fiscal TINYINT NOT NULL DEFAULT 0;
EOD;

$v = 249;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
CREATE TABLE IF NOT EXISTS external_api_key (
    f_id INT PRIMARY KEY AUTO_INCREMENT,
    f_partner VARCHAR(64) NOT NULL,
    f_token_hash CHAR(64) NOT NULL,
    f_enabled TINYINT NOT NULL DEFAULT 1,
    f_created DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_external_api_partner (f_partner)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS order_tracking_poll (
    f_token CHAR(48) NOT NULL PRIMARY KEY,
    f_last_poll DATETIME NOT NULL
) ENGINE=InnoDB;
ALTER TABLE cash_session ADD COLUMN IF NOT EXISTS f_cash_counted TINYINT NOT NULL DEFAULT 0;
UPDATE cash_session cs
SET f_cash_counted = 1
WHERE f_state = 2
  AND f_cash_counted = 0
  AND (
    ABS(COALESCE(cs.f_amount_difference, 0)) > 0.009
    OR EXISTS (
      SELECT 1 FROM cash_operations op
      WHERE op.f_session_id = cs.f_id
        AND op.f_operation_type IN (8, 9)
    )
  );
EOD;



$v = 250;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
ALTER TABLE s_salary ADD COLUMN IF NOT EXISTS f_fine DECIMAL(14,2) NOT NULL DEFAULT 0 AFTER f_bonus;
ALTER TABLE cash_session ADD COLUMN IF NOT EXISTS f_open_counted TINYINT NOT NULL DEFAULT 0;
ALTER TABLE cash_payment_types ADD COLUMN IF NOT EXISTS f_name VARCHAR(64) NULL;
INSERT IGNORE INTO cash_payment_types (f_id) VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11);
INSERT INTO l_dictionary (f_dict, f_dict_id, f_lang, f_value) VALUES
    ('cash_payment_types', 10, 'hy', 'Փոխանցում 2'),
    ('cash_payment_types', 11, 'hy', 'Փոխանցում 3'),
    ('cash_payment_types', 10, 'ru', 'Перевод 2'),
    ('cash_payment_types', 11, 'ru', 'Перевод 3')
    ON DUPLICATE KEY UPDATE f_value = VALUES(f_value);
INSERT INTO cash_operations_types (f_id, f_comment) VALUES (13, 'Cash Collection')
    ON DUPLICATE KEY UPDATE f_comment = VALUES(f_comment);
INSERT INTO l_dictionary (f_dict, f_dict_id, f_lang, f_value) VALUES
    ('cash_operations_types', 13, 'hy', 'Ինկասացիա'),
    ('cash_operations_types', 13, 'ru', 'Инкассация')
    ON DUPLICATE KEY UPDATE f_value = VALUES(f_value);
CREATE TABLE IF NOT EXISTS cash_discrepancy (
    f_id INT PRIMARY KEY AUTO_INCREMENT,
    f_date DATETIME NOT NULL,
    f_type TINYINT NOT NULL,
    f_stage TINYINT NOT NULL,
    f_amount DECIMAL(14,2) NOT NULL DEFAULT 0,
    f_currency_id INT NOT NULL DEFAULT 1,
    f_cashbox_id INT NOT NULL DEFAULT 0,
    f_session_id INT NOT NULL DEFAULT 0,
    f_user INT NULL,
    f_user_counted INT NULL,
    f_resolved TINYINT NOT NULL DEFAULT 0,
    f_resolved_user INT NULL,
    f_resolved_date DATETIME NULL,
    f_comment VARCHAR(1024) NULL,
    KEY idx_cash_discrepancy_date (f_date),
    KEY idx_cash_discrepancy_resolved (f_resolved)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS s_salary_payment_doc (
    f_date DATE NOT NULL PRIMARY KEY,
    f_uuid CHAR(36) NOT NULL,
    f_cashbox_id INT NOT NULL DEFAULT 0,
    f_payment_type_id INT NOT NULL DEFAULT 1,
    f_currency_id INT NOT NULL DEFAULT 1,
    f_user INT NULL,
    f_updated DATETIME NULL
) ENGINE=InnoDB;
ALTER TABLE c_goods ADD COLUMN IF NOT EXISTS f_store_doc TINYINT NOT NULL DEFAULT 1;
UPDATE c_goods SET f_store_doc = IF(COALESCE(f_type, 0) = 1, 1, 0);
ALTER TABLE external_api_key ADD COLUMN IF NOT EXISTS f_token VARCHAR(64) NULL;
EOD;

$v = 251;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
ALTER TABLE external_api_key ADD COLUMN IF NOT EXISTS f_table_id INT NOT NULL DEFAULT 0;
ALTER TABLE external_api_key DROP INDEX IF EXISTS uq_external_api_partner;
CREATE UNIQUE INDEX IF NOT EXISTS uq_external_api_partner_table ON external_api_key (f_partner, f_table_id);
CREATE TABLE IF NOT EXISTS guest_order_idempotency (
    f_key_hash CHAR(64) NOT NULL PRIMARY KEY,
    f_order_id CHAR(36) NOT NULL,
    f_table_id INT NOT NULL DEFAULT 0,
    f_api_key_id INT NULL,
    f_created DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY idx_guest_idem_order (f_order_id)
) ENGINE=InnoDB;
ALTER TABLE h_halls ADD COLUMN IF NOT EXISTS f_receipt_footer TEXT NULL;
ALTER TABLE cash_payment_types ADD COLUMN IF NOT EXISTS f_waiter TINYINT NOT NULL DEFAULT 1;
ALTER TABLE cash_payment_types ADD COLUMN IF NOT EXISTS f_require_partner TINYINT NOT NULL DEFAULT 1;
CREATE TABLE IF NOT EXISTS async_job (
    f_id CHAR(36) NOT NULL PRIMARY KEY,
    f_type VARCHAR(32) NOT NULL,
    f_user INT NOT NULL DEFAULT 0,
    f_status TINYINT NOT NULL DEFAULT 0,
    f_params LONGTEXT NULL,
    f_result LONGTEXT NULL,
    f_error TEXT NULL,
    f_created DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    f_started DATETIME NULL,
    f_finished DATETIME NULL,
    KEY idx_async_job_user (f_user, f_created)
) ENGINE=InnoDB;
EOD;

$v = 252;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
CREATE TABLE IF NOT EXISTS c_goods_prop_log (
    f_id INT PRIMARY KEY AUTO_INCREMENT,
    f_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    f_user INT NOT NULL DEFAULT 0,
    f_rolled TINYINT NOT NULL DEFAULT 0,
    f_rolled_date DATETIME NULL,
    f_rolled_user INT NULL,
    f_data JSON NULL,
    KEY idx_goods_prop_log_date (f_date),
    KEY idx_goods_prop_log_rolled (f_rolled)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS guest_order_round (
    f_id CHAR(36) NOT NULL PRIMARY KEY,
    f_header CHAR(36) NOT NULL,
    f_table_id INT NOT NULL DEFAULT 0,
    f_seq INT NOT NULL,
    f_public_token CHAR(48) NOT NULL,
    f_appended TINYINT NOT NULL DEFAULT 0,
    f_created DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_guest_round_token (f_public_token),
    UNIQUE KEY uq_guest_round_header_seq (f_header, f_seq),
    KEY idx_guest_round_header (f_header),
    KEY idx_guest_round_table (f_table_id)
) ENGINE=InnoDB;
ALTER TABLE guest_order_idempotency ADD COLUMN IF NOT EXISTS f_round_id CHAR(36) NULL;
ALTER TABLE cash_payment_types ADD COLUMN IF NOT EXISTS f_show_in_cashbox TINYINT NOT NULL DEFAULT 0;
CREATE TABLE IF NOT EXISTS o_goods_serial (
    f_id INT PRIMARY KEY AUTO_INCREMENT,
    f_header CHAR(36) NOT NULL,
    f_row CHAR(36) NOT NULL,
    f_goods INT NOT NULL,
    f_serial VARCHAR(128) NOT NULL,
    f_date DATE NULL,
    f_partner INT NULL,
    f_returned TINYINT NOT NULL DEFAULT 0,
    KEY idx_goods_serial_header (f_header),
    KEY idx_goods_serial_row (f_row),
    KEY idx_goods_serial_serial (f_serial)
) ENGINE=InnoDB;
ALTER TABLE s_settings_values MODIFY COLUMN f_value TEXT NULL;
ALTER TABLE cash_payment_types ADD COLUMN IF NOT EXISTS f_is_cash TINYINT NOT NULL DEFAULT 0;
ALTER TABLE cash_box ADD COLUMN IF NOT EXISTS f_payment_type_id INT NOT NULL DEFAULT 1;
SET sql_safe_updates = 0;
ALTER TABLE cash_box ADD COLUMN IF NOT EXISTS f_waiter TINYINT NOT NULL DEFAULT 1;
ALTER TABLE cash_box ADD COLUMN IF NOT EXISTS f_require_partner TINYINT NOT NULL DEFAULT 1;
ALTER TABLE cash_box ADD COLUMN IF NOT EXISTS f_show_in_cashbox TINYINT NOT NULL DEFAULT 0;
ALTER TABLE cash_box ADD COLUMN IF NOT EXISTS f_is_cash TINYINT NOT NULL DEFAULT 0;
UPDATE cash_payment_types p
LEFT JOIN cash_payment_types marked ON COALESCE(marked.f_is_cash, 0) <> 0
SET p.f_is_cash = 1
WHERE p.f_id = 1 AND marked.f_id IS NULL;
INSERT INTO cash_box (f_name, f_currency_id, f_payment_type_id)
SELECT COALESCE(NULLIF(TRIM(p.f_name), ''), (
    SELECT d.f_value FROM l_dictionary d
    WHERE d.f_dict = 'cash_payment_types' AND d.f_dict_id = p.f_id AND d.f_lang = 'hy'
    LIMIT 1
), ''), 1, p.f_id
FROM cash_payment_types p
WHERE NOT EXISTS (SELECT 1 FROM cash_box c WHERE c.f_payment_type_id = p.f_id);
UPDATE cash_operations SET f_affects_float = 1 WHERE f_payment_type_id = 1 AND f_affects_float = 0;
UPDATE cash_operations op
INNER JOIN (
    SELECT f_payment_type_id, MIN(f_id) AS f_id
    FROM cash_box
    GROUP BY f_payment_type_id
) dst ON dst.f_payment_type_id = IFNULL(op.f_payment_type_id, 1)
LEFT JOIN cash_box src ON src.f_id = op.f_cashbox_id
SET op.f_cashbox_id = dst.f_id
WHERE src.f_id IS NULL OR IFNULL(src.f_payment_type_id, 1) <> IFNULL(op.f_payment_type_id, 1);
ALTER TABLE cash_operations DROP COLUMN IF EXISTS f_payment_type_id;
UPDATE cash_operations t
INNER JOIN cash_box c ON c.f_id = t.f_cashbox_id
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET t.f_cashbox_id = c.f_payment_type_id
WHERE t.f_cashbox_id > 0 AND t.f_cashbox_id <> c.f_payment_type_id;
UPDATE cash_session t
INNER JOIN cash_box c ON c.f_id = t.f_cashbox_id
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET t.f_cashbox_id = c.f_payment_type_id
WHERE t.f_cashbox_id > 0 AND t.f_cashbox_id <> c.f_payment_type_id;
UPDATE cash_discrepancy t
INNER JOIN cash_box c ON c.f_id = t.f_cashbox_id
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET t.f_cashbox_id = c.f_payment_type_id
WHERE t.f_cashbox_id > 0 AND t.f_cashbox_id <> c.f_payment_type_id;
UPDATE s_salary_payment_doc t
INNER JOIN cash_box c ON c.f_id = t.f_cashbox_id
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET t.f_cashbox_id = c.f_payment_type_id
WHERE t.f_cashbox_id > 0 AND t.f_cashbox_id <> c.f_payment_type_id;
UPDATE o_header t
INNER JOIN cash_box c ON c.f_id = t.f_cashbox_id
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET t.f_cashbox_id = c.f_payment_type_id
WHERE t.f_cashbox_id > 0 AND t.f_cashbox_id <> c.f_payment_type_id;
UPDATE s_salary_payment_doc SET f_payment_type_id = f_cashbox_id WHERE f_cashbox_id > 0;
UPDATE workstations w
INNER JOIN cash_box c ON c.f_id = CAST(JSON_UNQUOTE(JSON_EXTRACT(w.f_config, '$.f_cashbox_id')) AS UNSIGNED)
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET w.f_config = JSON_SET(w.f_config, '$.f_cashbox_id', c.f_payment_type_id)
WHERE JSON_VALID(w.f_config)
  AND CAST(JSON_UNQUOTE(JSON_EXTRACT(w.f_config, '$.f_cashbox_id')) AS UNSIGNED) > 0
  AND CAST(JSON_UNQUOTE(JSON_EXTRACT(w.f_config, '$.f_cashbox_id')) AS UNSIGNED) <> c.f_payment_type_id;
UPDATE o_header h
INNER JOIN cash_box c ON c.f_id = CAST(JSON_UNQUOTE(JSON_EXTRACT(h.f_data, '$.f_cashbox_id')) AS UNSIGNED)
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET h.f_data = JSON_SET(h.f_data, '$.f_cashbox_id', c.f_payment_type_id)
WHERE JSON_VALID(h.f_data)
  AND CAST(JSON_UNQUOTE(JSON_EXTRACT(h.f_data, '$.f_cashbox_id')) AS UNSIGNED) > 0
  AND CAST(JSON_UNQUOTE(JSON_EXTRACT(h.f_data, '$.f_cashbox_id')) AS UNSIGNED) <> c.f_payment_type_id;
UPDATE store_document d
INNER JOIN cash_box c ON c.f_id = CAST(JSON_UNQUOTE(JSON_EXTRACT(d.f_data, '$.cashbox_id')) AS UNSIGNED)
INNER JOIN cash_payment_types p ON p.f_id = c.f_payment_type_id
SET d.f_data = JSON_SET(d.f_data, '$.cashbox_id', c.f_payment_type_id)
WHERE JSON_VALID(d.f_data)
  AND CAST(JSON_UNQUOTE(JSON_EXTRACT(d.f_data, '$.cashbox_id')) AS UNSIGNED) > 0
  AND CAST(JSON_UNQUOTE(JSON_EXTRACT(d.f_data, '$.cashbox_id')) AS UNSIGNED) <> c.f_payment_type_id;
UPDATE cash_session s
INNER JOIN (
    SELECT f_cashbox_id, MAX(f_id) AS keep_id
    FROM cash_session
    WHERE f_state = 1
    GROUP BY f_cashbox_id
    HAVING COUNT(*) > 1
) k ON k.f_cashbox_id = s.f_cashbox_id AND s.f_id <> k.keep_id
SET s.f_state = 2, s.f_date_close = IFNULL(s.f_date_close, NOW())
WHERE s.f_state = 1;
DROP TEMPORARY TABLE IF EXISTS tmp_cash_method;
CREATE TEMPORARY TABLE tmp_cash_method AS
SELECT p.f_id,
       COALESCE(NULLIF(TRIM(p.f_name), ''), (
           SELECT d.f_value FROM l_dictionary d
           WHERE d.f_dict = 'cash_payment_types' AND d.f_dict_id = p.f_id AND d.f_lang = 'hy'
           LIMIT 1
       )) AS f_name,
       COALESCE(p.f_waiter, 1) AS f_waiter,
       COALESCE(p.f_require_partner, 1) AS f_require_partner,
       COALESCE(p.f_show_in_cashbox, 0) AS f_show_in_cashbox,
       COALESCE(p.f_is_cash, 0) AS f_is_cash,
       COALESCE((
           SELECT c.f_currency_id FROM cash_box c
           WHERE c.f_payment_type_id = p.f_id
           ORDER BY c.f_id
           LIMIT 1
       ), 1) AS f_currency_id
FROM cash_payment_types p;
DELETE FROM cash_box WHERE EXISTS (SELECT 1 FROM cash_payment_types);
INSERT INTO cash_box (f_id, f_name, f_currency_id, f_payment_type_id, f_waiter, f_require_partner, f_show_in_cashbox, f_is_cash)
SELECT f_id, COALESCE(f_name, ''), f_currency_id, f_id, f_waiter, f_require_partner,
       IF(f_id = 1, 1, f_show_in_cashbox),
       IF(f_id = 1, 1, f_is_cash)
FROM tmp_cash_method;
DROP TEMPORARY TABLE IF EXISTS tmp_cash_method;
ALTER TABLE cash_box DROP COLUMN IF EXISTS f_payment_type_id;
INSERT IGNORE INTO cash_box (f_id, f_name, f_currency_id, f_waiter, f_require_partner, f_show_in_cashbox, f_is_cash) VALUES
    (1, 'Կանխիկ', 1, 1, 1, 1, 1),
    (2, 'Քարտ', 1, 1, 1, 0, 0),
    (3, 'Փոխանցում', 1, 1, 1, 0, 0),
    (4, 'Իդրամ', 1, 1, 1, 0, 0),
    (5, '', 1, 1, 1, 0, 0),
    (6, '', 1, 1, 1, 0, 0),
    (7, 'ԹելՍել', 1, 1, 1, 0, 0),
    (8, '', 1, 1, 1, 0, 0),
    (9, '', 1, 1, 1, 0, 0),
    (10, 'Փոխանցում 2', 1, 1, 1, 0, 0),
    (11, 'Փոխանցում 3', 1, 1, 1, 0, 0);
UPDATE cash_box SET f_is_cash = 1, f_show_in_cashbox = 1 WHERE f_id = 1;
UPDATE cash_box c
INNER JOIN l_dictionary d ON d.f_dict = 'cash_payment_types' AND d.f_dict_id = c.f_id AND d.f_lang = 'hy'
SET c.f_name = d.f_value
WHERE TRIM(COALESCE(c.f_name, '')) = '';
ALTER TABLE cash_box AUTO_INCREMENT = 12;
DROP TABLE IF EXISTS cash_payment_types;
UPDATE cash_operations op
INNER JOIN store_document sd ON sd.f_id = op.f_order_id AND sd.f_doc_type = 1
SET op.f_datetime = TIMESTAMP(
        DATE(op.f_datetime),
        TIME(COALESCE(
            STR_TO_DATE(JSON_UNQUOTE(JSON_EXTRACT(sd.f_data, '$.create_date')), '%d/%m/%Y %H:%i:%s'),
            STR_TO_DATE(JSON_UNQUOTE(JSON_EXTRACT(sd.f_data, '$.create_date')), '%Y-%m-%d %H:%i:%s'),
            op.f_datetime
        ))
    )
WHERE op.f_operation_type = 3
  AND TIME(op.f_datetime) = '00:00:00'
  AND JSON_EXTRACT(sd.f_data, '$.create_date') IS NOT NULL
  AND JSON_UNQUOTE(JSON_EXTRACT(sd.f_data, '$.create_date')) <> '';
CREATE TABLE IF NOT EXISTS guest_table_signal (
    f_id CHAR(36) NOT NULL PRIMARY KEY,
    f_table_id INT NOT NULL,
    f_header CHAR(36) NOT NULL DEFAULT '',
    f_kind VARCHAR(16) NOT NULL,
    f_state TINYINT NOT NULL DEFAULT 1,
    f_created DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    f_closed DATETIME NULL,
    KEY idx_guest_signal_open (f_table_id, f_state, f_kind)
) ENGINE=InnoDB;
EOD;

$v = 253;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
ALTER TABLE cash_box ADD COLUMN IF NOT EXISTS f_fiscal_tender TINYINT NOT NULL DEFAULT 0;
UPDATE cash_box SET f_fiscal_tender = 1 WHERE f_id = 1;
UPDATE cash_box SET f_fiscal_tender = 2 WHERE f_id = 2;
UPDATE cash_box SET f_fiscal_tender = 4 WHERE f_id = 4;
UPDATE cash_box SET f_fiscal_tender = 7 WHERE f_id = 7;
UPDATE cash_box SET f_fiscal_tender = 9 WHERE f_id = 9;
ALTER TABLE cash_box ADD COLUMN IF NOT EXISTS f_queue INT NOT NULL DEFAULT 0;
EOD;

$v = 254;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
EOD;

$v = 255;
$sql[$v] = <<<EOD
update s_app set f_version = '$v' where lower(f_app)='db';
ALTER TABLE s_user ADD COLUMN IF NOT EXISTS f_login_window TINYINT NOT NULL DEFAULT 0;
UPDATE s_user u
INNER JOIN s_db_access a ON a.f_user = u.f_id AND a.f_permit = 1
SET u.f_login_window = 1
WHERE COALESCE(u.f_login_window, 0) = 0;
CREATE TABLE IF NOT EXISTS store_job_progress (
    f_id CHAR(36) NOT NULL PRIMARY KEY,
    f_stage VARCHAR(16) NOT NULL DEFAULT '',
    f_done INT NOT NULL DEFAULT 0,
    f_total INT NOT NULL DEFAULT 0,
    f_sub_done INT NOT NULL DEFAULT 0,
    f_sub_total INT NOT NULL DEFAULT 0
) ENGINE=MyISAM;
EOD;

$update_verision = intval(stmtall("select * from s_app where lower(f_app)='db'")->fetch_assoc()["f_version"]);
for ($i = $update_verision + 1; $i <= $v; $i++) {
    if (isset($sql[$i])) {
        $sqls = explode(';', $sql[$i]);
        foreach ($sqls as $sss) {
            try {
                stmtall($sss);
                $executedFiles[] = "Update version $i executed successfully.<br>";
            } catch (Exception $e) {
                $errorFiles[] = "Error executing update version $i: " . $e->getMessage() . "<br>";
            }
        }
    } else {
        $skippedFiles[] = "Update version $i skipped, no SQL found.<br>";
    }
}

echo json_encode([
    "status" => "ok",
    "database" => $dbname,
    "database_version_updated" => "$update_verision => $v",
    "skipped_files" => $skippedFiles,
    "executed_files" => $executedFiles,
    "error_files" => $errorFiles,
    "message" => "Updates completed successfully."
]);
