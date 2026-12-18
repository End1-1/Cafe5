<?php
# © 2026 , Kudryashov Vasili
# Created: 2026-01-28 21:28:31
# Last Modified: 2026-12-06

require_once __DIR__ . "/../../worker/dict-dish-state.php";
require_once __DIR__ . "/../../../worker/fmt.php";

class SoldItems
{
    private $db;

    /** @var int 1=sold, 2=complimentary, 3=removed after service print */
    private const MODE_SOLD = 1;
    private const MODE_COMPLIMENTARY = 2;
    private const MODE_REMOVED_AFTER_PRINT = 3;

    public function __construct($db)
    {
        $this->db = $db;
    }

    public function get($params)
    {
        $filter = $this->normalizeFilter($params->filter ?? []);
        $viewMode = $this->resolveViewMode($filter);
        $summarize = (int)($filter["summarize"] ?? 1);

        [$date1, $date2] = $this->resolveDates($filter);
        $date_filter = "and oh.f_datecash BETWEEN '$date1' AND '$date2' ";

        $group_id = (int)($filter["group_id"] ?? 0);
        $group_filter = ($group_id > 0) ? " and g.f_group = $group_id " : "";

        $goods_id = (int)($filter["goods_id"] ?? 0);
        $goods_filter = ($goods_id > 0) ? " and g.f_id = $goods_id " : "";

        $fiscalOnly = (int)($filter["fiscal_receipt"] ?? 0) === 1;
        $fiscal_filter = $fiscalOnly
            ? " and CAST(COALESCE(NULLIF(JSON_VALUE(oh.f_data, '$.f_fiscal.rseq'), ''), '0') AS UNSIGNED) > 0 "
            : "";

        $modeFilters = $this->modeSqlFilters($viewMode);
        // Complimentary and removed lines: show where it happened (session, hall, table).
        $showPlace = $viewMode === self::MODE_COMPLIMENTARY
            || $viewMode === self::MODE_REMOVED_AFTER_PRINT;
        $guest_fields = "
            COALESCE(JSON_VALUE(oh.f_data, '$.f_guest.f_guest_name'), '') AS f_guest_name,
            COALESCE(JSON_VALUE(oh.f_data, '$.f_guest.f_guest_phone'), '') AS f_guest_phone,
            COALESCE(JSON_VALUE(oh.f_data, '$.f_guest.f_guest_address'), '') AS f_guest_address";
        if ($summarize === 1 && $showPlace) {
            $guest_fields = "
            MAX(COALESCE(JSON_VALUE(oh.f_data, '$.f_guest.f_guest_name'), '')) AS f_guest_name,
            MAX(COALESCE(JSON_VALUE(oh.f_data, '$.f_guest.f_guest_phone'), '')) AS f_guest_phone,
            MAX(COALESCE(JSON_VALUE(oh.f_data, '$.f_guest.f_guest_address'), '')) AS f_guest_address";
        }

        $removedCols = "";
        if ($viewMode === self::MODE_REMOVED_AFTER_PRINT) {
            $reasonExpr = "COALESCE(JSON_UNQUOTE(JSON_VALUE(og.f_data, '$.f_remove_reason')), '')";
            $typeExpr = "CASE og.f_state
                    WHEN " . DISH_STATE_MISTAKE . " THEN '" . $this->escapeLabel(Translator::t("Mistake")) . "'
                    WHEN " . DISH_STATE_VOID . " THEN '" . $this->escapeLabel(Translator::t("With store output")) . "'
                    ELSE CAST(og.f_state AS CHAR)
                  END";
            if ($summarize === 1 && !$showPlace) {
                $removedCols = "
                , ' ' as f_remove_reason
                , ' ' as f_remove_type";
            } else {
                if ($summarize === 1) {
                    $reasonExpr = "MAX($reasonExpr)";
                    $typeExpr = "MAX($typeExpr)";
                }
                $removedCols = "
                , $reasonExpr AS f_remove_reason
                , $typeExpr AS f_remove_type";
            }
        }

        // Bill line amount = qty × price × (1 + service − discount), same as WaiterDish::total().
        // Do not trust stale o_goods.f_total (qty changed while line was still unprinted).
        $billLine = $this->sqlBillLineTotalExpr();

        $tableSelect = $showPlace ? "COALESCE(t.f_name, '') as f_table_name," : "";

        if ($summarize === 1 && $showPlace) {
            // One row per dish on a check, so session / hall / table stay visible.
            $select_fields = "
                oh.f_id,
                oh.f_cash_session_id,
                oh.f_prefix,
                date_fmt(MIN(oh.f_datecash)) as f_datecash,
                h.f_name as f_hall_name,
                t.f_name as f_table_name,
                gr.f_name as f_group_name,
                g.f_name as f_item_name,
                money_fmt(sum(og.f_qty)) as f_qty,
                money_fmt(og.f_price) as f_price,
                money_fmt(sum($billLine)) as f_total,
                money_fmt(sum(sq.f_cogs_row)) as f_cosg,
                money_fmt(sum($billLine) - sum(COALESCE(sq.f_cogs_row, 0))) as f_profit
                $removedCols
                , $guest_fields
                , g.f_id as f_goods_id
            ";
            $group_by = "GROUP BY oh.f_id, oh.f_cash_session_id, oh.f_prefix, oh.f_datecash, h.f_name, t.f_name, gr.f_name, g.f_id, g.f_name, og.f_price";
            $order_by = "ORDER BY oh.f_datecash, oh.f_cash_session_id, h.f_name, t.f_name, oh.f_prefix, g.f_name";
        } elseif ($summarize === 1) {
            // Price = sale-time f_price; Total = billed amount. Same dish @ different prices → separate rows.
            $select_fields = "
                g.f_id as f_goods_id,
                ' ' as f_cash_session_id,
                ' ' as f_prefix,
                ' ' as f_datecash,
                ' ' as f_hall_name,
                gr.f_name as f_group_name,
                g.f_name as f_item_name,
                money_fmt(sum(og.f_qty)) as f_qty,
                money_fmt(og.f_price) as f_price,
                money_fmt(sum($billLine)) as f_total,
                money_fmt(sum(sq.f_cogs_row)) as f_cosg,
                money_fmt(sum($billLine) - sum(COALESCE(sq.f_cogs_row, 0))) as f_profit
                $removedCols
                , ' ' as f_guest_name
                , ' ' as f_guest_phone
                , ' ' as f_guest_address
            ";
            $group_by = "GROUP BY g.f_id, gr.f_name, g.f_name, og.f_price";
            $order_by = "ORDER BY gr.f_name, g.f_name, og.f_price";
        } else {
            // Detail by check lines: sale-time unit price + billed line total.
            $select_fields = "
                oh.f_id, 
                oh.f_cash_session_id,
                oh.f_prefix,
                date_fmt(oh.f_datecash) as f_datecash,
                h.f_name as f_hall_name,
                $tableSelect
                gr.f_name as f_group_name,
                g.f_name as f_item_name,
                money_fmt(og.f_qty) as f_qty,
                money_fmt(og.f_price) as f_price,
                money_fmt($billLine) as f_total,
                money_fmt(COALESCE(sq.f_cogs_row, 0)) as f_cosg,
                money_fmt(($billLine) - COALESCE(sq.f_cogs_row, 0)) as f_profit
                $removedCols
                , $guest_fields
                , g.f_id as f_goods_id
            ";
            $group_by = "";
            $order_by = "ORDER BY oh.f_datecash, oh.f_cash_session_id, h.f_name, t.f_name, oh.f_id, gr.f_name, g.f_name";
        }

        $sql = <<<EOD
    SELECT $select_fields
    FROM o_goods og 
    LEFT JOIN c_goods g ON g.f_id=og.f_goods
    LEFT JOIN c_groups gr ON gr.f_id=g.f_group
    LEFT JOIN o_header oh ON oh.f_id=og.f_header
    LEFT JOIN h_tables t ON t.f_id=oh.f_table
    LEFT JOIN h_halls h ON h.f_id=t.f_hall
    LEFT JOIN o_goods pkg ON pkg.f_id = og.f_parent AND pkg.f_header = og.f_header
    LEFT JOIN (
        SELECT f_row_sale_id, SUM(f_qty * f_price) as f_cogs_row 
        FROM store_calc_queue 
        GROUP BY f_row_sale_id
    ) sq ON sq.f_row_sale_id = og.f_id
    WHERE {$modeFilters["where"]}
    $date_filter 
    $group_filter
    $goods_filter
    $fiscal_filter
    $group_by
    $order_by
    EOD;

        $headers = [
            ($summarize === 1 && !$showPlace) ? Translator::t("Goods code") : Translator::t("Id"),
            Translator::t("Cash session"),
            Translator::t("Order"),
            Translator::t("Date"),
            Translator::t("Hall"),
        ];
        if ($showPlace) {
            $headers[] = Translator::t("Table");
        }
        array_push(
            $headers,
            Translator::t("Group"),
            Translator::t("Item name"),
            Translator::t("Qty"),
            Translator::t("Price"),
            Translator::t("Total"),
            Translator::t("Total COGS"),
            Translator::t("Profit")
        );
        if ($viewMode === self::MODE_REMOVED_AFTER_PRINT) {
            $headers[] = Translator::t("Reason of remove");
            $headers[] = Translator::t("Remove type");
        }
        $headers[] = Translator::t("Guest");
        $headers[] = Translator::t("Phone");
        $headers[] = Translator::t("Address");
        if ($summarize !== 1 || $showPlace) {
            $headers[] = Translator::t("Goods code");
        }

        // Sold summary: 0 goods, 1 session, 2 order, 3 date, 4 hall, 5 group, 6 name,
        // 7 qty, 8 price, 9 total, 10 cogs, 11 profit.
        // Complimentary / removed: table is inserted after hall, so name is col 7,
        // qty 8, total 10, cogs 11, profit 12. Col 0 is the order id.
        if ($summarize === 1 && !$showPlace) {
            $guestStart = ($viewMode === self::MODE_REMOVED_AFTER_PRINT) ? 14 : 12;
            // Col 0 = goods code (visible). Hide empty session/order/date/hall.
            $hidden = [1, 2, 3, 4];
            for ($i = $guestStart; $i < count($headers); $i++) {
                $hidden[] = $i;
            }
            if ($viewMode === self::MODE_REMOVED_AFTER_PRINT) {
                $hidden[] = 12;
                $hidden[] = 13;
            }
        } else {
            // Order id hidden. Session, hall and (for treats/removes) table stay visible.
            $hidden = [0];
        }

        $qtyCol = $showPlace ? 8 : 7;
        $totalCol = $showPlace ? 10 : 9;
        $cogsCol = $showPlace ? 11 : 10;
        $profitCol = $showPlace ? 12 : 11;

        return [
            "sql" => !(empty($params->debug)) ? $sql : "",
            "rows" => $this->db->select($sql)->fetch_all(MYSQLI_NUM),
            "toolbar" => ["delete" => true, "reload" => true, "filter" => true],
            "headers" => $headers,
            "hidden_columns" => $hidden,
            "sum" => [$qtyCol, $totalCol, $cogsCol, $profitCol],
            "filter" => $this->getFilterConfig($viewMode),
        ];
    }

    /**
     * Orders that contain the given goods in the selected period (for drill-down from Sold items).
     */
    public function byOrders($params)
    {
        $goodsId = (int)($params->goods_id ?? $params->f_goods ?? 0);
        if ($goodsId <= 0) {
            dieWithCode(Translator::t("Goods id is required"));
        }

        $viewMode = $this->resolveViewMode((array)$params);
        $date1 = isset($params->date1) ? date('Y-m-d', strtotime((string)$params->date1)) : date('Y-m-d');
        $date2 = isset($params->date2) ? date('Y-m-d', strtotime((string)$params->date2)) : date('Y-m-d');
        $groupId = (int)($params->group_id ?? 0);
        $fiscalOnly = (int)($params->fiscal_receipt ?? 0) === 1;

        $bindTypes = "iss";
        $bindValues = [$goodsId, $date1, $date2];
        $groupFilter = "";
        if ($groupId > 0) {
            $groupFilter = " AND g.f_group = ? ";
            $bindTypes .= "i";
            $bindValues[] = $groupId;
        }
        $fiscalFilter = $fiscalOnly
            ? " AND CAST(COALESCE(NULLIF(JSON_VALUE(oh.f_data, '$.f_fiscal.rseq'), ''), '0') AS UNSIGNED) > 0 "
            : "";

        $modeFilters = $this->modeSqlFilters($viewMode);

        $goodsName = $this->db->select(
            "SELECT COALESCE(f_name, '') AS f_name FROM c_goods WHERE f_id = ?",
            "i",
            [$goodsId]
        )->fetch_assoc();

        $sql = <<<EOD
        SELECT
            oh.f_id,
            oh.f_cash_session_id,
            oh.f_prefix,
            oh.f_datecash,
            COALESCE(h.f_name, '') AS f_hall_name,
            COALESCE(t.f_name, '') AS f_table_name,
            money_fmt(SUM(og.f_qty)) AS f_qty,
            money_fmt(SUM({$this->sqlBillLineTotalExpr()})) AS f_total,
            money_fmt(oh.f_amounttotal) AS f_order_total
        FROM o_goods og
        INNER JOIN o_header oh ON oh.f_id = og.f_header
        LEFT JOIN c_goods g ON g.f_id = og.f_goods
        LEFT JOIN h_tables t ON t.f_id = oh.f_table
        LEFT JOIN h_halls h ON h.f_id = t.f_hall
        LEFT JOIN o_goods pkg ON pkg.f_id = og.f_parent AND pkg.f_header = og.f_header
        WHERE {$modeFilters["where"]}
          AND og.f_goods = ?
          AND oh.f_datecash BETWEEN ? AND ?
          $groupFilter
          $fiscalFilter
        GROUP BY oh.f_id, oh.f_cash_session_id, oh.f_prefix, oh.f_datecash, h.f_name, t.f_name, oh.f_amounttotal
        ORDER BY oh.f_datecash, oh.f_cash_session_id, h.f_name, t.f_name, oh.f_prefix, oh.f_id
        EOD;

        $rows = $this->db->select($sql, $bindTypes, $bindValues)->fetch_all(MYSQLI_ASSOC);

        return [
            "title" => Translator::t("Orders") . ": " . ($goodsName["f_name"] ?? ("#" . $goodsId)),
            "goods_id" => $goodsId,
            "goods_name" => (string)($goodsName["f_name"] ?? ""),
            "date1" => $date1,
            "date2" => $date2,
            "viewmode" => $viewMode,
            "headers" => [
                Translator::t("Id"),
                Translator::t("Cash session"),
                Translator::t("Order"),
                Translator::t("Date"),
                Translator::t("Hall"),
                Translator::t("Table"),
                Translator::t("Qty"),
                Translator::t("Item total"),
                Translator::t("Order total"),
            ],
            "rows" => array_map(static function ($r) {
                return [
                    $r["f_id"],
                    $r["f_cash_session_id"],
                    $r["f_prefix"],
                    $r["f_datecash"],
                    $r["f_hall_name"],
                    $r["f_table_name"],
                    $r["f_qty"],
                    $r["f_total"],
                    $r["f_order_total"],
                ];
            }, $rows),
        ];
    }

    /**
     * COGS drill-down: each sold line for the goods with sale price and cost at sale time,
     * plus store_calc_queue components that formed that cost.
     */
    public function byCogs($params)
    {
        $goodsId = (int)($params->goods_id ?? $params->f_goods ?? 0);
        if ($goodsId <= 0) {
            dieWithCode(Translator::t("Goods id is required"));
        }

        $viewMode = $this->resolveViewMode((array)$params);
        $date1 = isset($params->date1) ? date('Y-m-d', strtotime((string)$params->date1)) : date('Y-m-d');
        $date2 = isset($params->date2) ? date('Y-m-d', strtotime((string)$params->date2)) : date('Y-m-d');
        $groupId = (int)($params->group_id ?? 0);
        $fiscalOnly = (int)($params->fiscal_receipt ?? 0) === 1;

        $bindTypes = "iss";
        $bindValues = [$goodsId, $date1, $date2];
        $groupFilter = "";
        if ($groupId > 0) {
            $groupFilter = " AND g.f_group = ? ";
            $bindTypes .= "i";
            $bindValues[] = $groupId;
        }
        $fiscalFilter = $fiscalOnly
            ? " AND CAST(COALESCE(NULLIF(JSON_VALUE(oh.f_data, '$.f_fiscal.rseq'), ''), '0') AS UNSIGNED) > 0 "
            : "";

        $modeFilters = $this->modeSqlFilters($viewMode);

        $goodsName = $this->db->select(
            "SELECT COALESCE(f_name, '') AS f_name, COALESCE(f_lastinputprice, 0) AS f_lastinputprice
             FROM c_goods WHERE f_id = ?",
            "i",
            [$goodsId]
        )->fetch_assoc();

        $sql = <<<EOD
        SELECT
            og.f_id AS f_row_id,
            oh.f_id AS f_order_id,
            oh.f_prefix,
            oh.f_datecash,
            COALESCE(h.f_name, '') AS f_hall_name,
            COALESCE(t.f_name, '') AS f_table_name,
            og.f_qty,
            og.f_price,
            ({$this->sqlBillLineTotalExpr()}) AS f_total,
            COALESCE(sq.f_cogs_row, 0) AS f_cogs,
            CASE
                WHEN og.f_qty > 0 THEN COALESCE(sq.f_cogs_row, 0) / og.f_qty
                ELSE 0
            END AS f_cogs_unit
        FROM o_goods og
        INNER JOIN o_header oh ON oh.f_id = og.f_header
        LEFT JOIN c_goods g ON g.f_id = og.f_goods
        LEFT JOIN h_tables t ON t.f_id = oh.f_table
        LEFT JOIN h_halls h ON h.f_id = t.f_hall
        LEFT JOIN o_goods pkg ON pkg.f_id = og.f_parent AND pkg.f_header = og.f_header
        LEFT JOIN (
            SELECT f_row_sale_id, SUM(f_qty * f_price) AS f_cogs_row
            FROM store_calc_queue
            GROUP BY f_row_sale_id
        ) sq ON sq.f_row_sale_id = og.f_id
        WHERE {$modeFilters["where"]}
          AND og.f_goods = ?
          AND oh.f_datecash BETWEEN ? AND ?
          $groupFilter
          $fiscalFilter
        ORDER BY oh.f_datecash, oh.f_prefix, oh.f_id, og.f_id
        EOD;

        $saleRows = $this->db->select($sql, $bindTypes, $bindValues)->fetch_all(MYSQLI_ASSOC);
        $rowIds = [];
        foreach ($saleRows as $r) {
            $rid = (string)($r["f_row_id"] ?? "");
            if ($rid !== "") {
                $rowIds[] = $rid;
            }
        }

        $componentsByRow = [];
        if (!empty($rowIds)) {
            $placeholders = implode(",", array_fill(0, count($rowIds), "?"));
            $compSql = <<<EOD
            SELECT
                scq.f_row_sale_id,
                scq.f_item_id,
                COALESCE(g.f_name, '') AS f_component_name,
                COALESCE(u.f_name, '') AS f_unit_name,
                scq.f_qty,
                scq.f_price,
                (scq.f_qty * scq.f_price) AS f_total
            FROM store_calc_queue scq
            LEFT JOIN c_goods g ON g.f_id = scq.f_item_id
            LEFT JOIN c_units u ON u.f_id = g.f_unit
            WHERE scq.f_row_sale_id IN ($placeholders)
            ORDER BY g.f_name
            EOD;
            $compBind = str_repeat("s", count($rowIds));
            $compRows = $this->db->select($compSql, $compBind, $rowIds)->fetch_all(MYSQLI_ASSOC);
            foreach ($compRows as $c) {
                $rid = (string)$c["f_row_sale_id"];
                if (!isset($componentsByRow[$rid])) {
                    $componentsByRow[$rid] = [];
                }
                $componentsByRow[$rid][] = [
                    "f_item_id" => (int)$c["f_item_id"],
                    "f_name" => (string)$c["f_component_name"],
                    "f_unit" => (string)$c["f_unit_name"],
                    "f_qty" => money_fmt($c["f_qty"]),
                    "f_price" => money_fmt($c["f_price"]),
                    "f_total" => money_fmt($c["f_total"]),
                ];
            }
        }

        $sumQty = 0.0;
        $sumTotal = 0.0;
        $sumCogs = 0.0;
        $rows = [];
        foreach ($saleRows as $r) {
            $rid = (string)$r["f_row_id"];
            $qty = (float)$r["f_qty"];
            $total = (float)$r["f_total"];
            $cogs = (float)$r["f_cogs"];
            $sumQty += $qty;
            $sumTotal += $total;
            $sumCogs += $cogs;
            $rows[] = [
                "f_row_id" => $rid,
                "f_order_id" => (string)$r["f_order_id"],
                "f_prefix" => (string)$r["f_prefix"],
                "f_datecash" => (string)$r["f_datecash"],
                "f_hall_name" => (string)$r["f_hall_name"],
                "f_table_name" => (string)$r["f_table_name"],
                "f_qty" => money_fmt($qty),
                "f_price" => money_fmt($r["f_price"]),
                "f_total" => money_fmt($total),
                "f_cogs_unit" => money_fmt($r["f_cogs_unit"]),
                "f_cogs" => money_fmt($cogs),
                "components" => $componentsByRow[$rid] ?? [],
            ];
        }

        return [
            "title" => Translator::t("COGS detail") . ": " . ($goodsName["f_name"] ?? ("#" . $goodsId)),
            "goods_id" => $goodsId,
            "goods_name" => (string)($goodsName["f_name"] ?? ""),
            "catalog_cost" => money_fmt($goodsName["f_lastinputprice"] ?? 0),
            "date1" => $date1,
            "date2" => $date2,
            "viewmode" => $viewMode,
            "sum_qty" => money_fmt($sumQty),
            "sum_total" => money_fmt($sumTotal),
            "sum_cogs" => money_fmt($sumCogs),
            "rows" => $rows,
        ];
    }

    /**
     * Distinct sale components in period (aggregated). Fast first step for progress UI.
     * Starts from o_header by date (indexed) — no JSON complimentary filters.
     */
    public function correctCogsList($params)
    {
        $ctx = $this->correctCogsContext($params);

        $goodsJoin = "";
        if ($ctx["goods_id"] > 0 || $ctx["group_id"] > 0) {
            $goodsJoin = "INNER JOIN o_goods og ON og.f_id = scq.f_row_sale_id";
            if ($ctx["group_id"] > 0) {
                $goodsJoin .= " INNER JOIN c_goods soldg ON soldg.f_id = og.f_goods";
            }
        }

        // One row per item: WAC ignores warehouse (all stores opening + receipts).
        $sql = <<<EOD
        SELECT
            scq.f_item_id,
            COALESCE(MAX(comp.f_name), '') AS f_item_name,
            SUM(scq.f_qty) AS f_qty_used,
            SUM(scq.f_qty * IFNULL(scq.f_price, 0)) AS f_cogs_old,
            COUNT(*) AS f_rows
        FROM o_header oh
        INNER JOIN store_calc_queue scq ON scq.f_doc_sale_id = oh.f_id AND scq.f_item_id > 0
        $goodsJoin
        LEFT JOIN c_goods comp ON comp.f_id = scq.f_item_id
        WHERE oh.f_state = 2
          AND oh.f_datecash BETWEEN ? AND ?
          {$ctx["group_filter"]}
          {$ctx["goods_filter"]}
        GROUP BY scq.f_item_id
        ORDER BY f_item_name
        EOD;

        $rowsRaw = $this->db->select($sql, $ctx["bind_types"], $ctx["bind_values"])->fetch_all(MYSQLI_ASSOC);
        $allStoresLabel = Translator::t("All stores");
        $items = [];
        foreach ($rowsRaw as $r) {
            $items[] = [
                "f_store_id" => 0,
                "f_store_name" => $allStoresLabel,
                "f_item_id" => (int)$r["f_item_id"],
                "f_item_name" => (string)$r["f_item_name"],
                "f_qty_used" => money_fmt($r["f_qty_used"]),
                "f_cogs_old" => money_fmt($r["f_cogs_old"]),
                "f_rows" => (int)$r["f_rows"],
                "qty_used" => (float)$r["f_qty_used"],
                "cogs_old" => (float)$r["f_cogs_old"],
            ];
        }

        return [
            "date1" => $ctx["date1"],
            "date2" => $ctx["date2"],
            "goods_id" => $ctx["goods_id"],
            "items" => $items,
            "count" => count($items),
            "message" => empty($items)
                ? Translator::t("No sale components found for the selected period")
                : "",
        ];
    }

    /**
     * Period WAC for one item (all warehouses) + projected COGS for that component.
     */
    public function correctCogsItemPlan($params)
    {
        $ctx = $this->correctCogsContext($params);
        $itemId = (int)($params->item_id ?? 0);
        if ($itemId <= 0) {
            dieWithCode(Translator::t("Goods id is required"));
        }

        $qtyUsed = isset($params->qty_used) ? (float)$params->qty_used : null;
        $cogsOld = isset($params->cogs_old) ? (float)$params->cogs_old : null;
        $itemName = trim((string)($params->item_name ?? ""));
        $storeName = Translator::t("All stores");
        $rowsCount = (int)($params->rows ?? 0);

        if ($qtyUsed === null || $cogsOld === null || $itemName === "") {
            $stat = $this->correctCogsComponentStat($ctx, $itemId);
            if (!$stat) {
                return [
                    "ok" => false,
                    "f_store_id" => 0,
                    "f_item_id" => $itemId,
                    "reason" => Translator::t("No sale components found for the selected period"),
                ];
            }
            $qtyUsed = (float)$stat["qty_used"];
            $cogsOld = (float)$stat["cogs_old"];
            $itemName = (string)$stat["f_item_name"];
            $rowsCount = (int)$stat["f_rows"];
        }

        $avg = $this->periodAveragePriceOne($ctx["date1"], $ctx["date2_exclusive"], $itemId);
        if (empty($avg["ok"])) {
            return [
                "ok" => false,
                "f_store_id" => 0,
                "f_store_name" => $storeName,
                "f_item_id" => $itemId,
                "f_item_name" => $itemName,
                "f_qty_open" => money_fmt($avg["qty_open"]),
                "f_sum_open" => money_fmt($avg["sum_open"]),
                "f_qty_in" => money_fmt($avg["qty_in"]),
                "f_sum_in" => money_fmt($avg["sum_in"]),
                "f_avg_price" => money_fmt(0),
                "f_qty_used" => money_fmt($qtyUsed),
                "f_cogs_old" => money_fmt($cogsOld),
                "f_cogs_new" => money_fmt($cogsOld),
                "f_delta" => money_fmt(0),
                "f_rows" => $rowsCount,
                "avg_price" => 0.0,
                "cogs_old_num" => $cogsOld,
                "cogs_new_num" => $cogsOld,
                "reason" => Translator::t("Cannot compute average price (no opening stock and no receipts)"),
            ];
        }

        $newPrice = (float)$avg["price"];
        $cogsNew = $qtyUsed * $newPrice;

        return [
            "ok" => true,
            "f_store_id" => 0,
            "f_store_name" => $storeName,
            "f_item_id" => $itemId,
            "f_item_name" => $itemName,
            "f_qty_open" => money_fmt($avg["qty_open"]),
            "f_sum_open" => money_fmt($avg["sum_open"]),
            "f_qty_in" => money_fmt($avg["qty_in"]),
            "f_sum_in" => money_fmt($avg["sum_in"]),
            "f_avg_price" => money_fmt($newPrice),
            "f_qty_used" => money_fmt($qtyUsed),
            "f_cogs_old" => money_fmt($cogsOld),
            "f_cogs_new" => money_fmt($cogsNew),
            "f_delta" => money_fmt($cogsNew - $cogsOld),
            "f_rows" => $rowsCount,
            "avg_price" => $newPrice,
            "cogs_old_num" => $cogsOld,
            "cogs_new_num" => $cogsNew,
        ];
    }

    /**
     * Apply period WAC to one item for all warehouses in store_calc_queue for the period.
     */
    public function correctCogsApplyItem($params)
    {
        $ctx = $this->correctCogsContext($params);
        $itemId = (int)($params->item_id ?? 0);
        if ($itemId <= 0) {
            dieWithCode(Translator::t("Goods id is required"));
        }

        $price = isset($params->avg_price) ? (float)$params->avg_price : null;
        if ($price === null || $price < 0) {
            $avg = $this->periodAveragePriceOne($ctx["date1"], $ctx["date2_exclusive"], $itemId);
            if (empty($avg["ok"])) {
                dieWithCode(Translator::t("Cannot compute average price (no opening stock and no receipts)"));
            }
            $price = (float)$avg["price"];
        }

        $goodsJoin = "";
        if ($ctx["goods_id"] > 0 || $ctx["group_id"] > 0) {
            $goodsJoin = "INNER JOIN o_goods og ON og.f_id = scq.f_row_sale_id";
            if ($ctx["group_id"] > 0) {
                $goodsJoin .= " INNER JOIN c_goods soldg ON soldg.f_id = og.f_goods";
            }
        }

        $sql = <<<EOD
        UPDATE store_calc_queue scq
        INNER JOIN o_header oh ON oh.f_id = scq.f_doc_sale_id
        $goodsJoin
        SET scq.f_price = ?
        WHERE oh.f_state = 2
          AND oh.f_datecash BETWEEN ? AND ?
          {$ctx["group_filter"]}
          {$ctx["goods_filter"]}
          AND scq.f_item_id = ?
        EOD;

        $types = "d" . $ctx["bind_types"] . "i";
        $values = array_merge([$price], $ctx["bind_values"], [$itemId]);
        $this->db->select($sql, $types, $values, true);

        return [
            "ok" => true,
            "f_store_id" => 0,
            "f_item_id" => $itemId,
            "avg_price" => $price,
            "f_avg_price" => money_fmt($price),
        ];
    }

    /**
     * Light context for COGS correction (no JSON complimentary filters — those made the list hang).
     *
     * @return array{
     *   date1:string,date2:string,date2_exclusive:string,goods_id:int,group_id:int,
     *   group_filter:string,goods_filter:string,bind_types:string,bind_values:array
     * }
     */
    private function correctCogsContext($params): array
    {
        $filter = $this->normalizeFilter($params->filter ?? []);
        if (empty($filter) && (isset($params->date1) || isset($params->date2))) {
            $filter = (array)$params;
        }

        [$date1, $date2] = $this->resolveDates($filter);
        $date2Exclusive = date('Y-m-d', strtotime($date2 . ' +1 day'));

        $groupId = (int)($filter["group_id"] ?? $params->group_id ?? 0);
        $goodsId = (int)($params->goods_id ?? $filter["goods_id"] ?? 0);

        $groupFilter = ($groupId > 0) ? " AND soldg.f_group = ? " : "";
        $goodsFilter = ($goodsId > 0) ? " AND og.f_goods = ? " : "";

        $bindTypes = "ss";
        $bindValues = [$date1, $date2];
        if ($groupId > 0) {
            $bindTypes .= "i";
            $bindValues[] = $groupId;
        }
        if ($goodsId > 0) {
            $bindTypes .= "i";
            $bindValues[] = $goodsId;
        }

        return [
            "date1" => $date1,
            "date2" => $date2,
            "date2_exclusive" => $date2Exclusive,
            "goods_id" => $goodsId,
            "group_id" => $groupId,
            "group_filter" => $groupFilter,
            "goods_filter" => $goodsFilter,
            "bind_types" => $bindTypes,
            "bind_values" => $bindValues,
        ];
    }

    private function correctCogsComponentStat(array $ctx, int $itemId): ?array
    {
        $goodsJoin = "";
        if ($ctx["goods_id"] > 0 || $ctx["group_id"] > 0) {
            $goodsJoin = "INNER JOIN o_goods og ON og.f_id = scq.f_row_sale_id";
            if ($ctx["group_id"] > 0) {
                $goodsJoin .= " INNER JOIN c_goods soldg ON soldg.f_id = og.f_goods";
            }
        }

        $sql = <<<EOD
        SELECT
            COALESCE(MAX(comp.f_name), '') AS f_item_name,
            SUM(scq.f_qty) AS qty_used,
            SUM(scq.f_qty * IFNULL(scq.f_price, 0)) AS cogs_old,
            COUNT(*) AS f_rows
        FROM o_header oh
        INNER JOIN store_calc_queue scq ON scq.f_doc_sale_id = oh.f_id
        $goodsJoin
        LEFT JOIN c_goods comp ON comp.f_id = scq.f_item_id
        WHERE oh.f_state = 2
          AND oh.f_datecash BETWEEN ? AND ?
          {$ctx["group_filter"]}
          {$ctx["goods_filter"]}
          AND scq.f_item_id = ?
        EOD;
        $types = $ctx["bind_types"] . "i";
        $values = array_merge($ctx["bind_values"], [$itemId]);
        $row = $this->db->select($sql, $types, $values)->fetch_assoc();
        if (!$row || (int)($row["f_rows"] ?? 0) <= 0) {
            return null;
        }
        return $row;
    }

    /**
     * Period WAC for one item across ALL warehouses:
     * P = (opening_sum + receipts_sum) / (opening_qty + receipts_qty).
     * Sales before a mid-period purchase still get this period average (operator responsibility).
     */
    private function periodAveragePriceOne(string $date1, string $date2Exclusive, int $itemId): array
    {
        $openSql = <<<EOD
        SELECT
            SUM(m.f_qty_in - m.f_qty_out) AS f_qty,
            SUM((m.f_qty_in - m.f_qty_out) * IFNULL(m.f_price, 0)) AS f_sum
        FROM store_moves m
        INNER JOIN store_document sd ON sd.f_id = m.f_doc
        WHERE m.f_item_id = ?
          AND sd.f_status = 1 AND sd.f_doc_date < ?
        EOD;
        $open = $this->db->select($openSql, "is", [$itemId, $date1])->fetch_assoc();

        $inSql = <<<EOD
        SELECT
            SUM(m.f_qty_in) AS f_qty,
            SUM(m.f_qty_in * IFNULL(m.f_price, 0)) AS f_sum
        FROM store_moves m
        INNER JOIN store_document sd ON sd.f_id = m.f_doc
        WHERE m.f_item_id = ?
          AND m.f_qty_in > 0
          AND sd.f_status = 1 AND sd.f_doc_date >= ? AND sd.f_doc_date < ?
        EOD;
        $in = $this->db->select($inSql, "iss", [$itemId, $date1, $date2Exclusive])->fetch_assoc();

        $qtyOpen = (float)($open["f_qty"] ?? 0);
        $sumOpen = (float)($open["f_sum"] ?? 0);
        $qtyIn = (float)($in["f_qty"] ?? 0);
        $sumIn = (float)($in["f_sum"] ?? 0);
        $qtyBase = $qtyOpen + $qtyIn;
        $sumBase = $sumOpen + $sumIn;

        if (abs($qtyBase) < 0.0001) {
            return [
                "ok" => false,
                "qty_open" => $qtyOpen,
                "sum_open" => $sumOpen,
                "qty_in" => $qtyIn,
                "sum_in" => $sumIn,
                "price" => 0.0,
            ];
        }

        return [
            "ok" => true,
            "qty_open" => $qtyOpen,
            "sum_open" => $sumOpen,
            "qty_in" => $qtyIn,
            "sum_in" => $sumIn,
            "price" => round($sumBase / $qtyBase, 2),
        ];
    }

    /**
     * Current complectation/recipe of the goods (catalog prices).
     */
    public function recipe($params)
    {
        $goodsId = (int)($params->goods_id ?? $params->f_goods ?? 0);
        if ($goodsId <= 0) {
            dieWithCode(Translator::t("Goods id is required"));
        }

        $goods = $this->db->select(
            "SELECT COALESCE(f_name, '') AS f_name,
                    COALESCE(f_lastinputprice, 0) AS f_lastinputprice,
                    COALESCE(f_complectout, 1) AS f_complectout
             FROM c_goods WHERE f_id = ?",
            "i",
            [$goodsId]
        )->fetch_assoc();
        if (!$goods) {
            dieWithCode(Translator::t("Goods not found"));
        }

        $sql = <<<EOD
        SELECT
            c.f_goods AS f_item_id,
            COALESCE(g.f_name, '') AS f_name,
            COALESCE(u.f_name, '') AS f_unit,
            c.f_qty,
            COALESCE(g.f_lastinputprice, 0) AS f_price,
            (c.f_qty * COALESCE(g.f_lastinputprice, 0)) AS f_total
        FROM c_goods_complectation c
        LEFT JOIN c_goods g ON g.f_id = c.f_goods
        LEFT JOIN c_units u ON u.f_id = g.f_unit
        WHERE c.f_base = ?
        ORDER BY g.f_name
        EOD;
        $compRows = $this->db->select($sql, "i", [$goodsId])->fetch_all(MYSQLI_ASSOC);

        $recipeTotal = 0.0;
        $rows = [];
        foreach ($compRows as $c) {
            $total = (float)$c["f_total"];
            $recipeTotal += $total;
            $rows[] = [
                "f_item_id" => (int)$c["f_item_id"],
                "f_name" => (string)$c["f_name"],
                "f_unit" => (string)$c["f_unit"],
                "f_qty" => money_fmt($c["f_qty"]),
                "f_price" => money_fmt($c["f_price"]),
                "f_total" => money_fmt($total),
            ];
        }

        $outputQty = (float)($goods["f_complectout"] ?? 1);
        if ($outputQty < 0.001) {
            $outputQty = 1.0;
        }
        $costPerUnit = $recipeTotal / $outputQty;

        return [
            "title" => Translator::t("Recipe") . ": " . ($goods["f_name"] ?? ("#" . $goodsId)),
            "goods_id" => $goodsId,
            "goods_name" => (string)($goods["f_name"] ?? ""),
            "catalog_cost" => money_fmt($goods["f_lastinputprice"] ?? 0),
            "complect_out" => money_fmt($outputQty),
            "recipe_total" => money_fmt($recipeTotal),
            "cost_per_unit" => money_fmt($costPerUnit),
            "rows" => $rows,
        ];
    }

    public function GetItem($params)
    {
        require_once __DIR__ . "/../../waiter/order.php";
        $ord = new Order();
        return $ord->GetOrder($params->id);
    }

    private function getFilterConfig(int $viewMode = self::MODE_SOLD): array
    {
        return [
            ["type" => "viewmode", "name" => "viewmode", "label" => Translator::t("View mode"), "default" => self::MODE_SOLD, "values" => [
                ["label" => Translator::t("Sold items"), "value" => self::MODE_SOLD],
                ["label" => Translator::t("Complimentary"), "value" => self::MODE_COMPLIMENTARY],
                ["label" => Translator::t("Removed after service print"), "value" => self::MODE_REMOVED_AFTER_PRINT],
            ]],
            ["type" => "combobox", "name" => "summarize", "label" => Translator::t("Summarize"), "default" => 1, "values" => [
                ["label" => Translator::t("Yes"), "value" => 1],
                ["label" => Translator::t("No"), "value" => 0]
            ]],
            ["type" => "date", "name" => "date1", "label" => Translator::t("Date start")],
            ["type" => "date", "name" => "date2", "label" => Translator::t("Date end")],
            ["type" => "number", "name" => "session_id", "label" => Translator::t("Session id")],
            ["type" => "keyvalue", "name" => "group_id", "label" => Translator::t("Group"), "function" => "goods_group"],
            ["type" => "keyvalue", "name" => "goods_id", "label" => Translator::t("Goods"), "function" => "goods"],
            ["type" => "checkbox", "name" => "fiscal_receipt", "label" => Translator::t("Sold with fiscal receipt"), "default" => 0],
        ];
    }

    private function normalizeFilter($filterRaw): array
    {
        $filter = [];
        foreach ($filterRaw as $item) {
            $curr = (array)$item;
            foreach ($curr as $k => $v) {
                $filter[$k] = $v;
            }
        }
        return $filter;
    }

    private function resolveViewMode(array $src): int
    {
        $mode = (int)($src["viewmode"] ?? self::MODE_SOLD);
        if (!in_array($mode, [self::MODE_SOLD, self::MODE_COMPLIMENTARY, self::MODE_REMOVED_AFTER_PRINT], true)) {
            return self::MODE_SOLD;
        }
        return $mode;
    }

    private function resolveDates(array $filter): array
    {
        $date1 = isset($filter["date1"]) ? date('Y-m-d', strtotime($filter["date1"])) : date('Y-m-d');
        $date2 = isset($filter["date2"]) ? date('Y-m-d', strtotime($filter["date2"])) : date('Y-m-d');
        if (method_exists($this->db, 'escape')) {
            $date1 = $this->db->escape($date1);
            $date2 = $this->db->escape($date2);
        }
        return [$date1, $date2];
    }

    /**
     * Billed line amount: qty × price × (1 + service − discount).
     * Mirrors WaiterDish::total() / Order::CountAmounts — avoids stale o_goods.f_total.
     */
    private function sqlBillLineTotalExpr(): string
    {
        $jsonTrue = "LOWER(COALESCE(JSON_UNQUOTE(JSON_VALUE(%s, '%s')), 'false')) IN ('true', '1')";
        $countService = sprintf($jsonTrue, "og.f_data", "$.f_count_service");
        $countDiscount = sprintf($jsonTrue, "og.f_data", "$.f_count_discount");
        $serviceFactor = "CAST(COALESCE(NULLIF(JSON_VALUE(og.f_data, '$.f_service_factor'), ''),
            NULLIF(JSON_VALUE(oh.f_data, '$.f_service_factor'), ''), '0') AS DECIMAL(18,6))";
        $discountFactor = "ABS(CAST(COALESCE(NULLIF(JSON_VALUE(og.f_data, '$.f_discount_factor'), ''),
            NULLIF(JSON_VALUE(oh.f_data, '$.f_discount_factor'), ''), '0') AS DECIMAL(18,6)))";

        return "(og.f_qty * og.f_price * (1
            + CASE WHEN $countService THEN $serviceFactor ELSE 0 END
            - CASE WHEN $countDiscount THEN $discountFactor ELSE 0 END))";
    }

    /**
     * @return array{where: string}
     */
    private function modeSqlFilters(int $viewMode): array
    {
        // Item-level treat (Waiter: mark selected dishes).
        $itemComplimentary = "LOWER(COALESCE(JSON_UNQUOTE(JSON_VALUE(og.f_data, '$.f_complimentary')), 'false')) IN ('true', '1')";
        // Whole-order treat at payment (header f_amount_complimentary covers the bill; dishes stay unmarked).
        $orderComplimentaryAmount = "CAST(COALESCE(NULLIF(JSON_VALUE(oh.f_data, '$.f_amount_complimentary'), ''), '0') AS DECIMAL(18,2))";
        $orderComplimentary = "$orderComplimentaryAmount > 0
            AND $orderComplimentaryAmount >= CAST(oh.f_amounttotal AS DECIMAL(18,2)) - 0.009";
        $complimentaryExpr = "(($itemComplimentary) OR ($orderComplimentary))";

        // Same rule as Order::CountAmounts — package children are not bill lines.
        $notPackageChild = "NOT (og.f_parent IS NOT NULL AND og.f_parent != '' AND pkg.f_type = 5)";

        $printedExpr = "LOWER(COALESCE(JSON_UNQUOTE(JSON_VALUE(og.f_data, '$.f_printed')), 'false')) IN ('true', '1')";

        switch ($viewMode) {
            case self::MODE_COMPLIMENTARY:
                return [
                    "where" => "oh.f_state=2 AND og.f_state=1 AND $complimentaryExpr AND $notPackageChild",
                ];
            case self::MODE_REMOVED_AFTER_PRINT:
                // Printed remove → state Mistake(2) / Void(3). Unprinted remove → state 0.
                return [
                    "where" => "og.f_state IN (" . DISH_STATE_MISTAKE . ", " . DISH_STATE_VOID . ") AND $printedExpr AND $notPackageChild",
                ];
            case self::MODE_SOLD:
            default:
                // Paid sold lines only: exclude treats (separate view) and package children.
                return [
                    "where" => "oh.f_state=2 AND og.f_state=1 AND NOT ($complimentaryExpr) AND $notPackageChild",
                ];
        }
    }

    private function escapeLabel(string $label): string
    {
        return str_replace(["\\", "'"], ["\\\\", "''"], $label);
    }
}
