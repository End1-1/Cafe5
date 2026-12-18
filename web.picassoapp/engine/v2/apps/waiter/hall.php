<?php
# © 2025 , Kudryashov Vasili
# Created: 2025-12-21 11:51:39
# Last Modified: 2026-05-03 13:00:00
require_once __DIR__ . "/index.php";
require_once __DIR__ . "/../ararix/guest-session.php";

class Hall extends Auth
{
    public function get($params)
    {
        // f_receipt_footer may be absent until run_update; do not break halls/tables for Waiter.
        $receiptFooterSql = "'' AS f_receipt_footer";
        try {
            if ($this->select("SHOW COLUMNS FROM h_halls LIKE 'f_receipt_footer'")->num_rows > 0) {
                $receiptFooterSql = "COALESCE(h.f_receipt_footer, '') AS f_receipt_footer";
            }
        } catch (Exception $e) {
            $receiptFooterSql = "'' AS f_receipt_footer";
        }

        // 1. Получаем список залов
        $sqlHalls = <<<EOD
        SELECT h.f_id, h.f_name, h.f_settings,
               {$receiptFooterSql},
               s.f_config AS f_data
        FROM h_halls h 
        LEFT JOIN sys_json_config s ON s.f_id = h.f_settings
        EOD;
        $halls = $this->select($sqlHalls)->fetch_all(MYSQLI_ASSOC);

        // 2. Получаем список столов с активными заказами
        // Фильтр по номеру заказа — в PHP (регистронезависимо, без LIKE/collation в SQL).
        $hourlyStartOnOpenSql = "0 AS f_hourly_start_on_open";
        try {
            if ($this->select("SHOW COLUMNS FROM h_tables LIKE 'f_hourly_start_on_open'")->num_rows > 0) {
                $hourlyStartOnOpenSql = "COALESCE(t.f_hourly_start_on_open, 0) AS f_hourly_start_on_open";
            }
        } catch (Exception $e) {
            $hourlyStartOnOpenSql = "0 AS f_hourly_start_on_open";
        }

        $sqlTables = <<<EOD
        SELECT 
            t.f_id, 
            t.f_hall, 
            t.f_name,
            t.f_hourly,
            {$hourlyStartOnOpenSql},
            oh.f_staff, 
            oh.f_amounttotal AS f_amount,
            json_value(oh.f_data, '$.f_time_open') AS f_time_open,
            oh.f_prefix,
            concat(u.f_last, ' ', left(u.f_first, 1), '.') AS f_current_staff_name,
            CASE 
                WHEN cast(json_value(oh.f_data, '$.f_precheck') AS INT) > 0 THEN 3
                WHEN length(coalesce(oh.f_id,'')) > 0 THEN 2        
                ELSE 1 
            END AS f_table_state,
            t.f_special_config, 
            json_merge_patch(
                ifnull(oh.f_data, '{}'), 
                ifnull(s.f_config, '{}')
            ) AS f_data
        FROM h_tables t
        LEFT JOIN o_header oh ON oh.f_table = t.f_id AND oh.f_state = 1
        LEFT JOIN s_user u ON u.f_id = oh.f_staff
        LEFT JOIN sys_json_config s ON s.f_id = t.f_special_config
        ORDER BY t.f_id
        EOD;

        $tables = $this->select($sqlTables)->fetch_all(MYSQLI_ASSOC);

        // 3. Фильтруем в PHP, если передан номер заказа (o_header.f_prefix)
        $orderNumber = isset($params->order_number) ? trim((string)$params->order_number) : '';

        if ($orderNumber !== '') {
            $tables = array_values(array_filter($tables, function ($t) use ($orderNumber) {
                $prefix = (string)($t['f_prefix'] ?? '');
                if ($prefix === '') {
                    return false;
                }

                return mb_stripos($prefix, $orderNumber) !== false;
            }));
        }

        $signals = guest_open_signal_map($this);
        foreach ($tables as &$tableRow) {
            $mark = $signals[(int)($tableRow["f_id"] ?? 0)] ?? null;
            $tableRow["f_comment"] = $mark["comment"] ?? "";
            $tableRow["f_guest_signal"] = (int)($mark["signal"] ?? 0);
            $tableRow["f_guest_signals"] = $mark["kinds"] ?? [];
        }
        unset($tableRow);

        // 4. Отдаем результат
        $this->result["halls"] = $halls;
        $this->result["tables"] = $tables;
        $this->echoResult();
    }

    /** Open guest calls (waiter / bill / assistance) for the requests screen. */
    public function signals($params)
    {
        if (!guest_table_exists($this, "guest_table_signal")) {
            $this->result["signals"] = [];
            $this->echoResult();
            return;
        }
        $rows = $this->select(
            "SELECT s.f_id, s.f_table_id, s.f_kind, s.f_created, s.f_header, s.f_state,
                    COALESCE(t.f_name, '') AS f_table_name
             FROM guest_table_signal s
             LEFT JOIN h_tables t ON t.f_id = s.f_table_id
             WHERE s.f_state = 1
             ORDER BY s.f_created DESC"
        )->fetch_all(MYSQLI_ASSOC);
        $this->result["signals"] = $rows;
        $this->echoResult();
    }

    public function closeSignal($params)
    {
        $table = (int)($params->table ?? 0);
        $kind = strtolower(trim((string)($params->kind ?? "")));
        if ($table <= 0 || $kind === "") {
            dieWithCode(Translator::t("Missing id"));
        }
        guest_signal_close($this, $table, [$kind]);
        $this->echoResult();
    }
}
