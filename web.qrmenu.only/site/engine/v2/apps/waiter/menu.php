<?php
# © 2025 , Kudryashov Vasili
# Created: 2025-12-28 14:59:24
# Last Modified: 2026-03-14 09:46:32
require_once __DIR__ . "/index.php";
require_once __DIR__ . "/../../worker/locale.php";
require_once __DIR__ . "/../../worker/selfboard-menu.php";

class Menu extends Auth
{
    public function get($params)
    {
        $payload = selfboard_menu_payload($this, $params);
        $this->result["groups"] = $payload["groups"];
        $this->result["parts"] = $payload["parts"];
        $this->result["dishes"] = $payload["dishes"];
        $this->result["locale"] = $payload["locale"];
        $this->echoResult();
    }

    public function GetComments($params)
    {
        $this->result["data"] = $this->select("select f_name from c_goods_comment")->fetch_all(MYSQLI_ASSOC);
        $this->echoResult();
    }

    public function GetRemoveReason($params)
    {
        $this->result["data"] = $this->select("select f_name from o_dish_remove_reason")->fetch_all(MYSQLI_ASSOC);
        $this->echoResult();
    }

    /**
     * Type/Size rows of a package (c_goods_complectation), same idea as the guest menu.
     */
    public function complectation($params)
    {
        $base = (int)($params->dish ?? $params->base ?? 0);
        if ($base <= 0) {
            dieWithCode(Translator::t("Dish is not on the menu"));
        }
        $locale = resolve_menu_locale($params, "hy");
        $sql = <<<SQL
        SELECT
            c.f_goods,
            c.f_price,
            c.f_qty,
            COALESCE(NULLIF(TRIM(tr.f_name), ''), g.f_name) AS f_goods_name,
            g.f_data
        FROM c_goods_complectation c
        INNER JOIN c_goods g ON g.f_id = c.f_goods
        LEFT JOIN c_goods_tr tr ON tr.f_goods_id = g.f_id AND tr.f_lang = ?
        WHERE c.f_base = ?
        ORDER BY c.f_price, g.f_name
        SQL;
        $rows = $this->select($sql, "si", [$locale, $base])->fetch_all(MYSQLI_ASSOC);
        $out = [];
        foreach ($rows as $row) {
            $data = selfboard_decode_goods_data($row["f_data"] ?? null);
            $dyn = is_array($data["f_dynamic_attributes"] ?? null) ? $data["f_dynamic_attributes"] : [];
            $out[] = [
                "goods_id" => (int)$row["f_goods"],
                "name" => (string)$row["f_goods_name"],
                "price" => (float)$row["f_price"],
                "qty" => (float)($row["f_qty"] ?? 1),
                "attr_type" => selfboard_dyn_label($dyn["Type"] ?? null),
                "attr_size" => selfboard_dyn_label($dyn["Size"] ?? null),
                "attr_measurement" => selfboard_dyn_measurement($dyn),
                "attr_type_price" => selfboard_dyn_price($dyn["Type"] ?? null),
                "attr_size_price" => selfboard_dyn_price($dyn["Size"] ?? null),
            ];
        }
        $this->result["rows"] = $out;
        $this->echoResult();
    }

    public function GetMenuNames($params)
    {
        $locale = resolve_menu_locale($params, 'hy');
        $sql = <<<SQL
        SELECT m.f_id,
               COALESCE(NULLIF(TRIM(tr.f_name), ''), m.f_name) AS f_name
        FROM c_menu_names m
        LEFT JOIN c_menu_names_tr tr ON tr.f_menu_id = m.f_id AND tr.f_lang = ?
        WHERE m.f_enabled = 1
        SQL;
        $this->result["names"] = $this->select($sql, "s", [$locale])->fetch_all(MYSQLI_ASSOC);
        $this->echoResult();
    }
}
