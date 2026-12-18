<?php
# © 2026 , Kudryashov Vasili

require_once __DIR__ . "/../../../worker/helper.php";
require_once __DIR__ . '/../../worker/dict-cash-operation-type.php';
require_once __DIR__ . "/../../worker/dict-payment.php";
require_once __DIR__ . "/../../worker/cash-ops-helper.php";

class Revenue
{
    private $db;

    public function __construct($db)
    {
        $this->db = $db;
    }

    public function get($params)
    {
        $filterRaw = $params->filter ?? [];
        $filter = [];
        foreach ($filterRaw as $item) {
            foreach ((array)$item as $k => $v) {
                $filter[$k] = $v;
            }
        }

        $currencyId = (int)($filter["currency"] ?? 1);
        if ($currencyId <= 0) $currencyId = 1;

        $viewMode = (int)($filter["viewmode"] ?? 1);

        switch ($viewMode) {
            case 1:
                return $this->getTotalCash($filter, $currencyId, "cashbox");
            case 2:
                return $this->getDetailedCash($filter, $currencyId, "cashbox");
            case 3:
                return $this->getDetailedCash($filter, $currencyId, "noncash");
            case 4:
                return $this->getShiftClosings($filter, $currencyId);
            case 5:
                require_once __DIR__ . "/cashdiscrepancies.php";
                $result = (new CashDiscrepancies($this->db))->listRows($filter, $currencyId);
                $result["filter"] = $this->getFilterConfig(5);
                return $result;
        }

        return ["rows" => [], "headers" => [], "filter" => $this->getFilterConfig()];
    }

    protected function getTotalCash($filter, $currencyId, string $scope = "cash")
    {
        if ($scope === "cashbox") {
            return $this->getTotalByMethod($filter, $currencyId);
        }

        $cashboxId = (int)($filter["cashbox"] ?? 0);
        $bindTypes = "i";
        $bindValues = [$currencyId];
        $cashFilter = "";

        if ($cashboxId > 0) {
            $cashFilter = " AND c.f_id = ? ";
            $bindTypes .= "i";
            $bindValues[] = $cashboxId;
        }

        $typeUnions = [];
        foreach ($this->cashboxVisiblePaymentTypeIds($scope) as $pt) {
            $typeUnions[] = "SELECT " . (int)$pt . " AS f_id";
        }
        $typeSql = implode(" UNION ALL ", $typeUnions);

        $sql = <<<EOD
    SELECT 
        c.f_id,
        c.f_name AS cashbox_name,
        COALESCE(NULLIF(c.f_name, ''), lp.f_value, CAST(pt.f_id AS CHAR)) AS payment_type,
        cur.f_name AS currency_name,
        money_fmt(IFNULL(SUM(op.f_debit), 0) - IFNULL(SUM(op.f_credit), 0)) AS balance
    FROM cash_box c
    CROSS JOIN e_currency cur ON cur.f_id = ?
    CROSS JOIN ($typeSql) pt
    LEFT JOIN cash_operations op ON op.f_cashbox_id = c.f_id
        AND op.f_currency_id = cur.f_id
        AND c.f_id = pt.f_id
    LEFT JOIN l_dictionary lp ON lp.f_dict_id = pt.f_id
        AND lp.f_dict = 'cash_payment_types' AND lp.f_lang = 'hy'
    WHERE 1=1 $cashFilter
    GROUP BY c.f_id, c.f_name, pt.f_id, lp.f_value, cur.f_name
    ORDER BY c.f_name, pt.f_id
    EOD;

        $rows = $this->db->select($sql, $bindTypes, $bindValues)->fetch_all(MYSQLI_NUM);
        $rows = $this->applyCashDrawerBalance($rows, 0, 4, $currencyId);
        return [
            "rows" => $rows,
            "headers" => [
                "ID",
                Translator::t("Cashbox"),
                Translator::t("Payment type"),
                Translator::t("Currency"),
                Translator::t("Balance"),
            ],
            "toolbar" => ["reload" => true, "filter" => true, "new" => true],
            "sum" => [4],
            "filter" => $this->getFilterConfig()
        ];
    }

    /**
     * One row per cashbox: the balance of operations on that cashbox.
     * The cashbox is the payment method.
     */
    private function getTotalByMethod($filter, $currencyId): array
    {
        $cashboxId = (int)($filter["cashbox"] ?? 0);
        $visible = array_map("intval", $this->cashboxVisiblePaymentTypeIds("cashbox"));
        if ($visible === []) {
            $visible = [PAYMENT_TYPE_CASH];
        }
        $visibleSql = implode(",", $visible);
        $bindTypes = "i";
        $bindValues = [$currencyId];
        $cashFilter = "";
        if ($cashboxId > 0) {
            $visibleSql = (string)$cashboxId;
        }

        $sql = <<<EOD
    SELECT
        c.f_id,
        COALESCE(NULLIF(TRIM(c.f_name), ''), lp.f_value, CAST(c.f_id AS CHAR)) AS cashbox_name,
        cur.f_name AS currency_name,
        money_fmt(IFNULL((
            SELECT SUM(op.f_debit) - SUM(op.f_credit)
            FROM cash_operations op
            WHERE op.f_currency_id = cur.f_id
              AND op.f_cashbox_id = c.f_id
        ), 0)) AS balance
    FROM cash_box c
    JOIN e_currency cur ON cur.f_id = ?
    LEFT JOIN l_dictionary lp ON lp.f_dict_id = c.f_id
        AND lp.f_dict = 'cash_payment_types' AND lp.f_lang = 'hy'
    WHERE c.f_id IN ($visibleSql) $cashFilter
    ORDER BY cashbox_name, c.f_id
    EOD;

        $rows = $this->db->select($sql, $bindTypes, $bindValues)->fetch_all(MYSQLI_NUM);
        $rows = $this->applyCashDrawerBalance($rows, 0, 3, $currencyId);
        return [
            "rows" => $rows,
            "headers" => [
                "ID",
                Translator::t("Cashbox"),
                Translator::t("Currency"),
                Translator::t("Balance"),
            ],
            "toolbar" => ["reload" => true, "filter" => true, "new" => true],
            "sum" => [3],
            "filter" => $this->getFilterConfig()
        ];
    }

    public function getDetailedCash($filter, $currencyId, string $scope = "cash")
    {
        $sessionId = (int)($filter["session_id"] ?? 0);
        $cashboxId = (int)($filter["cashbox"] ?? 0);
        $dateStart = (!empty($filter["date1"])) ? $filter["date1"] : '2000-01-01';
        $dateEnd = (!empty($filter["date2"])) ? $filter["date2"] : date('Y-m-d');
        $otherExpensesOnly = ($scope === "cash" || $scope === "cashbox")
            && (int)($filter['other_expenses'] ?? 0) === 1;
        $nonCash = $scope === "noncash";
        $multiType = !$otherExpensesOnly && ($scope === "cashbox" || $nonCash);

        $scopeSql = $this->paymentScopeSql($scope);
        if ($cashboxId > 0 && $scope === "cashbox") {
            $scopeSql = "";
        }
        $baseWhere = " op.f_currency_id = ? " . $scopeSql;
        $baseParams = [$currencyId];
        $baseTypes = "i";

        if ($sessionId > 0) {
            $baseWhere .= " AND op.f_session_id = ? ";
            $baseParams[] = $sessionId;
            $baseTypes .= "i";
        } elseif ($cashboxId > 0) {
            $baseWhere .= " AND op.f_cashbox_id = ? ";
            $baseParams[] = $cashboxId;
            $baseTypes .= "i";
        }

        if ($otherExpensesOnly) {
            $baseWhere .= ' AND (op.f_order_id IS NULL OR TRIM(op.f_order_id) = \'\')';
            $baseWhere .= ' AND op.f_operation_type IN ('
                . CASH_OP_TOTAL_EXPENSES . ','
                . CASH_OP_DEBT_REPAYMENT . ','
                . CASH_OP_UTILITIES . ','
                . CASH_OP_CASH_SHORTAGE
                . ')';
            $baseWhere .= ' AND (op.f_credit > 0 OR op.f_debit > 0)';
        }

        $openingByType = [];
        $openingTypeName = [];
        $session = null;
        if ($sessionId > 0) {
            $session = $this->db->select(
                "SELECT cs.f_id, cs.f_amount_open, cs.f_date_open, cs.f_cashbox_id,
                    COALESCE(cs.f_open_counted, 0) AS f_open_counted,
                    COALESCE(NULLIF(cb.f_name, ''), '') AS cashbox_name
                 FROM cash_session cs
                 LEFT JOIN cash_box cb ON cb.f_id = cs.f_cashbox_id
                 WHERE cs.f_id = ?",
                "i",
                [$sessionId]
            )->fetch_assoc();
            if ($session && !$otherExpensesOnly) {
                $pt = (int)$session["f_cashbox_id"];
                if ($pt <= 0) {
                    $pt = 1;
                }
                $openingByType[$pt] = payment_type_is_cash($this->db, $pt)
                    ? cash_ops_resolve_amount_open($this->db, $session)
                    : (float)$session["f_amount_open"];
                $openingTypeName[$pt] = (string)$session["cashbox_name"];
                if (!empty($session["f_date_open"])) {
                    $dateStart = date("Y-m-d", strtotime((string)$session["f_date_open"]));
                }
            }
        } elseif (!$otherExpensesOnly) {
            $sqlStart = "SELECT COALESCE(cb.f_id, 1),
                    COALESCE(MAX(NULLIF(cb.f_name, '')), MAX(lp.f_value), ''),
                    SUM(op.f_debit) - SUM(op.f_credit)
                FROM cash_operations op
                LEFT JOIN cash_box cb ON cb.f_id = op.f_cashbox_id
                LEFT JOIN l_dictionary lp ON lp.f_dict_id = cb.f_id
                    AND lp.f_dict = 'cash_payment_types' AND lp.f_lang = 'hy'
                WHERE $baseWhere AND op.f_datetime < ?
                GROUP BY COALESCE(cb.f_id, 1)";
            $paramsStart = $baseParams;
            $paramsStart[] = $dateStart . " 00:00:00";
            $typesStart = $baseTypes . "s";

            $resStart = $this->db->select($sqlStart, $typesStart, $paramsStart)->fetch_all(MYSQLI_NUM);
            foreach ($resStart as $startRow) {
                $pt = (int)$startRow[0];
                $openingByType[$pt] = (float)($startRow[2] ?? 0);
                $openingTypeName[$pt] = (string)$startRow[1];
            }
        }
        if (!$nonCash && $sessionId <= 0 && !isset($openingByType[1])) {
            $openingByType[1] = 0.0;
        }
        if ($sessionId <= 0) {
            $beforePeriod = date("Y-m-d H:i:s", strtotime($dateStart . " 00:00:00") - 1);
            foreach (array_keys($openingByType) as $pt) {
                if (payment_type_is_cash($this->db, (int)$pt)) {
                    $openingByType[$pt] = cash_ops_drawer_balance($this->db, (int)$pt, $currencyId, $beforePeriod);
                }
            }
        }
        foreach ($openingByType as $pt => $_) {
            if (!isset($openingTypeName[$pt]) || $openingTypeName[$pt] === "") {
                $openingTypeName[$pt] = payment_type_name($this->db, (int)$pt);
            }
        }

        // 2. Список операций
        $sqlOps = <<<EOD
    SELECT 
        op.f_id,                     -- index 0 (для редактирования)
        COALESCE(lot.f_value, CAST(op.f_operation_type AS CHAR)) AS f_operation_type_name,
        op.f_operation_type,         -- index 2 (id)
        op.f_order_id,               -- index 3 (UUID заказа; пусто = прямая кассовая операция)
        op.f_datetime,               -- index 4
        TRIM(CONCAT(u.f_last, ' ', LEFT(u.f_first, 1), '.')) AS operator_name, -- index 5
        COALESCE(NULLIF(cb.f_name, ''), lp.f_value) as payment_type,  -- index 6
        money_fmt(op.f_debit) as d_f, -- index 7
        money_fmt(op.f_credit) as c_f, -- index 8
        op.f_comment,                -- index 9
        op.f_debit,                  -- index 10 (raw)
        op.f_credit,                 -- index 11 (raw)
        COALESCE(cb.f_id, 1), -- index 12
        COALESCE(op.f_affects_float, 0), -- index 13
        COALESCE(op.f_session_id, 0) -- index 14
    FROM cash_operations op
    LEFT JOIN cash_box cb ON cb.f_id = op.f_cashbox_id
    LEFT JOIN l_dictionary lot ON lot.f_dict_id = op.f_operation_type AND lot.f_dict = 'cash_operations_types' AND lot.f_lang = 'hy'
    LEFT JOIN s_user u ON u.f_id = op.f_user
    LEFT JOIN l_dictionary lp ON lp.f_dict_id = cb.f_id AND lp.f_dict = 'cash_payment_types' AND lp.f_lang = 'hy'
    WHERE $baseWhere
    EOD;
        $paramsOps = $baseParams;
        $typesOps = $baseTypes;
        if ($sessionId <= 0) {
            $sqlOps .= " AND op.f_datetime BETWEEN ? AND ? ";
            $paramsOps[] = $dateStart . " 00:00:00";
            $paramsOps[] = $dateEnd . " 23:59:59";
            $typesOps .= "ss";
        }
        $sqlOps .= " ORDER BY op.f_datetime ASC, op.f_id ASC";

        $dbRows = $this->db->select($sqlOps, $typesOps, $paramsOps)->fetch_all(MYSQLI_NUM);
        $countSnaps = $otherExpensesOnly ? [] : $this->cashCountSnaps($sessionId, $cashboxId, $dateStart, $dateEnd, $currencyId);
        $snapIndex = 0;

        $rows = [];
        $balanceByType = $openingByType;

        if (!$otherExpensesOnly && !$multiType) {
            $rows[] = [
                "",
                "",
                "",
                "",
                $dateStart . " 00:00:00",
                "",
                Translator::t("OPENING BALANCE"),
                "",
                "",
                "",
                number_format((float)($openingByType[1] ?? 0), 2, '.', ' ')
            ];
        } elseif ($multiType) {
            if ($cashboxId > 0) {
                $openingTypes = [$cashboxId];
            } elseif ($scope === "cashbox") {
                $openingTypes = $this->cashboxVisiblePaymentTypeIds("cashbox");
            } else {
                $openingTypes = array_keys($openingByType);
            }
            foreach ($openingTypes as $pt) {
                $pt = (int)$pt;
                $opening = (float)($openingByType[$pt] ?? 0);
                if ($scope === "noncash" && abs($opening) < 0.0001) {
                    continue;
                }
                $rows[] = [
                    "",
                    "",
                    "",
                    "",
                    $dateStart . " 00:00:00",
                    "",
                    Translator::t("OPENING BALANCE"),
                    !empty($openingTypeName[$pt])
                        ? $openingTypeName[$pt]
                        : payment_type_name($this->db, $pt),
                    "",
                    "",
                    number_format($opening, 2, '.', ' ')
                ];
            }
        }

        foreach ($dbRows as $dbRow) {
            $operator    = $dbRow[5];
            $paymentType = $dbRow[6];
            $debitFmt    = $dbRow[7];
            $creditFmt   = $dbRow[8];
            $comment     = translate_cash_operation_comment((string)$dbRow[9]);
            $debitRaw    = (float)$dbRow[10];
            $creditRaw   = (float)$dbRow[11];

            $opType = (int)$dbRow[2];
            $opTime = (string)$dbRow[4];
            if (!$otherExpensesOnly) {
                $this->applyCashCountSnapsBefore($rows, $balanceByType, $countSnaps, $snapIndex, $opTime, false);
            }

            if (is_array($session) && self::isOpenCountSnapshot($session, [
                "f_order_id" => (string)$dbRow[3],
                "f_datetime" => (string)$dbRow[4],
                "f_comment" => (string)$dbRow[9],
                "f_debit" => $debitRaw,
                "f_credit" => $creditRaw,
            ])) {
                continue;
            }

            if ($otherExpensesOnly) {
                $expenseAmt = max($creditRaw, $debitRaw);
                $rows[] = [
                    $dbRow[0],
                    $dbRow[1],
                    $dbRow[2],
                    $dbRow[3],
                    $dbRow[4],
                    $operator,
                    $comment,
                    $paymentType,
                    "",
                    $expenseAmt > 0.009 ? money_fmt_php($expenseAmt) : "-",
                    "",
                ];
                continue;
            }

            $paymentTypeId = (int)$dbRow[12];
            if ($paymentTypeId <= 0) {
                $paymentTypeId = 1;
            }
            $currentBalance = (float)($balanceByType[$paymentTypeId] ?? 0);
            $isCash = payment_type_is_cash($this->db, $paymentTypeId);
            $isCountGap = $opType === CASH_OP_CASH_SHORTAGE || $opType === CASH_OP_CASH_OVERAGE;
            if ($isCash && $isCountGap) {
                $currentBalance += ($debitRaw - $creditRaw);
                $snapBalance = $this->cashCountSnapBalance($countSnaps, (int)($dbRow[14] ?? 0), $opTime);
                if ($snapBalance !== null) {
                    $currentBalance = $snapBalance;
                }
            } elseif (!$isCash || cash_ops_row_moves_drawer([
                "f_operation_type" => $opType,
                "f_affects_float" => (int)($dbRow[13] ?? 0),
                "f_session_id" => (int)($dbRow[14] ?? 0),
            ])) {
                $currentBalance += ($debitRaw - $creditRaw);
            }
            $balanceByType[$paymentTypeId] = $currentBalance;

            $rows[] = [
                $dbRow[0], // f_id
                $dbRow[1], // operation type name
                $dbRow[2], // f_operation_type id
                $dbRow[3], // f_order_id
                $dbRow[4], // f_datetime
                $operator,
                $comment,
                $paymentType,
                ($debitRaw > 0) ? $debitFmt : "",
                ($creditRaw > 0) ? $creditFmt : "-",
                money_fmt_php($currentBalance, 2, '.', ' ')
            ];
        }

        if (!$otherExpensesOnly) {
            $this->applyCashCountSnapsBefore($rows, $balanceByType, $countSnaps, $snapIndex, $dateEnd . " 23:59:59", true);
        }

        return [
            "rows" => $rows,
            "hidden_columns" => $otherExpensesOnly ? [0, 2, 3, 10] : [0, 2, 3],
            "headers" => [
                Translator::t("Id"),
                Translator::t("Type"),
                "TypeId",
                "UUID",
                Translator::t("DateTime"),
                Translator::t("Operator"),
                Translator::t("Comment"),
                Translator::t("Cashbox"),
                Translator::t("Income"),
                Translator::t("Outcome"),
                Translator::t("Balance")
            ],
            "toolbar" => ["reload" => true, "filter" => true, "new" => true],
            "sum" => $otherExpensesOnly ? [9] : [8, 9, 10],
            "filter" => $this->getFilterConfig($nonCash ? 3 : 2)
        ];
    }

    protected function getShiftClosings($filter, $currencyId)
    {
        $sessionId = (int)($filter["session_id"] ?? 0);
        $cashboxId = (int)($filter["cashbox"] ?? 0);
        $dateStart = (!empty($filter["date1"])) ? $filter["date1"] : "2000-01-01";
        $dateEnd = (!empty($filter["date2"])) ? $filter["date2"] : date("Y-m-d");

        $sql = <<<SQL
        SELECT cs.f_id, cs.f_state, cb.f_name, cs.f_date_open, cs.f_date_close,
            cs.f_amount_open, cs.f_amount_fact, cs.f_amount_expected, cs.f_amount_difference,
            COALESCE(cs.f_cash_counted, 0) AS f_cash_counted,
            TRIM(CONCAT(COALESCE(u.f_last, ''), ' ', LEFT(COALESCE(u.f_first, ''), 1), '.')) AS closer
        FROM cash_session cs
        INNER JOIN cash_box cb ON cb.f_id = cs.f_cashbox_id
        LEFT JOIN s_user u ON u.f_id = cs.f_user_close
        SQL;
        if ($sessionId > 0) {
            $sql .= " WHERE cs.f_id = ? ";
            $types = "i";
            $values = [$sessionId];
        } else {
            // Closed shifts by close date; currently open shifts always included.
            $sql .= " WHERE COALESCE(cb.f_currency_id, 1) = ?
          AND (
            cs.f_state = 1
            OR (cs.f_state = 2 AND CAST(cs.f_date_close AS DATE) BETWEEN ? AND ?)
          ) ";
            $types = "iss";
            $values = [$currencyId, $dateStart, $dateEnd];
            if ($cashboxId > 0) {
                $sql .= " AND cs.f_cashbox_id = ? ";
                $types .= "i";
                $values[] = $cashboxId;
            }
        }
        $stationBoxes = $this->stationCashCashboxIds();
        $sql .= " AND cs.f_cashbox_id IN (" . implode(",", $stationBoxes) . ") ";
        $sql .= " ORDER BY cs.f_date_open ASC, cs.f_id ASC ";
        $sessions = $this->db->select($sql, $types, $values)->fetch_all(MYSQLI_ASSOC);

        $opsBySession = [];
        if ($sessions) {
            $ids = [];
            foreach ($sessions as $session) {
                $ids[] = (int)$session["f_id"];
            }
            $in = implode(",", $ids);
            $stationBoxIn = implode(",", $stationBoxes);
            $opSql = <<<SQL
            SELECT op.f_id, op.f_session_id, op.f_datetime, op.f_operation_type, op.f_affects_float,
                COALESCE(op.f_order_id, '') AS f_order_id,
                COALESCE(lot.f_value, '') AS type_name,
                op.f_comment, op.f_debit, op.f_credit,
                TRIM(CONCAT(COALESCE(u.f_last, ''), ' ', LEFT(COALESCE(u.f_first, ''), 1), '.')) AS operator_name,
                COALESCE(NULLIF(TRIM(p.f_taxname), ''), NULLIF(TRIM(p.f_name), ''), '') AS partner_name,
                JSON_UNQUOTE(JSON_EXTRACT(sd.f_data, '$.create_date')) AS store_create_date,
                sd.f_doc_date AS store_doc_date
            FROM cash_operations op
            LEFT JOIN cash_box cb ON cb.f_id = op.f_cashbox_id
            LEFT JOIN l_dictionary lot ON lot.f_dict_id = op.f_operation_type
                AND lot.f_dict = 'cash_operations_types' AND lot.f_lang = 'hy'
            LEFT JOIN s_user u ON u.f_id = op.f_user
            LEFT JOIN store_document sd ON sd.f_id = op.f_order_id AND sd.f_doc_type = 1
            LEFT JOIN c_partners p ON p.f_id = sd.f_partner
            WHERE op.f_session_id IN ($in)
              AND op.f_cashbox_id IN ($stationBoxIn)
              AND op.f_operation_type NOT IN (
            SQL;
            $opSql .= CASH_OP_CASH_SHORTAGE . "," . CASH_OP_CASH_OVERAGE . ")
            ORDER BY op.f_datetime ASC, op.f_id ASC";
            $ops = $this->db->select($opSql)->fetch_all(MYSQLI_ASSOC);
            foreach ($ops as $op) {
                $opsBySession[(int)$op["f_session_id"]][] = $op;
            }
            foreach ($opsBySession as &$sessionOps) {
                $sessionOps = self::groupShiftOps($sessionOps);
            }
            unset($sessionOps);
        }

        $rows = [];
        $first = true;
        foreach ($sessions as $session) {
            if (!$first) {
                $rows[] = ["", "", "", "", "", "", "", ""];
            }
            $first = false;
            $sid = (int)$session["f_id"];
            $isOpen = (int)($session["f_state"] ?? 0) === 1;
            $cashbox = (string)$session["f_name"];
            $opened = (string)$session["f_date_open"];
            $closed = $isOpen ? Translator::t("Open") : (string)$session["f_date_close"];
            $closer = trim((string)$session["closer"], " .");
            $title = Translator::t("Shift") . " #" . $sid
                . "  " . Translator::t("Date open") . " " . $opened
                . "  " . Translator::t("Date close") . " " . $closed;
            if ($closer !== "") {
                $title .= "  " . $closer;
            }
            $rows[] = ["", $cashbox, $closed, $title, "", "", "", ""];

            $opening = (float)$session["f_amount_open"];
            $balance = $opening;
            $rows[] = [
                "",
                $cashbox,
                $opened,
                Translator::t("OPENING BALANCE"),
                "",
                "",
                "",
                money_fmt_php($opening),
            ];

            $currentGroup = null;
            foreach ($opsBySession[$sid] ?? [] as $op) {
                if (self::isOpenCountSnapshot($session, $op)) {
                    continue;
                }
                $groupKey = self::shiftOpGroupKey((int)$op["f_operation_type"]);
                if ($groupKey !== $currentGroup) {
                    $currentGroup = $groupKey;
                    $rows[] = [
                        "",
                        $cashbox,
                        "",
                        "— " . self::shiftOpGroupTitle($groupKey) . " —",
                        "",
                        "",
                        "",
                        "",
                    ];
                }
                $debit = (float)$op["f_debit"];
                $credit = (float)$op["f_credit"];
                $balance += $debit - $credit;
                $comment = translate_cash_operation_comment((string)$op["f_comment"]);
                $typeName = trim((string)$op["type_name"]);
                $isOpenCount = (int)$op["f_affects_float"] === 1
                    && in_array((int)$op["f_operation_type"], [CASH_OP_CASH_SHORTAGE, CASH_OP_CASH_OVERAGE], true);
                if ($isOpenCount && $comment !== "") {
                    $desc = $comment;
                } else {
                    $desc = $typeName !== "" ? $typeName : $comment;
                    if ($typeName !== "" && $comment !== "" && $comment !== $typeName) {
                        $desc .= " — " . $comment;
                    }
                }
                $operator = trim((string)$op["operator_name"], " .");
                if ($operator !== "") {
                    $desc .= " (" . $operator . ")";
                }
                $partnerName = "";
                if ((int)$op["f_operation_type"] === CASH_OP_PURCHASING_COSTS
                    || (!empty($op["partner_name"]) && (float)$op["f_credit"] > 0.009)) {
                    $partnerName = trim((string)($op["partner_name"] ?? ""));
                }
                $rows[] = [
                    "",
                    $cashbox,
                    self::shiftOpDisplayDateTime($op),
                    $desc,
                    $partnerName,
                    $debit > 0.009 ? money_fmt_php($debit) : "",
                    $credit > 0.009 ? money_fmt_php($credit) : "",
                    money_fmt_php($balance),
                ];
            }

            $expected = $isOpen
                ? cash_ops_session_expected_cash($this->db, $sid, $opening)
                : (float)$session["f_amount_expected"];
            $rows[] = [
                "",
                $cashbox,
                $closed,
                Translator::t("Expected cash"),
                "",
                "",
                "",
                money_fmt_php($expected),
            ];

            if ($isOpen) {
                $rows[] = [
                    "",
                    $cashbox,
                    $closed,
                    Translator::t("Shift is open"),
                    "",
                    "",
                    "",
                    "",
                ];
                continue;
            }

            $counted = (int)$session["f_cash_counted"] === 1;
            if (!$counted) {
                $rows[] = [
                    "",
                    $cashbox,
                    $closed,
                    Translator::t("Cash was not counted"),
                    "",
                    "",
                    "",
                    "",
                ];
                continue;
            }

            $fact = (float)$session["f_amount_fact"];
            $diff = (float)$session["f_amount_difference"];
            $rows[] = [
                "",
                $cashbox,
                $closed,
                Translator::t("Counted cash"),
                "",
                "",
                "",
                money_fmt_php($fact),
            ];
            if (abs($diff) < 0.009) {
                $result = Translator::t("Balanced");
                $resultAmount = 0.0;
            } elseif ($diff > 0) {
                $result = Translator::t("Cash Overage");
                $resultAmount = $diff;
            } else {
                $result = Translator::t("Cash Shortage");
                $resultAmount = abs($diff);
            }
            $rows[] = [
                "",
                $cashbox,
                $closed,
                $result,
                "",
                "",
                "",
                money_fmt_php($resultAmount),
            ];
        }

        return [
            "rows" => $rows,
            "hidden_columns" => [0],
            "headers" => [
                "ID",
                Translator::t("Cashbox"),
                Translator::t("DateTime"),
                Translator::t("Comment"),
                Translator::t("Supplier"),
                Translator::t("Income"),
                Translator::t("Outcome"),
                Translator::t("Balance"),
            ],
            "toolbar" => ["reload" => true, "filter" => true],
            "sum" => [5, 6],
            "filter" => $this->getFilterConfig(4),
        ];
    }

    /**
     * Cashboxes chosen on workstations as the cash drawer (f_cashbox_id).
     * Card, bank and other payment-method cashboxes are not shift drawers.
     *
     * @return list<int>
     */
    private function stationCashCashboxIds(): array
    {
        $ids = [];
        $rows = $this->db->select("SELECT f_config FROM workstations")->fetch_all(MYSQLI_ASSOC);
        foreach ($rows as $row) {
            $cfg = json_decode((string)($row["f_config"] ?? ""), true);
            if (!is_array($cfg)) {
                continue;
            }
            $id = (int)($cfg["f_cashbox_id"] ?? 0);
            if ($id > 0) {
                $ids[$id] = $id;
            }
        }
        if (!$ids) {
            try {
                $fallback = $this->db->select(
                    "SELECT f_id FROM cash_box WHERE COALESCE(f_is_cash, 0) <> 0"
                )->fetch_all(MYSQLI_ASSOC);
            } catch (Throwable $e) {
                $fallback = [];
            }
            foreach ($fallback as $r) {
                $id = (int)$r["f_id"];
                if ($id > 0) {
                    $ids[$id] = $id;
                }
            }
        }
        if (!$ids) {
            $ids[1] = 1;
        }
        return array_values($ids);
    }

    /**
     * Shift operations dated before the report period still belong to that shift's cash.
     *
     * @return list<array{time:string,cashbox_id:int,net:float}>
     */
    private function cashSessionCarryBeforePeriod(int $cashboxId, int $currencyId, string $dateStart, string $dateEnd): array
    {
        $from = $dateStart . " 00:00:00";
        $to = $dateEnd . " 23:59:59";
        $sql = "SELECT cs.f_date_open, op.f_cashbox_id,
                       SUM(op.f_debit - op.f_credit) AS f_net
                FROM cash_operations op
                INNER JOIN cash_session cs ON cs.f_id = op.f_session_id
                WHERE op.f_currency_id = ?
                  AND op.f_datetime < cs.f_date_open
                  AND cs.f_date_open >= ?
                  AND cs.f_date_open <= ?
                  AND op.f_affects_float = 1
                  AND op.f_operation_type NOT IN (?, ?)";
        $types = "issii";
        $args = [$currencyId, $from, $to, CASH_OP_CASH_SHORTAGE, CASH_OP_CASH_OVERAGE];
        if ($cashboxId > 0) {
            $sql .= " AND op.f_cashbox_id = ?";
            $types .= "i";
            $args[] = $cashboxId;
        }
        $sql .= " GROUP BY cs.f_id, cs.f_date_open, op.f_cashbox_id ORDER BY cs.f_date_open ASC";
        $rows = $this->db->select($sql, $types, $args)->fetch_all(MYSQLI_ASSOC);
        $carry = [];
        foreach ($rows as $row) {
            $boxId = (int)($row["f_cashbox_id"] ?? 0);
            if ($boxId <= 0 || !payment_type_is_cash($this->db, $boxId)) {
                continue;
            }
            $carry[] = [
                "time" => (string)$row["f_date_open"],
                "cashbox_id" => $boxId,
                "net" => (float)$row["f_net"],
            ];
        }
        return $carry;
    }

    /**
     * @param array<int,float> $balanceByType
     * @param list<array{time:string,cashbox_id:int,net:float}> $carry
     */
    private function applyCashSessionCarryBefore(array &$balanceByType, array $carry, int &$carryIndex, string $until, bool $inclusive): void
    {
        while ($carryIndex < count($carry)) {
            $item = $carry[$carryIndex];
            $cmp = strcmp($item["time"], $until);
            if ($cmp > 0 || ($cmp === 0 && !$inclusive)) {
                break;
            }
            $carryIndex++;
            $boxId = (int)$item["cashbox_id"];
            $balanceByType[$boxId] = round((float)($balanceByType[$boxId] ?? 0) + (float)$item["net"], 2);
        }
    }

    /**
     * Counted open and close set the cash balance base.
     *
     * @return list<array{time:string,cashbox_id:int,cashbox_name:string,balance:float,session_id:int}>
     */
    private function cashCountSnaps(int $sessionId, int $cashboxId, string $dateStart, string $dateEnd, int $currencyId): array
    {
        $sql = "SELECT cs.f_id, cs.f_cashbox_id, cs.f_date_open, cs.f_date_close, cs.f_state,
                       cs.f_amount_open, cs.f_amount_fact,
                       COALESCE(cs.f_open_counted, 0) AS f_open_counted,
                       COALESCE(cs.f_cash_counted, 0) AS f_cash_counted,
                       COALESCE(NULLIF(cb.f_name, ''), '') AS cashbox_name
                FROM cash_session cs
                LEFT JOIN cash_box cb ON cb.f_id = cs.f_cashbox_id
                WHERE 1=1";
        $types = "";
        $args = [];
        if ($sessionId > 0) {
            $sql .= " AND cs.f_id = ?";
            $types .= "i";
            $args[] = $sessionId;
        } else {
            $sql .= " AND ((cs.f_date_open BETWEEN ? AND ?) OR (cs.f_date_close BETWEEN ? AND ?))";
            $types .= "ssss";
            $from = $dateStart . " 00:00:00";
            $to = $dateEnd . " 23:59:59";
            array_push($args, $from, $to, $from, $to);
            if ($cashboxId > 0) {
                $sql .= " AND cs.f_cashbox_id = ?";
                $types .= "i";
                $args[] = $cashboxId;
            }
        }
        $sql .= " ORDER BY cs.f_id ASC";
        $sessions = $types === ""
            ? $this->db->select($sql)->fetch_all(MYSQLI_ASSOC)
            : $this->db->select($sql, $types, $args)->fetch_all(MYSQLI_ASSOC);

        $snaps = [];
        $from = $dateStart . " 00:00:00";
        $to = $dateEnd . " 23:59:59";
        foreach ($sessions as $session) {
            $boxId = (int)($session["f_cashbox_id"] ?? 0);
            if ($boxId <= 0 || !payment_type_is_cash($this->db, $boxId)) {
                continue;
            }
            $name = (string)($session["cashbox_name"] ?? "");
            $openAt = (string)($session["f_date_open"] ?? "");
            if ($openAt !== "" && $openAt >= $from && $openAt <= $to) {
                $snaps[] = [
                    "time" => $openAt,
                    "cashbox_id" => $boxId,
                    "cashbox_name" => $name,
                    "balance" => cash_ops_drawer_balance($this->db, $boxId, $currencyId, $openAt),
                    "session_id" => (int)$session["f_id"],
                ];
            }
            $closeAt = (string)($session["f_date_close"] ?? "");
            if ((int)($session["f_state"] ?? 0) === 2
                && !empty($session["f_cash_counted"])
                && $closeAt !== ""
                && $closeAt >= $from
                && $closeAt <= $to
            ) {
                $snaps[] = [
                    "time" => $closeAt,
                    "cashbox_id" => $boxId,
                    "cashbox_name" => $name,
                    "balance" => (float)$session["f_amount_fact"],
                    "session_id" => (int)$session["f_id"],
                ];
            }
        }
        usort($snaps, static function (array $a, array $b): int {
            $byTime = strcmp($a["time"], $b["time"]);
            return $byTime !== 0 ? $byTime : ($a["session_id"] <=> $b["session_id"]);
        });
        return $snaps;
    }

    /**
     * @param list<array<int,mixed>> $rows
     * @param array<int,float> $balanceByType
     * @param list<array{time:string,cashbox_id:int,cashbox_name:string,balance:float,session_id:int}> $snaps
     */
    private function applyCashCountSnapsBefore(
        array &$rows,
        array &$balanceByType,
        array $snaps,
        int &$snapIndex,
        string $until,
        bool $inclusive
    ): void {
        while ($snapIndex < count($snaps)) {
            $snap = $snaps[$snapIndex];
            $cmp = strcmp($snap["time"], $until);
            if ($cmp > 0 || ($cmp === 0 && !$inclusive)) {
                break;
            }
            $snapIndex++;
            $boxId = (int)$snap["cashbox_id"];
            $before = (float)($balanceByType[$boxId] ?? 0);
            $after = round((float)$snap["balance"], 2);
            $balanceByType[$boxId] = $after;
            if (abs($after - $before) < 0.009) {
                continue;
            }
            $rows[] = [
                "",
                "",
                "",
                "",
                $snap["time"],
                "",
                Translator::t("Cash balance"),
                $snap["cashbox_name"],
                "",
                "",
                money_fmt_php($after, 2, ".", " "),
            ];
        }
    }

    /**
     * @param list<array{time:string,cashbox_id:int,cashbox_name:string,balance:float,session_id:int}> $snaps
     */
    private function cashCountSnapBalance(array $snaps, int $sessionId, string $time): ?float
    {
        foreach ($snaps as $snap) {
            if ((int)$snap["session_id"] === $sessionId && $snap["time"] === $time) {
                return round((float)$snap["balance"], 2);
            }
        }
        return null;
    }

    /**
     * Cash drawer balance is the counted float, not the raw sum of every cash row.
     *
     * @param list<array<int,mixed>> $rows
     * @return list<array<int,mixed>>
     */
    private function applyCashDrawerBalance(array $rows, int $idIndex, int $balanceIndex, int $currencyId): array
    {
        foreach ($rows as &$row) {
            $id = (int)($row[$idIndex] ?? 0);
            if ($id > 0 && payment_type_is_cash($this->db, $id)) {
                $row[$balanceIndex] = money_fmt(cash_ops_drawer_balance($this->db, $id, $currencyId));
            }
        }
        unset($row);
        return $rows;
    }

    /**
     * Amount typed at shift open is a count of cash already in the drawer.
     * It must not show up as a payment line (the drawer count was stored as a cash operation).
     *
     * @param array<string,mixed> $session
     * @param array<string,mixed> $op
     */
    private static function isOpenCountSnapshot(array $session, array $op): bool
    {
        $comment = (string)($op["f_comment"] ?? "");
        if (str_contains($comment, "(book ")
            || str_contains($comment, "Cashbox open ")
            || str_contains($comment, "Դրամարկղի բացման")) {
            return true;
        }
        if (trim((string)($op["f_order_id"] ?? "")) !== "") {
            return false;
        }
        $openAt = substr(trim((string)($session["f_date_open"] ?? "")), 0, 19);
        $opAt = substr(trim((string)($op["f_datetime"] ?? "")), 0, 19);
        if ($openAt === "" || $opAt !== $openAt) {
            return false;
        }
        $typed = round((float)($session["f_amount_open"] ?? 0), 2);
        $amt = round(max((float)($op["f_debit"] ?? 0), (float)($op["f_credit"] ?? 0)), 2);
        return $typed >= 0.01 && abs($amt - $typed) < 0.02;
    }

    /**
     * Shift report groups: purchases → salaries → cash in/out → revenue.
     * @return int 1..4
     */
    private static function shiftOpGroupKey(int $operationType): int
    {
        return match ($operationType) {
            CASH_OP_PURCHASING_COSTS => 1,
            CASH_OP_SALARIES => 2,
            CASH_OP_SALES_REVENUE => 4,
            default => 3, // cash in/out, transfers, collection, debts, utilities, …
        };
    }

    private static function shiftOpGroupTitle(int $groupKey): string
    {
        return match ($groupKey) {
            1 => Translator::t("Purchasing Costs"),
            2 => Translator::t("Salaries and Wages"),
            4 => Translator::t("Sales Revenue"),
            default => Translator::t("Cash in / cash out"),
        };
    }

    /**
     * @param list<array<string,mixed>> $ops
     * @return list<array<string,mixed>>
     */
    private static function groupShiftOps(array $ops): array
    {
        usort($ops, static function (array $a, array $b): int {
            $ga = self::shiftOpGroupKey((int)$a["f_operation_type"]);
            $gb = self::shiftOpGroupKey((int)$b["f_operation_type"]);
            if ($ga !== $gb) {
                return $ga <=> $gb;
            }
            $byTime = strcmp(self::shiftOpDisplayDateTime($a), self::shiftOpDisplayDateTime($b));
            if ($byTime !== 0) {
                return $byTime;
            }
            return ((int)$a["f_id"]) <=> ((int)$b["f_id"]);
        });
        return $ops;
    }

    /** Prefer real clock time for purchase ops that were stored as date-only (00:00:00). */
    private static function shiftOpDisplayDateTime(array $op): string
    {
        $raw = trim((string)($op["f_datetime"] ?? ""));
        if ($raw === "") {
            return "";
        }
        $timePart = strlen($raw) >= 19 ? substr($raw, 11, 8) : "";
        if ($timePart !== "" && $timePart !== "00:00:00") {
            return $raw;
        }
        $create = trim((string)($op["store_create_date"] ?? ""));
        if ($create !== "") {
            $parsed = \DateTime::createFromFormat("d/m/Y H:i:s", $create)
                ?: \DateTime::createFromFormat("Y-m-d H:i:s", $create);
            if ($parsed) {
                $datePart = strlen($raw) >= 10 ? substr($raw, 0, 10) : $parsed->format("Y-m-d");
                return $datePart . " " . $parsed->format("H:i:s");
            }
        }
        $storeDoc = trim((string)($op["store_doc_date"] ?? ""));
        if ($storeDoc !== "" && strlen($storeDoc) >= 19 && substr($storeDoc, 11, 8) !== "00:00:00") {
            return $storeDoc;
        }
        return $raw;
    }

    /**
     * Cash plus payment types marked "show balance in cashbox".
     *
     * @return list<int>
     */
    private function cashboxVisiblePaymentTypeIds(string $scope = "cashbox"): array
    {
        if ($scope === "cash") {
            return [PAYMENT_TYPE_CASH];
        }
        $ids = [PAYMENT_TYPE_CASH];
        try {
            if ($this->db->select("SHOW COLUMNS FROM cash_box LIKE 'f_show_in_cashbox'")->num_rows > 0) {
                $rows = $this->db->select(
                    "SELECT f_id FROM cash_box WHERE COALESCE(f_show_in_cashbox, 0) <> 0"
                )->fetch_all(MYSQLI_ASSOC);
                foreach ($rows as $r) {
                    $id = (int)$r["f_id"];
                    if ($id > 0 && cash_ops_balance_type($id) && !in_array($id, $ids, true)) {
                        $ids[] = $id;
                    }
                }
            }
        } catch (Throwable $e) {
        }
        return $ids;
    }

    private function paymentScopeSql(string $scope): string
    {
        if ($scope === "noncash") {
            return " AND COALESCE(cb.f_id, 0) > 1 ";
        }
        if ($scope === "cashbox") {
            $ids = array_map("intval", $this->cashboxVisiblePaymentTypeIds("cashbox"));
            return " AND COALESCE(cb.f_id, 1) IN (" . implode(",", $ids) . ") ";
        }
        return " AND COALESCE(cb.f_id, 1) <= 1 ";
    }

    protected function getFilterConfig(int $viewMode = 0)
    {
        $config = [
            ["type" => "viewmode", "name" => "viewmode", "label" => Translator::t("View mode"), "default" => 1, "values" => [
                ["label" => Translator::t("Total by cashboxes"), "value" => 1],
                ["label" => Translator::t("Detailed movement"), "value" => 2],
                ["label" => Translator::t("Non-cash movement"), "value" => 3],
                ["label" => Translator::t("Shift close report"), "value" => 4],
                ["label" => Translator::t("Cash discrepancies"), "value" => 5],
            ]],
            ["type" => "date", "name" => "date1", "label" => Translator::t("Date start")],
            ["type" => "date", "name" => "date2", "label" => Translator::t("Date end")],
            ["type" => "keyvalue", "name" => "currency", "label" => Translator::t("Currency"), "default" => 1, "function" => "currency"],
            ["type" => "keyvalue", "name" => "cashbox", "label" => Translator::t("Cashbox"), "function" => "cashbox"]
        ];
        if (in_array($viewMode, [2, 3, 4], true)) {
            $config[] = ["type" => "number", "name" => "session_id", "label" => Translator::t("Session id")];
        }
        if ($viewMode === 5) {
            $config[] = ["type" => "combobox", "name" => "discrepancy_state", "label" => Translator::t("Status"), "default" => 0, "values" => [
                ["label" => Translator::t("All"), "value" => 0],
                ["label" => Translator::t("Unresolved"), "value" => 1],
                ["label" => Translator::t("Resolved"), "value" => 2],
            ]];
        }
        return $config;
    }
}
