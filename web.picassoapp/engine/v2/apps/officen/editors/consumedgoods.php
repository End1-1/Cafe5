<?php
# © 2026 , Kudryashov Vasili
# Created: 2026-01-28 21:28:31
# Last Modified: 2026-01-28 21:28:34

class ConsumedGoods
{
    private $db;

    public function __construct($db)
    {
        $this->db = $db;
    }

    public function get($params)
    {
        // Editors / table tab: only "Only consumed goods" (flat). Dish trees go via getTreeReport.
        $filter = $this->normalizeFilter($params);
        $filterSql = $this->buildSaleFilters(
            $filter["date1"],
            $filter["date2"],
            $filter["group_id"],
            $filter["goods_id"],
            2
        );
        return $this->getOnlyConsumed($filterSql);
    }

    /**
     * Tree payload for QTreeView (NTreeWidget / Report contract).
     * Accepts either editors filter array or flat report params.
     *
     * @return array{cols:array,childcols:array,rows:array,sum:array,filter:array,widget:array,hiddencols:array,handler:array,presentation:string}
     */
    public function getTreeReport($params): array
    {
        $filter = $this->normalizeFilter($params);
        $summarize = (int)($filter["summarize"] ?? 1);
        if ($summarize === 2) {
            $summarize = 1;
            $filter["summarize"] = 1;
        }
        $filterSql = $this->buildSaleFilters(
            $filter["date1"],
            $filter["date2"],
            $filter["group_id"],
            $filter["goods_id"],
            $summarize
        );
        $payload = $summarize === 0
            ? $this->getDetailedDishesTree($filterSql)
            : $this->getSummarizedDishesTree($filterSql);
        $payload["filter"] = $this->treeFilterConfig($summarize);
        $payload["widget"] = [
            "title" => Translator::t("Consumed goods"),
            "icon" => "goods_store.png",
            "version" => 2,
        ];
        $payload["handler"] = [];
        $payload["hiddencols"] = [];
        $payload["presentation"] = "tree";
        return $payload;
    }

    /**
     * @return array{date1:string,date2:string,group_id:int,goods_id:int,summarize:int}
     */
    public function normalizeFilter($params): array
    {
        $filter = [];
        $filterRaw = $params->filter ?? null;
        if (is_array($filterRaw) || $filterRaw instanceof Traversable) {
            foreach ($filterRaw as $item) {
                foreach ((array)$item as $k => $v) {
                    if ($v !== '' && $v !== null) {
                        $filter[$k] = $v;
                    }
                }
            }
        }
        // Flat report / NFilterDlg body
        foreach (["date1", "date2", "group_id", "goods_id", "summarize", "group", "goods"] as $k) {
            if (!isset($filter[$k]) && isset($params->$k) && $params->$k !== '' && $params->$k !== null) {
                $filter[$k] = $params->$k;
            }
        }
        if (!isset($filter["group_id"]) && isset($filter["group"])) {
            $filter["group_id"] = $filter["group"];
        }
        if (!isset($filter["goods_id"]) && isset($filter["goods"])) {
            $filter["goods_id"] = $filter["goods"];
        }

        $date1 = date('Y-m-d', strtotime($filter["date1"] ?? 'now'));
        $date2 = date('Y-m-d', strtotime($filter["date2"] ?? 'now'));
        if ($date1 === '1970-01-01') {
            $date1 = date('Y-m-d');
        }
        if ($date2 === '1970-01-01') {
            $date2 = date('Y-m-d');
        }

        return [
            "date1" => $date1,
            "date2" => $date2,
            "group_id" => (int)($filter["group_id"] ?? 0),
            "goods_id" => (int)($filter["goods_id"] ?? 0),
            "summarize" => (int)($filter["summarize"] ?? 1),
        ];
    }

    /**
     * @return array{date_filter:string,group_filter_dish:string,group_filter_cons:string,goods_filter_dish:string,goods_filter_cons:string,bindtypes:string,bindvalues:array}
     */
    private function buildSaleFilters(string $date1, string $date2, int $group_id, int $goods_id, int $summarize): array
    {
        $bindtypes = "ss";
        $bindvalues = [$date1, $date2];
        $date_filter = " AND oh.f_datecash BETWEEN ? AND ? ";

        $group_filter_dish = "";
        $group_filter_cons = "";
        if ($group_id > 0) {
            if ($summarize === 2) {
                $group_filter_cons = " AND g2.f_group = ? ";
            } else {
                $group_filter_dish = " AND g.f_group = ? ";
            }
            $bindtypes .= "i";
            $bindvalues[] = $group_id;
        }

        $goods_filter_dish = "";
        $goods_filter_cons = "";
        if ($goods_id > 0) {
            if ($summarize === 2) {
                $goods_filter_cons = " AND g2.f_id = ? ";
                $bindtypes .= "i";
                $bindvalues[] = $goods_id;
            } else {
                $goods_filter_dish = " AND (g.f_id = ? OR EXISTS (SELECT 1 FROM store_calc_queue qg WHERE qg.f_row_sale_id = og.f_id AND qg.f_item_id = ?)) ";
                $goods_filter_cons = " AND (g.f_id = ? OR g2.f_id = ?) ";
                $bindtypes .= "ii";
                $bindvalues[] = $goods_id;
                $bindvalues[] = $goods_id;
            }
        }

        return [
            "date_filter" => $date_filter,
            "group_filter_dish" => $group_filter_dish,
            "group_filter_cons" => $group_filter_cons,
            "goods_filter_dish" => $goods_filter_dish,
            "goods_filter_cons" => $goods_filter_cons,
            "bindtypes" => $bindtypes,
            "bindvalues" => $bindvalues,
        ];
    }

    private function tableReportMeta(array $headers, array $sum, array $rows): array
    {
        return [
            "rows" => $rows,
            "toolbar" => ["delete" => false, "reload" => true, "filter" => true],
            "headers" => $headers,
            "hidden_columns" => [],
            "sum" => $sum,
            "presentation" => "table",
            "filter" => [
                ["type" => "date", "name" => "date1", "label" => Translator::t("Date start")],
                ["type" => "date", "name" => "date2", "label" => Translator::t("Date end")],
                ["type" => "keyvalue", "name" => "group_id", "label" => Translator::t("Group"), "function" => "goods_group"],
                ["type" => "keyvalue", "name" => "goods_id", "label" => Translator::t("Goods"), "function" => "goods"],
            ],
        ];
    }

    private function treeFilterConfig(int $summarize): array
    {
        return [
            [
                "type" => "combo",
                "title" => Translator::t("Summarize"),
                "field" => "summarize",
                "default" => $summarize === 0 ? 0 : 1,
                "values" => [
                    ["key" => Translator::t("Summarize dishes"), "value" => 1],
                    ["key" => Translator::t("Dont summarize dishes"), "value" => 0],
                ],
            ],
            ["type" => "date", "title" => Translator::t("Date start"), "field" => "date1"],
            ["type" => "date", "title" => Translator::t("Date end"), "field" => "date2"],
            ["type" => "keyvalue", "title" => Translator::t("Group"), "field" => "group_id", "filter" => "goodsgroup"],
            ["type" => "keyvalue", "title" => Translator::t("Goods"), "field" => "goods_id", "filter" => "goods"],
        ];
    }

    private function treeColumns(): array
    {
        return [
            Translator::t("Storage"),
            Translator::t("Group"),
            Translator::t("Goods code"),
            Translator::t("Item name"),
            Translator::t("Sold qty"),
            Translator::t("Sold sum"),
            Translator::t("Consumed qty"),
            Translator::t("Consumed amount"),
        ];
    }

    private function treeChildColumns(): array
    {
        return [
            Translator::t("Storage"),
            Translator::t("Group"),
            Translator::t("Goods code"),
            Translator::t("Consumed item"),
            Translator::t("Qty"),
            Translator::t("Amount"),
        ];
    }

    /** Mode 2 — only consumed goods (flat table). */
    private function getOnlyConsumed(array $f): array
    {
        $sql = <<<EOD
        SELECT
            st.f_name AS f_store_name,
            gr2.f_name AS f_group_name,
            g2.f_id AS f_goods_code,
            g2.f_name AS f_consumed_item_name,
            money_fmt(SUM(ogc.f_qty)) AS f_consumed_qty,
            money_fmt(SUM(ogc.f_qty * ogc.f_price)) AS f_consumed_total
        FROM store_calc_queue ogc
        LEFT JOIN c_storages st ON st.f_id = ogc.f_store_id
        LEFT JOIN c_goods g2 ON g2.f_id = ogc.f_item_id
        LEFT JOIN c_groups gr2 ON gr2.f_id = g2.f_group
        LEFT JOIN o_goods og ON og.f_id = ogc.f_row_sale_id
        LEFT JOIN o_header oh ON oh.f_id = og.f_header
        WHERE oh.f_state = 2 AND og.f_state = 1
        {$f["date_filter"]}
        {$f["group_filter_cons"]}
        {$f["goods_filter_cons"]}
        GROUP BY st.f_name, gr2.f_name, g2.f_id, g2.f_name
        ORDER BY st.f_name, gr2.f_name, g2.f_name
        EOD;

        $headers = [
            Translator::t("Storage"),
            Translator::t("Group"),
            Translator::t("Goods code"),
            Translator::t("Consumed item"),
            Translator::t("Consumed qty"),
            Translator::t("Consumed amount"),
        ];
        $rows = $this->db->select($sql, $f["bindtypes"], $f["bindvalues"])->fetch_all(MYSQLI_NUM);
        return $this->tableReportMeta($headers, [4, 5], $rows);
    }

    /**
     * Mode 1 — QTreeView: dish parent (sold + total cost) → consumed children.
     */
    private function getSummarizedDishesTree(array $f): array
    {
        $dishSql = <<<EOD
        SELECT
            g.f_id AS f_goods_id,
            COALESCE(gr.f_name, '') AS f_group_name,
            COALESCE(g.f_name, '') AS f_item_name,
            ROUND(SUM(og.f_qty), 4) AS f_qty,
            ROUND(SUM(og.f_total), 2) AS f_total
        FROM o_goods og
        INNER JOIN o_header oh ON oh.f_id = og.f_header
        INNER JOIN c_goods g ON g.f_id = og.f_goods
        LEFT JOIN c_groups gr ON gr.f_id = g.f_group
        WHERE oh.f_state = 2 AND og.f_state = 1
          AND EXISTS (
              SELECT 1 FROM store_calc_queue ogc WHERE ogc.f_row_sale_id = og.f_id
          )
        {$f["date_filter"]}
        {$f["group_filter_dish"]}
        {$f["goods_filter_dish"]}
        GROUP BY g.f_id, gr.f_name, g.f_name
        ORDER BY gr.f_name, g.f_name
        EOD;

        $consSql = <<<EOD
        SELECT
            g.f_id AS f_goods_id,
            COALESCE(st.f_name, '') AS f_store_name,
            COALESCE(gr2.f_name, '') AS f_group_name,
            COALESCE(g2.f_id, 0) AS f_consumed_code,
            COALESCE(g2.f_name, '') AS f_consumed_item_name,
            ROUND(SUM(ogc.f_qty), 4) AS f_consumed_qty,
            ROUND(SUM(ogc.f_qty * ogc.f_price), 2) AS f_consumed_total
        FROM store_calc_queue ogc
        INNER JOIN o_goods og ON og.f_id = ogc.f_row_sale_id
        INNER JOIN o_header oh ON oh.f_id = og.f_header
        LEFT JOIN c_storages st ON st.f_id = ogc.f_store_id
        LEFT JOIN c_goods g ON g.f_id = og.f_goods
        LEFT JOIN c_goods g2 ON g2.f_id = ogc.f_item_id
        LEFT JOIN c_groups gr2 ON gr2.f_id = g2.f_group
        WHERE oh.f_state = 2 AND og.f_state = 1
        {$f["date_filter"]}
        {$f["group_filter_dish"]}
        {$f["goods_filter_cons"]}
        GROUP BY g.f_id, st.f_name, gr2.f_name, g2.f_id, g2.f_name
        ORDER BY g.f_id, st.f_name, g2.f_name
        EOD;

        $dishes = $this->db->select($dishSql, $f["bindtypes"], $f["bindvalues"])->fetch_all(MYSQLI_ASSOC);
        $cons = $this->db->select($consSql, $f["bindtypes"], $f["bindvalues"])->fetch_all(MYSQLI_ASSOC);

        $consByGoods = [];
        foreach ($cons as $c) {
            $consByGoods[(int)$c["f_goods_id"]][] = $c;
        }

        $rows = [];
        foreach ($dishes as $d) {
            $gid = (int)$d["f_goods_id"];
            $children = [];
            $costTotal = 0.0;
            $consumedQtyTotal = 0.0;
            foreach ($consByGoods[$gid] ?? [] as $c) {
                $cq = (float)$c["f_consumed_qty"];
                $ct = (float)$c["f_consumed_total"];
                $consumedQtyTotal += $cq;
                $costTotal += $ct;
                $children[] = [
                    "data" => [
                        $c["f_store_name"],
                        $c["f_group_name"],
                        (int)$c["f_consumed_code"],
                        $c["f_consumed_item_name"],
                        "",
                        "",
                        $cq,
                        $ct,
                    ],
                    "children" => [],
                ];
            }
            $rows[] = [
                "data" => [
                    "",
                    $d["f_group_name"],
                    $gid,
                    $d["f_item_name"],
                    (float)$d["f_qty"],
                    (float)$d["f_total"],
                    $consumedQtyTotal,
                    $costTotal,
                ],
                "children" => $children,
            ];
        }

        return $this->treeReportMeta($rows);
    }

    /**
     * Mode 0 — QTreeView: sale line parent → recipe components.
     */
    private function getDetailedDishesTree(array $f): array
    {
        $dishSql = <<<EOD
        SELECT
            og.f_id AS f_sale_row_id,
            g.f_id AS f_goods_id,
            COALESCE(gr.f_name, '') AS f_group_name,
            COALESCE(g.f_name, '') AS f_item_name,
            ROUND(og.f_qty, 4) AS f_qty,
            ROUND(og.f_total, 2) AS f_total
        FROM o_goods og
        INNER JOIN o_header oh ON oh.f_id = og.f_header
        INNER JOIN c_goods g ON g.f_id = og.f_goods
        LEFT JOIN c_groups gr ON gr.f_id = g.f_group
        WHERE oh.f_state = 2 AND og.f_state = 1
          AND EXISTS (
              SELECT 1 FROM store_calc_queue ogc WHERE ogc.f_row_sale_id = og.f_id
          )
        {$f["date_filter"]}
        {$f["group_filter_dish"]}
        {$f["goods_filter_dish"]}
        ORDER BY gr.f_name, g.f_name, og.f_id
        EOD;

        $consSql = <<<EOD
        SELECT
            ogc.f_row_sale_id AS f_sale_row_id,
            COALESCE(st.f_name, '') AS f_store_name,
            COALESCE(gr2.f_name, '') AS f_group_name,
            COALESCE(g2.f_id, 0) AS f_consumed_code,
            COALESCE(g2.f_name, '') AS f_consumed_item_name,
            ROUND(ogc.f_qty, 4) AS f_consumed_qty,
            ROUND(ogc.f_qty * ogc.f_price, 2) AS f_consumed_total
        FROM store_calc_queue ogc
        INNER JOIN o_goods og ON og.f_id = ogc.f_row_sale_id
        INNER JOIN o_header oh ON oh.f_id = og.f_header
        LEFT JOIN c_storages st ON st.f_id = ogc.f_store_id
        LEFT JOIN c_goods g ON g.f_id = og.f_goods
        LEFT JOIN c_goods g2 ON g2.f_id = ogc.f_item_id
        LEFT JOIN c_groups gr2 ON gr2.f_id = g2.f_group
        WHERE oh.f_state = 2 AND og.f_state = 1
        {$f["date_filter"]}
        {$f["group_filter_dish"]}
        {$f["goods_filter_cons"]}
        ORDER BY ogc.f_row_sale_id, st.f_name, g2.f_name
        EOD;

        $dishes = $this->db->select($dishSql, $f["bindtypes"], $f["bindvalues"])->fetch_all(MYSQLI_ASSOC);
        $cons = $this->db->select($consSql, $f["bindtypes"], $f["bindvalues"])->fetch_all(MYSQLI_ASSOC);

        $consBySale = [];
        foreach ($cons as $c) {
            $consBySale[(string)$c["f_sale_row_id"]][] = $c;
        }

        $rows = [];
        foreach ($dishes as $d) {
            $sid = (string)$d["f_sale_row_id"];
            $children = [];
            $costTotal = 0.0;
            $consumedQtyTotal = 0.0;
            foreach ($consBySale[$sid] ?? [] as $c) {
                $cq = (float)$c["f_consumed_qty"];
                $ct = (float)$c["f_consumed_total"];
                $consumedQtyTotal += $cq;
                $costTotal += $ct;
                $children[] = [
                    "data" => [
                        $c["f_store_name"],
                        $c["f_group_name"],
                        (int)$c["f_consumed_code"],
                        $c["f_consumed_item_name"],
                        "",
                        "",
                        $cq,
                        $ct,
                    ],
                    "children" => [],
                ];
            }
            $rows[] = [
                "data" => [
                    "",
                    $d["f_group_name"],
                    (int)$d["f_goods_id"],
                    $d["f_item_name"],
                    (float)$d["f_qty"],
                    (float)$d["f_total"],
                    $consumedQtyTotal,
                    $costTotal,
                ],
                "children" => $children,
            ];
        }

        return $this->treeReportMeta($rows);
    }

    private function treeReportMeta(array $rows): array
    {
        return [
            "rows" => $rows,
            "cols" => $this->treeColumns(),
            "headers" => $this->treeColumns(),
            "childcols" => $this->treeChildColumns(),
            "sum" => [["4" => 0], ["5" => 0], ["6" => 0], ["7" => 0]],
            "presentation" => "tree",
            "toolbar" => ["delete" => false, "reload" => true, "filter" => true],
            "hidden_columns" => [],
            "filter" => $this->treeFilterConfig(1),
        ];
    }

    public function GetItem($params)
    {
        require_once __DIR__ . "/../../waiter/order.php";
        $ord = new Order();
        return $ord->GetOrder($params->id);
    }

    /**
     * Closed sale documents for the report period (for store output recalculation).
     */
    public function listSaleDocs($params)
    {
        $filterRaw = $params->filter ?? [];
        $filter = [];
        foreach ($filterRaw as $item) {
            foreach ((array)$item as $k => $v) {
                if ($v !== '' && $v !== null) {
                    $filter[$k] = $v;
                }
            }
        }

        $date1 = date('Y-m-d', strtotime($filter["date1"] ?? 'now'));
        $date2 = date('Y-m-d', strtotime($filter["date2"] ?? 'now'));
        if ($date1 === '1970-01-01') {
            $date1 = date('Y-m-d');
        }
        if ($date2 === '1970-01-01') {
            $date2 = date('Y-m-d');
        }

        $bindtypes = "ss";
        $bindvalues = [$date1, $date2];

        $sql = <<<EOD
        SELECT
            oh.f_id,
            oh.f_prefix,
            date_fmt(oh.f_datecash) AS f_date
        FROM o_header oh
        WHERE oh.f_state = 2
          AND oh.f_datecash BETWEEN ? AND ?
        ORDER BY oh.f_datecash, oh.f_prefix
        EOD;

        $rows = $this->db->select($sql, $bindtypes, $bindvalues)->fetch_all(MYSQLI_ASSOC);
        return [
            "docs" => $rows,
            "date1" => $date1,
            "date2" => $date2,
        ];
    }

    /**
     * Rollback store write-off for one sale and post again from current recipes.
     */
    public function recalcSale($params)
    {
        $id = trim((string)($params->id ?? ""));
        if ($id === "") {
            dieWithCode(Translator::t("Order id is required"));
        }
        require_once __DIR__ . "/../../waiter/order.php";
        $ord = new Order();
        $costDepend = !empty($params->cost_depend_on_service_and_discount);
        $ord->RecalculateStoreOutput($id, $costDepend);
        return [
            "id" => $id,
            "ok" => true,
        ];
    }

    /**
     * Recalculate store output for all closed sales in the report filter (async job + progress).
     * Returns a sync array when there is nothing to do; otherwise answers with job_id and keeps working.
     *
     * @return array|null
     */
    public function recalcSalesBatch($params)
    {
        require_once __DIR__ . "/../../../worker/async-job.php";
        require_once __DIR__ . "/../../waiter/order.php";

        $list = $this->listSaleDocs($params);
        $docs = $list["docs"] ?? [];
        if (empty($docs)) {
            return [
                "empty" => true,
                "ok" => 0,
                "total" => 0,
                "date1" => $list["date1"] ?? null,
                "date2" => $list["date2"] ?? null,
            ];
        }

        $costDepend = !empty($params->cost_depend_on_service_and_discount);
        $jobId = async_job_create($this->db, "consumed_recalc_sales", $this->db->currentUserId(), [
            "date1" => $list["date1"] ?? null,
            "date2" => $list["date2"] ?? null,
            "count" => count($docs),
        ]);
        async_job_respond_and_continue(["job_id" => $jobId]);
        async_job_run($this->db, $jobId, function () use ($docs, $costDepend, $jobId) {
            $total = count($docs);
            $ok = 0;
            $errors = [];
            $ord = new Order();
            $ord->setStoreRecalcThrow(true);
            $this->writeJobProgress($jobId, "sales", 0, $total, 0, 0);
            foreach ($docs as $i => $doc) {
                if (async_job_is_cancel_requested($this->db, $jobId)) {
                    $this->clearJobProgress($jobId);
                    return [
                        "ok" => $ok,
                        "total" => $total,
                        "processed" => $i,
                        "errors" => $errors,
                        "cancelled" => true,
                    ];
                }
                $id = trim((string)($doc["f_id"] ?? ""));
                $prefix = trim((string)($doc["f_prefix"] ?? ""));
                $label = $prefix !== "" ? $prefix : $id;
                if ($id === "") {
                    $errors[] = [
                        "id" => "",
                        "label" => $label,
                        "error" => Translator::t("Order id is required"),
                    ];
                    $this->writeJobProgress($jobId, "sales", $i + 1, $total, 0, 0);
                    continue;
                }
                try {
                    $ord->RecalculateStoreOutput($id, $costDepend);
                    $ok++;
                } catch (Throwable $e) {
                    try {
                        $ord->rollback();
                    } catch (Throwable $ignored) {
                    }
                    $errors[] = [
                        "id" => $id,
                        "label" => $label,
                        "error" => $e->getMessage(),
                    ];
                }
                // Progress every 5 docs (and last) — REPLACE each order was measurable overhead.
                if ((($i + 1) % 5) === 0 || ($i + 1) === $total) {
                    $this->writeJobProgress($jobId, "sales", $i + 1, $total, 0, 0);
                }
            }
            $this->clearJobProgress($jobId);
            return [
                "ok" => $ok,
                "total" => $total,
                "processed" => $total,
                "errors" => $errors,
            ];
        });
        return null;
    }

    private function writeJobProgress(string $jobId, string $stage, int $done, int $total, int $subDone, int $subTotal): void
    {
        $this->db->select(
            "replace into store_job_progress (f_id, f_stage, f_done, f_total, f_sub_done, f_sub_total) values (?, ?, ?, ?, ?, ?)",
            "ssiiii",
            [$jobId, $stage, $done, $total, $subDone, $subTotal],
            true
        );
    }

    private function clearJobProgress(string $jobId): void
    {
        $this->db->select("delete from store_job_progress where f_id=?", "s", [$jobId], true);
    }
}
