<?php
# © 2026 , Kudryashov Vasili

require_once __DIR__ . "/index.php";

class Goods extends Auth
{
    /**
     * Catalog for the public site.
     * Optional params->lu (last update): filter groups/goods changed after this timestamp.
     * Units are always returned in full.
     */
    public function Catalog($params)
    {
        $lu = trim((string)($params->lu ?? ""));

        // Groups with f_online_sale=1, plus any group that already has online goods
        // (so goods.f_group always resolves in groups[]).
        $groupsSql = <<<SQL
            SELECT
                gr.f_id,
                gr.f_name AS f_hy,
                COALESCE(NULLIF(TRIM(tr_ru.f_name), ''), 'To translate') AS f_ru,
                COALESCE(NULLIF(TRIM(tr_en.f_name), ''), 'To translate') AS f_en,
                gr.lu
            FROM c_groups gr
            LEFT JOIN c_groups_tr tr_ru ON tr_ru.f_group_id = gr.f_id AND tr_ru.f_lang = 'ru'
            LEFT JOIN c_groups_tr tr_en ON tr_en.f_group_id = gr.f_id AND tr_en.f_lang = 'en'
            WHERE (
                CAST(COALESCE(JSON_VALUE(gr.f_data, '$.f_online_sale'), '0') AS UNSIGNED) = 1
                OR EXISTS (
                    SELECT 1
                    FROM c_goods g
                    WHERE g.f_group = gr.f_id
                      AND g.f_enabled = 1
                      AND CAST(COALESCE(JSON_VALUE(g.f_data, '$.f_online_sale'), '0') AS UNSIGNED) = 1
                )
            )
        SQL;
        $groupsTypes = "";
        $groupsBinds = [];
        if ($lu !== "") {
            $groupsSql .= " AND gr.lu > ?";
            $groupsTypes = "s";
            $groupsBinds[] = $lu;
        }
        $groupsSql .= " ORDER BY COALESCE(gr.f_order, 9999), gr.f_name";

        $goodsSql = <<<SQL
            SELECT
                g.f_id,
                g.f_group,
                g.f_name AS f_hy,
                COALESCE(NULLIF(TRIM(tr_ru.f_name), ''), 'To translate') AS f_ru,
                COALESCE(NULLIF(TRIM(tr_en.f_name), ''), 'To translate') AS f_en,
                g.f_unit,
                g.f_scancode as f_sku,
                gp.f_price1 AS f_retail,
                gp.f_price1disc AS f_retail_discounted,
                JSON_VALUE(g.f_data, '$.f_big_image_url') AS f_big_image_url,
                JSON_VALUE(g.f_data, '$.f_small_image_url') AS f_small_image_url,
                g.lu
            FROM c_goods g
            LEFT JOIN c_goods_prices gp ON gp.f_goods = g.f_id AND gp.f_currency = 1
            LEFT JOIN c_goods_tr tr_ru ON tr_ru.f_goods_id = g.f_id AND tr_ru.f_lang = 'ru'
            LEFT JOIN c_goods_tr tr_en ON tr_en.f_goods_id = g.f_id AND tr_en.f_lang = 'en'
            WHERE g.f_enabled = 1
              AND CAST(COALESCE(JSON_VALUE(g.f_data, '$.f_online_sale'), '0') AS UNSIGNED) = 1
        SQL;
        $goodsTypes = "";
        $goodsBinds = [];
        if ($lu !== "") {
            $goodsSql .= " AND g.lu > ?";
            $goodsTypes = "s";
            $goodsBinds[] = $lu;
        }
        $goodsSql .= " ORDER BY g.f_name";

        // No c_units_tr yet — ru/en stay as explicit placeholders.
        $unitsSql = <<<SQL
            SELECT
                u.f_id,
                u.f_name AS f_hy,
                'To translate' AS f_ru,
                'To translate' AS f_en
            FROM c_units u
            ORDER BY u.f_name
        SQL;

        $this->result["groups"] = $this->select($groupsSql, $groupsTypes, $groupsBinds)->fetch_all(MYSQLI_ASSOC);
        $this->result["goods"] = $this->select($goodsSql, $goodsTypes, $goodsBinds)->fetch_all(MYSQLI_ASSOC);
        $this->result["units"] = $this->select($unitsSql)->fetch_all(MYSQLI_ASSOC);
        $this->echoResult();
    }
}
