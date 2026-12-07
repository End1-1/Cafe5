<?php
# © 2026 , Kudryashov Vasili
# Catalog lists for the mobile store SPA.

require_once __DIR__ . "/index.php";

class Init extends Auth
{
    public function get($params)
    {
        $stores = $this->select(
            "SELECT f_id, f_name FROM c_storages WHERE COALESCE(f_state, 1) = 1 ORDER BY f_name",
            "",
            []
        )->fetch_all(MYSQLI_ASSOC);

        $groups = $this->select(
            "SELECT f_id, f_name FROM c_groups ORDER BY f_name",
            "",
            []
        )->fetch_all(MYSQLI_ASSOC);

        $units = $this->select(
            "SELECT f_id, f_name FROM c_units ORDER BY f_name",
            "",
            []
        )->fetch_all(MYSQLI_ASSOC);

        $partners = $this->select(
            "SELECT f_id,
                    COALESCE(NULLIF(TRIM(f_taxname), ''), NULLIF(TRIM(f_name), ''), CONCAT('#', f_id)) AS f_name
             FROM c_partners
             WHERE COALESCE(f_state, 1) > 0
               AND (COALESCE(f_category, 0) IN (0, 1, 2) OR f_category IS NULL)
             ORDER BY f_name
             LIMIT 500",
            "",
            []
        )->fetch_all(MYSQLI_ASSOC);

        $this->result["stores"] = array_map(static function ($r) {
            return ["id" => (int)$r["f_id"], "name" => (string)$r["f_name"]];
        }, $stores ?: []);

        $this->result["groups"] = array_map(static function ($r) {
            return ["id" => (int)$r["f_id"], "name" => (string)$r["f_name"]];
        }, $groups ?: []);

        $this->result["units"] = array_map(static function ($r) {
            return ["id" => (int)$r["f_id"], "name" => (string)$r["f_name"]];
        }, $units ?: []);

        $this->result["partners"] = array_map(static function ($r) {
            return ["id" => (int)$r["f_id"], "name" => (string)$r["f_name"]];
        }, $partners ?: []);

        $this->result["doc_types"] = [
            ["id" => 1, "name" => Translator::t("Input")],
            ["id" => 2, "name" => Translator::t("Output")],
            ["id" => 3, "name" => Translator::t("Movement")],
        ];
        $this->result["doc_statuses"] = [
            ["id" => 0, "name" => Translator::t("Draft")],
            ["id" => 1, "name" => Translator::t("Posted")],
        ];

        $user = $this->user ?? [];
        $this->result["user"] = [
            "id" => (int)($user["f_id"] ?? 0),
            "name" => trim(((string)($user["f_first"] ?? "")) . " " . ((string)($user["f_last"] ?? ""))),
            "login" => (string)($user["f_login"] ?? ""),
        ];

        $this->echoResult();
    }
}
