<?php
# © 2026 , Kudryashov Vasili
# Shift + Tender helpers for cash_session / cash_operations (not e_cash).

require_once __DIR__ . "/dict-payment.php";
require_once __DIR__ . "/dict-cash-operation-type.php";
require_once __DIR__ . "/../../worker/fmt.php";

/**
 * Display name of a payment type: custom cash_payment_types.f_name, else the translated default.
 *
 * @param object $db Auth-like with select()
 */
function payment_type_name(object $db, int $paymentTypeId): string
{
    static $custom = null;
    if ($custom === null) {
        $custom = [];
        try {
            $rows = $db->select(
                "SELECT f_id, f_name FROM cash_box WHERE COALESCE(f_name, '') <> ''"
            )->fetch_all(MYSQLI_ASSOC);
            foreach ($rows as $r) {
                $custom[(int)$r["f_id"]] = trim((string)$r["f_name"]);
            }
        } catch (Throwable $e) {
            $custom = [];
        }
    }
    if (($custom[$paymentTypeId] ?? '') !== '') {
        return $custom[$paymentTypeId];
    }
    $payment = require __DIR__ . "/dict-payment.php";
    return Translator::t($payment["names"][$paymentTypeId] ?? ("PT" . $paymentTypeId));
}

/**
 * Transfer payments (Bank / Bank 2 / Bank 3) require a partner unless the type flag is off.
 * Debt always requires a partner. Missing column or row means required (default on).
 *
 * @param object $db Auth-like with select()
 */
function payment_type_requires_partner(object $db, int $paymentTypeId): bool
{
    if ($paymentTypeId === PAYMENT_DEBT) {
        return true;
    }
    if (!in_array($paymentTypeId, [PAYMENT_TYPE_BANK, PAYMENT_TYPE_BANK2, PAYMENT_TYPE_BANK3], true)) {
        return false;
    }
    static $flags = null;
    if ($flags === null) {
        $flags = [];
        try {
            $has = $db->select("SHOW COLUMNS FROM cash_box LIKE 'f_require_partner'")->num_rows > 0;
            if ($has) {
                $rows = $db->select(
                    "SELECT f_id, COALESCE(f_require_partner, 1) AS f_require_partner FROM cash_box"
                )->fetch_all(MYSQLI_ASSOC);
                foreach ($rows as $r) {
                    $flags[(int)$r["f_id"]] = (int)$r["f_require_partner"] !== 0;
                }
            }
        } catch (Throwable $e) {
            $flags = [];
        }
    }
    if (!array_key_exists($paymentTypeId, $flags)) {
        return true;
    }
    return $flags[$paymentTypeId];
}

/**
 * Payment types that create cash_operations rows (turnover on the shift).
 */
function cash_ops_records_payment(int $paymentTypeId): bool
{
    $payment = require __DIR__ . "/dict-payment.php";
    if (!empty($payment["cashbox"][$paymentTypeId])) {
        return true;
    }
    return $paymentTypeId > PAYMENT_TYPE_BANK3;
}

/** Order field for a cashbox that is not one of the built-in payment columns. */
function order_custom_cashbox_field(int $cashboxId): string
{
    return "f_cb_" . $cashboxId;
}

/**
 * Amounts punched on cashboxes created in settings (id > 11).
 *
 * @param array<string,mixed> $odata
 * @return array<int,float>
 */
function order_custom_cashbox_amounts(array $odata): array
{
    $out = [];
    foreach ($odata as $key => $value) {
        if (!is_string($key) || !preg_match('/^f_cb_(\d+)$/', $key, $m)) {
            continue;
        }
        $id = (int)$m[1];
        if ($id <= PAYMENT_TYPE_BANK3) {
            continue;
        }
        $out[$id] = (float)$value;
    }
    return $out;
}

/**
 * Real-money types that can show a remaining balance next to cash.
 * Complimentary / other / debt / prepaid are excluded.
 */
function cash_ops_balance_type(int $paymentTypeId): bool
{
    $payment = require __DIR__ . "/dict-payment.php";
    return !empty($payment["balance"][$paymentTypeId]);
}

/**
 * Whether this type's remaining balance is shown in the cashbox UI.
 * Cash is always shown. Others follow cash_payment_types.f_show_in_cashbox.
 *
 * @param object $db Auth-like with select()
 */
function cash_ops_show_in_cashbox(object $db, int $paymentTypeId): bool
{
    if ($paymentTypeId === PAYMENT_TYPE_CASH) {
        return true;
    }
    if (!cash_ops_balance_type($paymentTypeId)) {
        return false;
    }
    static $flags = null;
    if ($flags === null) {
        $flags = [];
        try {
            $has = $db->select("SHOW COLUMNS FROM cash_box LIKE 'f_show_in_cashbox'")->num_rows > 0;
            if ($has) {
                $rows = $db->select(
                    "SELECT f_id, COALESCE(f_show_in_cashbox, 0) AS f_show_in_cashbox FROM cash_box"
                )->fetch_all(MYSQLI_ASSOC);
                foreach ($rows as $r) {
                    $flags[(int)$r["f_id"]] = (int)$r["f_show_in_cashbox"] !== 0;
                }
            }
        } catch (Throwable $e) {
            $flags = [];
        }
    }
    return !empty($flags[$paymentTypeId]);
}

/**
 * Remaining balances to show on the open cashbox / shift: cash = drawer float,
 * other flagged types = net of this session's cash_operations.
 *
 * @return list<array{f_payment_type_id:int,f_name:string,f_available:float,f_available_fmt:string}>
 */
function cash_ops_cashbox_session_display_balances(object $db, int $sessionId, float $expectedCash): array
{
    $payment = require __DIR__ . "/dict-payment.php";
    $nets = [];
    if ($sessionId > 0) {
        $rows = $db->select(
            "SELECT cb.f_id AS f_payment_type_id, SUM(COALESCE(op.f_debit, 0) - COALESCE(op.f_credit, 0)) AS f_net
             FROM cash_operations op
             JOIN cash_box cb ON cb.f_id = op.f_cashbox_id
             WHERE op.f_session_id = ?
             GROUP BY cb.f_id",
            "i",
            [$sessionId]
        )->fetch_all(MYSQLI_ASSOC);
        foreach ($rows as $r) {
            $nets[(int)$r["f_payment_type_id"]] = (float)$r["f_net"];
        }
    }

    $out = [];
    foreach ($payment["editable"] as $pt) {
        $pt = (int)$pt;
        if (!cash_ops_show_in_cashbox($db, $pt)) {
            continue;
        }
        $amount = $pt === PAYMENT_TYPE_CASH
            ? (float)$expectedCash
            : (float)($nets[$pt] ?? 0);
        $amount = round($amount, 2);
        $out[] = [
            "f_payment_type_id" => $pt,
            "f_name" => payment_type_name($db, $pt),
            "f_available" => $amount,
            "f_available_fmt" => money_fmt($amount),
        ];
    }
    return $out;
}

/**
 * Payment types that count as transferable cashbox funds (real money).
 */
function cash_ops_counts_as_funds(int $paymentTypeId): bool
{
    $payment = require __DIR__ . "/dict-payment.php";
    if (isset($payment["funds"][$paymentTypeId])) {
        return (bool)$payment["funds"][$paymentTypeId];
    }
    // Legacy fallback: cashbox + float/card-like before funds map existed.
    return !empty($payment["cashbox"][$paymentTypeId]) && cash_ops_affects_float($paymentTypeId);
}

/**
 * Only cash tender moves the physical drawer float (f_amount_expected).
 */
function cash_ops_affects_float(int $paymentTypeId): bool
{
    $payment = require __DIR__ . "/dict-payment.php";
    if (isset($payment["affects_float"][$paymentTypeId])) {
        return (bool)$payment["affects_float"][$paymentTypeId];
    }
    return $paymentTypeId === PAYMENT_TYPE_CASH;
}

/**
 * Insert one cash_operations row. Sets f_affects_float from payment type.
 *
 * @param object $db Auth-like with insert()
 * @param array<string,mixed> $row
 */
/**
 * Drawer cash follows cash_payment_types.f_is_cash. Missing column: only type 1.
 *
 * @param object $db Auth-like with select()
 */
function payment_type_is_cash(object $db, int $paymentTypeId): bool
{
    static $flags = null;
    if ($flags === null) {
        $flags = [];
        try {
            $has = $db->select("SHOW COLUMNS FROM cash_box LIKE 'f_is_cash'")->num_rows > 0;
            if ($has) {
                $rows = $db->select(
                    "SELECT f_id, COALESCE(f_is_cash, 0) AS f_is_cash FROM cash_box"
                )->fetch_all(MYSQLI_ASSOC);
                foreach ($rows as $r) {
                    $flags[(int)$r["f_id"]] = (int)$r["f_is_cash"] !== 0;
                }
            }
        } catch (Throwable $e) {
            $flags = [];
        }
    }
    if (array_key_exists($paymentTypeId, $flags)) {
        return $flags[$paymentTypeId];
    }
    return $paymentTypeId === PAYMENT_TYPE_CASH;
}

/**
 * The cashbox id of a payment method. They are the same id.
 *
 * @param object $db Auth-like with select()
 */
function cashbox_for_payment_type(object $db, int $paymentTypeId): int
{
    static $ids = null;
    if ($ids === null) {
        $ids = [];
        try {
            $rows = $db->select("SELECT f_id FROM cash_box")->fetch_all(MYSQLI_ASSOC);
            foreach ($rows as $r) {
                $ids[(int)$r["f_id"]] = true;
            }
        } catch (Throwable $e) {
            $ids = [];
        }
    }
    if ($paymentTypeId <= 0) {
        return 0;
    }
    if (!empty($ids[$paymentTypeId])) {
        return $paymentTypeId;
    }
    try {
        $row = $db->select("SELECT f_id FROM cash_box WHERE f_id = ?", "i", [$paymentTypeId])->fetch_assoc();
        if ($row) {
            $ids[$paymentTypeId] = true;
            return $paymentTypeId;
        }
    } catch (Throwable $e) {
    }
    return 0;
}

/**
 * Cashbox of a payment method. Creates one when the method does not have a cashbox yet.
 *
 * @param object $db Auth-like with select() and insert()
 */
function ensure_cashbox_for_payment_type(object $db, int $paymentTypeId): int
{
    if ($paymentTypeId <= 0) {
        return 0;
    }
    $row = $db->select(
        "SELECT f_id FROM cash_box WHERE f_id = ?",
        "i",
        [$paymentTypeId]
    )->fetch_assoc();
    if ($row) {
        return (int)$row["f_id"];
    }
    if (!method_exists($db, "insert")) {
        return 0;
    }
    $isCash = $paymentTypeId === PAYMENT_TYPE_CASH ? 1 : 0;
    $db->insert("cash_box", [
        "f_id" => $paymentTypeId,
        "f_name" => "",
        "f_currency_id" => 1,
        "f_waiter" => 1,
        "f_require_partner" => 1,
        "f_show_in_cashbox" => $isCash,
        "f_is_cash" => $isCash,
    ]);
    return $paymentTypeId;
}

/**
 * Open session of a cashbox, creating one with a zero opening float when none is open.
 *
 * @param object $db Auth-like with select() and insert()
 */
function cash_ops_ensure_open_session(object $db, int $cashboxId, int $userId): int
{
    if ($cashboxId <= 0) {
        return 0;
    }
    $row = $db->select(
        "SELECT f_id FROM cash_session WHERE f_state = 1 AND f_cashbox_id = ? ORDER BY f_id DESC LIMIT 1",
        "i",
        [$cashboxId]
    )->fetch_assoc();
    if ($row) {
        return (int)$row["f_id"];
    }
    if (!method_exists($db, "insert")) {
        dieWithCode(Translator::t("No active cashbox session"));
    }
    $db->insert("cash_session", [
        "f_state" => 1,
        "f_cashbox_id" => $cashboxId,
        "f_user_open" => $userId,
        "f_date_open" => date("Y-m-d H:i:s"),
        "f_amount_open" => 0,
        "f_amount_fact" => 0,
        "f_amount_expected" => 0,
        "f_amount_difference" => 0,
    ]);
    $opened = $db->select(
        "SELECT f_id FROM cash_session WHERE f_state = 1 AND f_cashbox_id = ? ORDER BY f_id DESC LIMIT 1",
        "i",
        [$cashboxId]
    )->fetch_assoc();
    return (int)($opened["f_id"] ?? 0);
}

/**
 * Workstation may list many cashless methods and at most one cash method.
 * Empty list leaves the stored cashbox id alone.
 *
 * @param list<int> $paymentTypeIds
 * @param array<int,bool> $isCashByType
 * @param array<int,int> $cashboxByType
 * @return array{ok:bool,cashbox_id:?int,error:string}
 */
function cash_ops_station_cashbox_id(array $paymentTypeIds, array $isCashByType, array $cashboxByType): array
{
    $ids = [];
    foreach ($paymentTypeIds as $pt) {
        $pt = (int)$pt;
        if ($pt > 0) {
            $ids[$pt] = $pt;
        }
    }
    if ($ids === []) {
        return ["ok" => true, "cashbox_id" => null, "error" => ""];
    }
    $cashIds = [];
    foreach ($ids as $pt) {
        if (empty($isCashByType[$pt])) {
            continue;
        }
        $box = (int)($cashboxByType[$pt] ?? 0);
        if ($box <= 0) {
            return ["ok" => false, "cashbox_id" => null, "error" => "No cashbox for this payment method"];
        }
        $cashIds[$box] = $box;
    }
    if (count($cashIds) > 1) {
        return ["ok" => false, "cashbox_id" => null, "error" => "Only one cash payment method is allowed on a workstation"];
    }
    if (count($cashIds) === 1) {
        return ["ok" => true, "cashbox_id" => (int)array_key_first($cashIds), "error" => ""];
    }
    return ["ok" => true, "cashbox_id" => 0, "error" => ""];
}

function cash_ops_insert(object $db, array $row): void
{
    unset($row["f_payment_type_id"]);
    $cashboxId = (int)($row["f_cashbox_id"] ?? 0);
    $cashbox = null;
    if ($cashboxId > 0 && method_exists($db, "select")) {
        try {
            $cashbox = $db->select(
                "SELECT f_currency_id, f_id AS f_payment_type_id FROM cash_box WHERE f_id=?",
                "i",
                [$cashboxId]
            )->fetch_assoc();
        } catch (Throwable $e) {
            $cashbox = $db->select(
                "SELECT f_currency_id FROM cash_box WHERE f_id=?",
                "i",
                [$cashboxId]
            )->fetch_assoc();
        }
    }
    if (!array_key_exists("f_affects_float", $row)) {
        $pt = (int)($cashbox["f_payment_type_id"] ?? 0);
        $row["f_affects_float"] = payment_type_is_cash($db, $pt) ? 1 : 0;
    }
    if (!isset($row["f_currency_id"]) || (int)$row["f_currency_id"] <= 0) {
        $currencyId = (int)($cashbox["f_currency_id"] ?? 1);
        if ($currencyId <= 0) {
            $currencyId = 1;
        }
        $row["f_currency_id"] = $currencyId;
    }
    if (!isset($row["f_debit"])) {
        $row["f_debit"] = 0;
    }
    if (!isset($row["f_credit"])) {
        $row["f_credit"] = 0;
    }
    $db->insert("cash_operations", $row);
}

/**
 * Adjust cash_session.f_amount_expected by cash-float delta only.
 * Positive delta = more expected cash in drawer.
 *
 * @param object $db Auth-like with select()
 */
function cash_ops_adjust_session_float(object $db, int $sessionId, float $delta): void
{
    if ($sessionId <= 0 || abs($delta) < 0.00001) {
        return;
    }
    $db->select(
        "UPDATE cash_session SET f_amount_expected = f_amount_expected + ? WHERE f_id = ?",
        "di",
        [$delta, $sessionId],
        true
    );
}

/**
 * Write each tender onto the cashbox of that payment method and its open session.
 * Cash tenders go to $cashboxId when that cashbox is marked cash (the station drawer).
 * $sessionId is ignored. Float moves only for methods marked cash.
 *
 * @param object $db
 * @param array<int,float> $debitsByPaymentType payment_type_id => debit amount
 * @return float cash float delta
 */
function cash_ops_post_sale_payments(
    object $db,
    int $cashboxId,
    int $sessionId,
    string $orderId,
    int $userId,
    array $debitsByPaymentType,
    string $comment = "",
    int $currencyId = 1,
    int $operationType = CASH_OP_SALES_REVENUE
): float {
    $stationCashbox = $cashboxId > 0 && payment_type_is_cash($db, $cashboxId)
        ? cashbox_for_payment_type($db, $cashboxId)
        : 0;
    unset($sessionId);
    $floatBySession = [];
    foreach ($debitsByPaymentType as $pt => $debit) {
        $pt = (int)$pt;
        $debit = (float)$debit;
        if ($debit < 0.00001 || !cash_ops_records_payment($pt)) {
            continue;
        }
        $box = ensure_cashbox_for_payment_type($db, $pt);
        if ($stationCashbox > 0 && payment_type_is_cash($db, $pt)) {
            $box = $stationCashbox;
        }
        if ($box <= 0) {
            continue;
        }
        $sid = cash_ops_ensure_open_session($db, $box, $userId);
        if ($sid <= 0) {
            dieWithCode(Translator::t("No active cashbox session"));
        }
        $affects = payment_type_is_cash($db, $pt);
        cash_ops_insert($db, [
            "f_cashbox_id" => $box,
            "f_session_id" => $sid,
            "f_order_id" => $orderId,
            "f_user" => $userId,
            "f_operation_type" => $operationType,
            "f_payment_type_id" => $pt,
            "f_datetime" => date("Y-m-d H:i:s"),
            "f_debit" => $debit,
            "f_credit" => 0,
            "f_currency_id" => $currencyId,
            "f_comment" => $comment,
            "f_affects_float" => $affects ? 1 : 0,
        ]);
        if ($affects) {
            $floatBySession[$sid] = ($floatBySession[$sid] ?? 0) + $debit;
        }
    }
    $floatDelta = 0.0;
    foreach ($floatBySession as $sid => $delta) {
        cash_ops_adjust_session_float($db, (int)$sid, (float)$delta);
        $floatDelta += (float)$delta;
    }
    return $floatDelta;
}

/**
 * Reverse float impact of an order's ops that affect the drawer, then delete those ops.
 * Call before DELETE FROM cash_operations WHERE f_order_id=...
 *
 * @param object $db
 */
function cash_ops_reverse_order_float(object $db, string $orderId): void
{
    $sessionRows = $db->select(
        "SELECT f_session_id,
                COALESCE(SUM(CASE WHEN f_affects_float = 1 THEN f_debit ELSE 0 END), 0) AS debit_sum,
                COALESCE(SUM(CASE WHEN f_affects_float = 1 THEN f_credit ELSE 0 END), 0) AS credit_sum
         FROM cash_operations
         WHERE f_order_id = ? AND f_session_id > 0
         GROUP BY f_session_id",
        "s",
        [$orderId]
    )->fetch_all(MYSQLI_ASSOC);

    foreach ($sessionRows as $sr) {
        $sid = (int)($sr["f_session_id"] ?? 0);
        if ($sid <= 0) {
            continue;
        }
        // Debits raised expected; credits lowered it — reverse both.
        $delta = (float)$sr["credit_sum"] - (float)$sr["debit_sum"];
        cash_ops_adjust_session_float($db, $sid, $delta);
    }
}

/**
 * Tender totals for a session (all recorded payment types).
 *
 * @param object $db
 * @return list<array{f_payment_type_id:int,f_name:string,f_debit:float,f_credit:float,f_net:float,f_affects_float:int}>
 */
function cash_ops_session_tender_breakdown(object $db, int $sessionId, float|int|string|null $amountOpen = 0.0): array
{
    $amountOpen = (float)($amountOpen ?? 0);
    $payment = require __DIR__ . "/dict-payment.php";
    $rows = $db->select(
        "SELECT cb.f_id AS f_payment_type_id,
                COALESCE(SUM(op.f_debit), 0) AS f_debit,
                COALESCE(SUM(op.f_credit), 0) AS f_credit,
                MAX(op.f_affects_float) AS f_affects_float
         FROM cash_operations op
         JOIN cash_box cb ON cb.f_id = op.f_cashbox_id
         WHERE op.f_session_id = ?
         GROUP BY cb.f_id
         ORDER BY cb.f_id",
        "i",
        [$sessionId]
    )->fetch_all(MYSQLI_ASSOC);

    $byPt = [];
    foreach ($rows as $r) {
        $pt = (int)$r["f_payment_type_id"];
        if ($pt <= 0 || !cash_ops_records_payment($pt)) {
            continue;
        }
        $debit = (float)$r["f_debit"];
        $credit = (float)$r["f_credit"];
        $byPt[$pt] = [
            "f_payment_type_id" => $pt,
            "f_name" => payment_type_name($db, $pt),
            "f_debit" => $debit,
            "f_credit" => $credit,
            "f_net" => $debit - $credit,
            "f_affects_float" => cash_ops_affects_float($pt) ? 1 : 0,
        ];
    }

    // Opening float counts as cash already in the drawer.
    if ($amountOpen > 0.00001 || isset($byPt[PAYMENT_TYPE_CASH])) {
        if (!isset($byPt[PAYMENT_TYPE_CASH])) {
            $byPt[PAYMENT_TYPE_CASH] = [
                "f_payment_type_id" => PAYMENT_TYPE_CASH,
                "f_name" => payment_type_name($db, PAYMENT_TYPE_CASH),
                "f_debit" => 0.0,
                "f_credit" => 0.0,
                "f_net" => 0.0,
                "f_affects_float" => 1,
            ];
        }
        $byPt[PAYMENT_TYPE_CASH]["f_net"] += $amountOpen;
        $byPt[PAYMENT_TYPE_CASH]["f_opening"] = $amountOpen;
    }

    ksort($byPt);
    return array_values($byPt);
}

/**
 * Net tender amounts for one order (payment fields minus change; change from cash first, then funds).
 *
 * @param array<string,mixed> $odata order f_data
 * @return array<int,float> payment_type_id => net amount
 */
function cash_ops_order_payment_debits(array $odata): array
{
    $payment = require __DIR__ . "/dict-payment.php";
    $debits = [];
    foreach ($payment["types"] as $pt) {
        $pn = $payment["fields"][$pt] ?? null;
        if ($pn === null) {
            continue;
        }
        $debits[(int)$pt] = (float)($odata[$pn] ?? 0);
    }
    foreach (order_custom_cashbox_amounts($odata) as $id => $amount) {
        $debits[(int)$id] = (float)$amount;
    }

    $change = (float)($odata["f_amount_change"] ?? 0);
    if ($change <= 0.00001) {
        return $debits;
    }

    $cashPt = PAYMENT_TYPE_CASH;
    $cashTendered = $debits[$cashPt] ?? 0.0;
    $deduct = min($change, $cashTendered);
    $debits[$cashPt] = $cashTendered - $deduct;
    $change -= $deduct;

    if ($change <= 0.00001) {
        return $debits;
    }

    foreach ($payment["types"] as $pt) {
        $pt = (int)$pt;
        if (empty($payment["funds"][$pt]) || $pt === PAYMENT_TYPE_CASH) {
            continue;
        }
        $deduct = min($change, $debits[$pt] ?? 0.0);
        $debits[$pt] = ($debits[$pt] ?? 0.0) - $deduct;
        $change -= $deduct;
        if ($change <= 0.00001) {
            break;
        }
    }

    return $debits;
}

/**
 * Sales for a session by payment type — from closed orders of this shift.
 * Independent of cashbox/funds flags: whatever was punched on the order is reported.
 *
 * @return list<array{f_payment_type_id:int,f_name:string,f_debit:float,f_credit:float,f_net:float,f_net_fmt:string}>
 */
function cash_ops_session_sales_by_payment(object $db, int $sessionId): array
{
    $payment = require __DIR__ . "/dict-payment.php";
    $rows = $db->select(
        "SELECT f_data FROM o_header WHERE f_cash_session_id = ? AND f_state = 2",
        "i",
        [$sessionId]
    )->fetch_all(MYSQLI_ASSOC);

    $byPt = [];
    foreach ($rows as $row) {
        $odata = json_decode($row["f_data"] ?? "{}", true);
        if (!is_array($odata)) {
            $odata = [];
        }
        foreach (cash_ops_order_payment_debits($odata) as $pt => $amount) {
            $pt = (int)$pt;
            $amount = (float)$amount;
            if ($pt <= 0 || $amount < 0.00001) {
                continue;
            }
            if (!isset($byPt[$pt])) {
                $byPt[$pt] = [
                    "f_payment_type_id" => $pt,
                    "f_name" => payment_type_name($db, $pt),
                    "f_debit" => 0.0,
                    "f_credit" => 0.0,
                    "f_net" => 0.0,
                ];
            }
            $byPt[$pt]["f_debit"] += $amount;
            $byPt[$pt]["f_net"] += $amount;
        }
    }

    ksort($byPt);
    $out = [];
    foreach ($byPt as $row) {
        $row["f_net_fmt"] = money_fmt($row["f_net"]);
        $out[] = $row;
    }
    return $out;
}

/**
 * Total sales revenue for a session (sum of all payment types punched on closed orders).
 */
function cash_ops_session_sales_revenue(object $db, int $sessionId): float
{
    $sum = 0.0;
    foreach (cash_ops_session_sales_by_payment($db, $sessionId) as $row) {
        $sum += (float)($row["f_net"] ?? 0);
    }
    return $sum;
}

define("CASH_DISCREPANCY_SHORTAGE", 1);
define("CASH_DISCREPANCY_OVERAGE", 2);
define("CASH_DISCREPANCY_STAGE_OPEN", 1);
define("CASH_DISCREPANCY_STAGE_CLOSE", 2);

/**
 * Salary corrections stored with no shift and f_affects_float = 0.
 * They change the cashbox balance and stay out of every shift total.
 */
function cash_ops_unbound_salary_net(object $db, int $cashboxId, int $currencyId, string $asOf): float
{
    if ($cashboxId <= 0) {
        return 0.0;
    }
    $row = $db->select(
        "SELECT COALESCE(SUM(f_debit), 0) - COALESCE(SUM(f_credit), 0) AS f_net
         FROM cash_operations
         WHERE f_cashbox_id = ? AND COALESCE(f_currency_id, 1) = ?
           AND f_operation_type = ? AND COALESCE(f_session_id, 0) = 0
           AND COALESCE(f_affects_float, 0) = 0
           AND f_datetime <= ?",
        "iiis",
        [$cashboxId, $currencyId, CASH_OP_SALARIES, $asOf]
    )->fetch_assoc();
    return (float)($row["f_net"] ?? 0);
}

/**
 * Cash left in the drawer.
 * Open shift: opening float plus operations that move the drawer.
 * Closed counted shift: the counted leftover, plus drawer moves after that close.
 * Shortage and overage are not part of this sum.
 * Salary corrections with no shift are added on top and are not part of a shift.
 */
function cash_ops_drawer_balance(object $db, int $cashboxId, int $currencyId = 1, ?string $asOf = null): float
{
    if ($cashboxId <= 0) {
        return 0.0;
    }
    $asOf = ($asOf !== null && $asOf !== "") ? $asOf : date("Y-m-d H:i:s");
    $currencyId = $currencyId > 0 ? $currencyId : 1;
    $unboundSalary = cash_ops_unbound_salary_net($db, $cashboxId, $currencyId, $asOf);

    $session = $db->select(
        "SELECT f_id, f_cashbox_id, f_state, f_date_open, f_date_close, f_amount_open, f_amount_fact,
                COALESCE(f_cash_counted, 0) AS f_cash_counted,
                COALESCE(f_open_counted, 0) AS f_open_counted
         FROM cash_session
         WHERE f_cashbox_id = ?
           AND f_date_open <= ?
           AND (f_state = 1 OR f_date_close IS NULL OR f_date_close >= ?)
         ORDER BY f_id DESC
         LIMIT 1",
        "iss",
        [$cashboxId, $asOf, $asOf]
    )->fetch_assoc();
    if ($session) {
        $openAmt = cash_ops_resolve_amount_open($db, $session);
        $net = cash_ops_float_net(
            $db,
            $cashboxId,
            $currencyId,
            (int)$session["f_id"],
            (string)$session["f_date_open"],
            $asOf
        );
        return round($openAmt + $net + $unboundSalary, 2);
    }

    $closed = $db->select(
        "SELECT f_id, f_cashbox_id, f_date_open, f_date_close, f_amount_open, f_amount_fact,
                COALESCE(f_cash_counted, 0) AS f_cash_counted,
                COALESCE(f_open_counted, 0) AS f_open_counted
         FROM cash_session
         WHERE f_cashbox_id = ? AND f_state = 2 AND f_date_close IS NOT NULL AND f_date_close <= ?
         ORDER BY f_id DESC
         LIMIT 1",
        "is",
        [$cashboxId, $asOf]
    )->fetch_assoc();
    if (!$closed) {
        $row = $db->select(
        "SELECT COALESCE(SUM(f_debit), 0) - COALESCE(SUM(f_credit), 0) AS f_net
         FROM cash_operations
         WHERE f_cashbox_id = ? AND COALESCE(f_currency_id, 1) = ?
           AND f_affects_float = 1 AND f_operation_type NOT IN (?, ?) AND f_datetime <= ?",
            "iiiis",
            [$cashboxId, $currencyId, CASH_OP_CASH_SHORTAGE, CASH_OP_CASH_OVERAGE, $asOf]
        )->fetch_assoc();
        return round((float)($row["f_net"] ?? 0) + $unboundSalary, 2);
    }

    if ((int)$closed["f_cash_counted"] === 1) {
        $base = (float)$closed["f_amount_fact"];
    } else {
        $base = cash_ops_resolve_amount_open($db, $closed);
        $base += cash_ops_float_net(
            $db,
            $cashboxId,
            $currencyId,
            (int)$closed["f_id"],
            (string)$closed["f_date_open"],
            (string)$closed["f_date_close"]
        );
    }
    $row = $db->select(
        "SELECT COALESCE(SUM(f_debit), 0) - COALESCE(SUM(f_credit), 0) AS f_net
         FROM cash_operations
         WHERE f_cashbox_id = ? AND COALESCE(f_currency_id, 1) = ?
           AND f_affects_float = 1 AND f_operation_type NOT IN (?, ?)
           AND COALESCE(f_session_id, 0) = 0
           AND f_datetime > ? AND f_datetime <= ?",
        "iiiiss",
        [$cashboxId, $currencyId, CASH_OP_CASH_SHORTAGE, CASH_OP_CASH_OVERAGE, (string)$closed["f_date_close"], $asOf]
    )->fetch_assoc();
    return round($base + (float)($row["f_net"] ?? 0) + $unboundSalary, 2);
}

/**
 * Balance shown for a cashbox. Cash uses the drawer. Other methods use their operations.
 */
function cash_ops_cashbox_balance(object $db, int $cashboxId, int $currencyId = 1, ?string $asOf = null): float
{
    if ($cashboxId <= 0) {
        return 0.0;
    }
    if (payment_type_is_cash($db, $cashboxId)) {
        return cash_ops_drawer_balance($db, $cashboxId, $currencyId, $asOf);
    }
    $asOf = ($asOf !== null && $asOf !== "") ? $asOf : date("Y-m-d H:i:s");
    $currencyId = $currencyId > 0 ? $currencyId : 1;
    $row = $db->select(
        "SELECT COALESCE(SUM(f_debit), 0) - COALESCE(SUM(f_credit), 0) AS f_net
         FROM cash_operations
         WHERE f_cashbox_id = ? AND COALESCE(f_currency_id, 1) = ? AND f_datetime <= ?",
        "iis",
        [$cashboxId, $currencyId, $asOf]
    )->fetch_assoc();
    return round((float)($row["f_net"] ?? 0), 2);
}

function cash_ops_resolve_amount_open(object $db, array $session): float
{
    $amount = (float)($session["f_amount_open"] ?? 0);
    if (abs($amount) >= 0.0001 || !empty($session["f_open_counted"])) {
        return $amount;
    }
    $cashboxId = (int)($session["f_cashbox_id"] ?? 0);
    $sessionId = (int)($session["f_id"] ?? 0);
    if ($cashboxId <= 0 || $sessionId <= 0) {
        return 0.0;
    }
    $prev = $db->select(
        "SELECT f_id, f_cashbox_id, f_date_open, f_date_close, f_amount_open, f_amount_fact,
                COALESCE(f_cash_counted, 0) AS f_cash_counted,
                COALESCE(f_open_counted, 0) AS f_open_counted
         FROM cash_session
         WHERE f_cashbox_id = ? AND f_state = 2 AND f_id < ?
         ORDER BY f_id DESC
         LIMIT 1",
        "ii",
        [$cashboxId, $sessionId]
    )->fetch_assoc();
    if (!$prev) {
        return 0.0;
    }
    if ((int)$prev["f_cash_counted"] === 1) {
        return round((float)$prev["f_amount_fact"], 2);
    }
    $openAmt = cash_ops_resolve_amount_open($db, $prev);
    $until = (string)($prev["f_date_close"] ?? $prev["f_date_open"] ?? date("Y-m-d H:i:s"));
    return round($openAmt + cash_ops_float_net($db, $cashboxId, 1, (int)$prev["f_id"], (string)$prev["f_date_open"], $until), 2);
}

function cash_ops_float_net(
    object $db,
    int $cashboxId,
    int $currencyId,
    int $sessionId,
    string $openedAt,
    string $until
): float {
    $row = $db->select(
        "SELECT COALESCE(SUM(f_debit), 0) - COALESCE(SUM(f_credit), 0) AS f_net
         FROM cash_operations
         WHERE f_cashbox_id = ? AND COALESCE(f_currency_id, 1) = ?
           AND f_affects_float = 1 AND f_operation_type NOT IN (?, ?) AND f_datetime <= ?
           AND (f_session_id = ? OR (COALESCE(f_session_id, 0) = 0 AND f_datetime >= ?))",
        "iiiisis",
        [$cashboxId, $currencyId, CASH_OP_CASH_SHORTAGE, CASH_OP_CASH_OVERAGE, $until, $sessionId, $openedAt]
    )->fetch_assoc();
    return (float)($row["f_net"] ?? 0);
}

/**
 * Post the count gap so the cashbox balance becomes the counted amount.
 * Shortage is money out, overage is money in. The row does not move the drawer
 * by itself: the counted amount is stored as the new balance base.
 *
 * @param object $db Auth-like with insert()
 * @param float $diff counted - shown balance (negative = shortage)
 */
function cash_ops_post_count_adjustment(
    object $db,
    int $cashboxId,
    int $sessionId,
    int $userId,
    int $currencyId,
    float $diff,
    string $datetime,
    string $stage
): void {
    $diff = round($diff, 2);
    if ($cashboxId <= 0 || abs($diff) < 0.009) {
        return;
    }
    $overage = $diff > 0;
    $amount = abs($diff);
    $comment = ($overage ? "Cash overage" : "Cash shortage") . " on " . $stage . ": " . number_format($amount, 2, ".", "");
    cash_ops_insert($db, [
        "f_cashbox_id" => $cashboxId,
        "f_session_id" => $sessionId,
        "f_order_id" => "",
        "f_user" => $userId,
        "f_operation_type" => $overage ? CASH_OP_CASH_OVERAGE : CASH_OP_CASH_SHORTAGE,
        "f_datetime" => $datetime,
        "f_debit" => $overage ? $amount : 0,
        "f_credit" => $overage ? 0 : $amount,
        "f_currency_id" => $currencyId > 0 ? $currencyId : 1,
        "f_affects_float" => 0,
        "f_comment" => mb_substr($comment, 0, 255),
    ]);
}

/**
 * Whether this cash row changes the real drawer balance.
 * Count shortage and overage are the snap to the counted amount, not a second movement.
 *
 * @param array<string,mixed> $op
 */
function cash_ops_row_moves_drawer(array $op): bool
{
    $type = (int)($op["f_operation_type"] ?? 0);
    if ($type === CASH_OP_CASH_SHORTAGE || $type === CASH_OP_CASH_OVERAGE) {
        return false;
    }
    if (!empty($op["f_affects_float"])) {
        return true;
    }
    return $type === CASH_OP_SALARIES
        && (int)($op["f_session_id"] ?? 0) === 0;
}

/**
 * Log a shortage/overage found on shift open or close into cash_discrepancy (to be resolved later).
 * The counted amount is the new balance base. The gap is also posted as a cash row.
 * Skipped silently while the table does not exist yet (DB update not applied).
 *
 * @param object $db Auth-like with select()/insert()
 * @param float $diff counted - shown balance (negative = shortage)
 */
function cash_discrepancy_log(
    object $db,
    int $stage,
    float $diff,
    int $cashboxId,
    int $sessionId,
    int $shiftUserId,
    int $countedUserId,
    int $currencyId,
    string $datetime
): void {
    static $tableExists = null;
    if ($tableExists === null) {
        $tableExists = $db->select("SHOW TABLES LIKE 'cash_discrepancy'")->num_rows > 0;
    }
    if (!$tableExists || abs($diff) < 0.009) {
        return;
    }
    $db->insert("cash_discrepancy", [
        "f_date" => $datetime,
        "f_type" => $diff < 0 ? CASH_DISCREPANCY_SHORTAGE : CASH_DISCREPANCY_OVERAGE,
        "f_stage" => $stage,
        "f_amount" => round(abs($diff), 2),
        "f_currency_id" => $currencyId > 0 ? $currencyId : 1,
        "f_cashbox_id" => $cashboxId,
        "f_session_id" => $sessionId,
        "f_user" => $shiftUserId,
        "f_user_counted" => $countedUserId,
        "f_resolved" => 0,
    ]);
}

/**
 * Expected cash in drawer = opening balance + operations that move the drawer.
 * Salary saved again can be stored with no shift. That cash still left the drawer
 * during this shift, so those rows reduce the close total.
 * Shortage/overage are not salary rows and stay out.
 */
function cash_ops_session_expected_cash(object $db, int $sessionId, float|int|string|null $amountOpen = 0): float
{
    $amountOpen = (float)($amountOpen ?? 0);
    $row = $db->select(
        "SELECT COALESCE(SUM(f_debit), 0) - COALESCE(SUM(f_credit), 0) AS f_net
         FROM cash_operations
         WHERE f_session_id = ? AND f_affects_float = 1
           AND f_operation_type NOT IN (?, ?)",
        "iii",
        [$sessionId, CASH_OP_CASH_SHORTAGE, CASH_OP_CASH_OVERAGE]
    )->fetch_assoc();
    $net = (float)($row["f_net"] ?? 0);
    if ($sessionId <= 0) {
        return $amountOpen + $net;
    }
    $session = $db->select(
        "SELECT f_cashbox_id, f_date_open, f_date_close FROM cash_session WHERE f_id = ?",
        "i",
        [$sessionId]
    )->fetch_assoc();
    $openedAt = trim((string)($session["f_date_open"] ?? ""));
    $cashboxId = (int)($session["f_cashbox_id"] ?? 0);
    if ($openedAt === "" || $cashboxId <= 0) {
        return $amountOpen + $net;
    }
    $until = trim((string)($session["f_date_close"] ?? ""));
    if ($until === "") {
        $until = date("Y-m-d H:i:s");
    }
    $loose = $db->select(
        "SELECT COALESCE(SUM(f_debit), 0) - COALESCE(SUM(f_credit), 0) AS f_net
         FROM cash_operations
         WHERE f_cashbox_id = ? AND f_operation_type = ?
           AND COALESCE(f_session_id, 0) = 0
           AND f_datetime >= ? AND f_datetime <= ?",
        "iiss",
        [$cashboxId, CASH_OP_SALARIES, $openedAt, $until]
    )->fetch_assoc();
    return $amountOpen + $net + (float)($loose["f_net"] ?? 0);
}
