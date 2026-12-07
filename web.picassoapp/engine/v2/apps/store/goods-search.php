<?php
# © 2026 , Kudryashov Vasili

require_once __DIR__ . "/index.php";

class GoodsSearch extends Auth
{
    public function get($params)
    {
        $q = trim((string)($params->q ?? ""));
        $storeId = (int)($params->store ?? 0);

        if (mb_strlen($q) < 1) {
            $this->result["rows"] = [];
            $this->echoResult();
            return;
        }

        $like = "%" . $q . "%";

        $storeSelect = "0 AS f_qty";
        $storeJoin = "";
        if ($storeId > 0) {
            $storeSelect = "COALESCE(ss.f_qty, 0) AS f_qty";
            $storeJoin = "LEFT JOIN (
                SELECT f_item_id, SUM(f_qty_left) AS f_qty
                FROM store_stock
                WHERE f_store_id = ?
                GROUP BY f_item_id
            ) ss ON ss.f_item_id = g.f_id";
        }

        $sql = <<<SQL
            SELECT
                g.f_id,
                g.f_name,
                COALESCE(g.f_scancode, '') AS f_barcode,
                g.f_group AS f_group_id,
                COALESCE(gr.f_name, '') AS f_group_name,
                g.f_unit AS f_unit_id,
                COALESCE(u.f_name, '') AS f_unit_name,
                COALESCE(g.f_lastinputprice, 0) AS f_lastinputprice,
                {$storeSelect}
            FROM c_goods g
            LEFT JOIN c_groups gr ON gr.f_id = g.f_group
            LEFT JOIN c_units u ON u.f_id = g.f_unit
            {$storeJoin}
            WHERE g.f_enabled = 1
              AND (g.f_name LIKE ? OR g.f_scancode LIKE ? OR CAST(g.f_id AS CHAR) = ?)
            ORDER BY g.f_name
            LIMIT 80
        SQL;

        if ($storeId > 0) {
            $bindTypes = "isss";
            $bindValues = [$storeId, $like, $like, $q];
        } else {
            $bindTypes = "sss";
            $bindValues = [$like, $like, $q];
        }

        $rows = $this->select($sql, $bindTypes, $bindValues)->fetch_all(MYSQLI_ASSOC);
        $this->result["rows"] = array_map(static function ($r) {
            return [
                "id" => (int)$r["f_id"],
                "name" => (string)$r["f_name"],
                "barcode" => (string)$r["f_barcode"],
                "group_id" => (int)$r["f_group_id"],
                "group_name" => (string)$r["f_group_name"],
                "unit_id" => (int)$r["f_unit_id"],
                "unit_name" => (string)$r["f_unit_name"],
                "last_price" => (float)$r["f_lastinputprice"],
                "qty" => (float)$r["f_qty"],
            ];
        }, $rows ?: []);

        $this->echoResult();
    }
}
