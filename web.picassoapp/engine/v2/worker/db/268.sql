-- 268: закрыт. Новые изменения — в 269.sql.

-- Heal stale o_goods.f_total on closed checks (qty changed while unprinted / no kitchen printers).
-- Formula matches Order::CountAmounts / WaiterDish::total: qty × price × (1 + service − discount).
-- Does NOT touch o_header (f_amounttotal and payment fields stay as paid).
UPDATE o_goods og
INNER JOIN o_header oh ON oh.f_id = og.f_header
LEFT JOIN o_goods pkg ON pkg.f_id = og.f_parent AND pkg.f_header = og.f_header
SET og.f_total = CASE
    WHEN LOWER(COALESCE(JSON_UNQUOTE(JSON_VALUE(og.f_data, '$.f_complimentary')), 'false')) IN ('true', '1')
        THEN 0
    ELSE ROUND(
        og.f_qty * og.f_price * (
            1
            + CASE
                WHEN LOWER(COALESCE(JSON_UNQUOTE(JSON_VALUE(og.f_data, '$.f_count_service')), 'false')) IN ('true', '1')
                THEN CAST(COALESCE(
                    NULLIF(JSON_VALUE(og.f_data, '$.f_service_factor'), ''),
                    NULLIF(JSON_VALUE(oh.f_data, '$.f_service_factor'), ''),
                    '0'
                ) AS DECIMAL(18, 6))
                ELSE 0
              END
            - CASE
                WHEN LOWER(COALESCE(JSON_UNQUOTE(JSON_VALUE(og.f_data, '$.f_count_discount')), 'false')) IN ('true', '1')
                THEN ABS(CAST(COALESCE(
                    NULLIF(JSON_VALUE(og.f_data, '$.f_discount_factor'), ''),
                    NULLIF(JSON_VALUE(oh.f_data, '$.f_discount_factor'), ''),
                    '0'
                ) AS DECIMAL(18, 6)))
                ELSE 0
              END
        ),
        2
    )
END
WHERE oh.f_state = 2
  AND og.f_state = 1
  AND NOT (
      og.f_parent IS NOT NULL
      AND og.f_parent != ''
      AND COALESCE(pkg.f_type, 0) = 5
  );

UPDATE s_app SET f_version = '268' WHERE LOWER(f_app) = 'db';
