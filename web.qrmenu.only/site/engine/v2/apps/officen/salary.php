<?php
# © 2026 , Kudryashov Vasili
# Created: 2026-03-13 10:51:39

require_once __DIR__ . "/index.php";
require_once __DIR__ . "/../../worker/helper.php";
require_once __DIR__ . "/../../worker/uuid.php";
require_once __DIR__ . "/../worker/cash-ops-helper.php";

class Salary extends Auth
{
    public function StaffPosition($params)
    {
        $staff = (int)($params->staff ?? $params->f_staff ?? 0);
        if ($staff <= 0) {
            dieWithCode("Employee is required");
        }

        $sql = <<<SQL
        SELECT
            u.f_group AS f_position,
            g.f_name AS f_position_name,
            (SELECT COALESCE(SUM(ss.f_amount_credit) - SUM(ss.f_amount_debit), 0)
             FROM s_salary ss WHERE ss.f_staff = u.f_id) AS f_debt
        FROM s_user u
        LEFT JOIN s_user_group g ON g.f_id = u.f_group
        WHERE u.f_id = ?
        SQL;

        $row = $this->select($sql, "i", [$staff])->fetch_assoc();
        $this->result["f_position"] = (int)($row["f_position"] ?? 0);
        $this->result["f_position_name"] = (string)($row["f_position_name"] ?? "");
        $this->result["f_debt"] = (float)($row["f_debt"] ?? 0);
        $this->echoResult();
    }

    /**
     * Staff with attendance on the day: checked out (DATE(f_out)=day) or still open (f_out IS NULL, DATE(f_in)=day).
     * Open shifts are included with f_shift_closed=false so salary is not calculated until checkout.
     */
    public function AutofillAccrual($params)
    {
        $date = trim((string)($params->date ?? ''));
        if ($date === '') {
            dieWithCode("Salary date is required");
        }

        if (strtotime($date . ' 00:00:00') === false) {
            dieWithCode("Invalid salary date");
        }

        $sql = <<<SQL
        SELECT
            u.f_id AS f_staff,
            TRIM(CONCAT(u.f_last, ' ', u.f_first)) AS f_staff_name,
            COALESCE(NULLIF(a.f_position, 0), u.f_group) AS f_position,
            gr.f_name AS f_position_name,
            (SELECT COALESCE(SUM(ss.f_amount_credit) - SUM(ss.f_amount_debit), 0)
             FROM s_salary ss WHERE ss.f_staff = u.f_id) AS f_debt,
            a.f_out,
            a.f_in
        FROM s_attendance a
        INNER JOIN s_user u ON u.f_id = a.f_worker
        LEFT JOIN s_user_group gr ON gr.f_id = COALESCE(NULLIF(a.f_position, 0), u.f_group)
        WHERE (a.f_out IS NOT NULL AND DATE(a.f_out) = ?)
           OR (a.f_out IS NULL AND DATE(a.f_in) = ?)
        ORDER BY a.f_worker,
                 CASE WHEN a.f_out IS NULL THEN 1 ELSE 0 END,
                 COALESCE(a.f_out, a.f_in) DESC
        SQL;

        $rows = $this->select($sql, 'ss', [$date, $date])->fetch_all(MYSQLI_ASSOC);

        $seen = [];
        $items = [];
        foreach ($rows as $row) {
            $staffId = (int)($row['f_staff'] ?? 0);
            if ($staffId <= 0 || isset($seen[$staffId])) {
                continue;
            }
            $seen[$staffId] = true;
            $times = $this->attendanceTimesForDay($staffId, $date);
            $shiftClosed = ($times['out'] ?? '') !== '';
            $items[] = [
                'f_staff' => $staffId,
                'f_staff_name' => (string)($row['f_staff_name'] ?? ''),
                'f_position' => (int)($row['f_position'] ?? 0),
                'f_position_name' => (string)($row['f_position_name'] ?? ''),
                'f_debt' => (float)($row['f_debt'] ?? 0),
                'f_time_in' => $times['in'],
                'f_time_out' => $times['out'],
                'f_shift_closed' => $shiftClosed,
            ];
        }

        $this->result['items'] = $items;
        $this->echoResult();
    }

    public function Open($params)
    {
        $date = $params->date ?? null;
        if (empty($date)) {
            dieWithCode("Salary date is required");
        }

        $f_type = (int)($params->f_type ?? $params->type ?? 1);
        if ($f_type !== 1 && $f_type !== 2) {
            dieWithCode("Invalid salary type");
        }

        $sql = <<<SQL
        SELECT
            s.f_id,
            s.f_staff,
            COALESCE(NULLIF(s.f_position, 0), u.f_group) AS f_position,
            CONCAT(u.f_last, ' ', u.f_first) AS f_staff_name,
            gr.f_name AS f_position_name,
            COALESCE(s.f_fixed, 0) AS f_fixed,
            COALESCE(s.f_calculated, 0) AS f_calculated,
            COALESCE(s.f_dish_taxable_base, 0) AS f_dish_taxable_base,
            COALESCE(s.f_bonus, 0) AS f_bonus,
            COALESCE(s.f_fine, 0) AS f_fine,
            COALESCE(s.f_amount_credit, 0) AS f_amount_credit,
            COALESCE(s.f_amount_debit, 0) AS f_amount_debit,
            COALESCE(s.f_cashbox_id, 0) AS f_cashbox_id,
            (SELECT COALESCE(SUM(ss.f_amount_credit) - SUM(ss.f_amount_debit), 0)
             FROM s_salary ss WHERE ss.f_staff = s.f_staff) AS f_debt
        FROM s_salary s
        LEFT JOIN s_user u ON u.f_id = s.f_staff
        LEFT JOIN s_user_group gr ON gr.f_id = COALESCE(NULLIF(s.f_position, 0), u.f_group)
        WHERE s.f_date = ?
          AND s.f_type = ?
        ORDER BY u.f_last, u.f_first, gr.f_name
        SQL;

        $items = $this->select($sql, "si", [$date, $f_type])->fetch_all(MYSQLI_ASSOC);
        $paidByStaff = [];
        $cashboxByStaff = [];
        if ($f_type === 1) {
            $paidRows = $this->select(
                "SELECT f_staff,
                        COALESCE(SUM(f_amount_debit), 0) AS f_paid,
                        COALESCE(MAX(f_cashbox_id), 0) AS f_cashbox_id
                 FROM s_salary WHERE f_date=? AND f_type=2 GROUP BY f_staff",
                "s",
                [$date]
            )->fetch_all(MYSQLI_ASSOC);
            foreach ($paidRows as $pr) {
                $sid = (int)$pr["f_staff"];
                $paidByStaff[$sid] = (float)$pr["f_paid"];
                $cashboxByStaff[$sid] = (int)$pr["f_cashbox_id"];
            }
        }
        $cashboxNames = [];
        foreach ($items as &$item) {
            $times = $this->attendanceTimesForDay((int)($item["f_staff"] ?? 0), (string)$date);
            $item["f_time_in"] = $times["in"];
            $item["f_time_out"] = $times["out"];
            $item["f_shift_closed"] = ($times["out"] ?? "") !== "";
            if ($f_type === 1) {
                $sid = (int)($item["f_staff"] ?? 0);
                $paid = (float)($paidByStaff[$sid] ?? 0.0);
                $item["f_paid"] = $paid;
                $item["f_payment_posted"] = $paid > 0.001 ? 1 : 0;
                $cbId = (int)($cashboxByStaff[$sid] ?? 0);
                $item["f_cashbox_id"] = $cbId;
                if ($cbId > 0) {
                    if (!isset($cashboxNames[$cbId])) {
                        $cb = $this->select("SELECT f_name FROM cash_box WHERE f_id=?", "i", [$cbId])->fetch_assoc();
                        $cashboxNames[$cbId] = (string)($cb["f_name"] ?? "");
                    }
                    $item["f_cashbox_name"] = $cashboxNames[$cbId];
                } else {
                    $item["f_cashbox_name"] = "";
                }
            } else {
                $paid = (float)($item["f_amount_debit"] ?? 0);
                $item["f_payment_posted"] = $paid > 0.001 ? 1 : 0;
                $cbId = (int)($item["f_cashbox_id"] ?? 0);
                if ($cbId > 0) {
                    if (!isset($cashboxNames[$cbId])) {
                        $cb = $this->select("SELECT f_name FROM cash_box WHERE f_id=?", "i", [$cbId])->fetch_assoc();
                        $cashboxNames[$cbId] = (string)($cb["f_name"] ?? "");
                    }
                    $item["f_cashbox_name"] = $cashboxNames[$cbId];
                } else {
                    $item["f_cashbox_name"] = "";
                }
            }
        }
        unset($item);
        $this->result["items"] = $items;
        if ($f_type === 1 || $f_type === 2) {
            $this->result["payment"] = $this->paymentSourceForDate((string)$date);
        }
        $this->echoResult();
    }

    /**
     * Payment statement source (cashbox + payment type) for the date; f_cashbox_id 0 = paid outside the cashboxes.
     *
     * @return array<string,mixed>
     */
    private function paymentSourceForDate(string $date): array
    {
        $row = $this->paymentHeader($date);
        if (!$row) {
            return ["exists" => false, "f_cashbox_id" => 0, "f_cashbox_name" => "", "f_payment_type_id" => PAYMENT_TYPE_CASH];
        }
        $cb = $this->select("SELECT f_name FROM cash_box WHERE f_id=?", "i", [(int)$row["f_cashbox_id"]])->fetch_assoc();
        return [
            "exists" => true,
            "f_cashbox_id" => (int)$row["f_cashbox_id"],
            "f_cashbox_name" => (string)($cb["f_name"] ?? ""),
            "f_payment_type_id" => (int)$row["f_payment_type_id"],
        ];
    }

    /**
     * Salary payment statement date for a cash row (cash_operations.f_order_id = f_uuid).
     */
    public function PaymentDate($params)
    {
        $uuid = trim((string)($params->uuid ?? ""));
        if ($uuid === "") {
            die(Translator::t("Document not found"));
        }
        if ($this->select("SHOW TABLES LIKE 's_salary_payment_doc'")->num_rows === 0) {
            die(Translator::t("Document not found"));
        }
        $row = $this->select(
            "SELECT f_date FROM s_salary_payment_doc WHERE f_uuid=? LIMIT 1",
            "s",
            [$uuid]
        )->fetch_assoc();
        $date = trim((string)($row["f_date"] ?? ""));
        if ($date === "") {
            die(Translator::t("Document not found"));
        }
        $this->result["date"] = $date;
        $this->echoResult();
    }

    private function paymentHeader(string $date): ?array
    {
        $exists = $this->select("SHOW TABLES LIKE 's_salary_payment_doc'")->num_rows > 0;
        if (!$exists) {
            return null;
        }
        $row = $this->select("SELECT * FROM s_salary_payment_doc WHERE f_date=?", "s", [$date])->fetch_assoc();
        return $row ?: null;
    }

    /**
     * Cash rows of a payment statement. f_state is 0 when the row has no shift.
     *
     * @return list<array<string,mixed>>
     */
    private function paymentCashRows(string $uuid): array
    {
        if ($uuid === "") {
            return [];
        }
        return $this->select(
            "SELECT op.f_session_id, op.f_debit, op.f_credit,
                    COALESCE(cs.f_state, 0) AS f_state
             FROM cash_operations op
             LEFT JOIN cash_session cs ON cs.f_id = op.f_session_id
             WHERE op.f_order_id = ?",
            "s",
            [$uuid]
        )->fetch_all(MYSQLI_ASSOC);
    }

    /**
     * @param list<array<string,mixed>> $rows
     */
    private function hasClosedPaymentCash(array $rows): bool
    {
        foreach ($rows as $r) {
            if ((int)$r["f_session_id"] > 0 && (int)$r["f_state"] === 2) {
                return true;
            }
        }
        return false;
    }

    /**
     * Money already out of closed shifts (credit - debit).
     *
     * @param list<array<string,mixed>> $rows
     */
    private function closedPaymentNet(array $rows): float
    {
        $net = 0.0;
        foreach ($rows as $r) {
            if ((int)$r["f_session_id"] > 0 && (int)$r["f_state"] === 2) {
                $net += (float)$r["f_credit"] - (float)$r["f_debit"];
            }
        }
        return round($net, 2);
    }

    private function openSessionId(int $cashboxId): int
    {
        if ($cashboxId <= 0) {
            return 0;
        }
        $session = $this->select(
            "SELECT f_id FROM cash_session WHERE f_cashbox_id = ? AND f_state = 1 ORDER BY f_id DESC LIMIT 1",
            "i",
            [$cashboxId]
        )->fetch_assoc();
        return (int)($session["f_id"] ?? 0);
    }

    /**
     * Cash payout must sit on the open shift of that cashbox.
     * Unbound rows (session 0) never show in shift movements and cause a shortage on close.
     */
    private function requireOpenSession(int $cashboxId): int
    {
        $sessionId = $this->openSessionId($cashboxId);
        if ($sessionId <= 0) {
            dieWithCode(Translator::t("No active cashbox session"));
        }
        return $sessionId;
    }

    /**
     * True when this statement still has cash rows on an open shift or without a shift.
     * Clearing the cashbox on re-save would delete them and leave a shortage.
     *
     * @param list<array<string,mixed>> $rows
     */
    private function hasAdjustablePaymentCash(array $rows): bool
    {
        foreach ($rows as $r) {
            $sid = (int)$r["f_session_id"];
            $state = (int)$r["f_state"];
            if ($sid <= 0 || $state === 1) {
                $net = (float)$r["f_credit"] - (float)$r["f_debit"];
                if (abs($net) >= 0.009) {
                    return true;
                }
            }
        }
        return false;
    }

    /** Soft prompt: client may remove the cash payment document and retry save. */
    private function respondNeedRemoveCashPayment(): void
    {
        $this->result["need_remove_cash_payment"] = true;
        $this->result["message"] = Translator::t(
            "Salary is already paid from the cashbox. Remove the cashbox payment and continue?"
        );
        $this->echoResult();
    }

    /**
     * Drop rows that are still editable: an open shift, or no shift.
     * Closed-shift rows and their stored totals stay.
     */
    private function unpostAdjustablePaymentCash(string $uuid): void
    {
        if ($uuid === "") {
            return;
        }
        $rows = $this->select(
            "SELECT op.f_session_id,
                    COALESCE(SUM(CASE WHEN op.f_affects_float = 1 THEN op.f_credit - op.f_debit ELSE 0 END), 0) AS f_delta
             FROM cash_operations op
             INNER JOIN cash_session cs ON cs.f_id = op.f_session_id AND cs.f_state = 1
             WHERE op.f_order_id = ?
             GROUP BY op.f_session_id",
            "s",
            [$uuid]
        )->fetch_all(MYSQLI_ASSOC);
        foreach ($rows as $r) {
            cash_ops_adjust_session_float($this, (int)$r["f_session_id"], (float)$r["f_delta"]);
        }
        $this->select(
            "DELETE op FROM cash_operations op
             LEFT JOIN cash_session cs ON cs.f_id = op.f_session_id
             WHERE op.f_order_id = ?
               AND (COALESCE(op.f_session_id, 0) = 0 OR cs.f_state = 1)",
            "s",
            [$uuid],
            true
        );
    }

    /**
     * Remove all salary cash ops for the statement and reverse float on any sessions that had them.
     * Cashboxes may work without sessions — no open-shift requirement.
     */
    private function unpostAllPaymentCash(string $uuid): void
    {
        if ($uuid === "") {
            return;
        }
        $rows = $this->select(
            "SELECT op.f_session_id,
                    COALESCE(SUM(CASE WHEN op.f_affects_float = 1 THEN op.f_credit - op.f_debit ELSE 0 END), 0) AS f_delta
             FROM cash_operations op
             WHERE op.f_order_id = ?
               AND COALESCE(op.f_session_id, 0) > 0
             GROUP BY op.f_session_id",
            "s",
            [$uuid]
        )->fetch_all(MYSQLI_ASSOC);
        foreach ($rows as $r) {
            cash_ops_adjust_session_float($this, (int)$r["f_session_id"], (float)$r["f_delta"]);
        }
        $this->select(
            "DELETE FROM cash_operations WHERE f_order_id = ?",
            "s",
            [$uuid],
            true
        );
    }

    /**
     * One salary cash operation per employee.
     * Session is optional: attach to open shift when present, otherwise session 0.
     *
     * @param list<array{staff:int,amount:float,cashbox?:int,payment_type?:int,currency?:int}> $payments
     */
    private function postPaymentCash(string $uuid, string $date, int $cashboxId, int $paymentTypeId, int $currencyId, int $sessionId, array $payments): void
    {
        $now = date("Y-m-d H:i:s");
        $dateLabel = date("d.m.Y", strtotime($date));
        $floatBySession = [];

        foreach ($payments as $p) {
            $rowCashbox = max(0, (int)($p["cashbox"] ?? $cashboxId));
            if ($rowCashbox <= 0) {
                continue;
            }
            $rowPaymentType = max(0, (int)($p["payment_type"] ?? $paymentTypeId));
            if ($rowPaymentType <= 0) {
                $rowPaymentType = $rowCashbox;
            }
            $rowCurrency = max(1, (int)($p["currency"] ?? $currencyId));
            $rowSession = array_key_exists("session", $p)
                ? max(0, (int)$p["session"])
                : $sessionId;
            if (!array_key_exists("session", $p) && $rowCashbox !== $cashboxId) {
                $rowSession = $this->openSessionId($rowCashbox);
            }

            $u = $this->select("SELECT TRIM(CONCAT(COALESCE(f_last, ''), ' ', COALESCE(f_first, ''))) AS f_name FROM s_user WHERE f_id=?",
                "i", [$p["staff"]])->fetch_assoc();
            // Store English template text; translate_cash_operation_comment localizes on display.
            $comment = "Salary payment " . $dateLabel . ": " . (string)($u["f_name"] ?? $p["staff"]);
            $affects = ($rowSession > 0 && payment_type_is_cash($this, $rowCashbox)) ? 1 : 0;
            cash_ops_insert($this, [
                "f_cashbox_id" => $rowCashbox,
                "f_session_id" => $rowSession,
                "f_order_id" => $uuid,
                "f_user" => (int)$this->userid,
                "f_staff" => max(0, (int)($p["staff"] ?? 0)),
                "f_operation_type" => CASH_OP_SALARIES,
                "f_payment_type_id" => $rowPaymentType,
                "f_datetime" => $now,
                "f_debit" => 0,
                "f_credit" => $p["amount"],
                "f_currency_id" => $rowCurrency,
                "f_affects_float" => $affects,
                "f_comment" => mb_substr($comment, 0, 255),
            ]);
            if ($affects && $rowSession > 0) {
                $floatBySession[$rowSession] = ($floatBySession[$rowSession] ?? 0.0) - (float)$p["amount"];
            }
        }
        foreach ($floatBySession as $sid => $delta) {
            cash_ops_adjust_session_float($this, (int)$sid, (float)$delta);
        }
    }

    /**
     * Part of the payout that belongs to the shift open right now.
     * Positive = more salary out of the drawer, negative = return into the cashbox.
     * Kept on the session so shift close subtracts the same cash that left the drawer.
     */
    private function postSalarySessionDelta(string $uuid, string $date, int $cashboxId, int $paymentTypeId, int $currencyId, int $sessionId, float $amount): void
    {
        $amount = round($amount, 2);
        if ($sessionId <= 0 || $cashboxId <= 0 || abs($amount) < 0.009) {
            return;
        }
        $dateLabel = date("d.m.Y", strtotime($date));
        $comment = $amount > 0
            ? "Salary payment " . $dateLabel
            : "Salary payment return " . $dateLabel;
        $affects = payment_type_is_cash($this, $cashboxId > 0 ? $cashboxId : $paymentTypeId) ? 1 : 0;
        cash_ops_insert($this, [
            "f_cashbox_id" => $cashboxId,
            "f_session_id" => $sessionId,
            "f_order_id" => $uuid,
            "f_user" => (int)$this->userid,
            "f_operation_type" => CASH_OP_SALARIES,
            "f_payment_type_id" => $paymentTypeId,
            "f_datetime" => date("Y-m-d H:i:s"),
            "f_debit" => $amount < 0 ? round(-$amount, 2) : 0,
            "f_credit" => $amount > 0 ? $amount : 0,
            "f_currency_id" => $currencyId,
            "f_affects_float" => $affects,
            "f_comment" => mb_substr($comment, 0, 255),
        ]);
        if ($affects) {
            cash_ops_adjust_session_float($this, $sessionId, -$amount);
        }
    }

    /**
     * Difference against money already posted on closed shifts.
     * Positive = more salary out, negative = return into the cashbox.
     * No shift. f_affects_float = 0 so shift totals ignore the row; the cashbox balance adds it back.
     * Only for reversing closed-shift totals when a payment document is removed.
     * Save / PayOne must never create unbound salary — that hides the expense from the shift
     * and leaves a shortage on close equal to the payout.
     */
    private function postUnboundSalaryDifference(string $uuid, string $date, int $cashboxId, int $paymentTypeId, int $currencyId, float $amount): void
    {
        $amount = round($amount, 2);
        if ($cashboxId <= 0 || abs($amount) < 0.009) {
            return;
        }
        $dateLabel = date("d.m.Y", strtotime($date));
        $comment = $amount > 0
            ? "Salary payment " . $dateLabel
            : "Salary payment return " . $dateLabel;
        cash_ops_insert($this, [
            "f_cashbox_id" => $cashboxId,
            "f_session_id" => 0,
            "f_order_id" => $uuid,
            "f_user" => (int)$this->userid,
            "f_operation_type" => CASH_OP_SALARIES,
            "f_payment_type_id" => $paymentTypeId,
            "f_datetime" => date("Y-m-d H:i:s"),
            "f_debit" => $amount < 0 ? round(-$amount, 2) : 0,
            "f_credit" => $amount > 0 ? $amount : 0,
            "f_currency_id" => $currencyId,
            "f_affects_float" => 0,
            "f_comment" => mb_substr($comment, 0, 255),
        ]);
    }

    /**
     * Delete a salary document for the date; a payment statement also removes its cash operations.
     */
    public function RemoveDocument($params)
    {
        $date = (string)($params->date ?? "");
        if ($date === "") {
            dieWithCode("Salary date is required");
        }
        $f_type = (int)($params->f_type ?? $params->type ?? 1);
        if ($f_type !== 1 && $f_type !== 2) {
            dieWithCode("Invalid salary type");
        }

        $this->beginTransaction();
        try {
            if ($f_type === 2) {
                require_once __DIR__ . "/../worker/cash-ops-helper.php";
                $header = $this->paymentHeader($date);
                if ($header) {
                    $uuid = (string)$header["f_uuid"];
                    $this->unpostAllPaymentCash($uuid);
                    $this->select("DELETE FROM s_salary_payment_doc WHERE f_date = ?", "s", [$date], true);
                }
            }
            $this->select("DELETE FROM s_salary WHERE f_date = ? AND f_type = ?", "si", [$date, $f_type], true);
            $this->commit();
        } catch (Throwable $e) {
            $this->rollback();
            dieWithCode("Salary remove failed: " . $e->getMessage());
        }

        $this->result["removed"] = true;
        $this->echoResult();
    }

    /**
     * One employee payout for a date. Appends a payment row and a cash operation.
     * Different cashboxes on the same date are allowed; cash session is optional.
     */
    public function PayOne($params)
    {
        $staff = (int)($params->staff ?? $params->f_staff ?? 0);
        $amount = round((float)($params->amount ?? 0), 2);
        $date = trim((string)($params->date ?? date("Y-m-d")));
        if ($staff <= 0) {
            dieWithCode(Translator::t("Employee is required"));
        }
        if ($amount <= 0) {
            dieWithCode(Translator::t("Amount is required"));
        }
        if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $date) || strtotime($date . " 00:00:00") === false) {
            dieWithCode(Translator::t("Invalid salary date"));
        }

        $user = $this->select(
            "SELECT f_group FROM s_user WHERE f_id=?",
            "i",
            [$staff]
        )->fetch_assoc();
        if (!$user) {
            dieWithCode(Translator::t("Employee not found"));
        }
        $position = (int)($user["f_group"] ?? 0);
        if ($position <= 0) {
            dieWithCode(Translator::t("Set the employee position first"));
        }

        $cashboxId = max(0, (int)($params->cashbox_id ?? 0));
        $paymentTypeId = (int)($params->payment_type_id ?? ($cashboxId > 0 ? $cashboxId : PAYMENT_TYPE_CASH));
        $currencyId = 1;
        if ($cashboxId > 0) {
            $methodBox = cashbox_for_payment_type($this, $paymentTypeId);
            if ($methodBox > 0) {
                $cashboxId = $methodBox;
            }
            $cb = $this->select(
                "SELECT f_currency_id FROM cash_box WHERE f_id=?",
                "i",
                [$cashboxId]
            )->fetch_assoc();
            if (!$cb) {
                dieWithCode(Translator::t("Cashbox not found"));
            }
            $currencyId = max(1, (int)($cb["f_currency_id"] ?? 1));
            if ($paymentTypeId <= 0) {
                $paymentTypeId = $cashboxId;
            }
        }

        $header = $this->paymentHeader($date);
        $payOneSessionId = $cashboxId > 0 ? $this->openSessionId($cashboxId) : 0;

        $this->beginTransaction();
        try {
            $this->insert("s_salary", [
                "f_date" => $date,
                "f_type" => 2,
                "f_staff" => $staff,
                "f_position" => $position,
                "f_fixed" => 0,
                "f_calculated" => 0,
                "f_bonus" => 0,
                "f_fine" => 0,
                "f_amount_credit" => 0,
                "f_amount_debit" => $amount,
                "f_cashbox_id" => $cashboxId,
            ]);

            if ($this->select("SHOW TABLES LIKE 's_salary_payment_doc'")->num_rows > 0) {
                $uuid = is_array($header) ? trim((string)($header["f_uuid"] ?? "")) : "";
                if ($uuid === "") {
                    $uuid = uuid_v4();
                }
                $headerCashbox = $cashboxId;
                if (is_array($header) && (int)($header["f_cashbox_id"] ?? 0) > 0
                    && (int)$header["f_cashbox_id"] !== $cashboxId) {
                    $headerCashbox = 0;
                }
                $this->select(
                    "INSERT INTO s_salary_payment_doc (f_date, f_uuid, f_cashbox_id, f_payment_type_id, f_currency_id, f_user, f_updated)
                     VALUES (?, ?, ?, ?, ?, ?, NOW())
                     ON DUPLICATE KEY UPDATE
                        f_uuid = IF(CHAR_LENGTH(f_uuid) < 8, VALUES(f_uuid), f_uuid),
                        f_cashbox_id = VALUES(f_cashbox_id),
                        f_payment_type_id = VALUES(f_payment_type_id),
                        f_currency_id = VALUES(f_currency_id),
                        f_user = VALUES(f_user),
                        f_updated = NOW()",
                    "ssiiii",
                    [$date, $uuid, $headerCashbox, $paymentTypeId, $currencyId, (int)$this->userid],
                    true
                );
                if ($cashboxId > 0) {
                    $this->postPaymentCash(
                        $uuid,
                        $date,
                        $cashboxId,
                        $paymentTypeId,
                        $currencyId,
                        $payOneSessionId,
                        [["staff" => $staff, "amount" => $amount, "cashbox" => $cashboxId,
                          "payment_type" => $paymentTypeId, "currency" => $currencyId,
                          "session" => $payOneSessionId]]
                    );
                }
            }

            $this->commit();
        } catch (Throwable $e) {
            $this->rollback();
            dieWithCode("Salary save failed: " . $e->getMessage());
        }

        $debt = $this->select(
            "SELECT COALESCE(SUM(f_amount_credit) - SUM(f_amount_debit), 0) AS f_debt
             FROM s_salary WHERE f_staff=?",
            "i",
            [$staff]
        )->fetch_assoc();
        $this->result["saved"] = true;
        $this->result["f_debt"] = (float)($debt["f_debt"] ?? 0);
        $this->echoResult();
    }

    /**
     * Staff ids that already have a posted type=2 payout on the date.
     *
     * @return array<int,true>
     */
    private function postedPaymentStaff(string $date): array
    {
        $rows = $this->select(
            "SELECT DISTINCT f_staff FROM s_salary WHERE f_date=? AND f_type=2 AND f_staff > 0",
            "s",
            [$date]
        )->fetch_all(MYSQLI_ASSOC);
        $out = [];
        foreach ($rows as $r) {
            $sid = (int)($r["f_staff"] ?? 0);
            if ($sid > 0) {
                $out[$sid] = true;
            }
        }
        return $out;
    }

    /**
     * Append new type=2 rows and cash ops only. Existing payouts stay untouched.
     *
     * @param list<array{staff:int,position:int,amount:float,cashbox:int}> $candidates
     * @param array<int,true> $alreadyPaid
     */
    private function appendNewPayments(string $date, array $candidates, array $alreadyPaid, int $docCashboxId, int $docPaymentTypeId): void
    {
        $payments = [];
        foreach ($candidates as $ap) {
            $staff = (int)($ap["staff"] ?? 0);
            $position = (int)($ap["position"] ?? 0);
            $debit = round((float)($ap["amount"] ?? 0), 2);
            $rowCashbox = max(0, (int)($ap["cashbox"] ?? 0));
            if ($staff <= 0 || $debit <= 0.001 || isset($alreadyPaid[$staff])) {
                continue;
            }
            if ($position <= 0) {
                $ur = $this->select("select f_group from s_user where f_id=?", "i", [$staff])->fetch_assoc();
                $position = (int)($ur["f_group"] ?? 0);
            }
            if ($position <= 0) {
                continue;
            }
            $this->insert("s_salary", [
                "f_date" => $date,
                "f_type" => 2,
                "f_staff" => $staff,
                "f_position" => $position,
                "f_fixed" => 0,
                "f_calculated" => 0,
                "f_bonus" => 0,
                "f_fine" => 0,
                "f_amount_credit" => 0,
                "f_amount_debit" => $debit,
                "f_cashbox_id" => $rowCashbox,
            ]);
            $payments[] = [
                "staff" => $staff,
                "amount" => $debit,
                "cashbox" => $rowCashbox,
            ];
            $alreadyPaid[$staff] = true;
        }

        if (empty($payments)) {
            return;
        }
        if ($this->select("SHOW TABLES LIKE 's_salary_payment_doc'")->num_rows === 0) {
            return;
        }

        require_once __DIR__ . "/../worker/cash-ops-helper.php";
        $header = $this->paymentHeader($date);
        $uuid = is_array($header) ? trim((string)($header["f_uuid"] ?? "")) : "";
        if ($uuid === "") {
            $uuid = uuid_v4();
        }

        $cashboxMeta = [];
        $usedCashboxes = [];
        foreach ($payments as &$p) {
            $cbId = max(0, (int)($p["cashbox"] ?? 0));
            $p["cashbox"] = $cbId;
            if ($cbId <= 0) {
                $p["payment_type"] = PAYMENT_TYPE_CASH;
                $p["currency"] = 1;
                $p["session"] = 0;
                continue;
            }
            if (!isset($cashboxMeta[$cbId])) {
                $cb = $this->select("SELECT f_currency_id FROM cash_box WHERE f_id=?", "i", [$cbId])->fetch_assoc();
                if (!$cb) {
                    throw new RuntimeException(Translator::t("Cashbox not found"));
                }
                $cashboxMeta[$cbId] = [
                    "currency" => max(1, (int)($cb["f_currency_id"] ?? 1)),
                    "session" => $this->openSessionId($cbId),
                ];
            }
            $p["payment_type"] = $cbId;
            $p["currency"] = $cashboxMeta[$cbId]["currency"];
            $p["session"] = $cashboxMeta[$cbId]["session"];
            $usedCashboxes[$cbId] = true;
        }
        unset($p);

        $headerCashbox = $docCashboxId;
        $headerPaymentType = $docPaymentTypeId;
        $headerCurrency = 1;
        if (is_array($header) && (int)($header["f_cashbox_id"] ?? 0) > 0) {
            // Keep an already stored header cashbox when present.
            $headerCashbox = (int)$header["f_cashbox_id"];
            $headerPaymentType = max(0, (int)($header["f_payment_type_id"] ?? $headerPaymentType));
            $headerCurrency = max(1, (int)($header["f_currency_id"] ?? 1));
        } elseif ($headerCashbox > 0 && isset($cashboxMeta[$headerCashbox])) {
            $headerCurrency = $cashboxMeta[$headerCashbox]["currency"] ?? 1;
        } elseif (count($usedCashboxes) === 1) {
            $only = (int)array_keys($usedCashboxes)[0];
            if ($headerCashbox <= 0) {
                $headerCashbox = $only;
                $headerPaymentType = $only;
            }
            $headerCurrency = $cashboxMeta[$only]["currency"] ?? 1;
        } elseif ($headerCashbox > 0) {
            $cb = $this->select("SELECT f_currency_id FROM cash_box WHERE f_id=?", "i", [$headerCashbox])->fetch_assoc();
            $headerCurrency = max(1, (int)($cb["f_currency_id"] ?? 1));
        }

        $this->select(
            "INSERT INTO s_salary_payment_doc (f_date, f_uuid, f_cashbox_id, f_payment_type_id, f_currency_id, f_user, f_updated)
             VALUES (?, ?, ?, ?, ?, ?, NOW())
             ON DUPLICATE KEY UPDATE
                f_uuid = IF(CHAR_LENGTH(f_uuid) < 8, VALUES(f_uuid), f_uuid),
                f_cashbox_id = IF(f_cashbox_id > 0, f_cashbox_id, VALUES(f_cashbox_id)),
                f_payment_type_id = IF(f_payment_type_id > 0, f_payment_type_id, VALUES(f_payment_type_id)),
                f_currency_id = IF(f_currency_id > 0, f_currency_id, VALUES(f_currency_id)),
                f_user = VALUES(f_user), f_updated = NOW()",
            "ssiiii",
            [$date, $uuid, $headerCashbox, $headerPaymentType, $headerCurrency, (int)$this->userid],
            true
        );

        // Re-read uuid in case an older header already had one.
        $header = $this->paymentHeader($date);
        $uuid = is_array($header) ? trim((string)($header["f_uuid"] ?? $uuid)) : $uuid;

        $cashPayments = array_values(array_filter($payments, static function ($p) {
            return (int)($p["cashbox"] ?? 0) > 0 && (float)($p["amount"] ?? 0) > 0.001;
        }));
        if (!empty($cashPayments)) {
            $this->postPaymentCash(
                $uuid,
                $date,
                $headerCashbox,
                $headerPaymentType,
                $headerCurrency,
                0,
                $cashPayments
            );
        }
    }

    /**
     * Unpost open-shift (or unbound) salary cash ops for one employee.
     * Closed-shift rows stay; their net credit is returned as locked_by_cashbox.
     *
     * @return array{found:bool, locked_by_cashbox:array<int,float>}
     */
    private function unpostStaffPaymentCash(string $uuid, int $staff, float $amount, string $staffName): array
    {
        $empty = ["found" => false, "locked_by_cashbox" => []];
        if ($uuid === "" || $staff <= 0) {
            return $empty;
        }
        require_once __DIR__ . "/../worker/cash-ops-helper.php";

        $hasStaffCol = $this->select("SHOW COLUMNS FROM cash_operations LIKE 'f_staff'")->num_rows > 0;
        $ops = [];
        if ($hasStaffCol) {
            // Original payouts only (credit); skip cancel-return debits on the same document.
            $ops = $this->select(
                "SELECT op.f_id, op.f_cashbox_id, op.f_session_id, op.f_credit, op.f_debit,
                        op.f_affects_float, COALESCE(cs.f_state, 0) AS f_session_state
                 FROM cash_operations op
                 LEFT JOIN cash_session cs ON cs.f_id = op.f_session_id
                 WHERE op.f_order_id = ?
                   AND op.f_operation_type = ?
                   AND op.f_staff = ?
                   AND op.f_credit > 0.009",
                "sii",
                [$uuid, CASH_OP_SALARIES, $staff]
            )->fetch_all(MYSQLI_ASSOC);
        }

        // Legacy rows without f_staff: match by amount + comment containing the employee name.
        if (empty($ops)) {
            $name = trim($staffName);
            $all = $this->select(
                "SELECT op.f_id, op.f_cashbox_id, op.f_session_id, op.f_credit, op.f_debit,
                        op.f_affects_float, op.f_comment, COALESCE(cs.f_state, 0) AS f_session_state
                 FROM cash_operations op
                 LEFT JOIN cash_session cs ON cs.f_id = op.f_session_id
                 WHERE op.f_order_id = ?
                   AND op.f_operation_type = ?
                   AND op.f_credit > 0.009",
                "si",
                [$uuid, CASH_OP_SALARIES]
            )->fetch_all(MYSQLI_ASSOC);
            foreach ($all as $op) {
                $credit = round((float)($op["f_credit"] ?? 0), 2);
                if ($amount > 0.001 && abs($credit - $amount) > 0.009) {
                    continue;
                }
                $comment = (string)($op["f_comment"] ?? "");
                if ($name !== "" && $name !== "0" && mb_stripos($comment, $name) === false) {
                    continue;
                }
                $ops[] = $op;
            }
        }

        if (empty($ops)) {
            return $empty;
        }

        $floatBySession = [];
        $ids = [];
        $lockedByCashbox = [];
        foreach ($ops as $op) {
            $sid = (int)($op["f_session_id"] ?? 0);
            $state = (int)($op["f_session_state"] ?? 0);
            $net = round((float)$op["f_credit"] - (float)$op["f_debit"], 2);
            $cb = (int)($op["f_cashbox_id"] ?? 0);

            // Closed shift: keep history, reverse via cancel return on the current shift.
            if ($sid > 0 && $state !== 1) {
                if ($cb > 0 && $net > 0.009) {
                    $lockedByCashbox[$cb] = ($lockedByCashbox[$cb] ?? 0.0) + $net;
                }
                continue;
            }

            // Open shift or unbound: remove the original row.
            $ids[] = (int)$op["f_id"];
            if ($sid > 0 && (int)($op["f_affects_float"] ?? 0) === 1) {
                $floatBySession[$sid] = ($floatBySession[$sid] ?? 0.0) + $net;
            }
        }
        foreach ($floatBySession as $sid => $delta) {
            cash_ops_adjust_session_float($this, (int)$sid, (float)$delta);
        }
        if (!empty($ids)) {
            $in = implode(",", array_map("intval", $ids));
            $this->select("DELETE FROM cash_operations WHERE f_id IN ($in)", "", [], true);
        }

        return ["found" => true, "locked_by_cashbox" => $lockedByCashbox];
    }

    /**
     * Cancel return: money comes back onto the open shift of the cashbox, or unbound if none.
     * Leaves historical payout rows on closed shifts; books a debit (plus) now.
     */
    private function postStaffPaymentCancelReturn(
        string $uuid,
        string $date,
        int $staff,
        string $staffName,
        int $cashboxId,
        float $amount
    ): void {
        $amount = round($amount, 2);
        if ($cashboxId <= 0 || $amount < 0.009) {
            return;
        }

        $sessionId = $this->openSessionId($cashboxId);
        $cb = $this->select("SELECT f_currency_id FROM cash_box WHERE f_id=?", "i", [$cashboxId])->fetch_assoc();
        $currencyId = max(1, (int)($cb["f_currency_id"] ?? 1));
        $dateLabel = date("d.m.Y", strtotime($date));
        $name = trim($staffName) !== "" ? trim($staffName) : (string)$staff;
        // English template; translate_cash_operation_comment localizes on display.
        $comment = "Salary payment cancel " . $dateLabel . ": " . $name;
        $affects = ($sessionId > 0 && payment_type_is_cash($this, $cashboxId)) ? 1 : 0;

        cash_ops_insert($this, [
            "f_cashbox_id" => $cashboxId,
            "f_session_id" => $sessionId,
            "f_order_id" => $uuid,
            "f_user" => (int)$this->userid,
            "f_staff" => max(0, $staff),
            "f_operation_type" => CASH_OP_SALARIES,
            "f_payment_type_id" => $cashboxId,
            "f_datetime" => date("Y-m-d H:i:s"),
            "f_debit" => $amount,
            "f_credit" => 0,
            "f_currency_id" => $currencyId,
            "f_affects_float" => $affects,
            "f_comment" => mb_substr($comment, 0, 255),
        ]);
        if ($affects && $sessionId > 0) {
            cash_ops_adjust_session_float($this, $sessionId, $amount);
        }
    }

    /**
     * Paid amounts grouped by cashbox (row cashbox, else document cashbox).
     *
     * @param list<array<string,mixed>> $paidRows
     * @return array<int,float>
     */
    private function paidAmountsByCashbox(array $paidRows, int $headerCashbox): array
    {
        $byCashbox = [];
        foreach ($paidRows as $r) {
            $cb = (int)($r["f_cashbox_id"] ?? 0);
            if ($cb <= 0) {
                $cb = $headerCashbox;
            }
            if ($cb <= 0) {
                continue;
            }
            $byCashbox[$cb] = ($byCashbox[$cb] ?? 0.0) + (float)($r["f_amount_debit"] ?? 0);
        }
        return $byCashbox;
    }

    /**
     * Cancel a posted salary payout for one employee on a date (right 904).
     * Open shift / unbound: remove the original cash ops.
     * Closed / other shift: keep history and book a plus (debit return) on the current open shift,
     * or unbound on the cashbox when there is no open shift.
     */
    public function CancelPayment($params)
    {
        if (!$this->permissions->check(CP_T9_SALARY_CANCEL_PAYMENT)) {
            dieWithCode(Translator::t("Access denied"));
        }

        $date = trim((string)($params->date ?? ""));
        $staff = (int)($params->staff ?? $params->f_staff ?? 0);
        if ($date === "" || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $date)) {
            dieWithCode(Translator::t("Invalid salary date"));
        }
        if ($staff <= 0) {
            dieWithCode(Translator::t("Employee is required"));
        }

        $paidRows = $this->select(
            "SELECT f_id, f_amount_debit, f_cashbox_id FROM s_salary
             WHERE f_date=? AND f_type=2 AND f_staff=?",
            "si",
            [$date, $staff]
        )->fetch_all(MYSQLI_ASSOC);
        if (empty($paidRows)) {
            dieWithCode(Translator::t("No salary payment to cancel"));
        }

        $amount = 0.0;
        foreach ($paidRows as $r) {
            $amount += (float)($r["f_amount_debit"] ?? 0);
        }
        $amount = round($amount, 2);

        $u = $this->select(
            "SELECT TRIM(CONCAT(COALESCE(f_last, ''), ' ', COALESCE(f_first, ''))) AS f_name FROM s_user WHERE f_id=?",
            "i",
            [$staff]
        )->fetch_assoc();
        $staffName = trim((string)($u["f_name"] ?? ""));

        $this->beginTransaction();
        try {
            $header = $this->paymentHeader($date);
            $uuid = is_array($header) ? trim((string)($header["f_uuid"] ?? "")) : "";
            $headerCashbox = is_array($header) ? (int)($header["f_cashbox_id"] ?? 0) : 0;

            $returnByCashbox = [];
            if ($uuid !== "") {
                $unpost = $this->unpostStaffPaymentCash($uuid, $staff, $amount, $staffName);
                if ($unpost["found"]) {
                    // Only amounts that sat on a closed shift need a cancel return now.
                    $returnByCashbox = $unpost["locked_by_cashbox"];
                } else {
                    // No matching cash rows — still book the money back from the payout totals.
                    $returnByCashbox = $this->paidAmountsByCashbox($paidRows, $headerCashbox);
                }
            } else {
                $returnByCashbox = $this->paidAmountsByCashbox($paidRows, $headerCashbox);
            }

            foreach ($returnByCashbox as $cb => $amt) {
                $this->postStaffPaymentCancelReturn(
                    $uuid,
                    $date,
                    $staff,
                    $staffName,
                    (int)$cb,
                    round((float)$amt, 2)
                );
            }

            $this->select(
                "DELETE FROM s_salary WHERE f_date=? AND f_type=2 AND f_staff=?",
                "si",
                [$date, $staff],
                true
            );

            $left = $this->select(
                "SELECT COUNT(*) AS c FROM s_salary WHERE f_date=? AND f_type=2",
                "s",
                [$date]
            )->fetch_assoc();
            if ((int)($left["c"] ?? 0) === 0 && $uuid !== "") {
                // Keep the payment document while historical cash rows (or cancel returns) remain.
                $orphans = $this->select(
                    "SELECT COUNT(*) AS c FROM cash_operations WHERE f_order_id=?",
                    "s",
                    [$uuid]
                )->fetch_assoc();
                if ((int)($orphans["c"] ?? 0) === 0) {
                    $this->select("DELETE FROM s_salary_payment_doc WHERE f_date=?", "s", [$date], true);
                }
            }

            $this->commit();
        } catch (Throwable $e) {
            $this->rollback();
            dieWithCode("Salary cancel failed: " . $e->getMessage());
        }

        $this->result["status"] = 0;
        $this->result["cancelled"] = true;
        $this->echoResult();
    }

    public function Save($params)
    {
        $date = $params->date ?? null;
        if (empty($date)) {
            dieWithCode("Salary date is required");
        }

        $f_type = (int)($params->f_type ?? $params->type ?? 1);
        if ($f_type !== 1 && $f_type !== 2) {
            dieWithCode("Invalid salary type");
        }

        $itemsRaw = $params->items ?? [];
        if (!is_array($itemsRaw)) {
            dieWithCode("Salary items must be an array");
        }

        // Document default cashbox; row f_cashbox_id overrides when set. Missing row value falls back to document.
        $docCashboxId = max(0, (int)($params->cashbox_id ?? 0));
        $docPaymentTypeId = max(0, (int)($params->payment_type_id ?? 0));
        if ($docPaymentTypeId <= 0) {
            $docPaymentTypeId = $docCashboxId > 0 ? $docCashboxId : PAYMENT_TYPE_CASH;
        }

        // New payouts only (existing type=2 for the staff+date are never rewritten).
        $paymentCandidates = [];
        foreach ($itemsRaw as $it) {
            if (empty($it)) {
                continue;
            }
            $staff = (int)($it->f_staff ?? $it->staff ?? 0);
            if ($staff <= 0) {
                continue;
            }
            $position = (int)($it->f_position ?? $it->position ?? 0);
            if ($f_type === 1) {
                $debit = max(0.0, (float)($it->f_amount_debit ?? $it->amount_debit ?? $it->debit ?? $it->payment ?? 0));
            } else {
                $debit = max(0.0, (float)($it->f_amount_debit ?? $it->amount_debit ?? $it->debit ?? 0));
            }
            if ($debit <= 0.001) {
                continue;
            }
            $rowCashbox = max(0, (int)($it->f_cashbox_id ?? $it->cashbox_id ?? $docCashboxId));
            $paymentCandidates[] = [
                "staff" => $staff,
                "position" => $position,
                "amount" => round($debit, 2),
                "cashbox" => $rowCashbox,
            ];
        }

        $canManualBonusFine = $this->permissions->check(CP_T9_SALARY_BONUS_FINE);
        $prevBonusByStaff = [];
        if (!$canManualBonusFine && $f_type === 1) {
            $prevRs = $this->select(
                "select f_staff, coalesce(f_bonus, 0) as f_bonus
                 from s_salary where f_date=? and f_type=1",
                "s",
                [$date]
            );
            while ($prevRow = $prevRs->fetch_assoc()) {
                $prevBonusByStaff[(int)$prevRow["f_staff"]] = (float)$prevRow["f_bonus"];
            }
        }

        $this->beginTransaction();
        try {
            $alreadyPaid = $this->postedPaymentStaff((string)$date);

            if ($f_type === 1) {
                // Accrual rows may be rewritten; posted payments stay.
                $this->select("delete from s_salary where f_date=? and f_type=1", "s", [$date], true);

                foreach ($itemsRaw as $it) {
                    if (empty($it)) {
                        continue;
                    }

                    $staff = (int)($it->f_staff ?? $it->staff ?? 0);
                    $position = (int)($it->f_position ?? $it->position ?? 0);
                    if ($staff <= 0) {
                        continue;
                    }
                    if ($position <= 0) {
                        $ur = $this->select("select f_group from s_user where f_id=?", "i", [$staff])->fetch_assoc();
                        $position = (int)($ur["f_group"] ?? 0);
                    }
                    if ($position <= 0) {
                        continue;
                    }

                    $fixed = (float)($it->f_fixed ?? 0);
                    $calculated = (float)($it->f_calculated ?? 0);
                    $dishTaxableBase = max(0.0, (float)($it->f_dish_taxable_base ?? 0));
                    $bonus = (float)($it->f_bonus ?? 0);
                    $fine = max(0.0, (float)($it->f_fine ?? 0));
                    // Without the manual bonus/fine right keep previous bonus; fine may still
                    // come from CalculateAccrual (auto late/early), so client fine is accepted.
                    if (!$canManualBonusFine) {
                        $bonus = (float)($prevBonusByStaff[$staff] ?? 0);
                    }
                    $credit = max(0.0, $fixed + $calculated + $bonus - $fine);

                    $this->insert("s_salary", [
                        "f_date" => $date,
                        "f_type" => 1,
                        "f_staff" => $staff,
                        "f_position" => $position,
                        "f_fixed" => $fixed,
                        "f_calculated" => $calculated,
                        "f_dish_taxable_base" => $dishTaxableBase,
                        "f_bonus" => $bonus,
                        "f_fine" => $fine,
                        "f_amount_credit" => $credit,
                        "f_amount_debit" => 0,
                        "f_cashbox_id" => 0,
                    ]);
                }
            }

            $this->appendNewPayments((string)$date, $paymentCandidates, $alreadyPaid, $docCashboxId, $docPaymentTypeId);

            $this->commit();
        } catch (Throwable $e) {
            $this->rollback();
            dieWithCode("Salary save failed: " . $e->getMessage());
        }

        $this->result["status"] = 0;
        $this->result["saved"] = true;
        $this->echoResult();
    }

    /**
     * Salary rules from s_user_group.f_data (see CE5UserGroup).
     * Optional positions[] — unique group ids from the document; if empty, all groups.
     */
    public function GetFormulas($params)
    {
        $formulas = $this->loadGroupFormulas($params->positions ?? $params->f_positions ?? null);
        $this->result["formulas"] = $formulas;
        $this->echoResult();
    }

    /**
     * Accrual calculation for document rows (f_type = 1).
     * rows[]: f_staff, f_position; f_bonus is preserved from the client when sent.
     */
    public function CalculateAccrual($params)
    {
        $date = $params->date ?? null;
        if (empty($date)) {
            dieWithCode("Salary date is required");
        }

        $rowsRaw = $params->rows ?? [];
        if (!is_array($rowsRaw) || count($rowsRaw) === 0) {
            dieWithCode("Rows are required");
        }

        [$date1, $date2] = $this->salaryDayRange($date);

        $positionIds = [];
        foreach ($rowsRaw as $row) {
            if (empty($row)) {
                continue;
            }
            $position = (int)($row->f_position ?? $row->position ?? 0);
            if ($position > 0) {
                $positionIds[$position] = true;
            }
        }

        $formulas = $this->loadGroupFormulas(array_keys($positionIds));

        // Count only closed shifts for position sharing; open-shift rows do not earn salary yet.
        $positionCounts = [];
        $shiftClosedByStaff = [];
        foreach ($rowsRaw as $row) {
            if (empty($row)) {
                continue;
            }
            $staff = (int)($row->f_staff ?? $row->staff ?? 0);
            $position = (int)($row->f_position ?? $row->position ?? 0);
            $times = $staff > 0 ? $this->attendanceTimesForDay($staff, $date1) : ["in" => "", "out" => ""];
            $closed = ($times["out"] ?? "") !== "";
            if ($staff > 0) {
                $shiftClosedByStaff[$staff] = $closed;
            }
            if ($position > 0 && $closed) {
                $positionCounts[$position] = ($positionCounts[$position] ?? 0) + 1;
            }
        }

        $items = [];
        foreach ($rowsRaw as $row) {
            if (empty($row)) {
                continue;
            }

            $staff = (int)($row->f_staff ?? $row->staff ?? 0);
            $position = (int)($row->f_position ?? $row->position ?? 0);
            $times = $staff > 0
                ? $this->attendanceTimesForDay($staff, $date1)
                : ["in" => "", "out" => ""];
            $shiftClosed = $shiftClosedByStaff[$staff] ?? (($times["out"] ?? "") !== "");
            $bonus = (float)($row->f_bonus ?? 0);

            if ($staff <= 0 || $position <= 0 || !$shiftClosed) {
                $items[] = [
                    "f_staff" => $staff,
                    "f_position" => $position,
                    "f_fixed" => 0,
                    "f_dish_taxable_base" => 0,
                    "f_calculated" => 0,
                    "f_bonus" => round($bonus, 2),
                    "f_late_minutes" => 0,
                    "f_early_minutes" => 0,
                    "f_fine" => 0,
                    "f_total" => 0,
                    "f_time_in" => $times["in"],
                    "f_time_out" => $times["out"],
                    "f_shift_closed" => $shiftClosed,
                ];
                continue;
            }

            $formula = $formulas[(string)$position] ?? $this->defaultFormula();
            $posCount = max(1, (int)($positionCounts[$position] ?? 1));

            $fixed = (float)($formula["f_fixed"] ?? 0);
            $varPart = $this->variableSalaryPart($staff, $position, $date1, $formula, $posCount);
            $calculated = (float)($varPart["variable"] ?? 0);
            $dishTaxableBase = (float)($varPart["dish_taxable_base"] ?? 0);
            [$fixed, $calculated] = $this->clampSalaryBase($fixed, $calculated, $formula);

            $late = $this->lateFineForStaffDay($staff, $date1, $formula);
            $early = $this->earlyLeaveFineForStaffDay($staff, $date1, $formula);
            $lateMinutes = (int)($late["late_minutes"] ?? 0);
            $earlyMinutes = (int)($early["early_minutes"] ?? 0);
            $fine = (float)($late["fine"] ?? 0) + (float)($early["fine"] ?? 0);
            $total = max(0.0, $fixed + $calculated + $bonus - $fine);
            $items[] = [
                "f_staff" => $staff,
                "f_position" => $position,
                "f_fixed" => round($fixed, 2),
                "f_dish_taxable_base" => round($dishTaxableBase, 2),
                "f_calculated" => round($calculated, 2),
                "f_bonus" => round($bonus, 2),
                "f_late_minutes" => $lateMinutes,
                "f_early_minutes" => $earlyMinutes,
                "f_fine" => round($fine, 2),
                "f_total" => round($total, 2),
                "f_time_in" => $times["in"],
                "f_time_out" => $times["out"],
                "f_shift_closed" => true,
            ];
        }

        $this->result["date_from"] = $date1;
        $this->result["date_to"] = $date2;
        $this->result["items"] = $items;
        $this->echoResult();
    }

    /**
     * Breakdown of dish sales base (percent dishes only) for salary accrual row.
     */
    public function DishSalesDetail($params)
    {
        $date = trim((string)($params->date ?? ''));
        if ($date === '') {
            dieWithCode("Salary date is required");
        }

        $staff = (int)($params->f_staff ?? $params->staff ?? 0);
        $position = (int)($params->f_position ?? $params->position ?? 0);
        $posCount = max(1, (int)($params->f_position_count ?? $params->position_count ?? 1));

        if ($staff <= 0) {
            dieWithCode("Employee is required");
        }
        if ($position <= 0) {
            dieWithCode("Position is required");
        }

        [$date1] = $this->salaryDayRange($date);
        $formulas = $this->loadGroupFormulas([$position]);
        $formula = $formulas[(string)$position] ?? $this->defaultFormula();
        $depCode = (int)($formula["f_dep"] ?? 0);
        $skipAmount = (float)($formula["f_skip_amount"] ?? -1);
        $byWorkingTime = !empty($formula["f_count_working_time"]);

        $staffRow = $this->select(
            "SELECT TRIM(CONCAT(u.f_last, ' ', u.f_first)) AS f_staff_name FROM s_user u WHERE u.f_id = ?",
            "i",
            [$staff]
        )->fetch_assoc();

        $detail = $this->buildDishPercentSalesDetail(
            $staff,
            $depCode,
            $date1,
            $byWorkingTime,
            $posCount,
            $skipAmount
        );

        $this->result["date"] = $date1;
        $this->result["f_staff"] = $staff;
        $this->result["f_staff_name"] = trim((string)($staffRow["f_staff_name"] ?? ""));
        $this->result["f_position"] = $position;
        $this->result["f_department"] = $depCode;
        $this->result["items"] = $detail["items"];
        $this->result["f_sales_total"] = $detail["f_sales_total"];
        $this->result["f_skip_amount"] = $detail["f_skip_amount"];
        $this->result["f_taxable_sales"] = $detail["f_taxable_sales"];
        $this->result["f_dish_taxable_base"] = $detail["f_dish_taxable_base"];
        $this->result["f_divide_by"] = $detail["f_divide_by"];
        $this->echoResult();
    }

    private function defaultFormula(): array
    {
        return [
            "f_fixed" => 0,
            "f_min" => 0,
            "f_max" => 0,
            "f_dep" => 0,
            "f_total" => 0,
            "f_owntotal" => 0,
            "f_skip_amount" => -1,
            "f_count_working_time" => false,
            "f_work_start_time" => "09:00",
            "f_work_end_time" => "18:00",
            "f_fine_per_minute" => 0,
            "f_maximum_fine_minutes" => 0,
        ];
    }

    private function parseGroupFormulaJson(mixed $json): array
    {
        if (is_array($json)) {
            $data = $json;
        } else {
            $data = json_decode(is_string($json) ? $json : '{}', true);
        }
        if (!is_array($data)) {
            $data = [];
        }

        return [
            "f_fixed" => (float)($data["f_fixed"] ?? 0),
            "f_min" => (float)($data["f_min"] ?? 0),
            "f_max" => (float)($data["f_max"] ?? 0),
            "f_dep" => (float)($data["f_dep"] ?? 0),
            "f_total" => (float)($data["f_total"] ?? 0),
            "f_owntotal" => (float)($data["f_owntotal"] ?? 0),
            "f_skip_amount" => (float)($data["f_skip_amount"] ?? -1),
            "f_count_working_time" => !empty($data["f_count_working_time"]),
            "f_work_start_time" => $this->normalizeHm((string)($data["f_work_start_time"] ?? "09:00"), "09:00"),
            "f_work_end_time" => $this->normalizeHm((string)($data["f_work_end_time"] ?? "18:00"), "18:00"),
            "f_fine_per_minute" => (float)($data["f_fine_per_minute"] ?? 0),
            "f_maximum_fine_minutes" => (int)($data["f_maximum_fine_minutes"] ?? 0),
        ];
    }

    private function normalizeHm(string $hm, string $fallback): string
    {
        $hm = trim($hm);
        if (preg_match('/^\d{1,2}:\d{2}/', $hm, $m)) {
            $parts = explode(':', $m[0]);
            $h = max(0, min(23, (int)$parts[0]));
            $min = max(0, min(59, (int)$parts[1]));
            return sprintf('%02d:%02d', $h, $min);
        }
        return $fallback;
    }

    /**
     * First check-in and last check-out of the day (HH:mm); empty when absent or shift still open.
     * @return array{in: string, out: string}
     */
    private function attendanceTimesForDay(int $staff, string $day): array
    {
        $empty = ["in" => "", "out" => ""];
        if ($staff <= 0 || $day === '') {
            return $empty;
        }

        $row = $this->select(
            "SELECT MIN(f_in) AS f_in, MAX(f_out) AS f_out,
                    SUM(f_out IS NULL) AS f_open
             FROM s_attendance
             WHERE f_worker = ? AND DATE(f_in) = ?",
            "is",
            [$staff, $day]
        )->fetch_assoc();

        $fmt = static function ($raw): string {
            $ts = strtotime((string)($raw ?? ''));
            return $ts === false || $raw === null || $raw === '' ? '' : date('H:i', $ts);
        };

        return [
            "in" => $fmt($row["f_in"] ?? null),
            "out" => (int)($row["f_open"] ?? 0) > 0 ? "" : $fmt($row["f_out"] ?? null),
        ];
    }

    /**
     * Late fine vs group work start time using first s_attendance.f_in of the day.
     * @return array{late_minutes: int, fine: float}
     */
    private function lateFineForStaffDay(int $staff, string $day, array $formula): array
    {
        $empty = ["late_minutes" => 0, "fine" => 0.0];
        if ($staff <= 0) {
            return $empty;
        }

        $finePerMinute = (float)($formula["f_fine_per_minute"] ?? 0);
        $maxMinutes = (int)($formula["f_maximum_fine_minutes"] ?? 0);
        if ($finePerMinute <= 0.0001 || $maxMinutes <= 0) {
            return $empty;
        }

        $startHm = $this->normalizeHm((string)($formula["f_work_start_time"] ?? "09:00"), "09:00");
        $scheduledTs = strtotime($day . ' ' . $startHm . ':00');
        if ($scheduledTs === false) {
            return $empty;
        }

        $row = $this->select(
            "SELECT MIN(f_in) AS f_in FROM s_attendance WHERE f_worker = ? AND DATE(f_in) = ?",
            "is",
            [$staff, $day]
        )->fetch_assoc();

        $inRaw = (string)($row["f_in"] ?? '');
        if ($inRaw === '') {
            return $empty;
        }
        $inTs = strtotime($inRaw);
        if ($inTs === false) {
            return $empty;
        }

        $lateMinutes = (int)max(0, floor(($inTs - $scheduledTs) / 60));
        $capped = min($lateMinutes, $maxMinutes);
        return [
            "late_minutes" => $lateMinutes,
            "fine" => $capped * $finePerMinute,
        ];
    }

    /**
     * Early-leave fine vs group work end time using last closed s_attendance.f_out of the day.
     * Skipped while any attendance for the day is still open.
     * @return array{early_minutes: int, fine: float}
     */
    private function earlyLeaveFineForStaffDay(int $staff, string $day, array $formula): array
    {
        $empty = ["early_minutes" => 0, "fine" => 0.0];
        if ($staff <= 0) {
            return $empty;
        }

        $finePerMinute = (float)($formula["f_fine_per_minute"] ?? 0);
        $maxMinutes = (int)($formula["f_maximum_fine_minutes"] ?? 0);
        if ($finePerMinute <= 0.0001 || $maxMinutes <= 0) {
            return $empty;
        }

        $endHm = $this->normalizeHm((string)($formula["f_work_end_time"] ?? "18:00"), "18:00");
        $scheduledTs = strtotime($day . ' ' . $endHm . ':00');
        if ($scheduledTs === false) {
            return $empty;
        }

        $row = $this->select(
            "SELECT MAX(f_out) AS f_out, SUM(f_out IS NULL) AS f_open
             FROM s_attendance WHERE f_worker = ? AND DATE(f_in) = ?",
            "is",
            [$staff, $day]
        )->fetch_assoc();

        if ((int)($row["f_open"] ?? 0) > 0) {
            return $empty;
        }

        $outRaw = (string)($row["f_out"] ?? '');
        if ($outRaw === '') {
            return $empty;
        }
        $outTs = strtotime($outRaw);
        if ($outTs === false) {
            return $empty;
        }

        $earlyMinutes = (int)max(0, floor(($scheduledTs - $outTs) / 60));
        $capped = min($earlyMinutes, $maxMinutes);
        return [
            "early_minutes" => $earlyMinutes,
            "fine" => $capped * $finePerMinute,
        ];
    }

    /**
     * Base for percent: if skipAmount >= 0, use max(0, sales − skip); else full sales.
     * Example: sales 35000, skip 15000 → taxable 20000 (percent from 20000, not 35000).
     */
    private function salesAfterSkip(float $sales, float $skipAmount): float
    {
        if ($skipAmount < 0) {
            return $sales;
        }
        return max(0.0, $sales - $skipAmount);
    }

    /**
     * Percent of revenue after optional f_skip_amount deduction.
     */
    private function revenuePercentAmount(float $revenueSum, float $percent, float $skipAmount): float
    {
        if ($percent <= 0.0001) {
            return 0.0;
        }
        return $this->salesAfterSkip($revenueSum, $skipAmount) * ($percent / 100.0);
    }

    /**
     * @param array<int>|null $positionIds
     * @return array<string, array<string, float>>
     */
    private function loadGroupFormulas($positionIds): array
    {
        $ids = [];
        if (is_array($positionIds)) {
            foreach ($positionIds as $id) {
                $id = (int)$id;
                if ($id > 0) {
                    $ids[$id] = true;
                }
            }
        }
        $ids = array_keys($ids);

        if (count($ids) > 0) {
            $placeholders = implode(",", array_fill(0, count($ids), "?"));
            $sql = "SELECT f_id, f_data FROM s_user_group WHERE f_id IN ($placeholders)";
            $types = str_repeat("i", count($ids));
            $rows = $this->select($sql, $types, $ids)->fetch_all(MYSQLI_ASSOC);
        } else {
            $rows = $this->select("SELECT f_id, f_data FROM s_user_group")->fetch_all(MYSQLI_ASSOC);
        }

        $formulas = [];
        foreach ($rows as $row) {
            $gid = (int)($row["f_id"] ?? 0);
            if ($gid <= 0) {
                continue;
            }
            $formulas[(string)$gid] = $this->parseGroupFormulaJson($row["f_data"] ?? null);
        }

        return $formulas;
    }

    /** @return array{0: string, 1: string} */
    private function salaryDayRange(string $date): array
    {
        $ts = strtotime($date);
        if ($ts === false) {
            $ts = time();
        }
        $day = date("Y-m-d", $ts);
        return [$day, $day];
    }

    /** @return array{variable: float, dish_taxable_base: float} */
    private function variableSalaryPart(int $staff, int $position, string $day, array $formula, int $posCount): array
    {
        $variable = 0.0;
        $dishTaxableBase = 0.0;
        $depCode = (int)($formula["f_dep"] ?? 0);
        $totalPct = (float)($formula["f_total"] ?? 0);
        $ownPct = (float)($formula["f_owntotal"] ?? 0);
        $skipAmount = (float)($formula["f_skip_amount"] ?? -1);
        $byWorkingTime = !empty($formula["f_count_working_time"]);

        if ($depCode > 0) {
            $dishPart = $this->dishOutputSalaryPart(
                $staff,
                $depCode,
                $day,
                $byWorkingTime,
                $byWorkingTime ? 1 : max(1, $posCount),
                $skipAmount
            );
            $variable += (float)($dishPart["amount"] ?? 0);
            $dishTaxableBase = (float)($dishPart["taxable_base"] ?? 0);
        }

        if ($totalPct > 0.0001) {
            $sql = <<<SQL
            SELECT COALESCE(SUM(oh.f_amounttotal), 0) AS revenue_sum
            FROM o_header oh
            WHERE oh.f_state = 2
              AND oh.f_datecash = ?
            SQL;
            $row = $this->select($sql, "s", [$day])->fetch_assoc();
            $revenueSum = (float)($row["revenue_sum"] ?? 0);
            $variable += $this->revenuePercentAmount($revenueSum, $totalPct, $skipAmount) / max(1, $posCount);
        }

        if ($ownPct > 0.0001) {
            $sql = <<<SQL
            SELECT COALESCE(SUM(oh.f_amounttotal), 0) AS revenue_sum
            FROM o_header oh
            WHERE oh.f_state = 2
              AND oh.f_datecash = ?
              AND oh.f_staff = ?
            SQL;
            $row = $this->select($sql, "si", [$day, $staff])->fetch_assoc();
            $revenueSum = (float)($row["revenue_sum"] ?? 0);
            $variable += $this->revenuePercentAmount($revenueSum, $ownPct, $skipAmount);
        }

        return [
            "variable" => $variable,
            "dish_taxable_base" => $dishTaxableBase,
        ];
    }

    /**
     * Salary from sold dishes — department, fixed and percent from c_goods.f_data.
     * Percent is taken from qty * price, without the service surcharge baked into f_total.
     * Only lines with service check printed (o_goods.f_data.f_printed = true).
     * Cash day: o_header.f_datecash; open and closed checks (f_state 1, 2).
     * Working-time clip uses o_goods.f_data.f_append_time.
     */
    /**
     * @return array{amount: float, taxable_base: float}
     */
    private function dishOutputSalaryPart(
        int $staff,
        int $depCode,
        string $day,
        bool $byWorkingTime,
        int $divideBy,
        float $skipAmount = -1
    ): array {
        $rows = $this->queryDishSalaryGoodsRows($depCode, $day);
        $windows = $byWorkingTime ? $this->attendanceWindowsOnDay($staff, $day) : [];

        $fixedSum = 0.0;
        $percentPay = 0.0;
        $percentSales = 0.0;

        foreach ($rows as $row) {
            $line = $this->parseDishSalaryGoodsRow($row);
            if ($line === null) {
                continue;
            }

            if ($byWorkingTime) {
                $appendTs = strtotime((string)($line["append_time"] ?? ''));
                if ($appendTs === false || !$this->isTimestampInWindows($appendTs, $windows)) {
                    continue;
                }
            }

            if ($line["sal_fixed"] > 0.0001) {
                $fixedSum += $line["f_qty"] * $line["sal_fixed"];
            } elseif ($line["sal_pct"] > 0.0001) {
                $salesBase = $line["f_qty"] * $line["f_price"];
                $percentSales += $salesBase;
                $percentPay += $salesBase * ($line["sal_pct"] / 100.0);
            }
        }

        $taxableSales = $this->salesAfterSkip($percentSales, $skipAmount);
        if ($percentPay > 0.0001 && $percentSales > 0.0001 && $taxableSales + 0.0001 < $percentSales) {
            // Scale mixed dish percents to the taxable pool (sales − skip).
            $percentPay *= ($taxableSales / $percentSales);
        } elseif ($taxableSales <= 0.0001) {
            $percentPay = 0.0;
        }

        $divide = max(1, $divideBy);
        return [
            "amount" => ($fixedSum + $percentPay) / $divide,
            "taxable_base" => ($percentSales > 0.0001 ? $taxableSales : 0.0) / $divide,
        ];
    }

    /**
     * Percent-dish breakdown for dish sales base column.
     *
     * @return array{
     *   items: array<int, array<string, float|int|string>>,
     *   f_sales_total: float,
     *   f_skip_amount: float,
     *   f_taxable_sales: float,
     *   f_dish_taxable_base: float,
     *   f_divide_by: int
     * }
     */
    private function buildDishPercentSalesDetail(
        int $staff,
        int $depCode,
        string $day,
        bool $byWorkingTime,
        int $divideBy,
        float $skipAmount = -1
    ): array {
        $empty = [
            "items" => [],
            "f_sales_total" => 0.0,
            "f_skip_amount" => $skipAmount,
            "f_taxable_sales" => 0.0,
            "f_dish_taxable_base" => 0.0,
            "f_divide_by" => max(1, $divideBy),
        ];

        if ($depCode <= 0) {
            return $empty;
        }

        $rows = $this->queryDishSalaryGoodsRows($depCode, $day);
        $windows = $byWorkingTime ? $this->attendanceWindowsOnDay($staff, $day) : [];
        $agg = [];

        foreach ($rows as $row) {
            $line = $this->parseDishSalaryGoodsRow($row);
            if ($line === null || $line["sal_pct"] <= 0.0001 || $line["sal_fixed"] > 0.0001) {
                continue;
            }

            if ($byWorkingTime) {
                $appendTs = strtotime((string)($line["append_time"] ?? ''));
                if ($appendTs === false || !$this->isTimestampInWindows($appendTs, $windows)) {
                    continue;
                }
            }

            $goodsId = (int)$line["goods_id"];
            if (!isset($agg[$goodsId])) {
                $agg[$goodsId] = [
                    "f_goods" => $goodsId,
                    "f_goods_name" => (string)$line["goods_name"],
                    "f_qty" => 0.0,
                    "f_sales" => 0.0,
                    "f_percent" => (float)$line["sal_pct"],
                ];
            }

            $agg[$goodsId]["f_qty"] += (float)$line["f_qty"];
            $agg[$goodsId]["f_sales"] += (float)$line["f_qty"] * (float)$line["f_price"];
        }

        $items = [];
        $percentSales = 0.0;
        foreach ($agg as $item) {
            $sales = round((float)$item["f_sales"], 2);
            $percent = (float)$item["f_percent"];
            $items[] = [
                "f_goods" => (int)$item["f_goods"],
                "f_goods_name" => (string)$item["f_goods_name"],
                "f_qty" => round((float)$item["f_qty"], 4),
                "f_sales" => $sales,
                "f_percent" => round($percent, 4),
                "f_pay" => round($sales * ($percent / 100.0), 2),
            ];
            $percentSales += $sales;
        }

        usort($items, static function (array $a, array $b): int {
            return strcmp((string)$a["f_goods_name"], (string)$b["f_goods_name"]);
        });

        $taxableSales = $this->salesAfterSkip($percentSales, $skipAmount);
        if ($percentSales > 0.0001 && $taxableSales + 0.0001 < $percentSales) {
            $ratio = $taxableSales / $percentSales;
            foreach ($items as &$item) {
                $item["f_pay"] = round((float)$item["f_pay"] * $ratio, 2);
            }
            unset($item);
        } elseif ($taxableSales <= 0.0001) {
            foreach ($items as &$item) {
                $item["f_pay"] = 0.0;
            }
            unset($item);
        }

        $divide = max(1, $divideBy);
        return [
            "items" => $items,
            "f_sales_total" => round($percentSales, 2),
            "f_skip_amount" => $skipAmount,
            "f_taxable_sales" => round($taxableSales, 2),
            "f_dish_taxable_base" => round(($percentSales > 0.0001 ? $taxableSales : 0.0) / $divide, 2),
            "f_divide_by" => $divide,
        ];
    }

    /** @return array<int, array<string, mixed>> */
    private function queryDishSalaryGoodsRows(int $depCode, string $day): array
    {
        $sql = <<<SQL
        SELECT
            cg.f_id AS goods_id,
            COALESCE(cg.f_name, '') AS goods_name,
            og.f_qty,
            og.f_price,
            CAST(JSON_UNQUOTE(JSON_VALUE(cg.f_data, '$.f_salary_fixed_value')) AS DECIMAL(18, 4)) AS sal_fixed,
            CAST(JSON_UNQUOTE(JSON_VALUE(cg.f_data, '$.f_salary_percent_value')) AS DECIMAL(18, 4)) AS sal_pct,
            JSON_UNQUOTE(JSON_VALUE(og.f_data, '$.f_append_time')) AS append_time
        FROM o_goods og
        INNER JOIN o_header oh ON oh.f_id = og.f_header
        INNER JOIN c_goods cg ON cg.f_id = og.f_goods
        WHERE oh.f_state IN (1, 2)
          AND og.f_state = 1
          AND oh.f_datecash = ?
          AND CAST(JSON_UNQUOTE(JSON_VALUE(cg.f_data, '$.f_salary_department')) AS SIGNED) = ?
          AND LOWER(COALESCE(JSON_UNQUOTE(JSON_VALUE(og.f_data, '$.f_printed')), 'false')) IN ('true', '1')
        SQL;

        return $this->select($sql, "si", [$day, $depCode])->fetch_all(MYSQLI_ASSOC);
    }

    /**
     * @return array<string, mixed>|null
     */
    private function parseDishSalaryGoodsRow(array $row): ?array
    {
        $fixed = (float)($row["sal_fixed"] ?? 0);
        $pct = (float)($row["sal_pct"] ?? 0);
        $name = trim((string)($row["goods_name"] ?? ""));
        $goodsId = (int)($row["goods_id"] ?? 0);
        if ($name === '' && $goodsId > 0) {
            $name = '#' . $goodsId;
        }

        if ($fixed > 0.0001 && $pct > 0.0001) {
            dieWithCode(
                'Goods "' . $name . '": both salary fixed amount and salary percent are set in product card. '
                . 'Leave only one of f_salary_fixed_value or f_salary_percent_value in goods f_data.'
            );
        }

        if ($fixed <= 0.0001 && $pct <= 0.0001) {
            return null;
        }

        return [
            "goods_id" => $goodsId,
            "goods_name" => $name,
            "f_qty" => (float)($row["f_qty"] ?? 0),
            "f_price" => (float)($row["f_price"] ?? 0),
            "sal_fixed" => $fixed,
            "sal_pct" => $pct,
            "append_time" => (string)($row["append_time"] ?? ''),
        ];
    }

    /**
     * Attendance intervals clipped to calendar day [00:00:00 .. 23:59:59].
     *
     * @return array<int, array{0: int, 1: int}>
     */
    private function attendanceWindowsOnDay(int $staff, string $day): array
    {
        $dayStart = strtotime($day . ' 00:00:00');
        $dayEnd = strtotime($day . ' 23:59:59');
        if ($dayStart === false || $dayEnd === false) {
            return [];
        }

        $sql = <<<SQL
        SELECT f_in, f_out
        FROM s_attendance
        WHERE f_worker = ?
          AND f_out IS NOT NULL
          AND f_in <= ?
          AND f_out >= ?
        ORDER BY f_in
        SQL;

        $rows = $this->select(
            $sql,
            'iss',
            [$staff, date('Y-m-d H:i:s', $dayEnd), date('Y-m-d H:i:s', $dayStart)]
        )->fetch_all(MYSQLI_ASSOC);

        $windows = [];
        foreach ($rows as $row) {
            $inTs = strtotime((string)($row['f_in'] ?? ''));
            $outTs = strtotime((string)($row['f_out'] ?? ''));
            if ($inTs === false || $outTs === false || $outTs < $inTs) {
                continue;
            }
            $start = max($inTs, $dayStart);
            $end = min($outTs, $dayEnd);
            if ($end >= $start) {
                $windows[] = [$start, $end];
            }
        }

        return $windows;
    }

    /**
     * @param array<int, array{0: int, 1: int}> $windows
     */
    private function isTimestampInWindows(int $ts, array $windows): bool
    {
        foreach ($windows as [$start, $end]) {
            if ($ts >= $start && $ts <= $end) {
                return true;
            }
        }

        return false;
    }

    /**
     * Clamp fixed + calculated (without bonus): trim calculated first, then fixed.
     *
     * @return array{0: float, 1: float}
     */
    private function clampSalaryBase(float $fixed, float $calculated, array $formula): array
    {
        $minVal = (float)($formula["f_min"] ?? 0);
        $maxVal = (float)($formula["f_max"] ?? 0);
        $sum = $fixed + $calculated;

        if ($minVal > 0.0001 && $sum < $minVal - 0.0001) {
            $calculated += $minVal - $sum;
            $sum = $fixed + $calculated;
        }

        if ($maxVal > 0.0001 && $sum > $maxVal + 0.0001) {
            $excess = $sum - $maxVal;
            $fromCalc = min($calculated, $excess);
            $calculated -= $fromCalc;
            $excess -= $fromCalc;
            if ($excess > 0.0001) {
                $fixed = max(0.0, $fixed - $excess);
            }
        }

        return [$fixed, $calculated];
    }
}
