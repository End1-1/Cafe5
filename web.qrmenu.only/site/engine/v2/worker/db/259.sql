-- Flint: цена за час на столе (своё значение у каждого стола)
ALTER TABLE h_tables
  ADD COLUMN IF NOT EXISTS f_hourly_price DECIMAL(14, 2) NOT NULL DEFAULT 0 AFTER f_hourly;

-- Фасовка: упаковка (закуп) → базовый товар на складе
CREATE TABLE IF NOT EXISTS c_goods_packaging (
  f_id INT NOT NULL AUTO_INCREMENT,
  f_goods INT NOT NULL COMMENT 'карточка упаковки (приход)',
  f_base INT NOT NULL COMMENT 'базовый товар (склад/калькуляция)',
  f_qty DECIMAL(14,4) NOT NULL COMMENT 'кол-во базы в 1 шт упаковки',
  PRIMARY KEY (f_id),
  UNIQUE KEY uk_goods_packaging_goods (f_goods),
  KEY idx_goods_packaging_base (f_base),
  CONSTRAINT chk_goods_packaging_qty CHECK (f_qty > 0),
  CONSTRAINT chk_goods_packaging_diff CHECK (f_goods <> f_base)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE store_user
  ADD COLUMN IF NOT EXISTS f_pack_item_id INT NULL DEFAULT NULL AFTER f_row,
  ADD COLUMN IF NOT EXISTS f_pack_qty DECIMAL(14,4) NULL DEFAULT NULL AFTER f_pack_item_id;

UPDATE s_app SET f_version = '259' WHERE LOWER(f_app) = 'db';
