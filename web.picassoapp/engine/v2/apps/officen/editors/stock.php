<?php
# © 2026 , Kudryashov Vasili
# Created: 2026-03-11 08:59:14
# Last Modified: 2026-11-15 15:10:00

class Stock
{
    private $db;

    public function __construct($db)
    {
        $this->db = $db;
    }

    /**
     * Основной метод получения остатков
     */
    public function get($params)
    {
        $filterRaw = $params->filter ?? [];
        $filter = [];
        foreach ($filterRaw as $item) {
            foreach ((array)$item as $k => $v) {
                $filter[$k] = $v;
            }
        }

        $viewMode = (int) ($filter["summarize"] ?? 1);
        $asOf = $this->balanceDate($filter);
        // Дата в прошлом — остаток на конец этого дня во всех режимах.
        // Сегодня — живой остаток из store_stock, кроме явного режима «на дату».
        $past = $asOf < date("Y-m-d");

        if ($viewMode === 2 || $past) {
            $rows = $this->getHistorical($filter, $viewMode !== 0, $asOf);
        } else {
            $rows = $this->getCurrentStock($filter, $viewMode === 1);
        }

        return [
            "rows" => $rows,
            "toolbar" => ["delete" => true, "reload" => true, "filter" => true],
            "headers" => [
                Translator::t("Id"),
                Translator::t("Storage"),
                Translator::t("Group"),
                Translator::t("Name"),
                Translator::t("Barcode"),
                Translator::t("Qty"),
                Translator::t("Unit"),
                Translator::t("Price"),
                Translator::t("Sum"),
                Translator::t("Expiry"),
            ],
            "hidden_columns" => [0],
            "col_widths" => [
                ["col" => 5, "width" => 100],
                ["col" => 8, "width" => 100]
            ],
            "sum" => [5, 8],
            "filter" => $this->getFilterConfig()
        ];
    }

    /**
     * Логика текущих остатков (summarize 0 и 1)
     */
    protected function getCurrentStock($filter, $summarize)
    {
        $filterExtra = "";
        $filterBindtypes = "";
        $filterBindvalues = [];
        $this->appendItemFilters($filter, $filterExtra, $filterBindtypes, $filterBindvalues, "st.f_store_id", "st.f_item_id");

        $joinsAndFrom = " FROM store_stock st
            LEFT JOIN c_goods g ON g.f_id = st.f_item_id
            LEFT JOIN c_groups gr ON gr.f_id = g.f_group
            LEFT JOIN c_units u ON u.f_id = g.f_unit
            LEFT JOIN c_storages s ON s.f_id = st.f_store_id
            WHERE 1=1 " . $filterExtra;

        if ($summarize) {
            $sql = "SELECT st.f_item_id, MAX(s.f_name), MAX(gr.f_name), MAX(g.f_name), MAX(g.f_scancode),
                    money_fmt(SUM(st.f_qty_left)), MAX(u.f_name),
                    money_fmt(SUM(st.f_qty_left * st.f_price) / NULLIF(SUM(st.f_qty_left), 0)),
                    money_fmt(SUM(st.f_qty_left * st.f_price)),
                    '' " . $joinsAndFrom . " GROUP BY st.f_store_id, st.f_item_id";
        } else {
            $sql = "SELECT st.f_item_id, s.f_name, gr.f_name, g.f_name, g.f_scancode,
                    money_fmt(st.f_qty_left), u.f_name, money_fmt(st.f_price), 
                    money_fmt(st.f_qty_left * st.f_price),
                    date_fmt(st.f_expiry_date) " . $joinsAndFrom;
        }

        return $this->db->select($sql, $filterBindtypes, $filterBindvalues)->fetch_all(MYSQLI_NUM);
    }

    /**
     * Остаток на конец даты по проведённым движениям.
     * Сумма — себестоимость остатка, а не оборот (f_total прихода и расхода оба положительные).
     */
    protected function getHistorical($filter, $summarize, $asOf)
    {
        $dateEnd = date("Y-m-d", strtotime($asOf . " +1 day"));

        $filterExtra = "";
        $filterBindtypes = "s";
        $filterBindvalues = [$dateEnd];
        $this->appendItemFilters($filter, $filterExtra, $filterBindtypes, $filterBindvalues, "m.f_store_id", "m.f_item_id");

        $qtyExpr = "SUM(m.f_qty_in - m.f_qty_out)";
        $sumExpr = "SUM((m.f_qty_in - m.f_qty_out) * IFNULL(m.f_price, 0))";
        $from = " FROM store_moves m
            INNER JOIN store_document sd ON sd.f_id = m.f_doc AND sd.f_status = 1 AND sd.f_doc_date < ?
            LEFT JOIN c_goods g ON g.f_id = m.f_item_id
            LEFT JOIN c_groups gr ON gr.f_id = g.f_group
            LEFT JOIN c_units u ON u.f_id = g.f_unit
            LEFT JOIN c_storages s ON s.f_id = m.f_store_id ";

        if ($summarize) {
            $sql = "SELECT m.f_item_id, MAX(s.f_name), MAX(gr.f_name), MAX(g.f_name), MAX(g.f_scancode),
                    money_fmt($qtyExpr), MAX(u.f_name),
                    money_fmt($sumExpr / NULLIF($qtyExpr, 0)),
                    money_fmt($sumExpr),
                    '' " . $from . "
                WHERE 1=1 $filterExtra
                GROUP BY m.f_store_id, m.f_item_id
                HAVING $qtyExpr <> 0";
        } else {
            $sql = "SELECT MAX(m.f_item_id), MAX(s.f_name), MAX(gr.f_name), MAX(g.f_name), MAX(g.f_scancode),
                    money_fmt($qtyExpr), MAX(u.f_name),
                    money_fmt($sumExpr / NULLIF($qtyExpr, 0)),
                    money_fmt($sumExpr),
                    date_fmt(MAX(ss.f_expiry_date)) " . $from . "
                LEFT JOIN store_stock ss ON ss.f_id = m.f_batch_id
                WHERE 1=1 $filterExtra
                GROUP BY m.f_store_id, m.f_batch_id
                HAVING $qtyExpr <> 0";
        }

        return $this->db->select($sql, $filterBindtypes, $filterBindvalues)->fetch_all(MYSQLI_NUM);
    }

    private function balanceDate(array $filter): string
    {
        $raw = trim((string) ($filter["date1"] ?? ""));
        if ($raw === "") {
            return date("Y-m-d");
        }
        $ts = strtotime($raw);
        if ($ts === false) {
            return date("Y-m-d");
        }
        return date("Y-m-d", $ts);
    }

    private function appendItemFilters(array $filter, string &$extra, string &$types, array &$values, string $storeCol, string $itemCol): void
    {
        if (($filter["store"] ?? 0) > 0) {
            $extra .= " AND $storeCol=? ";
            $types .= "i";
            $values[] = (int) $filter["store"];
        }
        if (($filter["goods_group"] ?? 0) > 0) {
            $extra .= " AND g.f_group=? ";
            $types .= "i";
            $values[] = (int) $filter["goods_group"];
        }
        if (($filter["goods"] ?? 0) > 0) {
            $extra .= " AND $itemCol=? ";
            $types .= "i";
            $values[] = (int) $filter["goods"];
        }
    }

    private function getFilterConfig()
    {
        return [
            ["type" => "date", "name" => "date1", "label" => Translator::t("Balance on date")],
            ["type" => "viewmode", "name" => "summarize", "label" => Translator::t("View mode"), "default" => 1, "values" => [
                ["label" => Translator::t("Current total"), "value" => 1],
                ["label" => Translator::t("Current detailed"), "value" => 0],
                ["label" => Translator::t("Historical on date"), "value" => 2]
            ]],
            ["type" => "keyvalue", "name" => "store", "label" => Translator::t("Storage"), "function" => "store"],
            ["type" => "keyvalue", "name" => "goods_group", "label" => Translator::t("Goods group"), "function" => "goods_group"],
            ["type" => "keyvalue", "name" => "goods", "label" => Translator::t("Goods"), "function" => "goods"],
        ];
    }
}
