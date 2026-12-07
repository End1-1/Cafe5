<?php
# © 2026 , Kudryashov Vasili
# Mobile journal: documents + first goods names preview.

require_once __DIR__ . "/index.php";

class Journal extends Auth
{
    public function get($params)
    {
        $date1 = date('Y-m-d', strtotime($params->date1 ?? 'now'));
        $date2 = date('Y-m-d', strtotime($params->date2 ?? 'now'));
        if ($date1 === '1970-01-01') {
            $date1 = date('Y-m-d');
        }
        if ($date2 === '1970-01-01') {
            $date2 = date('Y-m-d');
        }

        $sqlWhere = " WHERE CAST(sd.f_doc_date AS DATE) BETWEEN ? AND ? ";
        $bindTypes = "ssss";
        $bindValues = [Translator::$locale, Translator::$locale, $date1, $date2];

        $typeId = (int)($params->type_id ?? 0);
        if ($typeId > 0) {
            $sqlWhere .= " AND sd.f_doc_type = ? ";
            $bindTypes .= "i";
            $bindValues[] = $typeId;
        }

        if (property_exists($params, "status_id") && $params->status_id !== '' && $params->status_id !== null) {
            if (is_numeric($params->status_id)) {
                $sqlWhere .= " AND sd.f_status = ? ";
                $bindTypes .= "i";
                $bindValues[] = (int)$params->status_id;
            }
        }

        $storeId = (int)($params->store_id ?? 0);
        if ($storeId > 0) {
            $sqlWhere .= " AND (sd.f_store_in = ? OR sd.f_store_out = ?) ";
            $bindTypes .= "ii";
            $bindValues[] = $storeId;
            $bindValues[] = $storeId;
        }

        // Only input / output / movement for the mobile app.
        $sqlWhere .= " AND sd.f_doc_type IN (1, 2, 3) ";

        $sql = <<<SQL
            SELECT
                sd.f_id,
                sd.f_doc_type,
                sd.f_status,
                COALESCE(ld_status.f_value, CAST(sd.f_status AS CHAR)) AS f_status_name,
                COALESCE(ld_type.f_value, CAST(sd.f_doc_type AS CHAR)) AS f_type_name,
                date_fmt(sd.f_doc_date) AS f_doc_date,
                sd.f_user_id,
                COALESCE(si.f_name, '') AS f_store_in_name,
                COALESCE(so.f_name, '') AS f_store_out_name,
                money_fmt(sd.f_sum) AS f_sum,
                COALESCE(NULLIF(TRIM(p.f_taxname), ''), NULLIF(TRIM(p.f_name), ''), '') AS f_partner_name,
                COALESCE(JSON_VALUE(sd.f_data, '$.comment'), '') AS f_comment
            FROM store_document sd
            LEFT JOIN c_storages si ON si.f_id = sd.f_store_in
            LEFT JOIN c_storages so ON so.f_id = sd.f_store_out
            LEFT JOIN c_partners p ON p.f_id = sd.f_partner
            LEFT JOIN l_dictionary ld_status
                ON ld_status.f_dict_id = sd.f_status
               AND ld_status.f_dict = 'store_statuses'
               AND ld_status.f_lang = ?
            LEFT JOIN l_dictionary ld_type
                ON ld_type.f_dict_id = sd.f_doc_type
               AND ld_type.f_dict = 'store_types'
               AND ld_type.f_lang = ?
            {$sqlWhere}
            ORDER BY sd.f_doc_date DESC, sd.f_user_id DESC
            LIMIT 300
        SQL;

        $docs = $this->select($sql, $bindTypes, $bindValues)->fetch_all(MYSQLI_ASSOC);
        $previews = $this->loadItemPreviews(array_column($docs ?: [], "f_id"), 3);

        $rows = [];
        foreach ($docs ?: [] as $d) {
            $id = (string)$d["f_id"];
            $prev = $previews[$id] ?? ["names" => [], "total" => 0];
            $rows[] = [
                "id" => $id,
                "doc_type" => (int)$d["f_doc_type"],
                "status" => (int)$d["f_status"],
                "status_name" => (string)$d["f_status_name"],
                "type_name" => (string)$d["f_type_name"],
                "date" => (string)$d["f_doc_date"],
                "number" => (string)($d["f_user_id"] ?? ""),
                "store_in" => (string)$d["f_store_in_name"],
                "store_out" => (string)$d["f_store_out_name"],
                "sum" => (string)$d["f_sum"],
                "partner" => (string)$d["f_partner_name"],
                "comment" => (string)$d["f_comment"],
                "items" => $prev["names"],
                "items_total" => $prev["total"],
                "items_preview" => $this->formatPreview($prev["names"], $prev["total"]),
            ];
        }

        $this->result["rows"] = $rows;
        $this->echoResult();
    }

    /** @param list<string> $docIds */
    private function loadItemPreviews(array $docIds, int $limit): array
    {
        $out = [];
        if (empty($docIds)) {
            return $out;
        }

        $placeholders = implode(",", array_fill(0, count($docIds), "?"));
        $types = str_repeat("s", count($docIds));
        $sql = <<<SQL
            SELECT su.f_doc, g.f_name, su.f_row
            FROM store_user su
            LEFT JOIN c_goods g ON g.f_id = su.f_item_id
            WHERE su.f_doc IN ({$placeholders})
            ORDER BY su.f_doc, su.f_row, su.f_id
        SQL;
        $rows = $this->select($sql, $types, array_values($docIds))->fetch_all(MYSQLI_ASSOC);

        foreach ($rows ?: [] as $r) {
            $doc = (string)$r["f_doc"];
            if (!isset($out[$doc])) {
                $out[$doc] = ["names" => [], "total" => 0];
            }
            $out[$doc]["total"]++;
            if (count($out[$doc]["names"]) < $limit) {
                $name = trim((string)($r["f_name"] ?? ""));
                if ($name !== "") {
                    $out[$doc]["names"][] = $name;
                }
            }
        }

        return $out;
    }

    private function formatPreview(array $names, int $total): string
    {
        if (empty($names)) {
            return "";
        }
        $text = implode(", ", $names);
        $extra = $total - count($names);
        if ($extra > 0) {
            $text .= " +" . $extra;
        }
        return $text;
    }
}
