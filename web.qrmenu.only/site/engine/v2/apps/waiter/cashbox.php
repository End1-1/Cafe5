<?php
# © 2026 , Kudryashov Vasili
# Created: 2026-01-17 16:06:01
# Last Modified: 2026-03-15 19:50:23
require_once __DIR__ . "/index.php";
require_once __DIR__ . "/../worker/dict-cash-operation-type.php";
require_once __DIR__ . "/../worker/dict-payment.php";
require_once __DIR__ . "/../../worker/fmt.php";
require_once __DIR__ . "/../../worker/helper.php";

class Cashbox extends Auth
{
    private function cashboxIdFromRequestConfig($params): int
    {
        if (empty($params->config)) {
            return 0;
        }
        $cfg = $params->config;
        if (is_string($cfg)) {
            $cfg = json_decode($cfg, true);
        }
        if (!is_array($cfg)) {
            return 0;
        }
        $id = (int)($cfg["f_cashbox_id"] ?? $cfg["cashbox_id"] ?? 0);
        return $id > 0 ? $id : 0;
    }

    /**
     * Request cashbox_id, then config JSON, then any open cash_session (single-site fallback).
     */
    public function resolveCashboxId($params): int
    {
        $id = (int)($params->cashbox_id ?? 0);
        if ($id > 0) {
            return $id;
        }
        $id = $this->cashboxIdFromRequestConfig($params);
        if ($id > 0) {
            return $id;
        }
        $row = $this->select(
            "select f_cashbox_id from cash_session where f_state=1 order by f_id desc limit 1"
        )->fetch_assoc();
        return (int)($row["f_cashbox_id"] ?? 0);
    }

    /**
     * Request currency, then cash_box.f_currency_id, then 1.
     */
    public function resolveCurrencyId($params, int $cashboxId = 0): int
    {
        $id = (int)($params->currency_id ?? $params->f_currency_id ?? 0);
        if ($id > 0) {
            return $id;
        }
        if ($cashboxId <= 0) {
            $cashboxId = (int)($params->cashbox_id ?? $params->source_cashbox_id ?? 0);
        }
        if ($cashboxId > 0) {
            $row = $this->select(
                "SELECT f_currency_id FROM cash_box WHERE f_id=?",
                "i",
                [$cashboxId]
            )->fetch_assoc();
            $id = (int)($row["f_currency_id"] ?? 0);
            if ($id > 0) {
                return $id;
            }
        }
        return 1;
    }

    public function GetOpenedCashboxSessionId($cashbox_id)
    {
        $cashbox_session = $this->select("select f_id, f_cashbox_id from cash_session where f_state=1 and f_cashbox_id=?", "i", [$cashbox_id])->fetch_assoc();
        return $cashbox_session;
    }

    public function GetRawCashboxSession($cashbox_session_id)
    {
        return $this->select("select * from cash_session where f_id=?", "i", [$cashbox_session_id])->fetch_assoc();
    }

    public function GetCashboxSession($cashbox_session_id)
    {
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $sql = <<<EOD
        SELECT c.f_id, c.f_cashbox_id, COALESCE(cb.f_name, '') AS f_cashbox_name,
        COALESCE(cb.f_currency_id, 1) AS f_currency_id, c.f_state, c.f_amount_open,
        datetime_fmt(c.f_date_open, 0) as f_date_open, datetime_fmt(c.f_date_close, 0) as f_date_close, 
        money_fmt(c.f_amount_expected) as f_amount_expected,
        money_fmt(c.f_amount_fact) as f_amount_fact,
        money_fmt(c.f_amount_difference) as f_amount_difference,
        c.f_amount_difference as f_amount_difference_raw,
        concat(u1.f_last, ' ', LEFT(u1.f_first, 1), '.') AS f_user_open_name, 
        concat(u2.f_last, ' ', LEFT(u2.f_first, 1), '.') AS f_user_close_name, 
        count(distinct case when o.f_operation_type = ? then o.f_order_id end) as f_orders_count
        FROM cash_session c
        LEFT JOIN cash_box cb ON cb.f_id = c.f_cashbox_id
        LEFT JOIN s_user u1 ON u1.f_id=c.f_user_open
        LEFT JOIN s_user u2 ON u2.f_id=c.f_user_close
        left join cash_operations o on o.f_session_id=c.f_id
        where c.f_id=?
        limit 1
        EOD;

        $session = $this->select($sql, "ii", [CASH_OP_SALES_REVENUE, $cashbox_session_id])->fetch_assoc();
        if (!$session) {
            return null;
        }
        $raw = $this->GetRawCashboxSession((int)$cashbox_session_id);
        $amountOpen = $this->resolveSessionAmountOpen($raw ?: []);
        $cashboxId = (int)($raw["f_cashbox_id"] ?? $session["f_cashbox_id"] ?? 0);
        $currencyId = (int)($session["f_currency_id"] ?? 1);
        if ((int)($raw["f_state"] ?? 0) === 1) {
            // Open shift: show the same drawer balance the cashbox report uses.
            $expectedCash = cash_ops_drawer_balance($this, $cashboxId, $currencyId);
        } elseif (!empty($raw["f_cash_counted"])) {
            // Closed counted shift: expected is the balance that was on the cashbox before the count.
            $expectedCash = (float)($raw["f_amount_expected"] ?? 0);
        } else {
            $expectedCash = cash_ops_session_expected_cash($this, (int)$cashbox_session_id, $amountOpen);
        }
        $session["f_amount_expected_cash"] = money_fmt($expectedCash);
        $session["f_amount_expected_cash_raw"] = $expectedCash;
        $session["f_amount_open_raw"] = $amountOpen;
        $revenue = cash_ops_session_sales_revenue($this, (int)$cashbox_session_id);
        $session["f_amount_revenue"] = money_fmt($revenue);
        $session["f_amount_revenue_raw"] = $revenue;
        $session["tender_breakdown"] = cash_ops_session_tender_breakdown($this, (int)$cashbox_session_id, $amountOpen);
        $session["sales_by_payment"] = cash_ops_session_sales_by_payment($this, (int)$cashbox_session_id);
        $session["cashbox_balances"] = cash_ops_cashbox_session_display_balances(
            $this,
            (int)$cashbox_session_id,
            $expectedCash
        );
        return $session;
    }

    public function GetOpenCashboxSession($cashbox_id)
    {
        $cash_session = $this->GetOpenedCashboxSessionId($cashbox_id);
        if (!$cash_session) {
            return null;
        }

        return $this->GetCashboxSession($cash_session["f_id"]);
    }

    /**
     * Parse a money value from JSON: 227650, "227650", "227,650", "227.65".
     */
    private function parseMoneyAmount(mixed $value): float
    {
        if ($value === null || $value === "") {
            return 0.0;
        }
        if (is_int($value) || is_float($value)) {
            return round((float)$value, 2);
        }
        $s = trim(str_replace(["\xC2\xA0", " "], "", (string)$value));
        if ($s === "") {
            return 0.0;
        }
        if (preg_match('/^\d{1,3}([.,]\d{3})+$/', $s)) {
            $s = str_replace([".", ","], "", $s);
            return round((float)$s, 2);
        }
        $s = str_replace(",", ".", $s);
        return round((float)$s, 2);
    }

    /**
     * Cash left in drawer after the previous closed session for this cashbox.
     * Counted close → physical leftover (f_amount_fact).
     * Uncounted close → recomputed expected cash (not the possibly stale column).
     */
    private function previousClosingCash(int $cashboxId, ?int $beforeSessionId = null): float
    {
        if ($cashboxId <= 0) {
            return 0.0;
        }
        $sql = "SELECT f_id FROM cash_session WHERE f_cashbox_id = ? AND f_state = 2";
        $types = "i";
        $args = [$cashboxId];
        if ($beforeSessionId !== null && $beforeSessionId > 0) {
            $sql .= " AND f_id < ?";
            $types .= "i";
            $args[] = $beforeSessionId;
        }
        $sql .= " ORDER BY f_id DESC LIMIT 1";
        $prev = $this->select($sql, $types, $args)->fetch_assoc();
        if (!$prev) {
            return 0.0;
        }
        $raw = $this->GetRawCashboxSession((int)$prev["f_id"]) ?: [];
        $openAmt = (float)($raw["f_amount_open"] ?? 0);
        if (abs($openAmt) < 0.0001 && empty($raw["f_open_counted"])) {
            $openAmt = $this->previousClosingCash($cashboxId, (int)$prev["f_id"]);
        }
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $expected = cash_ops_session_expected_cash($this, (int)$prev["f_id"], $openAmt);
        $fact = (float)($raw["f_amount_fact"] ?? 0);
        if (!empty($raw["f_cash_counted"])) {
            return round($fact, 2);
        }
        return round($expected, 2);
    }

    /**
     * Opening float for a session: explicit amount_open, else carry previous close cash.
     * For sessions already opened with 0, still recover previous leftover at recount/close.
     */
    private function resolveSessionAmountOpen(array $rawSession): float
    {
        $amountOpen = (float)($rawSession["f_amount_open"] ?? 0);
        if (abs($amountOpen) >= 0.0001 || !empty($rawSession["f_open_counted"])) {
            return $amountOpen;
        }
        return $this->previousClosingCash(
            (int)($rawSession["f_cashbox_id"] ?? 0),
            (int)($rawSession["f_id"] ?? 0)
        );
    }

    /**
     * Returns open cash_session row (f_id, f_cashbox_id) or creates one.
     * amount_open=0 → carry cash left from previous closed session.
     */
    public function ensureOpenSession(int $cashbox_id, int $user_id, float $amount_open = 0): ?array
    {
        if ($cashbox_id <= 0) {
            return null;
        }
        $cash_session = $this->GetOpenedCashboxSessionId($cashbox_id);
        if ($cash_session) {
            return $cash_session;
        }
        if (abs($amount_open) < 0.0001) {
            require_once __DIR__ . "/../worker/cash-ops-helper.php";
            $amount_open = cash_ops_drawer_balance($this, $cashbox_id, $this->resolveCurrencyId((object)[], $cashbox_id));
        }
        $this->insert("cash_session", [
            "f_state" => 1,
            "f_cashbox_id" => $cashbox_id,
            "f_user_open" => $user_id,
            "f_date_open" => date("Y-m-d H:i:s"),
            "f_amount_open" => $amount_open,
            "f_amount_fact" => 0,
            "f_amount_expected" => $amount_open,
            "f_amount_difference" => 0,
        ]);

        return $this->GetOpenedCashboxSessionId($cashbox_id);
    }

    /**
     * One open session per calendar day for a cashbox.
     * No session → open; open but f_date_open before today → close (no cash count) and open new.
     *
     * @return array{f_id:int|string,f_cashbox_id:int}|null
     */
    public function ensureDailyOpenSession(int $cashbox_id, int $user_id, float $amount_open = 0): ?array
    {
        if ($cashbox_id <= 0) {
            return null;
        }
        $open = $this->GetOpenedCashboxSessionId($cashbox_id);
        if ($open) {
            $raw = $this->GetRawCashboxSession((int)$open["f_id"]);
            $openedAt = $raw["f_date_open"] ?? null;
            $openDay = $openedAt ? date("Y-m-d", strtotime((string)$openedAt)) : null;
            $today = date("Y-m-d");
            if ($openDay !== null && $openDay < $today) {
                $this->closeSessionInternal((object)[
                    "cashbox_id" => $cashbox_id,
                    "cash_counted" => false,
                    "amount_fact" => 0,
                    "currency_id" => $this->resolveCurrencyId((object)[], $cashbox_id),
                ], $user_id);
                $open = null;
            }
        }
        if (!$open) {
            return $this->ensureOpenSession($cashbox_id, $user_id, $amount_open);
        }
        return $open;
    }

    /**
     * Close open session without HTTP echo. Same rules as Close().
     */
    public function closeSessionInternal(object $params, ?int $user_id = null): array
    {
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $userId = $user_id ?? (int)$this->userid;
        $cashboxId = (int)($params->cashbox_id ?? 0);
        $cash_session = $this->GetOpenedCashboxSessionId($cashboxId);
        if (!$cash_session) {
            dieWithCode(Translator::t("No active session"));
        }
        $cashbox = $this->GetRawCashboxSession($cash_session["f_id"]);
        if (!$cashbox) {
            dieWithCode("Do you want to hack close function of cashbox?");
        }
        $cashCounted = !empty($params->cash_counted);
        // Cash left in the drawer after close (next shift opening float).
        $amountFact = (float)($params->amount_cash ?? ($params->amount_fact ?? 0));
        $collection = round((float)($params->amount_collection ?? 0), 2);
        if ($collection < 0) {
            $collection = 0.0;
        }
        $currencyId = $this->resolveCurrencyId($params, $cashboxId);
        // Always resolve opening float (explicit f_amount_open, else previous close cash).
        $amountOpen = (float)$this->resolveSessionAmountOpen(is_array($cashbox) ? $cashbox : []);
        // Persist recovered opening float on sessions opened with 0 before this fix.
        if (abs((float)($cashbox["f_amount_open"] ?? 0)) < 0.0001 && abs($amountOpen) >= 0.0001) {
            $cashbox["f_amount_open"] = $amountOpen;
        }
        // Compare the count with the balance the cashbox shows now, not with a separate shift book.
        $expectedCash = cash_ops_drawer_balance($this, $cashboxId, $currencyId);
        $now = date("Y-m-d H:i:s");
        $diff = 0.0;

        if ($cashCounted) {
            // Accounted total = left in drawer + collected. Compare to the shown cashbox balance.
            $accounted = round($amountFact + $collection, 2);
            $diff = round($accounted - $expectedCash, 2);
            if ($collection > 0.009) {
                $this->writeCashCollectionOps(
                    (int)$cash_session["f_cashbox_id"],
                    (int)$cash_session["f_id"],
                    $userId,
                    $collection,
                    $currencyId,
                    $now,
                    trim((string)($params->collection_comment ?? ""))
                );
            }
            if (abs($diff) > 0.0001) {
                $shiftUserId = (int)($cashbox["f_user_open"] ?? 0);
                cash_ops_post_count_adjustment(
                    $this,
                    (int)$cash_session["f_cashbox_id"],
                    (int)$cash_session["f_id"],
                    $userId,
                    $currencyId,
                    $diff,
                    $now,
                    "close"
                );
                cash_discrepancy_log(
                    $this,
                    CASH_DISCREPANCY_STAGE_CLOSE,
                    $diff,
                    (int)$cash_session["f_cashbox_id"],
                    (int)$cash_session["f_id"],
                    $shiftUserId > 0 ? $shiftUserId : $userId,
                    $userId,
                    $currencyId,
                    $now
                );
            }
        } else {
            // No cash count → cash stays in drawer; next shift opens with this amount.
            $amountFact = $expectedCash;
            $diff = 0.0;
            $collection = 0.0;
        }
        $cashbox["f_state"] = 2;
        $cashbox["f_date_close"] = $now;
        $cashbox["f_user_close"] = $userId;
        $cashbox["f_amount_fact"] = $amountFact;
        $cashbox["f_amount_expected"] = $expectedCash;
        $cashbox["f_amount_difference"] = $diff;
        $cashbox["f_cash_counted"] = $cashCounted ? 1 : 0;
        $this->update("cash_session", $cashbox, $cashbox["f_id"]);
        // Counted cash left in the drawer is the balance base after close.
        $session = $this->GetCashboxSession($cash_session["f_id"]);
        if (is_array($session)) {
            $session["f_amount_collection"] = money_fmt($collection);
            $session["f_amount_collection_raw"] = $collection;
            $session["f_amount_left_in_drawer"] = money_fmt($amountFact);
        }
        return $session;
    }

    public function CheckStatus($params)
    {
        $cashbox_id = $this->resolveCashboxId($params);
        if ($cashbox_id <= 0) {
            dieWithCode("cashbox_id not specified");
        }
        $this->result["cashbox_id"] = $cashbox_id;
        $cashbox = $this->GetOpenCashboxSession($cashbox_id);
        $this->result["cashbox_session_id"] = $cashbox ? $cashbox["f_id"]  : 0;
        $this->result["cashbox_session"] = $cashbox ?? [];
        $this->echoResult();
    }

    public function MoveMoney($params)
    {
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $withoutSession = !empty($params->without_session);
        $sessionId = 0;
        if (!$withoutSession) {
            $cash_session = $this->GetOpenCashboxSession($params->cashbox_id);
            if (!$cash_session) {
                die(Translator::t("No active session"));
            }
            $sessionId = (int)$cash_session["f_id"];
        }
        $v["f_cashbox_id"] = $params->cashbox_id;
        $v["f_session_id"] = $sessionId;
        $v["f_order_id"] = $params->f_order_id;
        $v["f_user"] = $this->userid;
        $v["f_operation_type"] = $this->resolveCashOperationType($params);
        $dt = trim((string)($params->f_datetime ?? ""));
        if ($dt !== "") {
            $ts = strtotime($dt);
            $v["f_datetime"] = $ts ? date("Y-m-d H:i:s", $ts) : date("Y-m-d H:i:s");
        } else {
            $v["f_datetime"] = date("Y-m-d H:i:s");
        }
        $v["f_debit"] = $params->f_debit;
        $v["f_credit"] = $params->f_credit;
        $v["f_currency_id"] = $this->resolveCurrencyId($params, (int)$params->cashbox_id);
        $v["f_comment"]  = $params->f_comment;
        cash_ops_insert($this, $v);
        if ($sessionId > 0 && $this->cashboxIsCash((int)$params->cashbox_id)) {
            $delta = (float)$v["f_debit"] - (float)$v["f_credit"];
            cash_ops_adjust_session_float($this, $sessionId, $delta);
        }
        $this->echoResult();
    }

    public function GetCashOperation($params)
    {
        $id = (int)($params->id ?? 0);
        if ($id <= 0) {
            dieWithCode("id not specified");
        }
        $row = $this->select(
            "SELECT op.f_id, op.f_cashbox_id, op.f_session_id, op.f_order_id, op.f_operation_type, COALESCE(cb.f_id, 1) AS f_payment_type_id, op.f_datetime, op.f_debit, op.f_credit, op.f_currency_id, op.f_comment FROM cash_operations op LEFT JOIN cash_box cb ON cb.f_id = op.f_cashbox_id WHERE op.f_id=?",
            "i",
            [$id]
        )->fetch_assoc();
        if (!$row) {
            die(Translator::t("Not found"));
        }
        $orderId = trim((string)($row["f_order_id"] ?? ""));
        if ($orderId !== "") {
            die(Translator::t("Only direct cash operations can be edited."));
        }
        $this->result["operation"] = $row;
        $this->result["operation"]["f_comment"] = translate_cash_operation_comment((string)($row["f_comment"] ?? ""));
        $this->echoResult();
    }

    public function UpdateCashOperation($params)
    {
        $id = (int)($params->id ?? 0);
        if ($id <= 0) {
            dieWithCode("id not specified");
        }
        $existing = $this->select(
            "SELECT f_id, f_order_id, f_cashbox_id, f_session_id, f_debit, f_credit, COALESCE(f_affects_float, 0) AS f_affects_float FROM cash_operations WHERE f_id=?",
            "i",
            [$id]
        )->fetch_assoc();
        if (!$existing) {
            die(Translator::t("Not found"));
        }
        $orderId = trim((string)($existing["f_order_id"] ?? ""));
        if ($orderId !== "") {
            die(Translator::t("Only direct cash operations can be edited."));
        }

        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $v = [];
        $cashboxId = (int)($params->f_cashbox_id ?? $params->cashbox_id ?? 0);
        if ($cashboxId <= 0) {
            $cashboxId = (int)($params->f_payment_type_id ?? 0);
        }
        if ($cashboxId <= 0) {
            dieWithCode("cashbox_id not specified");
        }
        ensure_cashbox_for_payment_type($this, $cashboxId);
        $v["f_cashbox_id"] = $cashboxId;
        $affects = payment_type_is_cash($this, $cashboxId) ? 1 : 0;
        $v["f_affects_float"] = $affects;
        $v["f_debit"] = (float)($params->f_debit ?? 0);
        $v["f_credit"] = (float)($params->f_credit ?? 0);
        $v["f_operation_type"] = $this->resolveCashOperationType($params);
        $dt = trim((string)($params->f_datetime ?? ""));
        if ($dt !== "") {
            $ts = strtotime($dt);
            $v["f_datetime"] = $ts ? date("Y-m-d H:i:s", $ts) : date("Y-m-d H:i:s");
        } else {
            $v["f_datetime"] = date("Y-m-d H:i:s");
        }
        $currencyRow = $this->select("SELECT f_currency_id FROM cash_box WHERE f_id=?", "i", [$cashboxId])->fetch_assoc();
        $currencyId = (int)($currencyRow["f_currency_id"] ?? 0);
        $v["f_currency_id"] = $currencyId > 0 ? $currencyId : 1;
        $v["f_comment"] = trim((string)($params->f_comment ?? ""));

        if ((float)$v["f_debit"] <= 0.009 && (float)$v["f_credit"] <= 0.009) {
            die(Translator::t("Amount must be greater than zero"));
        }
        if ($v["f_comment"] === "") {
            die(Translator::t("Comment is required"));
        }

        $oldSession = (int)($existing["f_session_id"] ?? 0);
        $oldBox = (int)($existing["f_cashbox_id"] ?? 0);
        $oldAffects = (int)($existing["f_affects_float"] ?? 0) !== 0;
        $oldDelta = $oldAffects ? ((float)$existing["f_debit"] - (float)$existing["f_credit"]) : 0.0;
        $newDelta = $affects ? ((float)$v["f_debit"] - (float)$v["f_credit"]) : 0.0;
        if ($oldSession > 0 && $oldBox !== $cashboxId) {
            if (abs($oldDelta) > 0.00001) {
                cash_ops_adjust_session_float($this, $oldSession, -$oldDelta);
            }
            $v["f_session_id"] = 0;
        } elseif ($oldSession > 0 && abs($newDelta - $oldDelta) > 0.00001) {
            cash_ops_adjust_session_float($this, $oldSession, $newDelta - $oldDelta);
        }

        $this->update("cash_operations", $v, $id);
        $this->echoResult();
    }

    public function DeleteCashOperation($params)
    {
        $id = (int)($params->id ?? 0);
        if ($id <= 0) {
            dieWithCode("id not specified");
        }
        $existing = $this->select(
            "SELECT f_id, f_order_id, f_session_id, f_debit, f_credit, COALESCE(f_affects_float, 0) AS f_affects_float FROM cash_operations WHERE f_id=?",
            "i",
            [$id]
        )->fetch_assoc();
        if (!$existing) {
            die(Translator::t("Not found"));
        }
        $orderId = trim((string)($existing["f_order_id"] ?? ""));
        if ($orderId !== "") {
            die(Translator::t("Only direct cash operations can be edited."));
        }

        $sessionId = (int)($existing["f_session_id"] ?? 0);
        if ($sessionId > 0 && (int)$existing["f_affects_float"] !== 0) {
            require_once __DIR__ . "/../worker/cash-ops-helper.php";
            $delta = (float)$existing["f_debit"] - (float)$existing["f_credit"];
            cash_ops_adjust_session_float($this, $sessionId, -$delta);
        }
        $this->select("DELETE FROM cash_operations WHERE f_id=?", "i", [$id], true);
        $this->echoResult();
    }

    public function Open($params)
    {
        $cashbox_id = $this->resolveCashboxId($params);
        if ($cashbox_id <= 0) {
            dieWithCode("cashbox_id not specified");
        }
        $this->result["cashbox_id"] = $cashbox_id;
        $amountOpen = $this->parseMoneyAmount($params->amount_open ?? 0);
        if (!empty($params->cash_counted)) {
            $this->result["open_reconcile"] = $this->openCountedSession(
                $cashbox_id,
                (int)$this->userid,
                $amountOpen,
                $params
            );
        } else {
            $this->ensureOpenSession($cashbox_id, (int)$this->userid, $amountOpen);
        }
        if ($this->cashboxIsCash($cashbox_id)) {
            $this->openCashlessSessions((int)$this->userid);
        }
        $cashbox = $this->GetOpenCashboxSession($cashbox_id);
        $this->result["cashbox_session"] = $cashbox ?? [];
        $this->echoResult();
    }

    /**
     * Cash that moved the drawer with no session (collection after close, office transfers) since the last close.
     * Shortage/overage rows are not drawer movement.
     */
    private function cashMovedOutsideSession(int $cashboxId): float
    {
        $last = $this->select(
            "SELECT MAX(f_date_close) AS f_date_close FROM cash_session WHERE f_cashbox_id = ? AND f_state = 2",
            "i",
            [$cashboxId]
        )->fetch_assoc();
        $since = (string)($last["f_date_close"] ?? "");
        if ($since === "") {
            return 0.0;
        }
        $row = $this->select(
            "SELECT COALESCE(SUM(f_debit), 0) - COALESCE(SUM(f_credit), 0) AS f_net
             FROM cash_operations
             WHERE f_cashbox_id = ? AND COALESCE(f_session_id, 0) = 0
               AND f_affects_float = 1
               AND f_operation_type NOT IN (?, ?)
               AND f_datetime >= ?",
            "iiis",
            [$cashboxId, CASH_OP_CASH_SHORTAGE, CASH_OP_CASH_OVERAGE, $since]
        )->fetch_assoc();
        return (float)($row["f_net"] ?? 0);
    }

    /**
     * Cash that the cashbox shows now. Open and closed shifts use the same balance.
     */
    private function drawerBookForOpen(int $cashboxId): float
    {
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        return cash_ops_drawer_balance($this, $cashboxId, $this->resolveCurrencyId((object)[], $cashboxId));
    }

    /**
     * Open with a physical cash count.
     * Compare the typed amount with the balance the cashbox shows now.
     * The typed amount becomes the new balance base. A gap is posted and warned.
     *
     * @return array<string,mixed>
     */
    private function openCountedSession(int $cashboxId, int $userId, float $counted, object $params): array
    {
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $counted = round($counted, 2);
        $existing = $this->GetOpenedCashboxSessionId($cashboxId);
        if ($existing) {
            return $this->applyOpenCountToSession(
                (int)$existing["f_id"],
                $cashboxId,
                $userId,
                $counted,
                $params
            );
        }

        $currencyId = $this->resolveCurrencyId($params, $cashboxId);
        $book = $this->drawerBookForOpen($cashboxId);
        $diff = round($counted - $book, 2);
        $now = date("Y-m-d H:i:s");

        $this->beginTransaction();
        $this->insert("cash_session", [
            "f_state" => 1,
            "f_cashbox_id" => $cashboxId,
            "f_user_open" => $userId,
            "f_date_open" => $now,
            "f_amount_open" => $counted,
            "f_open_counted" => 1,
            "f_amount_fact" => 0,
            "f_amount_expected" => $book,
            "f_amount_difference" => $diff,
        ]);
        $session = $this->GetOpenedCashboxSessionId($cashboxId);
        $sessionId = (int)($session["f_id"] ?? 0);
        cash_ops_post_count_adjustment($this, $cashboxId, $sessionId, $userId, $currencyId, $diff, $now, "open");
        $this->writeOpenCountDiscrepancy($cashboxId, $sessionId, $userId, $diff, $currencyId, $now);
        $this->commit();

        return $this->openReconcilePayload($book, $counted, $diff);
    }

    /**
     * Physical count on a session that was auto-opened with leftover (no count yet).
     * Book is this session's drawer (opening float + ops that move it), not the all-time cashbox sum.
     *
     * @return array<string,mixed>
     */
    private function applyOpenCountToSession(
        int $sessionId,
        int $cashboxId,
        int $userId,
        float $counted,
        object $params
    ): array {
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $raw = $this->GetRawCashboxSession($sessionId) ?: [];
        if (!empty($raw["f_open_counted"])) {
            dieWithCode(Translator::t("Cashbox session is already open"));
        }
        $currencyId = $this->resolveCurrencyId($params, $cashboxId);
        $oldOpen = $this->resolveSessionAmountOpen($raw);
        $book = cash_ops_drawer_balance($this, $cashboxId, $currencyId);
        $floatOps = round($book - $oldOpen, 2);
        $counted = round($counted, 2);
        $diff = round($counted - $book, 2);
        $newOpen = round($counted - $floatOps, 2);
        $now = date("Y-m-d H:i:s");

        $this->beginTransaction();
        $this->update("cash_session", [
            "f_amount_open" => $newOpen,
            "f_open_counted" => 1,
            "f_amount_expected" => $book,
            "f_amount_difference" => $diff,
        ], $sessionId);
        cash_ops_post_count_adjustment($this, $cashboxId, $sessionId, $userId, $currencyId, $diff, $now, "open");
        $this->writeOpenCountDiscrepancy($cashboxId, $sessionId, $userId, $diff, $currencyId, $now);
        $this->commit();

        return $this->openReconcilePayload($book, $counted, $diff);
    }

    /**
     * @return array<string,mixed>
     */
    private function openReconcilePayload(float $book, float $counted, float $diff): array
    {
        return [
            "f_amount_expected_cash" => money_fmt($book),
            "f_amount_book" => money_fmt($book),
            "f_amount_fact" => money_fmt($counted),
            "f_amount_open" => money_fmt($counted),
            "f_amount_difference" => money_fmt(abs($diff)),
            "f_amount_difference_raw" => $diff,
        ];
    }

    private function writeOpenCountDiscrepancy(
        int $cashboxId,
        int $sessionId,
        int $userId,
        float $diff,
        int $currencyId,
        string $now
    ): void {
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        if ($sessionId <= 0 || abs($diff) <= 0.009) {
            return;
        }
        // Counted cash is compared with the balance the cashbox shows.
        // The gap is posted so the counted amount becomes the new balance base.
        $prevSession = $this->select(
            "SELECT f_user_open, f_user_close FROM cash_session
             WHERE f_cashbox_id = ? AND f_state = 2 AND f_id < ?
             ORDER BY f_id DESC LIMIT 1",
            "ii",
            [$cashboxId, $sessionId]
        )->fetch_assoc();
        $shiftUserId = (int)($prevSession["f_user_close"] ?? 0);
        if ($shiftUserId <= 0) {
            $shiftUserId = (int)($prevSession["f_user_open"] ?? 0);
        }
        cash_discrepancy_log(
            $this,
            CASH_DISCREPANCY_STAGE_OPEN,
            $diff,
            $cashboxId,
            $sessionId,
            $shiftUserId > 0 ? $shiftUserId : $userId,
            $userId,
            $currencyId,
            $now
        );
    }

    public function Close($params)
    {
        $cashboxId = (int)($params->cashbox_id ?? 0);
        $session = $this->closeSessionInternal($params);
        if ($this->cashboxIsCash($cashboxId)) {
            $this->closeCashlessSessions((int)$this->userid);
        }
        $this->result["cashbox"] = $session;
        $this->echoResult();
    }

    private function cashboxIsCash(int $cashboxId): bool
    {
        if ($cashboxId <= 0) {
            return false;
        }
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        return payment_type_is_cash($this, $cashboxId);
    }

    /**
     * Cashless methods opened with the cash shift. No float count.
     */
    private function openCashlessSessions(int $userId): void
    {
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        foreach ($this->cashlessCashboxIds() as $id) {
            $this->ensureOpenSession($id, $userId, 0);
        }
    }

    private function closeCashlessSessions(int $userId): void
    {
        foreach ($this->cashlessCashboxIds() as $id) {
            if (!$this->GetOpenedCashboxSessionId($id)) {
                continue;
            }
            $this->closeSessionInternal((object)[
                "cashbox_id" => $id,
                "cash_counted" => false,
                "amount_fact" => 0,
            ], $userId);
        }
    }

    /** @return list<int> */
    private function cashlessCashboxIds(): array
    {
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $rows = $this->select("SELECT f_id FROM cash_box")->fetch_all(MYSQLI_ASSOC);
        $ids = [];
        foreach ($rows as $r) {
            $id = (int)$r["f_id"];
            if ($id <= 0 || payment_type_is_cash($this, $id)) {
                continue;
            }
            $ids[] = $id;
        }
        return $ids;
    }

    /**
     * Payment method of a cashbox. The cashbox id is the method id.
     */
    private function cashboxPaymentTypeId(int $cashboxId): int
    {
        if ($cashboxId <= 0) {
            return 0;
        }
        $row = $this->select("SELECT f_id FROM cash_box WHERE f_id=?", "i", [$cashboxId])->fetch_assoc();
        return $row ? $cashboxId : 0;
    }

    /**
     * Balance of this cashbox. The cashbox is the payment method.
     *
     * @return array<int,float> payment_type_id => available amount
     */
    private function cashboxFundsByCashbox(int $cashboxId, int $currencyId): array
    {
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $pt = $this->cashboxPaymentTypeId($cashboxId);
        if ($pt <= 0) {
            $pt = PAYMENT_TYPE_CASH;
        }
        $available = cash_ops_cashbox_balance($this, $cashboxId, $currencyId);
        if (!cash_ops_counts_as_funds($pt)) {
            return [];
        }
        return [$pt => $available];
    }

    /**
     * Available funds in the open session of a cashbox, split by (cashbox-relevant) payment type.
     * Cash payment type also includes the session opening amount.
     *
     * @return array<int,float> payment_type_id => available amount (only positive balances)
     */
    private function cashboxFundsBySession(int $sessionId, float $amountOpen): array
    {
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $funds = [];

        $rows = $this->select(
            "SELECT cb.f_id AS f_payment_type_id, SUM(COALESCE(op.f_debit,0) - COALESCE(op.f_credit,0)) AS f_available
             FROM cash_operations op
             JOIN cash_box cb ON cb.f_id = op.f_cashbox_id
             WHERE op.f_session_id=? AND op.f_affects_float = 1
             GROUP BY cb.f_id",
            "i",
            [$sessionId]
        )->fetch_all(MYSQLI_ASSOC);

        foreach ($rows as $r) {
            $pt = (int)$r["f_payment_type_id"];
            if ($pt <= 0 || !cash_ops_counts_as_funds($pt)) {
                continue;
            }
            $funds[$pt] = (float)$r["f_available"];
        }

        $funds[PAYMENT_TYPE_CASH] = ($funds[PAYMENT_TYPE_CASH] ?? 0) + $amountOpen;

        return $funds;
    }

    public function GetCashboxFunds($params)
    {
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $cashboxId = (int)($params->cashbox_id ?? 0);
        $paymentTypeId = (int)($params->payment_type_id ?? 0);
        if ($cashboxId <= 0 && $paymentTypeId > 0) {
            $cashboxId = cashbox_for_payment_type($this, $paymentTypeId);
        }

        $currencyId = $this->resolveCurrencyId($params, $cashboxId);
        if ($cashboxId <= 0) {
            $balance = 0.0;
            if ($paymentTypeId > 0) {
                $row = $this->select(
                    "SELECT SUM(COALESCE(op.f_debit, 0) - COALESCE(op.f_credit, 0)) AS f_available
                     FROM cash_operations op
                     JOIN cash_box c ON c.f_id = op.f_cashbox_id
                     WHERE COALESCE(op.f_currency_id, 1) = ?
                       AND c.f_id = ?",
                    "ii",
                    [$currencyId, $paymentTypeId]
                )->fetch_assoc();
                $balance = round((float)($row["f_available"] ?? 0), 2);
            }
            $this->result["funds"] = [];
            $this->result["balance"] = $balance;
            $this->result["currency_id"] = $currencyId;
            $this->echoResult();
            return;
        }

        $funds = $this->cashboxFundsByCashbox($cashboxId, $currencyId);

        $out = [];
        $balance = 0.0;
        foreach ($funds as $pt => $available) {
            $available = round((float)$available, 2);
            $out[] = [
                "f_payment_type_id" => (int)$pt,
                "f_name" => payment_type_name($this, (int)$pt),
                "f_available" => $available,
                "f_available_fmt" => number_format($available, 2, ".", ""),
            ];
            if ($paymentTypeId > 0 && (int)$pt === $paymentTypeId) {
                $balance = $available;
            }
        }
        if ($paymentTypeId <= 0) {
            if (count($funds) === 1) {
                $balance = round((float)reset($funds), 2);
            } else {
                foreach ($funds as $available) {
                    $balance += (float)$available;
                }
                $balance = round($balance, 2);
            }
        }

        $this->result["funds"] = $out;
        $this->result["balance"] = $balance;
        $this->result["currency_id"] = $currencyId;
        $this->echoResult();
    }

    /**
     * Cashbox of a payment method. Creates the cashbox when the method does not have one yet.
     */
    private function ensureMethodCashbox(int $cashboxId, int $paymentTypeId): int
    {
        if ($cashboxId > 0) {
            return $cashboxId;
        }
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        return ensure_cashbox_for_payment_type($this, $paymentTypeId);
    }

    public function TransferFunds($params)
    {
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $sourceId = $this->ensureMethodCashbox(
            (int)($params->source_cashbox_id ?? 0),
            (int)($params->source_payment_type_id ?? 0)
        );
        $destId = $this->ensureMethodCashbox(
            (int)($params->dest_cashbox_id ?? 0),
            (int)($params->dest_payment_type_id ?? 0)
        );
        $items = $params->items ?? [];

        if ($sourceId <= 0) {
            dieWithCode(Translator::t("Source cashbox is required"));
        }
        if ($destId <= 0) {
            dieWithCode(Translator::t("Destination cashbox is required"));
        }
        if ($sourceId === $destId) {
            dieWithCode(Translator::t("Source and destination must differ"));
        }

        $currencyId = $this->resolveCurrencyId($params, $sourceId);

        $transfers = [];
        foreach ((array)$items as $it) {
            $pt = (int)($it->f_payment_type_id ?? 0);
            $amount = round((float)($it->amount ?? 0), 2);
            if ($amount <= 0.00001) {
                continue;
            }
            $transfers[] = ["pt" => $pt, "amount" => $amount];
        }

        if (empty($transfers)) {
            dieWithCode(Translator::t("Amount must be greater than zero"));
        }

        $this->beginTransaction();

        $now = date("Y-m-d H:i:s");
        $userComment = trim((string)($params->comment ?? ""));
        $outComment = translate_template('Transfer to cashbox %cashbox', ['%cashbox' => (string)$destId]);
        $inComment = translate_template('Transfer from cashbox %cashbox', ['%cashbox' => (string)$sourceId]);
        if ($userComment !== "") {
            $outComment .= ": " . $userComment;
            $inComment .= ": " . $userComment;
        }

        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $sourceType = $this->cashboxPaymentTypeId($sourceId);
        $destType = $this->cashboxPaymentTypeId($destId);
        $sourceSession = $this->GetOpenedCashboxSessionId($sourceId);
        $destSession = $this->GetOpenedCashboxSessionId($destId);
        $sourceSessionId = (int)($sourceSession["f_id"] ?? 0);
        $destSessionId = (int)($destSession["f_id"] ?? 0);
        $sourceIsCash = $this->cashboxIsCash($sourceId);
        $destIsCash = $this->cashboxIsCash($destId);
        foreach ($transfers as $t) {
            $outType = $sourceType > 0 ? $sourceType : (int)$t["pt"];
            $inType = $destType > 0 ? $destType : (int)$t["pt"];
            $amount = (float)$t["amount"];
            cash_ops_insert($this, [
                "f_cashbox_id" => $sourceId,
                "f_session_id" => $sourceSessionId,
                "f_order_id" => "",
                "f_user" => $this->userid,
                "f_operation_type" => CASH_OP_TRANSFER_OUT,
                "f_payment_type_id" => $outType,
                "f_datetime" => $now,
                "f_debit" => 0,
                "f_credit" => $amount,
                "f_currency_id" => $currencyId,
                "f_comment" => $outComment,
            ]);
            if ($sourceSessionId > 0 && $sourceIsCash) {
                cash_ops_adjust_session_float($this, $sourceSessionId, -$amount);
            }

            cash_ops_insert($this, [
                "f_cashbox_id" => $destId,
                "f_session_id" => $destSessionId,
                "f_order_id" => "",
                "f_user" => $this->userid,
                "f_operation_type" => CASH_OP_TRANSFER_IN,
                "f_payment_type_id" => $inType,
                "f_datetime" => $now,
                "f_debit" => $amount,
                "f_credit" => 0,
                "f_currency_id" => $currencyId,
                "f_comment" => $inComment,
            ]);
            if ($destSessionId > 0 && $destIsCash) {
                cash_ops_adjust_session_float($this, $destSessionId, $amount);
            }
        }

        $this->commit();
        $this->echoResult();
    }

    /**
     * Destination of cash collection.
     * Waiter station that owns $sourceId wins when its f_collection_cashbox_id is set.
     * Otherwise the first common (5) or smart (2) station with a value. 0 = cash out only.
     */
    private function collectionCashboxId(int $sourceId = 0): int
    {
        if ($sourceId > 0) {
            $fromWaiter = $this->waiterCollectionCashboxId($sourceId);
            if ($fromWaiter > 0) {
                return $fromWaiter;
            }
        }
        foreach ([5, 2] as $type) {
            $row = $this->select(
                "SELECT f_config FROM workstations WHERE f_type = ? ORDER BY f_id ASC LIMIT 1",
                "i",
                [$type]
            )->fetch_assoc();
            if (!$row) {
                continue;
            }
            $cfg = json_decode((string)($row["f_config"] ?? "{}"), true);
            $id = is_array($cfg) ? max(0, (int)($cfg["f_collection_cashbox_id"] ?? 0)) : 0;
            if ($id > 0) {
                return $id;
            }
        }
        return 0;
    }

    /** f_collection_cashbox_id of a waiter station whose drawer is $sourceId. */
    private function waiterCollectionCashboxId(int $sourceId): int
    {
        $rows = $this->select(
            "SELECT f_config FROM workstations WHERE f_type = 1 ORDER BY f_id ASC"
        )->fetch_all(MYSQLI_ASSOC);
        foreach ($rows as $row) {
            $cfg = json_decode((string)($row["f_config"] ?? "{}"), true);
            if (!is_array($cfg)) {
                continue;
            }
            if ((int)($cfg["f_cashbox_id"] ?? 0) !== $sourceId) {
                continue;
            }
            $id = max(0, (int)($cfg["f_collection_cashbox_id"] ?? 0));
            if ($id > 0 && $id !== $sourceId) {
                return $id;
            }
        }
        return 0;
    }

    /**
     * Write collection ops (no transaction / echo). Session float adjusted when sessionId > 0.
     *
     * @return int destination cashbox id (0 if only outgoing)
     */
    private function writeCashCollectionOps(
        int $sourceId,
        int $sessionId,
        int $userId,
        float $amount,
        int $currencyId,
        string $now,
        string $userComment = ""
    ): int {
        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $destId = $this->collectionCashboxId($sourceId);
        if ($destId === $sourceId) {
            $destId = 0;
        }
        if ($destId > 0) {
            $exists = $this->select("SELECT f_id FROM cash_box WHERE f_id=?", "i", [$destId])->fetch_assoc();
            if (!$exists) {
                $destId = 0;
            }
        }

        $outComment = $destId > 0
            ? translate_template('Cash collection to cashbox %cashbox', ['%cashbox' => (string)$destId])
            : Translator::t('Cash collection');
        $inComment = translate_template('Cash collection from cashbox %cashbox', ['%cashbox' => (string)$sourceId]);
        if ($userComment !== "") {
            $outComment .= ": " . $userComment;
            $inComment .= ": " . $userComment;
        }

        cash_ops_insert($this, [
            "f_cashbox_id" => $sourceId,
            "f_session_id" => $sessionId,
            "f_order_id" => "",
            "f_user" => $userId,
            "f_operation_type" => CASH_OP_CASH_COLLECTION,
            "f_payment_type_id" => PAYMENT_TYPE_CASH,
            "f_datetime" => $now,
            "f_debit" => 0,
            "f_credit" => $amount,
            "f_currency_id" => $currencyId,
            "f_comment" => $outComment,
        ]);
        if ($sessionId > 0) {
            cash_ops_adjust_session_float($this, $sessionId, -$amount);
        }

        if ($destId > 0) {
            cash_ops_insert($this, [
                "f_cashbox_id" => $destId,
                "f_session_id" => 0,
                "f_order_id" => "",
                "f_user" => $userId,
                "f_operation_type" => CASH_OP_TRANSFER_IN,
                "f_payment_type_id" => PAYMENT_TYPE_CASH,
                "f_datetime" => $now,
                "f_debit" => $amount,
                "f_credit" => 0,
                "f_currency_id" => $currencyId,
                "f_comment" => $inComment,
            ]);
        }

        return $destId;
    }

    /**
     * Cash collection (encashment): cash leaves the source cashbox.
     * With f_collection_cashbox_id set, the same amount arrives there as a transfer;
     * otherwise only the outgoing operation is written.
     */
    public function CashCollection($params)
    {
        require_once __DIR__ . "/../worker/cash-ops-helper.php";

        $sourceId = $this->resolveCashboxId($params);
        if ($sourceId <= 0) {
            dieWithCode(Translator::t("Source cashbox is required"));
        }
        if (!payment_type_is_cash($this, $sourceId)) {
            dieWithCode(Translator::t("Cash collection is only for the cash payment method"));
        }
        $amount = round((float)($params->amount ?? 0), 2);
        if ($amount <= 0.009) {
            dieWithCode(Translator::t("Amount must be greater than zero"));
        }

        $currencyId = $this->resolveCurrencyId($params, $sourceId);
        $openSession = $this->GetOpenedCashboxSessionId($sourceId);
        $sessionId = (int)($openSession["f_id"] ?? 0);
        $now = date("Y-m-d H:i:s");

        $this->beginTransaction();
        $destId = $this->writeCashCollectionOps(
            $sourceId,
            $sessionId,
            (int)$this->userid,
            $amount,
            $currencyId,
            $now,
            trim((string)($params->comment ?? ""))
        );
        $this->commit();

        $this->result["dest_cashbox_id"] = $destId;
        $this->result["amount"] = $amount;
        $this->echoResult();
    }

    /**
     * Open balance for one partner: suppliers (doc_type=1) credit-debit; customers (2) debit-credit.
     */
    public function PartnerDebtBalance($params)
    {
        $partnerId = (int)($params->partner_id ?? 0);
        $docType = (int)($params->doc_type ?? 0);
        $currencyId = (int)($params->currency_id ?? 0);
        if ($partnerId <= 0) {
            dieWithCode(Translator::t("Partner is required"));
        }
        if ($docType !== 1 && $docType !== 2) {
            dieWithCode(Translator::t("Invalid debt type"));
        }
        if ($currencyId <= 0) {
            $currencyId = 1;
        }

        $balExpr = $docType === 2
            ? "COALESCE(SUM(d.f_debit), 0) - COALESCE(SUM(d.f_credit), 0)"
            : "COALESCE(SUM(d.f_credit), 0) - COALESCE(SUM(d.f_debit), 0)";
        $row = $this->select(
            "SELECT {$balExpr} AS bal
             FROM cash_debts d
             WHERE d.f_partner=? AND d.f_doc_type=? AND d.f_currency_id=?",
            "iii",
            [$partnerId, $docType, $currencyId]
        )->fetch_assoc();

        $this->result["balance"] = (float)($row["bal"] ?? 0);
        $this->result["partner_id"] = $partnerId;
        $this->result["doc_type"] = $docType;
        $this->result["currency_id"] = $currencyId;
        $this->echoResult();
    }

    public function RedeemDebt($params)
    {
        require_once __DIR__ . "/../../worker/uuid.php";

        $docType = (int)($params->doc_type ?? 0);
        $partnerId = (int)($params->partner_id ?? 0);
        $currencyId = (int)($params->currency_id ?? 0);
        $amount = (float)($params->amount ?? 0);
        $cashboxId = (int)($params->cashbox_id ?? 0);
        $paymentTypeId = (int)($params->payment_type_id ?? 1);
        $comment = trim((string)($params->comment ?? ""));

        $dateStr = trim((string)($params->date ?? ""));
        if ($dateStr === "") {
            $txnDate = date("Y-m-d");
        } else {
            $ts = strtotime($dateStr);
            if ($ts === false) {
                dieWithCode(Translator::t("Invalid date"));
            }
            $txnDate = date("Y-m-d", $ts);
        }
        $opDateTime = $txnDate . " " . date("H:i:s");

        if ($docType !== 1 && $docType !== 2) {
            dieWithCode(Translator::t("Invalid debt type"));
        }
        if ($partnerId <= 0) {
            dieWithCode(Translator::t("Partner is required"));
        }
        if ($currencyId <= 0) {
            dieWithCode(Translator::t("Currency is required"));
        }
        if ($amount <= 0.00001) {
            dieWithCode(Translator::t("Amount must be greater than zero"));
        }

        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $allowedPts = [
            PAYMENT_TYPE_CASH,
            PAYMENT_TYPE_CARD,
            PAYMENT_TYPE_BANK,
            PAYMENT_TYPE_BANK2,
            PAYMENT_TYPE_BANK3,
            PAYMENT_TYPE_IDRAM,
            PAYMENT_TELCELL,
        ];
        if (!in_array($paymentTypeId, $allowedPts, true)) {
            dieWithCode(Translator::t("Invalid payment type"));
        }

        // Funds tenders (cash/card/idram/telcell) move through an open cashbox session.
        // Bank transfer only updates the debt ledger — no till required.
        $needsCashbox = cash_ops_counts_as_funds($paymentTypeId);
        if ($needsCashbox) {
            if ($cashboxId <= 0) {
                dieWithCode(Translator::t("Cashbox not selected"));
            }
        } else {
            $cashboxId = 0;
        }

        $uuid = uuid_v4();
        $opComment = $comment !== ""
            ? $comment
            : ($docType === 1
                ? Translator::t("Debt redeem supplier")
                : Translator::t("Debt redeem customer"));

        $debtRow = [
            "f_date" => $txnDate,
            "f_partner" => $partnerId,
            "f_doc_type" => $docType,
            "f_doc_uuid" => $uuid,
            "f_currency_id" => $currencyId,
            "f_comment" => $opComment,
        ];
        if ($docType === 1) {
            $debtRow["f_credit"] = 0;
            $debtRow["f_debit"] = $amount;
        } else {
            $debtRow["f_credit"] = $amount;
            $debtRow["f_debit"] = 0;
        }

        $this->beginTransaction();
        $debtId = (int)$this->insert("cash_debts", $debtRow);

        if ($needsCashbox) {
            $cashSession = $this->GetOpenedCashboxSessionId($cashboxId);
            if (!$cashSession) {
                $this->rollback();
                dieWithCode(Translator::t("No active session"));
            }

            if ($docType === 1) {
                cash_ops_insert($this, [
                    "f_cashbox_id" => (int)$cashSession["f_cashbox_id"],
                    "f_session_id" => (int)$cashSession["f_id"],
                    "f_order_id" => $uuid,
                    "f_user" => $this->userid,
                    "f_operation_type" => CASH_OP_DEBT_REPAYMENT,
                    "f_payment_type_id" => $paymentTypeId,
                    "f_datetime" => $opDateTime,
                    "f_debit" => 0,
                    "f_credit" => $amount,
                    "f_currency_id" => $currencyId,
                    "f_comment" => $opComment,
                ]);
                if (cash_ops_affects_float($paymentTypeId)) {
                    cash_ops_adjust_session_float($this, (int)$cashSession["f_id"], -$amount);
                }
            } else {
                cash_ops_insert($this, [
                    "f_cashbox_id" => (int)$cashSession["f_cashbox_id"],
                    "f_session_id" => (int)$cashSession["f_id"],
                    "f_order_id" => $uuid,
                    "f_user" => $this->userid,
                    "f_operation_type" => CASH_OP_DEBT_RECOVERY,
                    "f_payment_type_id" => $paymentTypeId,
                    "f_datetime" => $opDateTime,
                    "f_debit" => $amount,
                    "f_credit" => 0,
                    "f_currency_id" => $currencyId,
                    "f_comment" => $opComment,
                ]);
                if (cash_ops_affects_float($paymentTypeId)) {
                    cash_ops_adjust_session_float($this, (int)$cashSession["f_id"], $amount);
                }
            }
        }

        $this->commit();
        $this->result["debt_id"] = $debtId;
        $this->result["doc_uuid"] = $uuid;
        $this->echoResult();
    }

    /**
     * Load redeem (manual debt payment) for edit. Only rows not linked to store/order docs.
     */
    public function GetRedeemDebt($params)
    {
        $debtId = (int)($params->debt_id ?? 0);
        if ($debtId <= 0) {
            dieWithCode(Translator::t("id not specified"));
        }
        $debt = $this->loadDebtRow($debtId);
        if (!$debt) {
            die(Translator::t("Not found"));
        }
        $uuid = (string)$debt["f_doc_uuid"];
        if ((int)($debt["f_is_opening"] ?? 0) === 1 || $this->isLinkedDebtDocument($uuid)) {
            die(Translator::t("Only debt payments can be edited"));
        }

        $partner = $this->select(
            "SELECT f_id, TRIM(CONCAT(COALESCE(f_taxname,''), ' ', COALESCE(f_name,''))) AS f_name
             FROM c_partners WHERE f_id=?",
            "i",
            [(int)$debt["f_partner"]]
        )->fetch_assoc();

        $op = $this->findRedeemCashOperation($debt);
        // Heal legacy rows that were saved with empty f_order_id.
        if ($op && trim((string)($op["f_order_id"] ?? "")) === "") {
            $this->select(
                "UPDATE cash_operations SET f_order_id=? WHERE f_id=?",
                "si",
                [$uuid, (int)$op["f_id"]],
                true
            );
            $op["f_order_id"] = $uuid;
        }

        $cashboxName = "";
        if ($op && (int)$op["f_cashbox_id"] > 0) {
            $cb = $this->select("SELECT f_name FROM cash_box WHERE f_id=?", "i", [(int)$op["f_cashbox_id"]])->fetch_assoc();
            $cashboxName = (string)($cb["f_name"] ?? "");
        }

        $docType = (int)$debt["f_doc_type"];
        $amount = $docType === 1 ? (float)$debt["f_debit"] : (float)$debt["f_credit"];
        $comment = (string)($debt["f_comment"] ?? "");
        if ($comment === "" && $op) {
            $comment = (string)($op["f_comment"] ?? "");
        }
        $this->result["redeem"] = [
            "debt_id" => (int)$debt["f_id"],
            "doc_uuid" => $uuid,
            "doc_type" => $docType,
            "partner_id" => (int)$debt["f_partner"],
            "partner_name" => trim((string)($partner["f_name"] ?? "")),
            "currency_id" => (int)$debt["f_currency_id"],
            "date" => (string)$debt["f_date"],
            "amount" => $amount,
            "comment" => $comment,
            "cash_op_id" => $op ? (int)$op["f_id"] : 0,
            "cashbox_id" => $op ? (int)$op["f_cashbox_id"] : 0,
            "cashbox_name" => $cashboxName,
            "payment_type_id" => $op ? (int)$op["f_payment_type_id"] : PAYMENT_TYPE_BANK,
        ];
        $this->echoResult();
    }

    public function UpdateRedeemDebt($params)
    {
        $debtId = (int)($params->debt_id ?? 0);
        if ($debtId <= 0) {
            dieWithCode(Translator::t("id not specified"));
        }

        $amount = (float)($params->amount ?? 0);
        $paymentTypeId = (int)($params->payment_type_id ?? PAYMENT_TYPE_CASH);
        $comment = trim((string)($params->comment ?? ""));

        $dateStr = trim((string)($params->date ?? ""));
        if ($dateStr === "") {
            dieWithCode(Translator::t("Invalid date"));
        }
        $ts = strtotime($dateStr);
        if ($ts === false) {
            dieWithCode(Translator::t("Invalid date"));
        }
        $txnDate = date("Y-m-d", $ts);
        $opDateTime = $txnDate . " " . date("H:i:s");

        if ($amount <= 0.00001) {
            dieWithCode(Translator::t("Amount must be greater than zero"));
        }

        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $allowedPts = [
            PAYMENT_TYPE_CASH,
            PAYMENT_TYPE_CARD,
            PAYMENT_TYPE_BANK,
            PAYMENT_TYPE_BANK2,
            PAYMENT_TYPE_BANK3,
            PAYMENT_TYPE_IDRAM,
            PAYMENT_TELCELL,
        ];
        if (!in_array($paymentTypeId, $allowedPts, true)) {
            dieWithCode(Translator::t("Invalid payment type"));
        }

        $debt = $this->loadDebtRow($debtId);
        if (!$debt) {
            die(Translator::t("Not found"));
        }
        $uuid = (string)$debt["f_doc_uuid"];
        if ((int)($debt["f_is_opening"] ?? 0) === 1 || $this->isLinkedDebtDocument($uuid)) {
            die(Translator::t("Only debt payments can be edited"));
        }

        $docType = (int)$debt["f_doc_type"];
        $oldAmount = $docType === 1 ? (float)$debt["f_debit"] : (float)$debt["f_credit"];
        $opComment = $comment !== ""
            ? $comment
            : ($docType === 1
                ? Translator::t("Debt redeem supplier")
                : Translator::t("Debt redeem customer"));

        $debtUpdate = [
            "f_date" => $txnDate,
            "f_comment" => $opComment,
        ];
        if ($docType === 1) {
            $debtUpdate["f_credit"] = 0;
            $debtUpdate["f_debit"] = $amount;
        } else {
            $debtUpdate["f_credit"] = $amount;
            $debtUpdate["f_debit"] = 0;
        }

        $this->beginTransaction();
        $this->updateDebtRow($debtId, $debtUpdate);

        $op = $this->findRedeemCashOperation($debt);
        if ($op) {
            $methodBox = ensure_cashbox_for_payment_type($this, $paymentTypeId);
            $opUpdate = [
                "f_order_id" => $uuid,
                "f_datetime" => $opDateTime,
                "f_comment" => $opComment,
                "f_affects_float" => payment_type_is_cash($this, $paymentTypeId) ? 1 : 0,
            ];
            if ($methodBox > 0) {
                $opUpdate["f_cashbox_id"] = $methodBox;
            }
            if ($docType === 1) {
                $opUpdate["f_debit"] = 0;
                $opUpdate["f_credit"] = $amount;
            } else {
                $opUpdate["f_debit"] = $amount;
                $opUpdate["f_credit"] = 0;
            }
            $this->update("cash_operations", $opUpdate, (int)$op["f_id"]);

            $delta = $amount - $oldAmount;
            require_once __DIR__ . "/../worker/cash-ops-helper.php";
            if (abs($delta) > 0.00001 && (int)$op["f_session_id"] > 0 && cash_ops_affects_float($paymentTypeId)) {
                if ($docType === 1) {
                    cash_ops_adjust_session_float($this, (int)$op["f_session_id"], -$delta);
                } else {
                    cash_ops_adjust_session_float($this, (int)$op["f_session_id"], $delta);
                }
            }
        }

        $this->commit();
        $this->echoResult();
    }

    public function DeleteRedeemDebt($params)
    {
        $debtId = (int)($params->debt_id ?? 0);
        if ($debtId <= 0) {
            dieWithCode(Translator::t("id not specified"));
        }

        $debt = $this->loadDebtRow($debtId);
        if (!$debt) {
            die(Translator::t("Not found"));
        }
        $uuid = (string)$debt["f_doc_uuid"];
        if ((int)($debt["f_is_opening"] ?? 0) === 1 || $this->isLinkedDebtDocument($uuid)) {
            die(Translator::t("Only debt payments can be deleted"));
        }

        $docType = (int)$debt["f_doc_type"];
        $amount = $docType === 1 ? (float)$debt["f_debit"] : (float)$debt["f_credit"];

        $this->beginTransaction();
        $op = $this->findRedeemCashOperation($debt);
        if ($op) {
            require_once __DIR__ . "/../worker/cash-ops-helper.php";
            $opPt = (int)($op["f_payment_type_id"] ?? PAYMENT_TYPE_CASH);
            if ((int)$op["f_session_id"] > 0 && $amount > 0.00001 && cash_ops_affects_float($opPt)) {
                if ($docType === 1) {
                    cash_ops_adjust_session_float($this, (int)$op["f_session_id"], $amount);
                } else {
                    cash_ops_adjust_session_float($this, (int)$op["f_session_id"], -$amount);
                }
            }
            $this->select("DELETE FROM cash_operations WHERE f_id=?", "i", [(int)$op["f_id"]], true);
            $this->select("DELETE FROM cash_operations WHERE f_order_id=?", "s", [$uuid], true);
        }
        $this->select("DELETE FROM cash_debts WHERE f_id=?", "i", [$debtId], true);
        $this->commit();
        $this->echoResult();
    }

    /**
     * Stored initial balance for one partner and currency.
     * Suppliers (doc_type=1): positive amount is credit (we owe).
     * Customers (doc_type=2): positive amount is debit (they owe us).
     */
    public function GetOpeningBalance($params)
    {
        $partnerId = (int)($params->partner_id ?? 0);
        $docType = (int)($params->doc_type ?? 0);
        $currencyId = (int)($params->currency_id ?? 0);
        if ($partnerId <= 0) {
            dieWithCode(Translator::t("Partner is required"));
        }
        if ($docType !== 1 && $docType !== 2) {
            dieWithCode(Translator::t("Invalid debt type"));
        }
        if ($currencyId <= 0) {
            dieWithCode(Translator::t("Currency is required"));
        }

        $row = $this->select(
            "SELECT f_id, f_date, f_credit, f_debit, COALESCE(f_comment, '') AS f_comment
             FROM cash_debts
             WHERE f_partner=? AND f_doc_type=? AND f_currency_id=? AND f_is_opening=1
             ORDER BY f_id
             LIMIT 1",
            "iii",
            [$partnerId, $docType, $currencyId]
        )->fetch_assoc();

        $amount = 0.0;
        $debtId = 0;
        $date = "";
        $comment = "";
        if ($row) {
            $debtId = (int)$row["f_id"];
            $date = (string)$row["f_date"];
            $comment = (string)$row["f_comment"];
            $credit = (float)$row["f_credit"];
            $debit = (float)$row["f_debit"];
            $amount = $docType === 2 ? ($debit - $credit) : ($credit - $debit);
        }

        $this->result["opening"] = [
            "debt_id" => $debtId,
            "partner_id" => $partnerId,
            "doc_type" => $docType,
            "currency_id" => $currencyId,
            "date" => $date,
            "amount" => round($amount, 2),
            "comment" => $comment,
        ];
        $this->echoResult();
    }

    public function SaveOpeningBalance($params)
    {
        require_once __DIR__ . "/../../worker/uuid.php";

        $partnerId = (int)($params->partner_id ?? 0);
        $docType = (int)($params->doc_type ?? 0);
        $currencyId = (int)($params->currency_id ?? 0);
        $delete = (int)($params->delete ?? 0) === 1;
        $amount = round((float)($params->amount ?? 0), 2);
        $comment = trim((string)($params->comment ?? ""));
        if (function_exists("mb_substr")) {
            $comment = mb_substr($comment, 0, 255);
        } else {
            $comment = substr($comment, 0, 255);
        }

        if ($partnerId <= 0) {
            dieWithCode(Translator::t("Partner is required"));
        }
        if ($docType !== 1 && $docType !== 2) {
            dieWithCode(Translator::t("Invalid debt type"));
        }
        if ($currencyId <= 0) {
            dieWithCode(Translator::t("Currency is required"));
        }
        if (!$delete && abs($amount) < 0.00001) {
            dieWithCode(Translator::t("Enter a non-zero amount"));
        }

        $dateStr = trim((string)($params->date ?? ""));
        $txnDate = "2000-01-01";
        if (!$delete) {
            if ($dateStr === "") {
                dieWithCode(Translator::t("Invalid date"));
            }
            $ts = strtotime($dateStr);
            if ($ts === false) {
                dieWithCode(Translator::t("Invalid date"));
            }
            $txnDate = date("Y-m-d", $ts);
        }

        $credit = 0.0;
        $debit = 0.0;
        if ($amount >= 0) {
            if ($docType === 2) {
                $debit = $amount;
            } else {
                $credit = $amount;
            }
        } else {
            $abs = abs($amount);
            if ($docType === 2) {
                $credit = $abs;
            } else {
                $debit = $abs;
            }
        }

        $this->beginTransaction();
        $this->select(
            "DELETE FROM cash_debts WHERE f_partner=? AND f_doc_type=? AND f_currency_id=? AND f_is_opening=1",
            "iii",
            [$partnerId, $docType, $currencyId],
            true
        );
        $debtId = 0;
        if (!$delete) {
            $debtId = (int)$this->insert("cash_debts", [
                "f_date" => $txnDate,
                "f_partner" => $partnerId,
                "f_doc_type" => $docType,
                "f_doc_uuid" => uuid_v4(),
                "f_credit" => $credit,
                "f_debit" => $debit,
                "f_currency_id" => $currencyId,
                "f_comment" => $comment,
                "f_is_opening" => 1,
            ]);
        }
        $this->commit();

        $this->result["debt_id"] = $debtId;
        $this->result["amount"] = $delete ? 0 : $amount;
        $this->echoResult();
    }

    private function loadDebtRow(int $debtId): ?array
    {
        $row = $this->select(
            "SELECT f_id, f_date, f_partner, f_doc_type, f_doc_uuid, f_credit, f_debit, f_currency_id,
                    COALESCE(f_is_opening, 0) AS f_is_opening,
                    COALESCE(f_comment, '') AS f_comment
             FROM cash_debts WHERE f_id=?",
            "i",
            [$debtId]
        )->fetch_assoc();
        return $row ?: null;
    }

    private function updateDebtRow(int $debtId, array $fields): void
    {
        $this->update("cash_debts", $fields, $debtId);
    }

    /**
     * @param array<string,mixed> $debt
     * @return array<string,mixed>|null
     */
    private function findRedeemCashOperation(array $debt): ?array
    {
        $uuid = (string)($debt["f_doc_uuid"] ?? "");
        if ($uuid !== "") {
            $op = $this->select(
                "SELECT op.f_id, op.f_cashbox_id, op.f_session_id, op.f_order_id, COALESCE(cb.f_id, 1) AS f_payment_type_id, op.f_datetime, op.f_debit, op.f_credit, op.f_comment
                 FROM cash_operations op
                 LEFT JOIN cash_box cb ON cb.f_id = op.f_cashbox_id
                 WHERE op.f_order_id=? LIMIT 1",
                "s",
                [$uuid]
            )->fetch_assoc();
            if ($op) {
                return $op;
            }
        }

        $docType = (int)($debt["f_doc_type"] ?? 0);
        $amount = $docType === 1 ? (float)$debt["f_debit"] : (float)$debt["f_credit"];
        $date = (string)($debt["f_date"] ?? "");
        if ($amount <= 0.00001 || $date === "") {
            return null;
        }
        $opType = $docType === 1 ? CASH_OP_DEBT_REPAYMENT : CASH_OP_DEBT_RECOVERY;
        if ($docType === 1) {
            $op = $this->select(
                "SELECT op.f_id, op.f_cashbox_id, op.f_session_id, op.f_order_id, COALESCE(cb.f_id, 1) AS f_payment_type_id, op.f_datetime, op.f_debit, op.f_credit, op.f_comment
                 FROM cash_operations op
                 LEFT JOIN cash_box cb ON cb.f_id = op.f_cashbox_id
                 WHERE (op.f_order_id IS NULL OR op.f_order_id='')
                   AND op.f_operation_type=?
                   AND DATE(op.f_datetime)=?
                   AND ABS(op.f_credit-?) < 0.009
                 ORDER BY op.f_id DESC
                 LIMIT 1",
                "isd",
                [$opType, $date, $amount]
            )->fetch_assoc();
        } else {
            $op = $this->select(
                "SELECT op.f_id, op.f_cashbox_id, op.f_session_id, op.f_order_id, COALESCE(cb.f_id, 1) AS f_payment_type_id, op.f_datetime, op.f_debit, op.f_credit, op.f_comment
                 FROM cash_operations op
                 LEFT JOIN cash_box cb ON cb.f_id = op.f_cashbox_id
                 WHERE (op.f_order_id IS NULL OR op.f_order_id='')
                   AND op.f_operation_type=?
                   AND DATE(op.f_datetime)=?
                   AND ABS(op.f_debit-?) < 0.009
                 ORDER BY op.f_id DESC
                 LIMIT 1",
                "isd",
                [$opType, $date, $amount]
            )->fetch_assoc();
        }
        return $op ?: null;
    }

    private function isLinkedDebtDocument(string $uuid): bool
    {
        if ($uuid === "") {
            return true;
        }
        $store = $this->select("SELECT f_id FROM store_document WHERE f_id=? LIMIT 1", "s", [$uuid])->fetch_assoc();
        if ($store) {
            return true;
        }
        $order = $this->select("SELECT f_id FROM o_header WHERE f_id=? LIMIT 1", "s", [$uuid])->fetch_assoc();
        return (bool)$order;
    }

    /**
     * Manual cash movement: explicit f_operation_type or infer from debit/credit.
     */
    private function resolveCashOperationType(object $params): int
    {
        $opType = (int)($params->f_operation_type ?? 0);
        if ($opType > 0) {
            return $opType;
        }

        $debit = (float)($params->f_debit ?? 0);
        $credit = (float)($params->f_credit ?? 0);
        if ($debit > 0.009) {
            return CASH_OP_DEBT_RECOVERY;
        }
        if ($credit > 0.009) {
            return CASH_OP_TOTAL_EXPENSES;
        }

        return 0;
    }
}
