<?php
# © 2026 , Kudryashov Vasili
# Created: 2026-03-11 08:59:14
# Last Modified: 2026-11-27 14:10:00

require_once __DIR__ . "/../../../worker/helper.php";

class StoreMoves
{

    private $db;

    public function __construct($db)
    {
        $this->db = $db;
    }

    public function get($params)
    {
        $filter = $this->normalizeFilter($params->filter ?? []);
        $viewMode = (int)($filter["viewmode"] ?? 1);
        if ($viewMode === 2) {
            return $this->getTAccount($filter);
        }
        return $this->getMoves($filter);
    }

    protected function getMoves(array $filter)
    {
        [$date1, $date2] = $this->periodDates($filter);
        $date_filter = "where cast(sd.f_doc_date as date) BETWEEN  '$date1' AND '$date2' ";

        $bindtypes = "";
        $bindvalues = [];
        $bindtypes .= "s";
        $bindvalues[] = Translator::$locale;

        if (($filter["type_id"] ?? 0) > 0) {
            $bindtypes .= "i";
            $bindvalues[] = $filter["type_id"];
            $date_filter .= " and sd.f_doc_type=? ";
        }

        if (($filter["store_in_id"] ?? 0) > 0) {
            $bindtypes .= "i";
            $bindvalues[] = $filter["store_in_id"];
            $date_filter .= " and sd.f_store_in=? ";
        }

        if (($filter["store_out_id"] ?? 0) > 0) {
            $bindtypes .= "i";
            $bindvalues[] = $filter["store_out_id"];
            $date_filter .= " and sd.f_store_out=? ";
        }

        if (array_key_exists('status_id', $filter)
            && $filter['status_id'] !== ''
            && $filter['status_id'] !== null
            && is_numeric($filter['status_id'])) {
            $bindtypes .= "i";
            $bindvalues[] = (int)$filter['status_id'];
            $date_filter .= " and sd.f_status=? ";
        }

        if (($filter["patner_id"] ?? 0) > 0) {
            $bindtypes .= "i";
            $bindvalues[] = $filter["patner_id"];
            $date_filter .= " and sd.f_partner=? ";
        }

        if (($filter["goods_id"] ?? 0) > 0) {
            $bindtypes .= "i";
            $bindvalues[] = (int)$filter["goods_id"];
            $date_filter .= " and su.f_item_id=? ";
        }

        // Drill-down from T-account: only docs that posted qty_in (1) or qty_out (2) in store_moves.
        $moveSide = (int)($filter["move_side"] ?? 0);
        if ($moveSide === 1 || $moveSide === 2) {
            $qtyCol = $moveSide === 2 ? "sm.f_qty_out" : "sm.f_qty_in";
            $sideSql = " and exists (
                select 1 from store_moves sm
                where sm.f_doc = sd.f_id
                  and sm.f_item_id = su.f_item_id
                  and $qtyCol > 0.0001 ";
            if (($filter["store_id"] ?? 0) > 0) {
                $bindtypes .= "i";
                $bindvalues[] = (int)$filter["store_id"];
                $sideSql .= " and sm.f_store_id=? ";
            }
            $sideSql .= ") ";
            $date_filter .= $sideSql;
        }

        $sql = <<<EOD
        SELECT sd.f_id, ld2.f_value, 
        date_fmt(sd.f_doc_date), sd.f_user_id, si.f_name as f_store_in_name, so.f_name as f_store_out_name,
        g.f_id as f_goods_code, g.f_name as f_goods_name, money_fmt(su.f_qty), money_fmt(su.f_price), money_fmt(su.f_total), p.f_taxname,
        json_value(sd.f_data, '$.comment'), JSON_VALUE(sd.f_data, '$.create_user'), JSON_VALUE(sd.f_data, '$.create_date')
        from store_user su
        left join store_document sd on sd.f_id=su.f_doc
        left join c_goods g on g.f_id=su.f_item_id
        LEFT JOIN c_storages si ON si.f_id=sd.f_store_in
        LEFT JOIN c_storages so ON so.f_id=sd.f_store_out
        LEFT JOIN l_dictionary ld2 ON ld2.f_dict_id=sd.f_doc_type AND ld2.f_dict='store_types' AND ld2.f_lang=?
        left join c_partners p on p.f_id=sd.f_partner
        $date_filter
        EOD;

        $headers = [
            Translator::t("Id"),
            Translator::t("Type"),
            Translator::t("Date"),
            Translator::t("Number"),
            Translator::t("Input store"),
            Translator::t("Output store"),
            Translator::t("Goods code"),
            Translator::t("Goods"),
            Translator::t("Qty"),
            Translator::t("Price"),
            Translator::t("Sum"),
            Translator::t("Partner"),
            Translator::t("Comment"),
            Translator::t("Created by"),
            Translator::t("Created date"),
        ];

        return [
            "debug" => $sql,
            "rows" => $this->db->select($sql, $bindtypes, $bindvalues)->fetch_all(MYSQLI_NUM),
            "toolbar" => ["delete" => true, "reload" => true, "filter" => true],
            "headers" => $headers,
            "hidden_columns" => [0],
            "sum" => [8, 10],
            "filter" => $this->getMovesFilterConfig(),
        ];
    }

    protected function getTAccount(array $filter)
    {
        [$date1, $date2] = $this->periodDates($filter);
        $showAmounts = !empty($filter["show_amounts"]);
        $storeId = (int)($filter["store_id"] ?? 0);
        $goodsId = (int)($filter["goods_id"] ?? 0);

        $headers = [
            Translator::t("Date"),
            Translator::t("Opening"),
            Translator::t("In"),
            Translator::t("Out"),
            Translator::t("Closing"),
        ];
        $sumCols = [1, 2, 3, 4];
        if ($showAmounts) {
            $headers = array_merge($headers, [
                Translator::t("Opening sum"),
                Translator::t("In sum"),
                Translator::t("Out sum"),
                Translator::t("Closing sum"),
            ]);
            $sumCols = [1, 2, 3, 4, 5, 6, 7, 8];
        }

        $empty = [
            "rows" => [],
            "toolbar" => ["delete" => false, "reload" => true, "filter" => true],
            "headers" => $headers,
            "hidden_columns" => [],
            "sum" => $sumCols,
            "filter" => $this->getTAccountFilterConfig(),
        ];

        // Goods is required. Store is optional: empty = all storages for that goods.
        if ($goodsId <= 0) {
            return $empty;
        }

        $storeSql = "";
        $openTypes = "si";
        $openValues = [$date1, $goodsId];
        $daysTypes = "ssi";
        $daysValues = [$date1, $date2, $goodsId];
        if ($storeId > 0) {
            $storeSql = " AND m.f_store_id = ? ";
            $openTypes .= "i";
            $openValues[] = $storeId;
            $daysTypes .= "i";
            $daysValues[] = $storeId;
        }

        $openSql = "SELECT
                IFNULL(SUM(m.f_qty_in - m.f_qty_out), 0) AS qty,
                IFNULL(SUM((m.f_qty_in - m.f_qty_out) * IFNULL(m.f_price, 0)), 0) AS amount
            FROM store_moves m
            INNER JOIN store_document sd ON sd.f_id = m.f_doc AND sd.f_status = 1
            WHERE sd.f_doc_date < ?
              AND m.f_item_id = ?
              $storeSql";
        $openRow = $this->db->select($openSql, $openTypes, $openValues)->fetch_assoc();
        $qty = (float)($openRow["qty"] ?? 0);
        $amount = (float)($openRow["amount"] ?? 0);

        $daysSql = "SELECT
                CAST(sd.f_doc_date AS date) AS d,
                date_fmt(CAST(sd.f_doc_date AS date)) AS d_fmt,
                IFNULL(SUM(m.f_qty_in), 0) AS qty_in,
                IFNULL(SUM(m.f_qty_out), 0) AS qty_out,
                IFNULL(SUM(m.f_qty_in * IFNULL(m.f_price, 0)), 0) AS sum_in,
                IFNULL(SUM(m.f_qty_out * IFNULL(m.f_price, 0)), 0) AS sum_out
            FROM store_moves m
            INNER JOIN store_document sd ON sd.f_id = m.f_doc AND sd.f_status = 1
            WHERE CAST(sd.f_doc_date AS date) BETWEEN ? AND ?
              AND m.f_item_id = ?
              $storeSql
            GROUP BY CAST(sd.f_doc_date AS date)
            HAVING ABS(SUM(m.f_qty_in)) > 0.0001 OR ABS(SUM(m.f_qty_out)) > 0.0001
            ORDER BY d";
        $dayRows = $this->db->select($daysSql, $daysTypes, $daysValues)->fetch_all(MYSQLI_ASSOC);

        $rows = [];
        foreach ($dayRows as $day) {
            $qtyIn = (float)$day["qty_in"];
            $qtyOut = (float)$day["qty_out"];
            $sumIn = (float)$day["sum_in"];
            $sumOut = (float)$day["sum_out"];
            $closingQty = $qty + $qtyIn - $qtyOut;
            $closingAmount = $amount + $sumIn - $sumOut;

            $row = [
                $day["d_fmt"],
                money_fmt_php($qty),
                money_fmt_php($qtyIn),
                money_fmt_php($qtyOut),
                money_fmt_php($closingQty),
            ];
            if ($showAmounts) {
                $row[] = money_fmt_php($amount);
                $row[] = money_fmt_php($sumIn);
                $row[] = money_fmt_php($sumOut);
                $row[] = money_fmt_php($closingAmount);
            }
            $rows[] = $row;

            $qty = $closingQty;
            $amount = $closingAmount;
        }

        return [
            "rows" => $rows,
            "toolbar" => ["delete" => false, "reload" => true, "filter" => true],
            "headers" => $headers,
            "hidden_columns" => [],
            "sum" => $sumCols,
            "filter" => $this->getTAccountFilterConfig(),
        ];
    }

    private function getViewModeFilter()
    {
        return [
            "type" => "viewmode",
            "name" => "viewmode",
            "label" => Translator::t("View mode"),
            "default" => 1,
            "values" => [
                ["label" => Translator::t("Store moves"), "value" => 1],
                ["label" => Translator::t("T-account"), "value" => 2],
            ],
        ];
    }

    private function getMovesFilterConfig()
    {
        return [
            $this->getViewModeFilter(),
            ["type" => "date", "name" => "date1", "label" => Translator::t("Date start")],
            ["type" => "date", "name" => "date2", "label" => Translator::t("Date end")],
            ["type" => "keyvalue", "name" => "goods_id", "label" => Translator::t("Goods"), "function" => "goods"],
            ["type" => "keyvalue", "name" => "status_id", "label" => Translator::t("Status"), "function" => "store_doc_status"],
            ["type" => "keyvalue", "name" => "type_id", "label" => Translator::t("Type"), "function" => "store_doc_type"],
            ["type" => "keyvalue", "name" => "store_in_id", "label" => Translator::t("Input store"), "function" => "store"],
            ["type" => "keyvalue", "name" => "store_out_id", "label" => Translator::t("Output store"), "function" => "store"],
            ["type" => "keyvalue", "name" => "patner_id", "label" => Translator::t("Partner"), "function" => "partner"],
        ];
    }

    private function getTAccountFilterConfig()
    {
        return [
            $this->getViewModeFilter(),
            ["type" => "date", "name" => "date1", "label" => Translator::t("Date start")],
            ["type" => "date", "name" => "date2", "label" => Translator::t("Date end")],
            ["type" => "keyvalue", "name" => "store_id", "label" => Translator::t("Storage"), "function" => "store"],
            ["type" => "keyvalue", "name" => "goods_id", "label" => Translator::t("Goods"), "function" => "goods"],
            [
                "type" => "checkbox",
                "name" => "show_amounts",
                "label" => Translator::t("Show amounts"),
                "default" => 0,
            ],
        ];
    }

    private function normalizeFilter($filterRaw): array
    {
        $filter = [];
        foreach ($filterRaw as $item) {
            foreach ((array)$item as $k => $v) {
                $filter[$k] = $v;
            }
        }
        return $filter;
    }

    private function periodDates(array $filter): array
    {
        $date1 = $filter["date1"] ?? date('Y-m-d');
        $date2 = $filter["date2"] ?? date('Y-m-d');
        $date1 = date('Y-m-d', strtotime($date1));
        $date2 = date('Y-m-d', strtotime($date2));
        if ($date1 === false || $date1 === '1970-01-01') {
            $date1 = date('Y-m-d');
        }
        if ($date2 === false || $date2 === '1970-01-01') {
            $date2 = date('Y-m-d');
        }
        return [$date1, $date2];
    }

    public function GetItem($params) {}
}
