<?php
# © 2026 , Kudryashov Vasili
# Created: 2026-02-06 17:03:39
# Last Modified: 2026-12-18 14:38:00

require_once __DIR__ . "/index.php";

class Partners extends Auth
{

    private $validator;
    public function __construct()
    {
        // require (not require_once): require_once returns true if file was already loaded.
        $this->validator = require __DIR__ . "/dict-validators.php";
        return parent::__construct();
    }

    public function GetPartnerData($id)
    {
        $partnerId = (int)$id;
        if ($partnerId <= 0 || !is_array($this->validator)) {
            return null;
        }
        $sql = $this->validator["select"]["c_partners"]["sql"] ?? "";
        if ($sql === "") {
            return null;
        }
        $sql = str_replace("1=1", "p.f_id=?", $sql);
        $locale = Translator::$locale ?? "hy";
        return $this->select($sql, "ssi", [$locale, $locale, $partnerId])->fetch_assoc() ?: null;
    }

    public function Get($params)
    {
        $id = (int)($params->f_id ?? $params->id ?? 0);
        $partner = $this->GetPartnerData($id);
        if (!$partner) {
            dieWithCode("Partner not found");
        }
        $this->result["status"] = 1;
        $this->result["partner"] = $partner;
        $this->echoResult();
    }

    public function GetByTin($params)
    {
        $tin = trim((string)($params->f_taxcode ?? ""));
        if ($tin === "") {
            dieWithCode("f_taxcode is required");
        }
        $row = $this->select(
            "select f_id from c_partners where f_taxcode=? and f_state>0 limit 1",
            "s",
            [$tin]
        )->fetch_assoc();
        if (!$row) {
            dieWithCode("Partner not found");
        }
        $this->result["partner"] = $this->GetPartnerData((int)$row["f_id"]);
        $this->echoResult();
    }

    public function Save($params)
    {

        if (!is_array($this->validator) || !isset($this->validator["save"]["c_partners"])) {
            dieWithCode("Partner validators not loaded");
        }
        $data = $this->ValidateParams($params, $this->validator["save"]["c_partners"]);
        $this->ensurePartnerCategory((int)($data->f_category ?? 0));
        $this->ensurePartnerGroup((int)($data->f_group ?? 0));
        $isNew = empty($data->f_id);
        if ($isNew) {
            $data->f_id = $this->insert("c_partners", $data);
        } else {
            $this->update("c_partners", $data, $data->f_id);
        }
        $partner = $this->GetPartnerData($data->f_id);
        if (!$partner) {
            dieWithCode("Partner saved but could not be reloaded");
        }
        $this->result["status"] = 1;
        $this->result["partner"] = $partner;

        try {
            $notify = require __DIR__ . "/../../worker/ws-notify.php";
            if (is_object($notify) && method_exists($notify, "notify")) {
                $notify->notify("partners", (int)$data->f_id, $isNew);
            }
        } catch (Throwable $e) {
            // WS notify must not fail partner save
        }

        $this->echoResult();
    }

    /**
     * Superadmin only. Rewrites partner history to partner 1, then deletes the partner.
     */
    public function Remove($params)
    {
        if ($this->currentUserId() !== 1) {
            dieWithCode(Translator::t("Only superadmin can delete partner"));
        }

        $id = (int)($params->f_id ?? $params->id ?? 0);
        if ($id <= 0) {
            dieWithCode(Translator::t("Id is required"));
        }
        if ($id === 1) {
            dieWithCode(Translator::t("Default partner cannot be deleted"));
        }

        $partner = $this->select(
            "SELECT f_id, COALESCE(f_name, '') AS f_name FROM c_partners WHERE f_id = ?",
            "i",
            [$id]
        )->fetch_assoc();
        if (!$partner) {
            dieWithCode(Translator::t("Partner not found"), 404);
        }

        $fallback = $this->select("SELECT f_id FROM c_partners WHERE f_id = 1")->fetch_assoc();
        if (!$fallback) {
            dieWithCode(Translator::t("Default partner (1) not found"));
        }

        $this->beginTransaction();
        try {
            $this->reassignPartnerHistory($id, 1);
            $this->delete("c_partners", $id);
            $this->commit();
        } catch (Throwable $e) {
            $this->rollback();
            dieWithCode($e->getMessage());
        }

        try {
            $notify = require __DIR__ . "/../../worker/ws-notify.php";
            if (is_object($notify) && method_exists($notify, "notify")) {
                $notify->notify("partners", $id, false);
            }
        } catch (Throwable $e) {
            // WS notify must not fail partner delete
        }

        $this->result["status"] = 1;
        $this->result["message"] = Translator::t("Deleted");
        $this->echoResult();
    }

    /** Move every partner reference from $fromId to $toId before the partner row is deleted. */
    private function reassignPartnerHistory(int $fromId, int $toId): void
    {
        $refs = [
            ["store_document", "f_partner"],
            ["a_header", "f_partner"],
            ["cash_debts", "f_partner"],
            ["b_clients_debts", "f_costumer"],
            ["o_header", "f_partner"],
            ["o_draft_sale", "f_partner"],
            ["o_goods_serial", "f_partner"],
            ["o_goods", "f_guest"],
            ["o_additional", "f_customer"],
            ["op_header", "f_customer"],
            ["o_header_hotel", "f_guest"],
            ["o_preorder", "f_guest"],
            ["o_route", "f_partner"],
            ["o_route_exec", "f_partner"],
            ["c_goods", "f_supplier"],
            ["c_storages", "f_partner"],
            ["c_goods_partner", "f_partner"],
            ["c_goods_special_prices", "f_partner"],
            ["b_discount_ops", "f_partner_id"],
            ["b_cards_discount", "f_client"],
            ["b_discount_cards", "f_client"],
            ["b_accumulate_cards", "f_client"],
            ["b_gift_card", "f_costumer"],
            ["b_car", "f_costumer"],
        ];

        foreach ($refs as [$table, $column]) {
            if (!$this->columnExists($table, $column)) {
                continue;
            }
            $this->select(
                "UPDATE `$table` SET `$column` = ? WHERE `$column` = ?",
                "ii",
                [$toId, $fromId],
                true
            );
        }

        if ($this->columnExists("o_header", "f_data")) {
            $this->select(
                "UPDATE o_header
                 SET f_data = JSON_SET(f_data, '$.f_guest.f_guest_id', ?)
                 WHERE f_data IS NOT NULL
                   AND JSON_VALID(f_data)
                   AND CAST(JSON_UNQUOTE(JSON_EXTRACT(f_data, '$.f_guest.f_guest_id')) AS UNSIGNED) = ?",
                "ii",
                [$toId, $fromId],
                true
            );
        }

        if ($this->columnExists("as_convert", "f_tableid")) {
            $this->select(
                "DELETE FROM as_convert WHERE f_table = 'c_partners' AND f_tableid = ?",
                "i",
                [$fromId],
                true
            );
        }
    }

    private function columnExists(string $table, string $column): bool
    {
        $row = $this->select(
            "SELECT 1
             FROM information_schema.COLUMNS
             WHERE TABLE_SCHEMA = DATABASE()
               AND TABLE_NAME = ?
               AND COLUMN_NAME = ?
             LIMIT 1",
            "ss",
            [$table, $column]
        )->fetch_assoc();
        return $row !== null;
    }

    /** Ensure FK target exists. Categories match c_partners_category: 1 main, 2 supplier, 3 customer. */
    private function ensurePartnerCategory(int $id): void
    {
        $defaults = [
            1 => "General",
            2 => "Supplier",
            3 => "Customer",
        ];
        $this->ensureLookupRow("c_partners_category", $id, $defaults, "f_category");
    }

    private function ensurePartnerGroup(int $id): void
    {
        $defaults = [
            1 => "Main",
            2 => "Retail",
            3 => "Shop",
        ];
        $this->ensureLookupRow("c_partners_group", $id, $defaults, "f_group");
    }

    private function ensureLookupRow(string $table, int $id, array $defaults, string $field): void
    {
        if ($id <= 0) {
            dieWithCode("$field is required");
        }
        $row = $this->select("select f_id from `$table` where f_id=?", "i", [$id])->fetch_assoc();
        if ($row) {
            return;
        }
        if (!isset($defaults[$id])) {
            dieWithCode("Unknown $field: $id");
        }
        $this->select(
            "insert ignore into `$table` (f_id, f_name) values (?, ?)",
            "is",
            [$id, $defaults[$id]],
            true
        );
    }
}
